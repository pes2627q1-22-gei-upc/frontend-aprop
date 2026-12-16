import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/auth/google_sign_in_initializer.dart';
import '../../../core/l10n/locale_controller.dart';
import '../../../core/l10n/pending_language.dart';
import '../models/app_user.dart';
import '../models/auth_failure.dart';
import '../models/auth_session_failure.dart';
import '../repositories/auth_session_access.dart';
import '../models/user_profile.dart';
import '../repositories/auth_repository.dart';
import '../repositories/user_sync_repository.dart';
import 'firebase_auth_failure.dart';

/// Comptes reals amb Firebase Auth: correu i contrasenya, i Google (a
/// Android amb el selector del sistema i a la web amb una finestra emergent).
///
/// El nom d'usuari és al backend ([UserSyncRepository]). El nom i els cognoms
/// van provisionalment al `displayName` de Firebase, fins que el backend els
/// desi (DP-026).
class FirebaseAuthRepository implements AuthRepository, AuthSessionAccess {
  FirebaseAuthRepository({
    required this._userSync,
    FirebaseAuth? auth,
    GoogleSignIn? googleSignIn,
    SharedPreferencesAsync? preferences,
  }) : _auth = auth ?? FirebaseAuth.instance,
       _googleSignIn = googleSignIn ?? GoogleSignIn.instance,
       _preferences = preferences ?? SharedPreferencesAsync();

  /// Idioma dels correus que envia Firebase (verificació del compte i
  /// restabliment de la contrasenya): el de l'app en aquell moment.
  static String get _emailLanguage => LocaleController.active.languageCode;

  final UserSyncRepository _userSync;
  final FirebaseAuth _auth;
  final GoogleSignIn _googleSignIn;

  /// Còpia de l'últim nom d'usuari conegut, per si el backend no respon.
  final SharedPreferencesAsync _preferences;

  /// Perfils ja consultats en aquesta sessió, per no preguntar-los al backend
  /// cada vegada que Firebase avisa d'un canvi (com renovar el token).
  final Map<String, UserProfile> _profiles = {};

  /// Avisa que l'usuari ha canviat sense que Firebase ho emeti: el nom
  /// d'usuari desat al dispositiu o la verificació del correu en recarregar.
  final StreamController<void> _localChanges = StreamController.broadcast();

  String? _scopeUid;
  Object? _sessionScope;
  Object? _closingScope;

  @override
  Object? get sessionScope {
    _observeIdentity(_auth.currentUser);
    return identical(_closingScope, _sessionScope) ? null : _sessionScope;
  }

  void _observeIdentity(User? user) {
    if (_scopeUid == user?.uid) return;
    if (_scopeUid case final previous?) _profiles.remove(previous);
    _scopeUid = user?.uid;
    _sessionScope = user == null ? null : Object();
  }

  @override
  void reportAccountDeactivated(Object? scope) {
    if (scope == null || !identical(scope, sessionScope)) return;
    if (_scopeUid case final uid?) _profiles.remove(uid);
    _localChanges.addError(
      AuthSessionFailure(AuthFailure.accountDeactivated, scope),
    );
  }

  @override
  Stream<AppUser?> authStateChanges() {
    late final StreamController<User?> changes;
    StreamSubscription<User?>? firebaseChanges;
    StreamSubscription<void>? localChanges;

    changes = StreamController<User?>(
      onListen: () {
        firebaseChanges = _auth.userChanges().listen(
          (user) {
            _observeIdentity(user);
            changes.add(user);
          },
          onError: (Object error, StackTrace stack) {
            if (error is FirebaseAuthException &&
                error.code == 'user-disabled') {
              final scope = sessionScope;
              if (scope != null) {
                changes.addError(
                  AuthSessionFailure(AuthFailure.accountDeactivated, scope),
                  stack,
                );
                return;
              }
              changes.addError(AuthFailure.accountDeactivated, stack);
              return;
            }
            changes.addError(error, stack);
          },
        );
        localChanges = _localChanges.stream.listen(
          (_) => changes.add(_auth.currentUser),
          onError: changes.addError,
        );
      },
      onCancel: () async {
        await firebaseChanges?.cancel();
        await localChanges?.cancel();
      },
    );

    // `asyncMap` respecta l'ordre: un canvi antic no pot arribar després d'un
    // de més nou encara que trigui més a llegir el nom d'usuari.
    return changes.stream.asyncMap(_toAppUser);
  }

  @override
  Future<void> signIn({
    required String usernameOrEmail,
    required String password,
  }) async {
    // TODO(DP-026): entrar amb el nom d'usuari depèn d'un endpoint del backend.
    if (!usernameOrEmail.contains('@')) throw AuthFailure.emailRequired;

    await _run(
      () => _auth.signInWithEmailAndPassword(
        email: usernameOrEmail,
        password: password,
      ),
      failureFromCode: signInFailureFromFirebaseCode,
    );
  }

  @override
  Future<void> register({
    required String firstName,
    required String lastName,
    required String username,
    required String email,
    required String password,
  }) async {
    final credential = await _run(
      () => _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      ),
    );
    final user = credential.user!;

    // A partir d'aquí el compte ja existeix i AuthGate ja mostra la
    // verificació del correu. Si un pas posterior fallés i es mostrés l'error,
    // tornar a enviar el formulari diria «ja hi ha un compte amb aquest
    // correu». Per això no s'aturen: el correu es pot reenviar des de la
    // pantalla de verificació.
    // Si el nom d'usuari ja és d'algú altre, l'usuari en triarà un altre
    // després de verificar el correu, i la pantalla li explicarà per què.
    await _ignoreFailure(() => user.updateDisplayName('$firstName $lastName'));
    await _ignoreFailure(() async {
      try {
        final profile = await _syncUsername(user.uid, username);
        if (profile.created) {
          // TODO(DP-079): new accounts default to 'ca' on the backend; push
          // the locally selected language immediately after creation. If it
          // fails, it stays pending and is retried on the next sign-in.
          await _ignoreFailure(() => _pushInitialLanguage(user.uid));
        }
        await _saveName(user.uid, '$firstName $lastName');
      } on AuthFailure catch (failure) {
        if (failure != AuthFailure.usernameAlreadyInUse) rethrow;
        await _preferences.setString(_rejectedUsernameKey(user.uid), username);
      }
    });
    await _ignoreFailure(() => _sendEmailVerification(user));
    _localChanges.add(null);
  }

  @override
  Future<bool> signInWithGoogle() async {
    if (kIsWeb) return _signInWithGooglePopup();

    await _initializeGoogle();

    final GoogleSignInAccount account;
    try {
      // Obre el selector de comptes del sistema.
      account = await _googleSignIn.authenticate();
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) return false;
      rethrow;
    }

    final idToken = account.authentication.idToken;
    if (idToken == null) {
      throw StateError('Google no ha retornat el token del compte.');
    }

    await _run(
      () => _auth.signInWithCredential(
        GoogleAuthProvider.credential(idToken: idToken),
      ),
    );
    return true;
  }

  /// A la web, Firebase obre la finestra emergent de Google. S'ha de cridar
  /// sense cap `await` abans: si no, el navegador no la considera una acció
  /// de l'usuari i la bloqueja.
  Future<bool> _signInWithGooglePopup() async {
    final scope = sessionScope;
    try {
      await _auth.signInWithPopup(GoogleAuthProvider());
      return true;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'popup-closed-by-user' ||
          e.code == 'cancelled-popup-request') {
        return false;
      }
      if (e.code == 'user-disabled') reportAccountDeactivated(scope);
      throw authFailureFromFirebaseCode(e.code) ?? e;
    }
  }

  @override
  Future<void> chooseUsername(String username) async {
    final user = _requireCurrentUser();
    final profile = await _syncUsername(user.uid, username);
    if (profile.created) {
      await _ignoreFailure(() => _pushInitialLanguage(user.uid));
    }
    // Primer accés amb Google (o nom rebutjat en registrar-se): el backend
    // encara no té el nom, i el de Firebase és el bo.
    if (profile.name.isEmpty) {
      await _ignoreFailure(() => _saveName(user.uid, user.displayName ?? ''));
    }
    _localChanges.add(null);
  }

  @override
  Future<void> sendEmailVerification() {
    return _run(() => _sendEmailVerification(_requireCurrentUser()));
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    try {
      await _run(() async {
        await _auth.setLanguageCode(_emailLanguage);
        await _auth.sendPasswordResetEmail(email: email);
      });
    } on FirebaseAuthException catch (e) {
      // Sense compte amb aquest correu, com si s'hagués enviat: no es pot
      // revelar quins correus estan registrats.
      if (e.code == 'user-not-found') return;
      rethrow;
    }
  }

  @override
  Future<bool> checkEmailVerified() async {
    await _run(_requireCurrentUser().reload);

    final verified = _auth.currentUser?.emailVerified ?? false;
    // Recarregar no sempre fa emetre `userChanges`: ho forcem perquè
    // AuthGate deixi passar l'usuari.
    if (verified) _localChanges.add(null);
    return verified;
  }

  /// Firebase el renova sol quan està a punt de caducar (dura una hora).
  @override
  Future<String?> currentIdToken() => _run(
    () async => sessionScope == null ? null : _auth.currentUser?.getIdToken(),
  );

  @override
  Future<void> deleteAccount() async {
    final deletedByServer = await _syncOperation(_userSync.deleteAccount);
    // Sense backend, el compte de Firebase s'esborra des d'aquí.
    if (!deletedByServer) await _run(() => _requireCurrentUser().delete());
    await signOut();
  }

  @override
  Future<void> signOut() async {
    final owner = sessionScope;
    final uid = _scopeUid;
    _closingScope = owner;
    try {
      if (uid != null) _profiles.remove(uid);
      _observeIdentity(_auth.currentUser);
      if (identical(owner, _sessionScope)) await _auth.signOut();
    } finally {
      if (identical(_closingScope, owner)) _closingScope = null;
      _observeIdentity(_auth.currentUser);
    }
    // Firebase access is already closed. Provider cleanup must not sign out a
    // later account or prevent returning to the login screen.
    if (!kIsWeb) unawaited(_cleanupGoogle());
  }

  Future<void> _cleanupGoogle() async {
    if (_auth.currentUser != null) return;
    try {
      await _initializeGoogle();
      if (_auth.currentUser == null) await _googleSignIn.signOut();
    } catch (_) {
      // Firebase already signed out. Provider cleanup never gates app access.
    }
  }

  Future<void> _sendEmailVerification(User user) async {
    await _auth.setLanguageCode(_emailLanguage);
    await user.sendEmailVerification();
  }

  /// El paquet de Google s'ha d'inicialitzar una sola vegada. L'identificador
  /// del client web el llegeix de `google-services.json`. Si falla, es torna a
  /// provar la vegada següent.
  Future<void> _initializeGoogle() =>
      ensureGoogleSignInInitialized(_googleSignIn);

  Future<AppUser?> _toAppUser(User? user) async {
    if (user == null) return null;

    final scope = sessionScope;
    if (scope == null || _auth.currentUser?.uid != user.uid) {
      throw const AuthSessionChanged();
    }
    final UserProfile? profile;
    try {
      profile = await _profileFor(user);
    } on AuthFailure catch (failure) {
      if (failure == AuthFailure.accountDeactivated) {
        throw AuthSessionFailure(failure, scope);
      }
      rethrow;
    }
    if (!identical(scope, sessionScope)) throw const AuthSessionChanged();
    final username = profile?.username;
    // El nom del backend mana; mentre no en té, el de Firebase.
    final name = profile?.name ?? '';
    final (firstName, lastName) = splitDisplayName(
      name.isNotEmpty ? name : user.displayName,
    );
    final serverId = profile?.id ?? '';
    final rejected = username == null
        ? await _preferences.getString(_rejectedUsernameKey(user.uid))
        : null;
    _checkScope(user.uid, scope);
    return AppUser(
      id: user.uid,
      serverId: serverId.isEmpty ? null : serverId,
      email: user.email ?? '',
      firstName: firstName,
      lastName: lastName,
      emailVerified: user.emailVerified,
      username: username,
      rejectedUsername: rejected,
    );
  }

  /// Perfil del backend, o `null` si encara no té nom d'usuari.
  Future<UserProfile?> _profileFor(User user) async {
    final uid = user.uid;
    final owner = _requireScope(uid);
    final known = _profiles[uid];
    if (known != null) return known;

    try {
      final profile = await _syncOperation(() => _userSync.sync());
      if (profile == null) return null;
      await _remember(uid, profile, owner);
      // Si en registrar-se no es va poder desar el nom, es torna a provar.
      if (profile.name.isEmpty) {
        await _ignoreFailure(() => _saveName(uid, user.displayName ?? ''));
      }
      return _profiles[uid];
    } catch (error) {
      if (error == AuthFailure.accountDeactivated ||
          error is AuthSessionFailure ||
          error is AuthSessionChanged) {
        rethrow;
      }
      // Sense connexió no es demana un nom nou: es fa servir l'últim conegut.
      debugPrint("Auth: no s’ha pogut consultar el perfil.");
      final username = await _preferences.getString(_cachedUsernameKey(uid));
      _checkScope(uid, owner);
      if (username == null) return null;
      return UserProfile(
        id: await _preferences.getString(_cachedServerIdKey(uid)) ?? '',
        username: username,
        email: '',
        name: await _preferences.getString(_cachedNameKey(uid)) ?? '',
      );
    }
  }

  /// Crea l'usuari al backend amb [username]. Si ja existia, el backend en
  /// conserva el nom original.
  Future<UserProfile> _syncUsername(String uid, String username) async {
    final owner = _requireScope(uid);
    final profile = await _syncOperation(
      () => _userSync.sync(username: username),
    );
    if (profile == null) {
      throw StateError('El backend no ha retornat cap usuari.');
    }
    return _remember(uid, profile, owner);
  }

  /// Conserva la tria per compte fins que el servidor accepti el canvi.
  Future<void> _pushInitialLanguage(String uid) async {
    final owner = _requireScope(uid);
    final language = _emailLanguage;
    final pending = PendingLanguage();
    await pending.save(uid, language);
    _checkScope(uid, owner);
    await _syncOperation(() => _userSync.updateLanguage(language));
    await pending.clearIfMatches(uid, language);
  }

  /// Desa el nom i cognoms al backend (`PATCH /users/me`).
  // TODO(DP-026): el backend només té un camp «name», sense separar el nom
  // dels cognoms.
  Future<void> _saveName(String uid, String name) async {
    if (name.trim().isEmpty) return;
    final owner = _requireScope(uid);
    final profile = await _syncOperation(
      () => _userSync.updateName(name.trim()),
    );
    await _remember(uid, profile, owner);
  }

  Future<UserProfile> _remember(
    String uid,
    UserProfile received,
    Object owner,
  ) async {
    _checkScope(uid, owner);
    // Si una resposta no porta l'identificador, es conserva el que ja se sabia.
    final knownId = _profiles[uid]?.id ?? '';
    final profile = received.id.isNotEmpty || knownId.isEmpty
        ? received
        : UserProfile(
            id: knownId,
            username: received.username,
            email: received.email,
            name: received.name,
          );
    await _preferences.setString(_cachedUsernameKey(uid), profile.username);
    _checkScope(uid, owner);
    await _preferences.setString(_cachedNameKey(uid), profile.name);
    _checkScope(uid, owner);
    if (profile.id.isNotEmpty) {
      await _preferences.setString(_cachedServerIdKey(uid), profile.id);
    }
    // Ja té nom: l'avís del nom rebutjat deixa de tenir sentit.
    _checkScope(uid, owner);
    await _preferences.remove(_rejectedUsernameKey(uid));
    _checkScope(uid, owner);
    _profiles[uid] = profile;
    return profile;
  }

  Object _requireScope(String uid) {
    final scope = sessionScope;
    if (scope == null || _auth.currentUser?.uid != uid) {
      throw const AuthSessionChanged();
    }
    return scope;
  }

  void _checkScope(String uid, Object owner) {
    if (_auth.currentUser?.uid != uid || !identical(owner, sessionScope)) {
      throw const AuthSessionChanged();
    }
  }

  Future<T> _syncOperation<T>(Future<T> Function() operation) async {
    final owner = sessionScope;
    if (owner == null) throw const AuthSessionChanged();
    try {
      final result = await operation();
      if (!identical(owner, sessionScope)) throw const AuthSessionChanged();
      return result;
    } on AuthFailure catch (failure) {
      if (failure == AuthFailure.accountDeactivated) {
        reportAccountDeactivated(owner);
      }
      rethrow;
    } on FirebaseAuthException catch (error) {
      if (error.code == 'user-disabled') {
        reportAccountDeactivated(owner);
        throw AuthFailure.accountDeactivated;
      }
      rethrow;
    }
  }

  String _cachedUsernameKey(String uid) => 'auth.cachedUsername.$uid';

  String _cachedNameKey(String uid) => 'auth.cachedName.$uid';

  String _cachedServerIdKey(String uid) => 'auth.cachedServerId.$uid';

  /// Es desa al dispositiu perquè l'avís sobrevisqui si l'app es tanca abans
  /// de verificar el correu.
  String _rejectedUsernameKey(String uid) => 'auth.rejectedUsername.$uid';

  User _requireCurrentUser() {
    return _auth.currentUser ??
        (throw StateError('No hi ha cap sessió iniciada.'));
  }

  /// Executa una operació de Firebase i en tradueix els errors coneguts.
  Future<T> _run<T>(
    Future<T> Function() operation, {
    AuthFailure? Function(String code) failureFromCode =
        authFailureFromFirebaseCode,
  }) async {
    final scope = sessionScope;
    try {
      return await operation();
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-disabled') reportAccountDeactivated(scope);
      throw failureFromCode(e.code) ?? e;
    }
  }

  Future<void> _ignoreFailure(Future<void> Function() operation) async {
    try {
      await operation();
    } catch (error) {
      if (error == AuthFailure.accountDeactivated) rethrow;
      debugPrint('Auth: pas opcional del registre no completat.');
    }
  }
}

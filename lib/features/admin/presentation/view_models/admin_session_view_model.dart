import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../models/admin_failure.dart';
import '../../models/admin_identity.dart';
import '../../models/admin_moderator.dart';
import '../../repositories/admin_access_repository.dart';
import '../../repositories/admin_auth_repository.dart';

enum AdminSessionState {
  checking,
  signedOut,
  authorized,
  forbidden,
  expired,
  error,
}

class AdminSessionViewModel extends ChangeNotifier {
  AdminSessionViewModel({
    required AdminAuthRepository authRepository,
    required AdminAccessRepository accessRepository,
  }) : _auth = authRepository,
       _access = accessRepository;

  final AdminAuthRepository _auth;
  final AdminAccessRepository _access;
  StreamSubscription<AdminIdentity?>? _subscription;
  AdminIdentity? _identity;
  AdminModerator? _moderator;
  AdminSessionState _state = AdminSessionState.checking;
  AdminFailure? _failure;
  AdminFailure? _loginFailure;
  bool _isBusy = false;
  bool _isSuspended = false;
  bool _isSigningOut = false;
  bool _isDisposed = false;
  int _revision = 0;

  AdminSessionState get state => _state;
  AdminModerator? get moderator => _moderator;
  AdminFailure? get failure => _failure;
  AdminFailure? get loginFailure => _loginFailure;
  bool get isBusy => _isBusy;
  int get sessionVersion => _revision;

  void start() {
    if (_subscription != null || _isDisposed) return;
    _subscription = _auth.identityChanges().listen(
      (identity) {
        _identity = identity;
        _loginFailure = null;
        if (identity == null) {
          _revision++;
          _setState(AdminSessionState.signedOut);
        } else {
          unawaited(verifyAccess());
        }
      },
      onError: (Object error) {
        _revision++;
        _identity = null;
        _setState(AdminSessionState.error, failure: AdminFailure.unexpected);
      },
      onDone: () {
        if (_isDisposed) return;
        _revision++;
        _identity = null;
        _setState(
          AdminSessionState.error,
          failure: AdminFailure.sessionExpired,
        );
      },
    );
  }

  Future<void> verifyAccess() async {
    if (_isDisposed) return;
    if (_isSuspended || _isSigningOut) return;
    if (_identity == null) {
      _setState(AdminSessionState.signedOut);
      return;
    }
    final revision = ++_revision;
    _setState(AdminSessionState.checking);
    try {
      final moderator = await _access.verifyAccess();
      if (_isDisposed || revision != _revision) return;
      _moderator = moderator;
      _state = AdminSessionState.authorized;
      notifyListeners();
    } catch (error) {
      if (_isDisposed || revision != _revision) return;
      final failure = error is AdminFailure ? error : AdminFailure.unexpected;
      _setState(switch (failure) {
        AdminFailure.forbidden => AdminSessionState.forbidden,
        AdminFailure.sessionExpired => AdminSessionState.expired,
        _ => AdminSessionState.error,
      }, failure: failure);
    }
  }

  /// An authenticated admin endpoint can revoke access during a session.
  /// Hide privileged content immediately; retry is an explicit user action.
  void rejectAccess({required bool expired}) {
    if (_isDisposed || _state != AdminSessionState.authorized) return;
    _revision++;
    _setState(
      expired ? AdminSessionState.expired : AdminSessionState.forbidden,
      failure: expired ? AdminFailure.sessionExpired : AdminFailure.forbidden,
    );
  }

  /// Hide privileged content while the browser is inactive. Recheck on resume.
  void suspend() {
    if (_isDisposed) return;
    _isSuspended = true;
    _revision++;
    if (_identity != null) _setState(AdminSessionState.checking);
  }

  Future<void> resume() async {
    if (_isDisposed) return;
    _isSuspended = false;
    await verifyAccess();
  }

  void clearLoginFailure() {
    if (_loginFailure == null || _isDisposed) return;
    _loginFailure = null;
    notifyListeners();
  }

  Future<void> signIn({required String email, required String password}) async {
    if (_isBusy || _isDisposed || _state != AdminSessionState.signedOut) return;
    final trimmed = email.trim();
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(trimmed)) {
      _loginFailure = AdminFailure.invalidEmail;
      notifyListeners();
      return;
    }
    if (password.isEmpty) {
      _loginFailure = AdminFailure.passwordRequired;
      notifyListeners();
      return;
    }
    await _signIn(() async {
      await _auth.signIn(email: trimmed, password: password);
    });
  }

  Future<void> signInWithGoogle() => _signIn(() async {
    await _auth.signInWithGoogle();
  });

  Future<void> _signIn(Future<void> Function() operation) async {
    if (_isBusy || _isDisposed || _state != AdminSessionState.signedOut) return;
    _isBusy = true;
    _loginFailure = null;
    notifyListeners();
    try {
      await operation();
      // Session events, not the success of the form, trigger authorization.
    } catch (error) {
      if (!_isDisposed && _state == AdminSessionState.signedOut) {
        _loginFailure = error is AdminFailure ? error : AdminFailure.unexpected;
      }
    } finally {
      if (!_isDisposed) {
        _isBusy = false;
        notifyListeners();
      }
    }
  }

  Future<void> signOut() async {
    if (_isDisposed || _isBusy) return;
    _isBusy = true;
    _isSigningOut = true;
    _revision++;
    _setState(AdminSessionState.checking);
    try {
      await _auth.signOut();
      if (_isDisposed) return;
      _identity = null;
      _revision++;
      _setState(AdminSessionState.signedOut);
    } catch (_) {
      if (!_isDisposed) {
        _revision++;
        _setState(AdminSessionState.error, failure: AdminFailure.unexpected);
      }
    } finally {
      if (!_isDisposed) {
        _isSigningOut = false;
        _isBusy = false;
        notifyListeners();
      }
    }
  }

  void _setState(AdminSessionState state, {AdminFailure? failure}) {
    if (_isDisposed) return;
    _moderator = null;
    _state = state;
    _failure = failure;
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _revision++;
    unawaited(_subscription?.cancel());
    super.dispose();
  }
}

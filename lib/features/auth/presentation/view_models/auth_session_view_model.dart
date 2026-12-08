import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../models/app_user.dart';
import '../../models/auth_failure.dart';
import '../../models/auth_session_failure.dart';
import '../../repositories/auth_repository.dart';
import '../../repositories/auth_session_access.dart';

/// Owns the gate's session and closes access before asynchronous sign-out.
class AuthSessionViewModel extends ChangeNotifier {
  AuthSessionViewModel({required this._repository});
  final AuthRepository _repository;
  StreamSubscription<AppUser?>? _subscription;
  AppUser? _user;
  bool _isLoading = true;
  bool _deactivated = false;
  bool _isSigningOut = false;
  bool _signOutFailed = false;
  bool _disposed = false;
  Object? _blockedScope;
  int _revision = 0;

  AppUser? get user => _user;
  bool get isLoading => _isLoading;
  bool get isDeactivated => _deactivated;
  bool get isSigningOut => _isSigningOut;
  bool get signOutFailed => _signOutFailed;
  bool get canReturnToLogin =>
      _deactivated && !_isSigningOut && !_signOutFailed;

  Object? get _scope => switch (_repository) {
    final AuthSessionAccess access => access.sessionScope,
    _ => null,
  };

  void start() {
    if (_subscription != null || _disposed) return;
    _subscription = _repository.authStateChanges().listen(
      _receive,
      onError: _error,
    );
  }

  void _receive(AppUser? user) {
    if (_disposed) return;
    if (_deactivated) {
      // Sign-out emits null; retain the explanation until acknowledged.
      if (user == null ||
          (_repository is AuthSessionAccess &&
              (_scope == null || identical(_blockedScope, _scope)))) {
        return;
      }
      _revision++;
      _deactivated = false;
      _blockedScope = null;
      _isSigningOut = false;
      _signOutFailed = false;
    }
    _user = user;
    _isLoading = false;
    notifyListeners();
  }

  void _error(Object error) {
    if (_disposed || error is AuthSessionChanged) return;
    final AuthFailure? failure;
    if (error is AuthSessionFailure) {
      if (!identical(error.scope, _scope)) return;
      failure = error.failure;
    } else {
      failure = error is AuthFailure ? error : null;
    }
    if (failure == AuthFailure.accountDeactivated) {
      if (_deactivated) return;
      _blockedScope = _scope;
      _deactivated = true;
      _user = null;
      _isLoading = false;
      _revision++;
      unawaited(closeDeactivatedSession());
    } else {
      // A connection or generic authentication error is not proof of account
      // deactivation. Preserve a previously resolved user and allow login otherwise.
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> closeDeactivatedSession() async {
    if (_disposed || !_deactivated || _isSigningOut) return;
    final revision = _revision;
    _isSigningOut = true;
    _signOutFailed = false;
    notifyListeners();
    try {
      await _repository.signOut();
    } catch (_) {
      if (!_disposed && revision == _revision) _signOutFailed = true;
    } finally {
      if (!_disposed && revision == _revision) {
        _isSigningOut = false;
        notifyListeners();
      }
    }
  }

  void returnToLogin() {
    if (_disposed || !canReturnToLogin) return;
    _deactivated = false;
    _blockedScope = null;
    _revision++;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _revision++;
    unawaited(_subscription?.cancel());
    super.dispose();
  }
}

import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

final Expando<_GoogleSignInInit> _initializations = Expando<_GoogleSignInInit>(
  'googleSignInInitialization',
);

class _GoogleSignInInit {
  _GoogleSignInInit(this.clientId, this.future);

  final String? clientId;
  final Future<void> future;
}

/// Ensures [GoogleSignIn.initialize] runs at most once per [GoogleSignIn]
/// instance across features (Google login and Google Calendar OAuth).
///
/// The first [clientId] is remembered. A later call with a different id fails
/// an assertion: [GoogleSignIn.initialize] cannot be repeated with another
/// client. If initialization fails, the cached future is cleared so a later
/// attempt can retry.
Future<void> ensureGoogleSignInInitialized(
  GoogleSignIn googleSignIn, {
  String? clientId,
}) {
  return _ensureGoogleSignInInitialized(
    googleSignIn,
    clientId: clientId,
    initialize: () => googleSignIn.initialize(clientId: clientId),
  );
}

/// Same single-init rules as [ensureGoogleSignInInitialized].
///
/// Tests pass a fake [host] because [GoogleSignIn]'s constructor is private.
@visibleForTesting
Future<void> ensureGoogleSignInInitializedForHost(
  Object host, {
  String? clientId,
  required Future<void> Function() initialize,
}) {
  return _ensureGoogleSignInInitialized(
    host,
    clientId: clientId,
    initialize: initialize,
  );
}

Future<void> _ensureGoogleSignInInitialized(
  Object host, {
  String? clientId,
  required Future<void> Function() initialize,
}) {
  final existing = _initializations[host];
  if (existing != null) {
    assert(
      existing.clientId == clientId,
      'ensureGoogleSignInInitialized clientId mismatch: '
      'first=${existing.clientId}, later=$clientId',
    );
    return existing.future;
  }

  late final Future<void> future;
  future = initialize().catchError((Object error) {
    final current = _initializations[host];
    if (current != null && identical(current.future, future)) {
      _initializations[host] = null;
    }
    throw error;
  });
  _initializations[host] = _GoogleSignInInit(clientId, future);
  return future;
}

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../core/auth/google_sign_in_initializer.dart';
import '../../../core/calendar_export/google_calendar_export.dart';
import '../../../core/calendar_export/google_calendar_export_repository.dart';

/// Requests a Google OAuth access token for [googleCalendarEventsScope] using
/// `google_sign_in` (Android/iOS, or Web with `GOOGLE_WEB_CLIENT_ID`) and
/// Firebase's [GoogleAuthProvider] popup fallback on Web.
///
/// TODO(DP-085): Android requires Google Calendar API enabled and the OAuth
/// consent screen configured in Google Cloud Console for the app's SHA-1;
/// iOS requires `GoogleService-Info.plist`, `GIDClientID` and reversed client
/// ID URL scheme; Web GIS requires `--dart-define=GOOGLE_WEB_CLIENT_ID=...`
/// (otherwise only Google-linked Firebase accounts can re-authenticate via
/// popup). Popup codes `user-mismatch` and `no-such-provider` are unavailable.
class GoogleSignInCalendarAuthorizer implements GoogleCalendarAuthorizer {
  GoogleSignInCalendarAuthorizer({
    this._googleSignIn,
    this._firebaseAuth,
    String? webClientId,
    bool? isWeb,
    TargetPlatform? targetPlatform,
    Future<void> Function(GoogleSignIn googleSignIn, {String? clientId})?
    initializeGoogleSignIn,
    this._authorizeScopes,
    this._clearAuthorizationToken,
    this._requestWebAccessToken,
  }) : _webClientId = webClientId ?? _defaultWebClientId,
       _isWeb = isWeb ?? kIsWeb,
       _targetPlatform = targetPlatform ?? defaultTargetPlatform,
       _initializeGoogleSignIn =
           initializeGoogleSignIn ?? ensureGoogleSignInInitialized;

  static const String _defaultWebClientId = String.fromEnvironment(
    'GOOGLE_WEB_CLIENT_ID',
    defaultValue: '',
  );

  final GoogleSignIn? _googleSignIn;
  final FirebaseAuth? _firebaseAuth;
  final String _webClientId;
  final bool _isWeb;
  final TargetPlatform _targetPlatform;
  final Future<void> Function(GoogleSignIn googleSignIn, {String? clientId})
  _initializeGoogleSignIn;
  final Future<String> Function(List<String> scopes)? _authorizeScopes;
  final Future<void> Function(String accessToken)? _clearAuthorizationToken;
  final Future<String?> Function()? _requestWebAccessToken;

  GoogleSignIn get _resolvedGoogleSignIn =>
      _googleSignIn ?? GoogleSignIn.instance;

  @override
  Future<String?> requestAccessToken() async {
    if (_isWeb) {
      return _requestWebToken();
    }

    if (_targetPlatform != TargetPlatform.android &&
        _targetPlatform != TargetPlatform.iOS) {
      throw const GoogleCalendarExportException(
        GoogleCalendarExportErrorCode.unavailable,
      );
    }

    return _requestWithGoogleSignIn();
  }

  @override
  Future<void> clearAccessToken(String accessToken) async {
    if (accessToken.isEmpty) return;
    if (_isWeb && _webClientId.isEmpty && _clearAuthorizationToken == null) {
      return;
    }
    if (!_isWeb &&
        _targetPlatform != TargetPlatform.android &&
        _targetPlatform != TargetPlatform.iOS) {
      return;
    }

    if (_clearAuthorizationToken case final clear?) {
      await clear(accessToken);
      return;
    }

    final client = _resolvedGoogleSignIn;
    await _initializeGoogleSignIn(
      client,
      clientId: _isWeb && _webClientId.isNotEmpty ? _webClientId : null,
    );
    await client.authorizationClient.clearAuthorizationToken(
      accessToken: accessToken,
    );
  }

  Future<String?> _requestWithGoogleSignIn({String? clientId}) async {
    try {
      final authorize = _authorizeScopes;
      final String accessToken;
      if (authorize != null) {
        accessToken = await authorize(const [googleCalendarEventsScope]);
      } else {
        final client = _resolvedGoogleSignIn;
        await _initializeGoogleSignIn(client, clientId: clientId);
        final authorization = await client.authorizationClient.authorizeScopes(
          const [googleCalendarEventsScope],
        );
        accessToken = authorization.accessToken;
      }

      if (accessToken.trim().isEmpty) {
        throw const GoogleCalendarExportException(
          GoogleCalendarExportErrorCode.authorizationFailed,
        );
      }
      return accessToken;
    } on GoogleCalendarExportException {
      rethrow;
    } on GoogleSignInException catch (error) {
      return _handleGoogleSignInException(error);
    } on PlatformException catch (error) {
      throw GoogleCalendarExportException(
        GoogleCalendarExportErrorCode.unavailable,
        error.message,
      );
    } on MissingPluginException catch (error) {
      throw GoogleCalendarExportException(
        GoogleCalendarExportErrorCode.unavailable,
        error.message,
      );
    }
  }

  Future<String?> _requestWebToken() async {
    if (_webClientId.isNotEmpty) {
      return _requestWithGoogleSignIn(clientId: _webClientId);
    }
    if (_requestWebAccessToken case final request?) {
      return request();
    }

    final user = (_firebaseAuth ?? FirebaseAuth.instance).currentUser;
    if (user == null) {
      throw const GoogleCalendarExportException(
        GoogleCalendarExportErrorCode.unavailable,
      );
    }

    final provider = GoogleAuthProvider()..addScope(googleCalendarEventsScope);
    try {
      final result = await user.reauthenticateWithPopup(provider);
      final credential = result.credential;
      final token = credential is OAuthCredential
          ? credential.accessToken
          : null;
      if (token == null || token.trim().isEmpty) {
        throw const GoogleCalendarExportException(
          GoogleCalendarExportErrorCode.authorizationFailed,
        );
      }
      return token;
    } on GoogleCalendarExportException {
      rethrow;
    } on FirebaseAuthException catch (error) {
      final code = googleCalendarWebPopupErrorCode(error.code);
      if (code == null) return null;
      throw GoogleCalendarExportException(code, error.message);
    }
  }

  /// Maps a Firebase popup failure. `null` means the user closed the popup.
  ///
  /// `user-mismatch` and `no-such-provider` mean this Firebase account cannot
  /// grant Google Calendar access, so the export is unavailable rather than a
  /// retryable authorization error.
  @visibleForTesting
  static GoogleCalendarExportErrorCode? googleCalendarWebPopupErrorCode(
    String code,
  ) {
    switch (code) {
      case 'popup-closed-by-user':
      case 'cancelled-popup-request':
        return null;
      case 'user-mismatch':
      case 'no-such-provider':
        return GoogleCalendarExportErrorCode.unavailable;
      default:
        return GoogleCalendarExportErrorCode.authorizationFailed;
    }
  }

  String? _handleGoogleSignInException(GoogleSignInException error) {
    switch (error.code) {
      case GoogleSignInExceptionCode.canceled:
        return null;
      case GoogleSignInExceptionCode.clientConfigurationError:
      case GoogleSignInExceptionCode.providerConfigurationError:
      case GoogleSignInExceptionCode.uiUnavailable:
        throw GoogleCalendarExportException(
          GoogleCalendarExportErrorCode.unavailable,
          error.description,
        );
      case GoogleSignInExceptionCode.interrupted:
      case GoogleSignInExceptionCode.unknownError:
      case GoogleSignInExceptionCode.userMismatch:
        throw GoogleCalendarExportException(
          GoogleCalendarExportErrorCode.authorizationFailed,
          error.description,
        );
    }
  }
}

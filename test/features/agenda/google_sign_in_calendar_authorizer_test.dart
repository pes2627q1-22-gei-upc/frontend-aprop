import 'package:aprop/features/agenda/data/google_sign_in_calendar_authorizer.dart';
import 'package:aprop/features/agenda/models/google_calendar_export.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';

void main() {
  test(
    'Requests the calendar.events scope on Android and returns token',
    () async {
      List<String>? requestedScopes;
      final authorizer = GoogleSignInCalendarAuthorizer(
        isWeb: false,
        targetPlatform: TargetPlatform.android,
        authorizeScopes: (scopes) async {
          requestedScopes = scopes;
          return 'ya29.android-token';
        },
      );

      final token = await authorizer.requestAccessToken();

      expect(token, 'ya29.android-token');
      expect(requestedScopes, [
        'https://www.googleapis.com/auth/calendar.events',
      ]);
    },
  );

  test('Returns null when user cancels Google Sign-In consent', () async {
    final authorizer = GoogleSignInCalendarAuthorizer(
      isWeb: false,
      targetPlatform: TargetPlatform.android,
      authorizeScopes: (_) async => throw const GoogleSignInException(
        code: GoogleSignInExceptionCode.canceled,
      ),
    );

    expect(await authorizer.requestAccessToken(), isNull);
  });

  test('Maps client/provider configuration errors and PlatformException to unavailable', () async {
    for (final code in [
      GoogleSignInExceptionCode.clientConfigurationError,
      GoogleSignInExceptionCode.providerConfigurationError,
      GoogleSignInExceptionCode.uiUnavailable,
    ]) {
      final authorizer = GoogleSignInCalendarAuthorizer(
        isWeb: false,
        targetPlatform: TargetPlatform.iOS,
        authorizeScopes: (_) async =>
            throw GoogleSignInException(code: code, description: 'missing id'),
      );
      await expectLater(
        authorizer.requestAccessToken(),
        throwsA(
          isA<GoogleCalendarExportException>().having(
            (e) => e.code,
            'code',
            GoogleCalendarExportErrorCode.unavailable,
          ),
        ),
      );
    }

    final platformErrorAuthorizer = GoogleSignInCalendarAuthorizer(
      isWeb: false,
      targetPlatform: TargetPlatform.android,
      authorizeScopes: (_) async =>
          throw PlatformException(code: 'SIGN_IN_FAILED'),
    );
    await expectLater(
      platformErrorAuthorizer.requestAccessToken(),
      throwsA(
        isA<GoogleCalendarExportException>().having(
          (e) => e.code,
          'code',
          GoogleCalendarExportErrorCode.unavailable,
        ),
      ),
    );
  });

  test(
    'Maps interrupted/unknown GoogleSignInException to authorizationFailed',
    () async {
      final authorizer = GoogleSignInCalendarAuthorizer(
        isWeb: false,
        targetPlatform: TargetPlatform.android,
        authorizeScopes: (_) async => throw const GoogleSignInException(
          code: GoogleSignInExceptionCode.interrupted,
        ),
      );

      await expectLater(
        authorizer.requestAccessToken(),
        throwsA(
          isA<GoogleCalendarExportException>().having(
            (e) => e.code,
            'code',
            GoogleCalendarExportErrorCode.authorizationFailed,
          ),
        ),
      );
    },
  );

  test('Throws unavailable on unsupported desktop platforms', () async {
    final authorizer = GoogleSignInCalendarAuthorizer(
      isWeb: false,
      targetPlatform: TargetPlatform.windows,
    );

    await expectLater(
      authorizer.requestAccessToken(),
      throwsA(
        isA<GoogleCalendarExportException>().having(
          (e) => e.code,
          'code',
          GoogleCalendarExportErrorCode.unavailable,
        ),
      ),
    );
  });

  test('Delegates clearAccessToken on supported mobile platforms', () async {
    final cleared = <String>[];
    final authorizer = GoogleSignInCalendarAuthorizer(
      isWeb: false,
      targetPlatform: TargetPlatform.android,
      clearAuthorizationToken: (token) async => cleared.add(token),
    );

    await authorizer.clearAccessToken('ya29.old');

    expect(cleared, ['ya29.old']);
  });

  test(
    'Web authorizer uses GIS scopes when webClientId is configured',
    () async {
      List<String>? scopesRequested;
      final authorizer = GoogleSignInCalendarAuthorizer(
        isWeb: true,
        webClientId: '12345.apps.googleusercontent.com',
        authorizeScopes: (scopes) async {
          scopesRequested = scopes;
          return 'ya29.web-gis-token';
        },
      );

      expect(await authorizer.requestAccessToken(), 'ya29.web-gis-token');
      expect(scopesRequested, [googleCalendarEventsScope]);
    },
  );

  test(
    'Web authorizer uses popup delegate when webClientId is empty',
    () async {
      final authorizer = GoogleSignInCalendarAuthorizer(
        isWeb: true,
        webClientId: '',
        requestWebAccessToken: () async => null,
      );

      expect(await authorizer.requestAccessToken(), isNull);
    },
  );

  test('Maps web popup user-mismatch and no-such-provider to unavailable', () {
    expect(
      GoogleSignInCalendarAuthorizer.googleCalendarWebPopupErrorCode(
        'user-mismatch',
      ),
      GoogleCalendarExportErrorCode.unavailable,
    );
    expect(
      GoogleSignInCalendarAuthorizer.googleCalendarWebPopupErrorCode(
        'no-such-provider',
      ),
      GoogleCalendarExportErrorCode.unavailable,
    );
    expect(
      GoogleSignInCalendarAuthorizer.googleCalendarWebPopupErrorCode(
        'popup-closed-by-user',
      ),
      isNull,
    );
    expect(
      GoogleSignInCalendarAuthorizer.googleCalendarWebPopupErrorCode(
        'network-request-failed',
      ),
      GoogleCalendarExportErrorCode.authorizationFailed,
    );
  });
}

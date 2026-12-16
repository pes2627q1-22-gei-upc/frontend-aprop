import 'package:aprop/core/auth/google_sign_in_initializer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'ensureGoogleSignInInitialized runs once and keeps the first clientId',
    () async {
      final host = Object();
      var calls = 0;
      String? seenClientId;

      Future<void> initialize() async {
        calls++;
        seenClientId = 'web-client';
      }

      final first = ensureGoogleSignInInitializedForHost(
        host,
        clientId: 'web-client',
        initialize: initialize,
      );
      final second = ensureGoogleSignInInitializedForHost(
        host,
        clientId: 'web-client',
        initialize: () async {
          calls++;
        },
      );

      expect(identical(first, second), isTrue);
      await first;
      expect(calls, 1);
      expect(seenClientId, 'web-client');

      expect(
        () => ensureGoogleSignInInitializedForHost(
          host,
          clientId: 'other-client',
          initialize: () async => calls++,
        ),
        throwsA(isA<AssertionError>()),
      );
      expect(calls, 1);

      final otherHost = Object();
      await ensureGoogleSignInInitializedForHost(
        otherHost,
        clientId: 'other-client',
        initialize: () async => calls++,
      );
      expect(calls, 2);
    },
  );

  test('A failed initialization can be retried', () async {
    final host = Object();
    var calls = 0;

    await expectLater(
      ensureGoogleSignInInitializedForHost(
        host,
        clientId: 'web-client',
        initialize: () async {
          calls++;
          throw StateError('plugin missing');
        },
      ),
      throwsA(isA<StateError>()),
    );

    await ensureGoogleSignInInitializedForHost(
      host,
      clientId: 'web-client',
      initialize: () async => calls++,
    );
    expect(calls, 2);
  });
}

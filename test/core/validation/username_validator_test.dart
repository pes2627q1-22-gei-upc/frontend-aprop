import 'package:aprop/core/validation/username_validator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('UsernameValidator.isValid', () {
    test(
      'accepts valid usernames including dots, hyphens, underscores and case',
      () {
        const valid = [
          'pepe.garcia',
          'pepe-garcia',
          'pepe_garcia',
          'Pepe.Garcia99',
          'laia.soler_92',
          'abc',
          'a.b',
          'a-b',
          'a_b',
          '1.2',
          'A0Z',
          'a.b.c.d',
        ];

        for (final username in valid) {
          expect(UsernameValidator.isValid(username), isTrue, reason: username);
        }
        expect(UsernameValidator.isValid('a' * 30), isTrue);
      },
    );

    test('rejects invalid usernames', () {
      const invalid = [
        '',
        'a',
        'ab',
        '.pepe',
        'pepe.',
        '_pepe',
        'pepe_',
        '-pepe',
        'pepe-',
        'pepe..garcia',
        'a..b',
        'pepe garcia',
        ' pepe.garcia ',
        'pepe@mail',
        'pepe@mail.com',
        'pépé',
        'pepeç',
        'pepe!',
        '...',
      ];

      for (final username in invalid) {
        expect(UsernameValidator.isValid(username), isFalse, reason: username);
      }
      expect(UsernameValidator.isValid('a' * 31), isFalse);
    });
  });

  group('UsernameValidator.validate', () {
    test('trims outer spaces and returns null for valid values', () {
      expect(
        UsernameValidator.validate(
          '  pepe.garcia  ',
          emptyMessage: 'empty',
          invalidMessage: 'invalid',
        ),
        isNull,
      );
    });

    test('returns emptyMessage when blank, or invalidMessage as fallback', () {
      expect(
        UsernameValidator.validate(
          '   ',
          emptyMessage: 'empty',
          invalidMessage: 'invalid',
        ),
        'empty',
      );
      expect(
        UsernameValidator.validate(null, invalidMessage: 'invalid'),
        'invalid',
      );
    });

    test('returns invalidMessage when non-empty input violates the rule', () {
      for (final bad in [
        '.pepe',
        'pepe.',
        'pepe..garcia',
        'pepe garcia',
        'pepe@mail',
      ]) {
        expect(
          UsernameValidator.validate(
            bad,
            emptyMessage: 'empty',
            invalidMessage: 'invalid',
          ),
          'invalid',
          reason: bad,
        );
      }
    });
  });
}

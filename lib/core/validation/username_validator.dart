/// Shared username validation matching the backend rule (Issue #314).
///
/// A valid username has 3 to 30 ASCII characters (`a-z`, `A-Z`, `0-9`, `.`,
/// `_`, `-`), starts and ends with a letter or digit, and contains no
/// consecutive dots (`..`).
abstract final class UsernameValidator {
  static const int minLength = 3;
  static const int maxLength = 30;

  static final RegExp pattern = RegExp(
    r'^[a-zA-Z0-9][a-zA-Z0-9._-]{1,28}[a-zA-Z0-9]$',
  );

  /// Reports whether [username] follows the unified rule.
  ///
  /// Surrounding whitespace is not trimmed here; callers validating form input
  /// should trim first or call [validate].
  static bool isValid(String username) {
    return pattern.hasMatch(username) && !username.contains('..');
  }

  /// Trims [value] and returns `null` when valid, [emptyMessage] when empty
  /// (falling back to [invalidMessage]), or [invalidMessage] otherwise.
  static String? validate(
    String? value, {
    String? emptyMessage,
    required String invalidMessage,
  }) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return emptyMessage ?? invalidMessage;
    if (!isValid(trimmed)) return invalidMessage;
    return null;
  }
}

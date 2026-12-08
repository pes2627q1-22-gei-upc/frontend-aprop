import '../../../core/network/utc_timestamp.dart';
import '../models/admin_event.dart';

Map<String, Object?> adminObject(Object? value) {
  if (value is! Map<String, Object?>) {
    throw const FormatException('Expected moderation object');
  }
  return value;
}

String adminText(Map<String, Object?> json, String key) {
  final value = json[key];
  if (value is! String) throw FormatException('Expected $key');
  return value;
}

int adminNonNegativeInt(Object? value) {
  if (value is! int || value < 0) {
    throw const FormatException('Expected non-negative integer');
  }
  return value;
}

int adminPositiveInt(Object? value) {
  final id = adminNonNegativeInt(value);
  if (id == 0) throw const FormatException('Expected positive ID');
  return id;
}

DateTime adminTimestamp(Object? value) {
  // Go encodes nanoseconds; Dart preserves microseconds.
  if (value is String) {
    value = value.replaceFirstMapped(
      RegExp(r'(\.\d{6})\d{1,3}(Z|[+-]\d\d:\d\d)$'),
      (match) => '${match[1]}${match[2]}',
    );
  }
  return utcTimestamp(value);
}

AdminPerson adminPerson(Object? value, {bool creator = false}) {
  final json = adminObject(value);
  final id = adminText(json, 'id');
  if (!RegExp(
        r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
      ).hasMatch(id) ||
      id == '00000000-0000-0000-0000-000000000000') {
    throw const FormatException('Expected user UUID');
  }
  return AdminPerson(
    id: id,
    username: adminText(json, 'username'),
    name: adminText(json, 'name'),
    picture: adminText(json, 'profile-picture'),
    email: creator ? adminText(json, 'email') : '',
    accountState: creator ? adminText(json, 'account-state') : '',
  );
}

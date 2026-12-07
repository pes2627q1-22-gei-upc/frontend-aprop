import '../models/xp_history.dart';

XpHistoryPage xpHistoryPageFromJson(
  Object? decoded, {
  required int pageNum,
  required int pageSize,
}) {
  if (decoded is! Map<String, Object?> ||
      decoded['page-num'] is! int ||
      decoded['page-size'] is! int ||
      decoded['page-num'] != pageNum ||
      decoded['page-size'] != pageSize ||
      decoded['total'] is! int ||
      (decoded['total'] as int) < 0 ||
      decoded['items'] is! List<Object?>) {
    throw const FormatException('Expected an XP history page');
  }
  final total = decoded['total'] as int;
  final rows = decoded['items'] as List<Object?>;
  final offset = pageNum * pageSize;
  if (rows.length > pageSize ||
      (rows.isNotEmpty && offset + rows.length > total) ||
      (rows.isEmpty && offset < total)) {
    throw const FormatException('Inconsistent XP history pagination');
  }
  return XpHistoryPage(
    pageNum: pageNum,
    pageSize: pageSize,
    total: total,
    items: rows.map(_entry).toList(),
  );
}

XpHistoryEntry _entry(Object? decoded) {
  if (decoded is! Map<String, Object?> ||
      decoded['action'] is! String ||
      (decoded['action'] as String).trim().isEmpty ||
      decoded['points'] is! int ||
      (decoded['points'] as int) <= 0) {
    throw const FormatException('Expected an XP gain');
  }
  final action = switch (decoded['action']) {
    'interest-test' => XpAction.interestTest,
    'attendance' => XpAction.attendance,
    'rating' => XpAction.rating,
    'event-creation' => XpAction.eventCreation,
    _ => XpAction.other,
  };
  return XpHistoryEntry(
    action: action,
    points: decoded['points'] as int,
    earnedAt: _earnedAt(decoded['earned-at']),
  );
}

DateTime _earnedAt(Object? value) {
  if (value is! String) {
    throw const FormatException('Expected an earned-at timestamp');
  }
  final match = RegExp(
    r'^(\d{4})-(\d{2})-(\d{2})T(\d{2}):(\d{2}):(\d{2})(?:\.\d+)?(?:Z|[+-]\d{2}:\d{2})$',
  ).firstMatch(value);
  final parsed = DateTime.tryParse(value);
  if (match == null || parsed == null) {
    throw const FormatException('Expected a zoned earned-at timestamp');
  }
  final parts = [for (var i = 1; i <= 6; i++) int.parse(match.group(i)!)];
  final date = DateTime.utc(parts[0], parts[1], parts[2]);
  if (parts[0] < 1 ||
      date.year != parts[0] ||
      date.month != parts[1] ||
      date.day != parts[2] ||
      parts[3] > 23 ||
      parts[4] > 59 ||
      parts[5] > 59) {
    throw const FormatException('Invalid earned-at date');
  }
  return parsed.toUtc();
}

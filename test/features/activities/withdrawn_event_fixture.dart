import 'backend_event_fixture.dart';

Map<String, Object?> withdrawnEvent({
  String state = 'Withdrawn',
  DateTime? day,
}) => {
  ...backendEvent(7),
  'title': 'Activitat comunitària',
  'is-official': false,
  'creator': '22222222-2222-4222-8222-222222222222',
  'creator-name': 'Persona organitzadora',
  'state': state,
  if (day != null)
    'start-date': DateTime.utc(day.year, day.month, day.day).toIso8601String(),
  if (day != null)
    'end-date': DateTime.utc(day.year, day.month, day.day).toIso8601String(),
};

import 'package:aprop/features/agenda/data/shared_preferences_planned_day_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const repository = SharedPreferencesPlannedDayRepository();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('Saves and loads planned days isolated per user', () async {
    await repository.savePlannedDay(
      userId: 'user-a',
      activityId: 'expo-1',
      day: DateTime(2026, 12, 20, 18, 30),
    );
    await repository.savePlannedDay(
      userId: 'user-b',
      activityId: 'expo-1',
      day: DateTime(2026, 12, 24),
    );

    expect(await repository.loadPlannedDays('user-a'), {
      'expo-1': DateTime(2026, 12, 20),
    });
    expect(await repository.loadPlannedDays('user-b'), {
      'expo-1': DateTime(2026, 12, 24),
    });
    expect(await repository.loadPlannedDays('user-c'), isEmpty);
  });

  test('Clears a single activity without affecting others', () async {
    await repository.savePlannedDay(
      userId: 'user-a',
      activityId: 'expo-1',
      day: DateTime(2026, 12, 20),
    );
    await repository.savePlannedDay(
      userId: 'user-a',
      activityId: 'expo-2',
      day: DateTime(2026, 12, 22),
    );

    await repository.clearPlannedDay(userId: 'user-a', activityId: 'expo-1');
    expect(await repository.loadPlannedDays('user-a'), {
      'expo-2': DateTime(2026, 12, 22),
    });

    await repository.clearPlannedDay(userId: 'user-a', activityId: 'expo-2');
    expect(await repository.loadPlannedDays('user-a'), isEmpty);
  });

  test('Ignores malformed or impossible stored dates', () async {
    SharedPreferences.setMockInitialValues({
      'agenda.planned_days.user-a': '{"valid":"2026-10-05","bad":"not-a-date","impossible":"2026-02-31","num":123}',
    });

    expect(await repository.loadPlannedDays('user-a'), {
      'valid': DateTime(2026, 10, 5),
    });
  });
}

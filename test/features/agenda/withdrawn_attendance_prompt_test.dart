import 'package:aprop/app/theme/app_theme.dart';
import 'package:aprop/features/activities/data/activity_json_mapper.dart';
import 'package:aprop/features/activities/presentation/view_models/enrollment_view_model.dart';
import 'package:aprop/features/agenda/presentation/screens/agenda_screen.dart';
import 'package:aprop/features/attendance/presentation/view_models/attendance_view_model.dart';
import 'package:aprop/features/attendance/repositories/attendance_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../activities/fake_activity_repository.dart';
import '../activities/fake_enrollment_repository.dart';
import '../activities/withdrawn_event_fixture.dart';

class _Attendance implements AttendanceRepository {
  int writes = 0;
  @override
  Future<bool?> getAttendance({
    required String userId,
    required String activityId,
  }) async => null;
  @override
  Future<void> setAttendance({
    required String userId,
    required String activityId,
    required bool? attended,
  }) async {
    writes++;
  }
}

void main() {
  testWidgets(
    'A known withdrawal hides stale attendance even when the detail refresh fails',
    (tester) async {
      final active = activityFromJson(withdrawnEvent(state: 'Active'));
      final repo = FakeActivityRepository()..findActivity = (_) async => active;
      final enrolled = FakeEnrollmentRepository()..emit('u', {'7'});
      final availability = EnrollmentViewModel(
        userId: 'u',
        repository: enrolled,
      )..load();
      final attendanceRepo = _Attendance();
      final attendance = AttendanceViewModel(
        userId: 'u',
        repository: attendanceRepo,
        canAnswer: (id) => !availability.isWithdrawn(id),
      );
      final refresh = ValueNotifier(0);
      addTearDown(() async {
        refresh.dispose();
        attendance.dispose();
        availability.dispose();
        await enrolled.dispose();
      });
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: AgendaScreen(
              userId: 'u',
              enrollmentRepository: enrolled,
              activityRepository: repo,
              onActivitySelected: (_) {},
              activitiesChanged: refresh,
              attendanceViewModel: attendance,
              activityStateChanges: availability,
              isActivityWithdrawn: availability.isWithdrawn,
              now: () => DateTime(2026, 12, 5),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Com va anar?'), findsOneWidget);
      availability.markWithdrawn('7');
      await tester.pump();
      expect(find.text('Com va anar?'), findsNothing);
      // Even an event callback retained before the rebuild cannot submit it.
      expect(await attendance.answer('7', attended: true), isFalse);
      expect(attendanceRepo.writes, 0);
      repo.findActivity = (_) async => throw StateError('offline');
      refresh.value++;
      await tester.pumpAndSettle();
      expect(find.text('Com va anar?'), findsNothing);
      expect(find.text('Sí, hi vaig anar'), findsNothing);
      expect(find.text('No hi vaig anar'), findsNothing);
      expect(attendanceRepo.writes, 0);
      expect(availability.isEnrolled('7'), isTrue);
      expect(tester.takeException(), isNull);
    },
  );
}

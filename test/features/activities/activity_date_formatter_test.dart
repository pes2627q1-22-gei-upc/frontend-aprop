import 'package:aprop/features/activities/models/activity.dart';
import 'package:aprop/features/activities/presentation/formatters/activity_date_formatter.dart';
import 'package:aprop/features/notifications/presentation/formatters/notification_formatter.dart';
import 'package:flutter_test/flutter_test.dart';

Activity _activity({
  required DateTime startsAt,
  DateTime? endsAt,
  bool isPermanent = false,
  String? schedule,
}) => Activity(
  id: 'a',
  title: 'Exposició',
  category: 'Exposicions',
  municipality: 'Girona',
  startsAt: startsAt,
  endsAt: endsAt,
  isPermanent: isPermanent,
  schedule: schedule,
  imageAsset: 'assets/images/jazz_al_parc.jpg',
  source: ActivitySource.culturalAgenda,
);

void main() {
  final now = DateTime(2026, 12, 6, 10);

  group('Any a les targetes (Issue #381)', () {
    test('Una activitat de l’any vinent porta l’any', () {
      final concert = _activity(startsAt: DateTime(2027, 1, 9, 19));

      expect(
        formatActivityWhen(concert, includeDayMonth: true, now: now),
        'Dissabte 9 de gener de 2027 · 19.00 h',
      );
    });

    test('Una de l’any actual continua sense l’any', () {
      final concert = _activity(startsAt: DateTime(2026, 12, 19, 12));

      expect(
        formatActivityWhen(concert, includeDayMonth: true, now: now),
        'Dissabte 19 de desembre · 12.00 h',
      );
    });
  });

  group('Activitats llargues ja començades (#345)', () {
    test('Diuen fins quan duren en lloc de la data d’inici', () {
      final cycle = _activity(
        startsAt: DateTime(2026, 1, 1),
        endsAt: DateTime(2026, 12, 31),
      );

      expect(
        formatActivityWhen(cycle, includeDayMonth: true, now: now),
        'Fins al 31 de desembre',
      );
      expect(formatActivityWhen(cycle, now: now), 'Fins al 31 de desembre');
    });

    test('Amb l’any si acaben un altre any, i amb l’horari', () {
      final exhibition = _activity(
        startsAt: DateTime(2026, 10, 14),
        endsAt: DateTime(2027, 2, 25),
        schedule: 'De dimarts a diumenge, de 10 a 18 h',
      );

      expect(
        formatActivityWhen(exhibition, includeDayMonth: true, now: now),
        'Fins al 25 de febrer de 2027 · De dimarts a diumenge, de 10 a 18 h',
      );
    });

    test('Sense horari, no s’hi afegeix l’hora d’inici: semblaria la de '
        'tancament', () {
      final workshop = _activity(
        startsAt: DateTime(2026, 12, 1, 18),
        endsAt: DateTime(2026, 12, 20),
      );

      expect(
        formatActivityWhen(workshop, includeDayMonth: true, now: now),
        'Fins al 20 de desembre',
      );
      expect(
        notificationActivitySchedule(workshop, now: now),
        'Fins al 20 de desembre',
      );
      // Before it starts, the start time is still shown.
      expect(
        formatActivityWhen(
          workshop,
          includeDayMonth: true,
          now: DateTime(2026, 11, 30),
        ),
        contains('18.00 h'),
      );
    });

    test('Una de permanent ja començada diu que és permanent', () {
      final permanent = _activity(
        startsAt: DateTime(2020, 3, 1),
        isPermanent: true,
      );

      expect(
        formatActivityWhen(permanent, includeDayMonth: true, now: now),
        'Activitat permanent',
      );
    });

    test('Si encara no ha començat, o comença avui, mana la data d’inici', () {
      final upcoming = _activity(
        startsAt: DateTime(2026, 12, 12),
        endsAt: DateTime(2027, 1, 10),
      );
      final today = _activity(
        startsAt: DateTime(2026, 12, 6),
        endsAt: DateTime(2026, 12, 20),
      );

      expect(
        formatActivityWhen(upcoming, includeDayMonth: true, now: now),
        'Dissabte 12 de desembre',
      );
      expect(
        formatActivityWhen(today, includeDayMonth: true, now: now),
        'Diumenge 6 de desembre',
      );
    });

    test('La fitxa (data completa) continua mostrant l’inici', () {
      final cycle = _activity(
        startsAt: DateTime(2026, 1, 1),
        endsAt: DateTime(2026, 12, 31),
      );

      expect(
        formatActivityWhen(cycle, includeDate: true, now: now),
        'Dijous 1 de gener de 2026',
      );
    });

    test('Els avisos també diuen fins quan dura', () {
      final picabia = _activity(
        startsAt: DateTime(2026, 6, 27),
        endsAt: DateTime(2027, 1, 10),
      );

      expect(
        notificationActivitySchedule(picabia, now: now),
        'Fins al 10 de gener de 2027',
      );
    });
  });
}

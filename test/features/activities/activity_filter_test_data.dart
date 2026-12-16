import 'package:aprop/features/activities/models/activity.dart';

Activity event(
  String id,
  DateTime date, {
  String category = 'Música',
  String municipality = 'Barcelona',
  DateTime? endsAt,
  bool isPermanent = false,
}) => Activity(
  id: id,
  title: id,
  category: category,
  municipality: municipality,
  startsAt: date,
  endsAt: endsAt,
  isPermanent: isPermanent,
  imageAsset: 'assets/images/jazz_al_parc.jpg',
  source: ActivitySource.culturalAgenda,
);

import '../../models/activity.dart';

/// Text d'ubicació per a les targetes: mostra el municipi i, si no n'hi ha
/// (com a les activitats de Talaia o en esdeveniments que només informen el
/// lloc), fa servir les indicacions/lloc (`directions`) sense alterar
/// `Activity.municipality`.
String activityLocationLabel(Activity activity) {
  final municipality = activity.municipality.trim();
  if (municipality.isNotEmpty) return municipality;
  return activity.directions?.trim() ?? '';
}

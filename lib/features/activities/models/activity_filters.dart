import 'activity.dart';
import 'activity_category_labels.dart';

/// Calendar days are kept as local civil dates, matching the catalogue.
class ActivityDateRange {
  ActivityDateRange({required DateTime start, DateTime? end})
    : start = _day(start),
      end = _day(end ?? start) {
    if (this.end.isBefore(this.start)) {
      throw ArgumentError('The end date must not precede the start date.');
    }
  }

  final DateTime start;
  final DateTime end;

  bool get isSingleDay => start == end;

  bool contains(DateTime value) {
    final day = _day(value);
    return !day.isBefore(start) && !day.isAfter(end);
  }

  /// Whether [activity] takes place on any day of this range: it starts no
  /// later than [end] and its last day (end day, or start day for one-day
  /// plans) is not before [start]. Permanent activities never end, so an
  /// exhibition that opened earlier still matches (Issue #379).
  bool overlaps(Activity activity) {
    final first = _day(activity.startsAt);
    if (first.isAfter(end)) return false;
    if (activity.isPermanent) return true;
    final last = _day(activity.endsAt ?? activity.startsAt);
    return !last.isBefore(start);
  }

  @override
  bool operator ==(Object other) =>
      other is ActivityDateRange && start == other.start && end == other.end;

  @override
  int get hashCode => Object.hash(start, end);
}

enum ActivityDatePreset { today, tomorrow, thisWeekend }

ActivityDateRange activityDatePresetRange(
  ActivityDatePreset preset,
  DateTime today,
) {
  final day = _day(today);
  return switch (preset) {
    ActivityDatePreset.today => ActivityDateRange(start: day),
    ActivityDatePreset.tomorrow => ActivityDateRange(
      start: DateTime(day.year, day.month, day.day + 1),
    ),
    ActivityDatePreset.thisWeekend => ActivityDateRange(
      start: DateTime(
        day.year,
        day.month,
        day.day + (day.weekday == DateTime.sunday ? -1 : 6 - day.weekday),
      ),
      end: DateTime(
        day.year,
        day.month,
        day.day + (day.weekday == DateTime.sunday ? 0 : 7 - day.weekday),
      ),
    ),
  };
}

/// Approved example labels for the demo catalogue. HTTP uses GET /categories.
const activityFilterCategories = [
  'Música',
  'Teatre',
  'Cinema',
  'Dansa',
  'Exposicions',
  'Llibres i lletres',
  'Fires i mercats',
  'Cultura popular',
];

class ActivityFilters {
  ActivityFilters({
    this.dates,
    Iterable<String> categories = const [],
    Iterable<String> municipalities = const [],
  }) : categories = Set.unmodifiable(categories),
       _categoryKeys = Set.unmodifiable(categories.map(_categoryKey)),
       municipalities = Set.unmodifiable(municipalities),
       _municipalityKeys = Set.unmodifiable(
         municipalities.map(activityMunicipalityKey),
       );

  final ActivityDateRange? dates;
  final Set<String> categories;
  final Set<String> _categoryKeys;

  // TODO(DP-104): the API has no municipality filter; it is applied here.
  /// Chosen on the map. Matched on [activityMunicipalityKey], so
  /// «Lleida» and «lleida» are the same municipality.
  final Set<String> municipalities;
  final Set<String> _municipalityKeys;

  bool get isActive =>
      dates != null || categories.isNotEmpty || municipalities.isNotEmpty;

  ActivityFilters withDates(ActivityDateRange? value) => ActivityFilters(
    dates: value,
    categories: categories,
    municipalities: municipalities,
  );

  ActivityFilters withCategories(Iterable<String> value) => ActivityFilters(
    dates: dates,
    categories: value,
    municipalities: municipalities,
  );

  ActivityFilters withMunicipalities(Iterable<String> value) => ActivityFilters(
    dates: dates,
    categories: categories,
    municipalities: value,
  );

  /// Only [municipalities] differ: the server query stays the same.
  bool differsOnlyInMunicipalities(ActivityFilters other) =>
      withMunicipalities(const []) == other.withMunicipalities(const []);

  bool matches(Activity activity) =>
      (dates?.overlaps(activity) ?? true) &&
      (_categoryKeys.isEmpty ||
          activity.categories.any(
            (category) => _categoryKeys.contains(_categoryKey(category)),
          )) &&
      (_municipalityKeys.isEmpty ||
          _municipalityKeys.contains(
            activityMunicipalityKey(activity.municipality),
          ));

  List<Activity> applyTo(Iterable<Activity> source) =>
      List.unmodifiable(source.where(matches));

  /// Unknown categories are not silently treated as matching a chosen one.
  int missingCategoryCount(Iterable<Activity> source) => categories.isEmpty
      ? 0
      : source
            .where(
              (activity) =>
                  (dates?.overlaps(activity) ?? true) &&
                  activity.categories.every(isUncategorizedActivityCategory),
            )
            .length;

  @override
  bool operator ==(Object other) =>
      other is ActivityFilters &&
      dates == other.dates &&
      categories.length == other.categories.length &&
      categories.every(other.categories.contains) &&
      _municipalityKeys.length == other._municipalityKeys.length &&
      _municipalityKeys.every(other._municipalityKeys.contains);

  @override
  int get hashCode => Object.hash(
    dates,
    Object.hashAllUnordered(categories),
    Object.hashAllUnordered(_municipalityKeys),
  );
}

/// A municipality to choose and how many loaded activities it has.
typedef ActivityMunicipalityOption = ({String name, int count});

/// The municipalities of [source] that the other filters let through, one per
/// [activityMunicipalityKey], with most activities first (ties by name). The
/// chosen ones stay even if the loaded zone has none of them now. Activities
/// without a municipality are left out.
List<ActivityMunicipalityOption> activityMunicipalityOptions(
  Iterable<Activity> source,
  ActivityFilters filters,
) {
  final names = <String, String>{};
  final counts = <String, int>{};
  for (final activity in filters.withMunicipalities(const []).applyTo(source)) {
    final name = activity.municipality.trim();
    final key = activityMunicipalityKey(name);
    if (key.isEmpty) continue;
    names.putIfAbsent(key, () => name);
    counts[key] = (counts[key] ?? 0) + 1;
  }
  for (final name in filters.municipalities) {
    final key = activityMunicipalityKey(name);
    if (key.isNotEmpty) names.putIfAbsent(key, () => name);
  }
  final keys = names.keys.toList()
    ..sort((a, b) {
      final byCount = (counts[b] ?? 0).compareTo(counts[a] ?? 0);
      return byCount != 0 ? byCount : a.compareTo(b);
    });
  return List.unmodifiable([
    for (final key in keys) (name: names[key]!, count: counts[key] ?? 0),
  ]);
}

/// Case and accents do not matter: «L’Hospitalet» and «l'hospitalet» match.
String activityMunicipalityKey(String name) => activityFilterSearchKey(name);

/// What a filter search compares: «Música» and «musica» are the same.
String activityFilterSearchKey(String text) => text
    .trim()
    .toLowerCase()
    .replaceAll(RegExp('[àáâä]'), 'a')
    .replaceAll(RegExp('[èéêë]'), 'e')
    .replaceAll(RegExp('[ìíîï]'), 'i')
    .replaceAll(RegExp('[òóôö]'), 'o')
    .replaceAll(RegExp('[ùúûü]'), 'u')
    .replaceAll('ç', 'c')
    .replaceAll('ñ', 'n')
    .replaceAll('·', '')
    .replaceAll(RegExp("[’'`]"), "'")
    .replaceAll(RegExp(r'\s+'), ' ');

DateTime _day(DateTime value) => DateTime(value.year, value.month, value.day);

String _categoryKey(String value) => canonicalActivityCategoryKey(value);

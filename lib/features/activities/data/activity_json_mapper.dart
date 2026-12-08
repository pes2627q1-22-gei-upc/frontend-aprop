import '../models/activity.dart';
import '../models/activity_category_labels.dart';
import '../models/geo_point.dart';
import '../models/new_activity.dart';

/// Converteix un objecte JSON d'esdeveniment del backend (en `kebab-case`)
/// al model de domini [Activity] (en `camelCase`).
Activity activityFromJson(Map<String, Object?> json) {
  final rawId = json['id'];
  final id = rawId is int ? rawId.toString() : _text(rawId);
  final title = _text(json['title']);
  final rawDate = _text(json['start-date']);
  if (id == null ||
      (int.tryParse(id) ?? 0) < 1 ||
      title == null ||
      rawDate == null) {
    throw const FormatException('An event needs an ID, title and start date');
  }
  final startsAt = _parseEventInstant(rawDate);
  // Sense data de fi, el backend hi desa la d'inici: aleshores no n'hi ha.
  final endsAt = _tryEventInstant(_text(json['end-date']));
  final image =
      parseActivityCover(json['image-url']) ??
      parseActivityCover(json['images']);
  final rawCategories = json['categories'] ?? json['category'];
  final categories = parseActivityCategories(rawCategories);
  // Talaia is imported as official, but its reserved namespace identifies
  // the external provider before display labels discard that namespace.
  final isExternal = switch (rawCategories) {
    final List values => values.whereType<String>().any(_isTalaiaCategory),
    final String value => _isTalaiaCategory(value),
    _ => false,
  };
  final isOfficial =
      json['is-official'] as bool? ?? (json['code'] as num? ?? 0) != 0;
  final latitude = (json['latitude'] as num?)?.toDouble() ?? 0;
  final longitude = (json['longitude'] as num?)?.toDouble() ?? 0;
  final place = _text(json['place']);
  final address = _text(json['address']);
  final directions = <String>[
    ?place,
    if (address != null && address != place) address,
  ].join(' · ');

  final creatorUuid = _text(json['creator']);
  final creatorName = _text(json['creator-name']) ?? 'un usuari';
  // An invalid value is ignored rather than failing the whole activity;
  // 0 mirrors profileFromJson: no ratings yet, not a 0,0 score.
  final rawReliability = json['creator-reliability'];
  final reliability =
      rawReliability is num &&
          rawReliability.isFinite &&
          rawReliability > 0 &&
          rawReliability <= 5
      ? rawReliability.toDouble()
      : null;
  final hasFriends = json['has-friends'] as bool? ?? false;

  final rawPrice = json['price'];
  final double? price = switch (rawPrice) {
    final num n => n.toDouble(),
    _ => json['free'] == true ? 0 : null,
  };

  return Activity(
    id: id,
    title: title,
    category: categories.firstOrNull ?? 'Activitat',
    categories: categories,
    municipality: _municipality(json['municipality']) ?? place ?? '',
    // Local civil time. Midnight UTC stays the calendar day (hour unknown).
    startsAt: startsAt,
    endsAt: endsAt != null && endsAt.isAfter(startsAt) ? endsAt : null,
    imageAsset: image?.asset ?? '',
    imageUrl: image?.url,
    source: isExternal
        ? ActivitySource.external
        : isOfficial
        ? ActivitySource.culturalAgenda
        : ActivitySource.community,
    creator: isOfficial || isExternal
        ? null
        : ActivityCreator(
            name: creatorName,
            userId: creatorUuid,
            reliability: reliability,
            isFriend: hasFriends,
          ),
    description: _text(json['description']),
    directions: directions.isEmpty ? null : directions,
    location: latitude == 0 && longitude == 0
        ? null
        : GeoPoint(latitude: latitude, longitude: longitude),
    price: price,
    schedule: _text(json['schedule']),
    modality: _modalityFromJson[_text(json['modality'])],
    isPermanent: json['permanent'] == true,
    // R7: withdrawal only applies to community events. Official imports do
    // not inherit a moderation state, even in an inconsistent payload.
    state: isOfficial || isExternal
        ? ActivityState.active
        : _activityState(json['state']),
    onlineUrl: _url(json['activity-url']),
    website: _url(json['url']),
    links: _links(json['related-urls'], json['url-names']),
    tickets: _text(json['tickets']),
    ticketsUrl: _url(json['tickets-url']),
    email: _text(json['email']),
    phone: _text(json['phone']),
  );
}

// TODO(DP-094): the API has no source field; its importer reserves `talaia:`.
bool _isTalaiaCategory(String value) => value.trim().startsWith('talaia:');

/// Valors de `modality` al backend (un `enum` de la base de dades).
// TODO(DP-059): no hi ha contracte escrit; són els valors de l'`enum`.
const _modalityToJson = {
  ActivityModality.inPerson: 'Face-to-Face',
  ActivityModality.online: 'Online',
  ActivityModality.mixed: 'Online and Face-to-Face',
};
final _modalityFromJson = {
  for (final MapEntry(:key, :value) in _modalityToJson.entries) value: key,
};

/// Només adreces web completes; la resta no es pot obrir ni copiar com a
/// enllaç.
String? _url(Object? value) {
  final text = _text(value);
  final uri = text == null ? null : Uri.tryParse(text);
  if (uri == null || !(uri.scheme == 'http' || uri.scheme == 'https')) {
    return null;
  }
  return uri.host.isEmpty ? null : text;
}

/// `related-urls` i `url-names` són dues llistes separades per comes. Les
/// adreces se separen davant de cada `http`; si els noms no hi quadren (un nom
/// també pot portar comes), es fa servir el domini com a nom.
List<ActivityLink> _links(Object? rawUrls, Object? rawNames) {
  final urls = [
    for (final part in (_text(rawUrls) ?? '').split(
      RegExp(r',\s*(?=https?://)'),
    ))
      ?_url(part),
  ];
  final names = (_text(rawNames) ?? '')
      .split(',')
      .map((name) => name.trim())
      .toList();
  final namesMatch = names.length == urls.length;
  return [
    for (final (index, url) in urls.indexed)
      ActivityLink(
        name: namesMatch && names[index].isNotEmpty
            ? names[index]
            : Uri.parse(url).host.replaceFirst(RegExp(r'^www\.'), ''),
        url: url,
      ),
  ];
}

/// Converteix un [NewActivity] al cos JSON en `kebab-case` que espera `POST /events`.
// TODO(DP-017): el preu i la imatge no es desen en aquest cos.
Map<String, Object?> newActivityToJson(NewActivity activity) {
  final startDate = _eventInstantToJson(activity.startsAt);
  return <String, Object?>{
    'title': activity.title,
    'description': activity.description,
    // L'etiqueta del backend (`agenda:categories/teatre`): amb un nom que no
    // existeix, el backend en crearia una categoria nova.
    'categories': activity.categories,
    'municipality': activity.municipality,
    // En llegir-la, lloc i adreça s'ajunten com a indicacions: si totes dues
    // portessin el mateix text, sortiria repetit.
    'address': activity.directions ?? '',
    'start-date': startDate,
    // Sense data de fi, l'activitat acaba el mateix dia que comença.
    'end-date': switch (activity.endsAt) {
      final endsAt? => _eventInstantToJson(endsAt),
      null => startDate,
    },
    // (0, 0) vol dir sense ubicació.
    'latitude': activity.location?.latitude ?? 0.0,
    'longitude': activity.location?.longitude ?? 0.0,
    // Sense preu no se sap si és gratuïta.
    if (activity.price case final price?) 'free': price == 0,
    // L'hora també va a start-date. L'«Horari» és la nota i el text de
    // l'agenda oficial, que no té hora a la data.
    'schedule': activity.schedule ?? '',
    'modality': _modalityToJson[activity.modality],
    'permanent': activity.isPermanent,
    'activity-url': activity.onlineUrl ?? '',
    'is-official': false,
  };
}

/// Instant que es desa: l'hora triada, en UTC, sense perdre els minuts.
String _eventInstantToJson(DateTime date) => date.toUtc().toIso8601String();

DateTime _parseEventInstant(String raw) {
  final parsed = _tryEventInstant(raw);
  if (parsed == null) {
    throw const FormatException('Invalid event start date');
  }
  return parsed;
}

/// Un RFC3339 amb hora passa a l'hora local. Una data sense rellotge, o
/// exactament mitjanit UTC, es queda en aquell dia civil a les 00.00 locals:
/// l'agenda oficial i les activitats antigues arriben com a `T00:00:00Z`
/// quan l'hora no es coneix.
DateTime? _tryEventInstant(String? raw) {
  if (raw == null) return null;
  final parsed = DateTime.tryParse(raw.trim());
  if (parsed == null) return null;
  if (_isDateOnly(raw) || _isUtcMidnight(parsed)) {
    return DateTime(parsed.year, parsed.month, parsed.day);
  }
  final local = parsed.toLocal();
  return DateTime(local.year, local.month, local.day, local.hour, local.minute);
}

bool _isDateOnly(String raw) {
  final value = raw.trim();
  return !value.contains('T') && !value.contains(':');
}

bool _isUtcMidnight(DateTime parsed) =>
    parsed.isUtc &&
    parsed.hour == 0 &&
    parsed.minute == 0 &&
    parsed.second == 0 &&
    parsed.millisecond == 0 &&
    parsed.microsecond == 0;

String? _text(Object? value) {
  if (value is! String) return null;
  final text = value.trim();
  return text.isEmpty ? null : text;
}

/// Parses an event cover value (`image-url` or comma-separated `images`),
/// resolving relative `/content/dam/` Gencat paths against the official host.
({String asset, String? url})? parseActivityCover(Object? value) {
  final raw = _text(value);
  if (raw == null) return null;
  if (raw.startsWith('assets/')) return (asset: raw, url: null);
  // Gencat separates covers with commas and can return /content/dam/ paths.
  // TODO(DP-037): Prefer absolute image URLs from the API when available.
  for (final candidate in raw.split(
    RegExp(r',\s*(?=https?://|/content/dam/)'),
  )) {
    var uri = Uri.tryParse(candidate.trim());
    if (uri == null) continue;
    if (candidate.trim().startsWith('/content/dam/')) {
      uri = Uri.https('agenda.cultura.gencat.cat', '/').resolveUri(uri);
    }
    if ((uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.isNotEmpty &&
        uri.userInfo.isEmpty) {
      return (asset: '', url: uri.toString());
    }
  }
  return null;
}

/// Parses raw backend category tags (`agenda:categories/*`, `agenda:ambits/*`,
/// or plain names) into unique, readable, non-empty labels.
List<String> parseActivityCategories(Object? rawCategories) {
  final tags = rawCategories is List
      ? rawCategories.whereType<String>()
      : [if (rawCategories is String) rawCategories];
  // TODO(DP-046): Choose the badge only after removing labels without a name.
  return List<String>.unmodifiable(
    tags
        .map(activityCategoryLabel)
        .where((label) => label.trim().isNotEmpty)
        .toSet(),
  );
}

String activityCategoryLabel(String tag, {String languageCode = 'ca'}) =>
    localizeActivityCategory(tag, languageCode: languageCode);

const _lowercaseWords = {'de', 'del', 'dels', 'la', 'les', 'el', 'els', 'i'};

String? _municipality(Object? tag) {
  final raw = _text(tag);
  if (raw == null) return null;
  if (!raw.contains('/') && !raw.contains('-')) {
    return raw;
  }
  final slug = raw.split('/').last;
  if (slug.isEmpty) return null;

  final words = slug.split('-').where((w) => w.isNotEmpty).toList();
  final name = StringBuffer();
  for (var i = 0; i < words.length; i++) {
    final word = words[i];
    final elided = (word == 'l' || word == 'd') && i + 1 < words.length;
    final keepLowercase = i > 0 && (elided || _lowercaseWords.contains(word));
    name.write(keepLowercase ? word : _capitalize(word));
    if (i + 1 < words.length) name.write(elided ? '’' : ' ');
  }
  return name.toString();
}

String _capitalize(String text) =>
    text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);

// The published moderation contract (#176/#337) preserves Withdrawn in detail
// and agenda DTOs. Only community activities participate in this state machine.
ActivityState _activityState(Object? value) => switch (value) {
  null || '' || 'Active' => ActivityState.active,
  'Cancelled' => ActivityState.cancelled,
  'Withdrawn' => ActivityState.withdrawn,
  _ => throw const FormatException('Unknown community activity state'),
};

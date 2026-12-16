import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../core/l10n/locale_controller.dart';
import '../../models/activity.dart';
import '../../models/geo_bounds.dart';
import '../../models/geo_point.dart';
import '../formatters/activity_date_formatter.dart';
import '../formatters/activity_location_formatter.dart';
import '../view_models/user_location_view_model.dart';
import 'activity_badges.dart';
import 'activity_image.dart';
import 'activity_information_row.dart';
import 'activity_map_groups.dart';
import 'activity_source_label.dart';
import 'map_group_icon.dart';
import 'map_style_theme.dart';
import 'user_location_marker.dart';

/// Durada de les transicions de la targeta i dels botons que s'hi aparten.
const mapOverlayAnimationDuration = Duration(milliseconds: 280);
const _overlayCurve = Curves.easeOutCubic;
const _cardMargin = 12.0;
const _initialZoom = 7.0;

/// Marge, en píxels lògics, que queda al voltant d'un grup en apropar-s'hi.
const _clusterPadding = 64.0;

/// Temps durant el qual un toc al mapa es considera el mateix clic que s'ha
/// fet sobre una cosa que el tapa (vegeu `_onMapTap`).
const _cardClickEcho = Duration(milliseconds: 500);

/// Zoom mínim en anar on és la persona: el barri, amb les activitats del
/// voltant.
const _locateZoom = 14.0;

/// En obrir el mapa es veu un radi d'uns 5 km al voltant de la persona: prou
/// a prop per veure les activitats del voltant.
const _openRadiusMeters = 5000.0;

/// El món que dibuixa Google: la projecció acaba a ±85,05° de latitud. Les
/// longituds no poden ser ±180: es convertirien en la mateixa i, a la web,
/// Google rebutjaria el límit («eastern longitude cannot equal western»).
final _worldBounds = LatLngBounds(
  southwest: const LatLng(-85.0511, -179.9999),
  northeast: const LatLng(85.0511, 179.9999),
);

/// Fins on es pot moure la càmera. A iOS, sense límit: el plugin crea el
/// requadre a partir de dues cantonades i Google en tria el costat més estret,
/// que per al món sencer és la franja de 0,0002° de la línia de canvi de data,
/// al mig del Pacífic. La càmera hi quedava tancada (mapa de mar, sense poder
/// desplaçar-se i la ubicació portant a l'oceà).
// TODO(DP-109): comprovar-ho en un iPhone.
CameraTargetBounds cameraLimitsFor(TargetPlatform platform) =>
    platform == TargetPlatform.iOS
    ? CameraTargetBounds.unbounded
    : CameraTargetBounds(_worldBounds);

/// Mida, en píxels lògics, de la imatge del món sencer a zoom 0.
const _worldSize = 256.0;

/// Zoom mínim perquè el món ompli el mapa: més enllà, Google el repeteix de
/// costat i deixa franges grises a dalt i a baix.
double minimumZoomFor(Size size) {
  final side = math.max(size.width, size.height);
  if (side <= _worldSize) return 0;
  return math.log(side / _worldSize) / math.ln2;
}

/// Zona que es pot demanar al backend a partir de les cantonades que dona el
/// mapa, o null si no n'hi ha cap de vàlida. El backend rebutja (400) les
/// coordenades que no són números, fora de rang o amb el mínim per sobre del
/// màxim. Abans que el mapa tingui mida, la zona és un sol punt; si travessa
/// la longitud 180°, es demanen totes les longituds.
// TODO(DP-109): a iOS el mapa donava zones invàlides i l'avís d'error.
GeoBounds? requestableArea(GeoPoint southWest, GeoPoint northEast) {
  final values = [
    southWest.latitude,
    southWest.longitude,
    northEast.latitude,
    northEast.longitude,
  ];
  if (values.any((value) => !value.isFinite)) return null;
  final south = southWest.latitude.clamp(-90.0, 90.0);
  final north = northEast.latitude.clamp(-90.0, 90.0);
  if (south >= north) return null;
  var west = southWest.longitude.clamp(-180.0, 180.0);
  var east = northEast.longitude.clamp(-180.0, 180.0);
  if (west == east) return null;
  if (west > east) {
    west = -180.0;
    east = 180.0;
  }
  return GeoBounds(
    southWest: GeoPoint(latitude: south, longitude: west),
    northEast: GeoPoint(latitude: north, longitude: east),
  );
}

/// Requadre que conté un cercle de [radiusMeters] al voltant de [center].
GeoBounds boundsAround(GeoPoint center, double radiusMeters) {
  const metersPerDegree = 111320.0;
  final latitudeDelta = radiusMeters / metersPerDegree;
  final cosine = math.cos(center.latitude * math.pi / 180).abs();
  final longitudeDelta =
      radiusMeters / (metersPerDegree * math.max(cosine, 0.01));
  return GeoBounds(
    southWest: GeoPoint(
      latitude: math.max(center.latitude - latitudeDelta, -85),
      longitude: center.longitude - longitudeDelta,
    ),
    northEast: GeoPoint(
      latitude: math.min(center.latitude + latitudeDelta, 85),
      longitude: center.longitude + longitudeDelta,
    ),
  );
}

/// Distància des de baix del botó «La meva ubicació», a la cantonada: el Mapa
/// ja no té el botó «Assistent» a sota (#317).
// TODO(DP-057): posició sense mockup.
const _locationButtonBottom = 16.0;

/// Marge de sota del botó «Llegenda» quan no hi ha targeta. Google posa el
/// seu logotip (obligatori) a la cantonada de baix a l'esquerra: amb menys,
/// el botó el tapa i en queda el text a sota (#315).
const _legendBottom = 40.0;

/// Identificador del punt «ets aquí» i del seu cercle de precisió.
const userLocationMarkerId = 'user-location';

/// Marcadors de l'Agenda Cultural, usuaris, amistats i Talaia (Extern).
enum ActivityMarkerKind { official, community, friend, external }

ActivityMarkerKind activityMarkerKind(Activity activity) {
  if (activity.source == ActivitySource.external) {
    return ActivityMarkerKind.external;
  }
  if (activity.source == ActivitySource.culturalAgenda) {
    return ActivityMarkerKind.official;
  }
  return (activity.creator?.isFriend ?? false)
      ? ActivityMarkerKind.friend
      : ActivityMarkerKind.community;
}

const activityMarkerAssets = {
  ActivityMarkerKind.external: 'assets/icons/marker_external.png',
  ActivityMarkerKind.official: 'assets/icons/marker_official.png',
  ActivityMarkerKind.community: 'assets/icons/marker_community.png',
  ActivityMarkerKind.friend: 'assets/icons/marker_friend.png',
};

/// Mapa d'Inici (fig. 7): un marcador per activitat amb ubicació, agrupats amb
/// un número quan són a prop. Tocar-ne un mostra una targeta resumida amb
/// «Veure activitat».
class ActivitiesMap extends StatefulWidget {
  const ActivitiesMap({
    super.key,
    required this.activities,
    required this.onActivitySelected,
    this.onOverlayHeightChanged,
    this.onVisibleAreaChanged,
    this.interactive = true,
    this.participationActionBuilder,
    this.userLocation,
    this.preferredCategories = const [],
  });

  final List<Activity> activities;

  /// Active category filter values, if any, prioritized first on the map card.
  final Iterable<String> preferredCategories;

  /// On és la persona. Sense, el mapa no mostra el punt ni el botó.
  final UserLocationViewModel? userLocation;
  final ValueChanged<String> onActivitySelected;

  /// Acció per apuntar-se des de la targeta del marcador. Qui conté el mapa
  /// decideix què hi va; sense, la targeta porta «Veure activitat».
  final Widget Function(Activity activity)? participationActionBuilder;

  /// Espai que ocupa la targeta del marcador des de baix (0 si no n'hi ha),
  /// perquè qui conté el mapa pugui apartar-hi els seus botons.
  final ValueChanged<double>? onOverlayHeightChanged;

  /// Zona visible en obrir el mapa i cada cop que s'acaba de moure, per
  /// carregar-ne les activitats.
  final ValueChanged<GeoBounds>? onVisibleAreaChanged;

  /// Fals mentre hi ha un panell a sobre del mapa (filtres de dates o
  /// categories). A la web, el mapa de Google és per sota de Flutter i, si
  /// no, continuaria rebent arrossegaments, la roda del ratolí i clics.
  final bool interactive;

  @override
  State<ActivitiesMap> createState() => _ActivitiesMapState();
}

class _ActivitiesMapState extends State<ActivitiesMap> {
  GoogleMapController? _controller;

  /// Ja s'ha anat a buscar la persona en obrir el mapa (només la primera
  /// vegada que es veu la pestanya).
  bool _locatedOnOpen = false;

  /// On anar quan el mapa estigui creat, si la posició arriba abans.
  GeoPoint? _pendingFocus;
  String? _selectedId;
  double _cardHeight = 0;
  double _reportedOverlay = 0;

  /// Zoom amb què s'agrupen els marcadors. Es posa al dia quan el mapa
  /// s'acaba de moure, no a cada pas, perquè els grups no parpellegin.
  double _zoom = _initialZoom;
  double _cameraZoom = _initialZoom;

  /// Cert des que el mapa s'ha vist per primer cop. Les pestanyes es
  /// construeixen totes en obrir l'app, i a iOS el mapa de Google creat amagat
  /// quedava al mar, sense rebre gestos.
  // TODO(DP-109): comprovar-ho a iOS; a Android no hi canvia res de visible.
  bool _hasBeenVisible = false;

  /// Cercles dels grups ja dibuixats. Es guarden pel text («5», «2019»...),
  /// els colors i la densitat de píxels: si canvia el tema o la pantalla, es
  /// tornen a dibuixar.
  final Map<_GroupIconKey, BitmapDescriptor> _groupIcons = {};
  final Set<_GroupIconKey> _drawingGroupIcons = {};

  /// Últims grups calculats, perquè obrir o tancar la targeta no els torni a
  /// calcular: amb milers d'activitats, és feina.
  List<ActivityMapGroup> _groups = const [];
  List<Activity>? _groupedActivities;
  double? _groupedZoom;

  List<ActivityMapGroup> _groupsFor(List<Activity> activities) {
    if (!identical(activities, _groupedActivities) || _groupedZoom != _zoom) {
      _groups = groupActivitiesForMap(activities, _zoom);
      _groupedActivities = activities;
      _groupedZoom = _zoom;
    }
    return _groups;
  }

  double get _overlayHeight =>
      _selectedId == null ? 0 : _cardHeight + _cardMargin;

  void _reportOverlay() {
    final overlay = _overlayHeight;
    if (overlay == _reportedOverlay) return;
    _reportedOverlay = overlay;
    widget.onOverlayHeightChanged?.call(overlay);
  }

  void _onCardSize(Size size) {
    if (!mounted) return;
    if (size.height != _cardHeight) {
      setState(() => _cardHeight = size.height);
    }
    // S'avisa encara que l'alçada sigui la d'abans: si la targeta s'havia
    // tancat, els botons han de tornar a pujar.
    _reportOverlay();
  }

  @override
  void didUpdateWidget(covariant ActivitiesMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.userLocation != widget.userLocation) {
      _stopLateFocus(oldWidget.userLocation);
      _stopUserLocation(oldWidget.userLocation);
      _startUserLocation(widget.userLocation);
    }
    if (_selectedId != null &&
        !widget.activities.any(
          (activity) => activity.id == _selectedId && activity.location != null,
        )) {
      _selectedId = null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _reportOverlay();
      });
    }
  }

  @override
  void initState() {
    super.initState();
    GestureBinding.instance.pointerRouter.addGlobalRoute(_onPointer);
    // En tornar a l'app (p. ex. de donar el permís a la configuració), es
    // torna a mirar si es pot mostrar on és la persona.
    _lifecycle = AppLifecycleListener(
      onResume: () => widget.userLocation?.show(),
      // En segon pla no cal saber on és: s'estalvia bateria.
      onHide: () => widget.userLocation?.hide(),
    );
    _startUserLocation(widget.userLocation);
  }

  @override
  void dispose() {
    GestureBinding.instance.pointerRouter.removeGlobalRoute(_onPointer);
    _stopLateFocus(widget.userLocation);
    _stopUserLocation(widget.userLocation);
    _lifecycle.dispose();
    _controller?.dispose();
    super.dispose();
  }

  late final AppLifecycleListener _lifecycle;

  BitmapDescriptor? _userLocationIcon;
  bool _drawingUserLocationIcon = false;

  void _startUserLocation(UserLocationViewModel? location) {
    if (location == null) return;
    location
      ..addListener(_onUserLocationChanged)
      ..show();
  }

  void _stopUserLocation(UserLocationViewModel? location) {
    location
      ?..removeListener(_onUserLocationChanged)
      ..hide();
  }

  void _onUserLocationChanged() {
    if (mounted) setState(() {});
  }

  BitmapDescriptor? _userLocationIconFor(Color fill, Color border) {
    if (_userLocationIcon == null && !_drawingUserLocationIcon) {
      _drawingUserLocationIcon = true;
      drawUserLocationIcon(
        fill: fill,
        border: border,
        devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      ).then(
        (icon) {
          if (mounted) setState(() => _userLocationIcon = icon);
        },
        // Si no es pot dibuixar, es torna a provar en el proper redibuix.
        onError: (Object _) {
          _drawingUserLocationIcon = false;
        },
      );
    }
    return _userLocationIcon;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // MainShell construeix totes les pestanyes en obrir l'app: el permís es
    // demana quan la pestanya Mapa es veu per primer cop, no abans.
    if (!_locatedOnOpen &&
        widget.userLocation != null &&
        TickerMode.valuesOf(context).enabled) {
      _locatedOnOpen = true;
      _locateOnOpen();
    }
  }

  /// En obrir el mapa, demana el permís si cal i hi mostra uns 5 km al
  /// voltant de la persona. Si no es pot, es queda a Catalunya sense avisar:
  /// el botó «La meva ubicació» ja explica per què.
  // TODO(DP-074): radi de 5 km i permís en obrir el mapa, a petició de
  // l'usuari; sense mockup.
  Future<void> _locateOnOpen() async {
    final location = widget.userLocation;
    if (location == null) return;
    final LocateResult result;
    try {
      result = await location.locate();
    } catch (_) {
      return;
    }
    if (!mounted) return;
    final position = location.position;
    if (result == LocateResult.located && position != null) {
      _focusAround(position.point);
    } else if (result == LocateResult.unavailable) {
      // The GPS can take longer than the search (a phone just switched on,
      // the emulator): go there when the position arrives, soon enough.
      _focusWhenLocated(location);
    }
  }

  /// How long after opening the map a late position still moves it: later,
  /// the person may already be looking at another place.
  static const _lateFocusWindow = Duration(seconds: 30);
  VoidCallback? _lateFocus;

  void _focusWhenLocated(UserLocationViewModel location) {
    final deadline = DateTime.now().add(_lateFocusWindow);
    void listener() {
      final position = location.position;
      if (position == null) return;
      _stopLateFocus(location);
      if (mounted && DateTime.now().isBefore(deadline)) {
        _focusAround(position.point);
      }
    }

    _stopLateFocus(location);
    _lateFocus = listener;
    location.addListener(listener);
  }

  void _stopLateFocus(UserLocationViewModel? location) {
    final listener = _lateFocus;
    _lateFocus = null;
    if (listener != null) location?.removeListener(listener);
  }

  void _focusAround(GeoPoint point) {
    final controller = _controller;
    if (controller == null) {
      _pendingFocus = point;
      return;
    }
    final bounds = boundsAround(point, _openRadiusMeters);
    controller.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: _toLatLng(bounds.southWest),
          northeast: _toLatLng(bounds.northEast),
        ),
        0,
      ),
    );
  }

  /// «La meva ubicació»: demana el permís si cal i porta el mapa on és la
  /// persona. Si no es pot, explica per què i, si es pot, com arreglar-ho.
  Future<void> _locate() async {
    final location = widget.userLocation;
    if (location == null) return;
    // The button wins over a late move pending from opening the map.
    _stopLateFocus(location);
    final result = await location.locate();
    if (!mounted) return;

    final position = location.position;
    if (result == LocateResult.located && position != null) {
      _controller?.animateCamera(
        CameraUpdate.newLatLngZoom(
          _toLatLng(position.point),
          math.max(_cameraZoom, _locateZoom),
        ),
      );
      return;
    }

    // TODO(DP-057): textos sense mockup.
    final (message, action) = switch (result) {
      LocateResult.located ||
      LocateResult.unavailable => (context.l10n.mapLocateError, null),
      LocateResult.denied => (context.l10n.mapLocateDenied, null),
      LocateResult.deniedForever when location.canOpenSettings => (
        context.l10n.mapLocateDeniedForever,
        SnackBarAction(
          label: context.l10n.mapLocateSettings,
          onPressed: location.openAppSettings,
        ),
      ),
      LocateResult.deniedForever => (context.l10n.mapLocateBrowserDenied, null),
      LocateResult.serviceDisabled => (
        context.l10n.mapLocationDisabled,
        location.canOpenSettings
            ? SnackBarAction(
                label: context.l10n.mapLocationEnable,
                onPressed: location.openLocationSettings,
              )
            : null,
      ),
    };
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message), action: action));
  }

  void _select(Activity activity) {
    setState(() => _selectedId = activity.id);
    // Amb l'alçada coneguda els botons ja comencen a pujar; si la targeta nova
    // fa una altra mida, _onCardSize ho corregeix.
    if (_cardHeight > 0) _reportOverlay();
    final location = activity.location;
    if (location != null) {
      _controller?.animateCamera(CameraUpdate.newLatLng(_toLatLng(location)));
    }
  }

  /// Panells que obre el mateix mapa (llegenda, activitats d'un mateix
  /// lloc) i que encara són oberts.
  int _openSheets = 0;

  /// El mapa només respon quan no té res a sobre.
  bool get _isInteractive => widget.interactive && _openSheets == 0;

  Future<void> _showSheet(WidgetBuilder builder, {bool tall = false}) async {
    setState(() => _openSheets++);
    try {
      await showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        isScrollControlled: tall,
        builder: builder,
      );
    } finally {
      // A la web, el clic que tanca el panell també arriba al mapa: torna a
      // respondre al fotograma següent, quan aquest clic ja ha passat.
      WidgetsBinding.instance
        ..addPostFrameCallback((_) {
          if (mounted) setState(() => _openSheets--);
        })
        ..scheduleFrame();
    }
  }

  /// Últim clic acabat sobre alguna cosa de Flutter que tapa el mapa: la
  /// targeta, l'avís de «Desfer», un diàleg...
  DateTime? _overlayReleasedAt;

  /// A la web, el mapa de Google és per sota de Flutter i també rep els
  /// clics fets sobre el que hi ha a sobre: en prémer «M’hi apunto» o
  /// «Desfer», tancaria la targeta. Per això es mira cada clic que acaba
  /// dins del mapa: si el que hi ha a sobre no és el mapa, és d'una altra
  /// cosa.
  void _onPointer(PointerEvent event) {
    if (event is! PointerUpEvent || !mounted) return;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    final local = box.globalToLocal(event.position);
    if (!(Offset.zero & box.size).contains(local)) return;

    final result = HitTestResult();
    WidgetsBinding.instance.hitTestInView(result, event.position, event.viewId);
    final target = result.path.firstOrNull?.target;
    // iOS uses a different render surface. Treating its map as an overlay
    // suppresses the native marker callback that follows pointer-up.
    if (target is! PlatformViewRenderBox && target is! RenderUiKitView) {
      _overlayReleasedAt = DateTime.now();
    }
  }

  /// El mapa respon a un toc (al mapa, a un marcador o a un grup) només si no
  /// té res a sobre i el toc no és el mateix clic fet just abans sobre una
  /// cosa que el tapa, com la targeta.
  // TODO(DP-045): treure-ho si es fa servir `pointer_interceptor`.
  bool get _acceptsTap {
    if (!_isInteractive) return false;
    final released = _overlayReleasedAt;
    return released == null ||
        DateTime.now().difference(released) >= _cardClickEcho;
  }

  void _onMapTap() {
    if (_acceptsTap) _clearSelection();
  }

  void _clearSelection() {
    if (_selectedId == null) return;
    setState(() => _selectedId = null);
    _reportOverlay();
  }

  /// Tocar un grup hi apropa el mapa fins que hi caben tots els marcadors, que
  /// així es van separant. Si són tots al mateix lloc, se'n mostra la llista.
  void _onGroupTap(ActivityMapGroup group) {
    if (!_acceptsTap) return;
    _clearSelection();
    final bounds = group.bounds;
    if (isSamePlace(bounds)) {
      _showSamePlace(List.of(group.activities));
      return;
    }
    _controller?.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: _toLatLng(bounds.southWest),
          northeast: _toLatLng(bounds.northEast),
        ),
        _clusterPadding,
      ),
    );
  }

  /// Les activitats d'un mateix lloc sempre van en grup: un marcador sol és
  /// una sola activitat.
  void _onMarkerTap(Activity activity) {
    if (_acceptsTap) _select(activity);
  }

  /// Cercle del grup amb el text [label]. Mentre es dibuixa, un marcador del
  /// color de l'app.
  BitmapDescriptor _groupIcon(String label, ColorScheme colors) {
    final key = (
      label: label,
      fill: colors.primary,
      textColor: colors.onPrimary,
      border: colors.surface,
      devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
    );
    final icon = _groupIcons[key];
    if (icon != null) return icon;
    if (_drawingGroupIcons.add(key)) {
      drawMapGroupIcon(
        label,
        fill: key.fill,
        textColor: key.textColor,
        border: key.border,
        devicePixelRatio: key.devicePixelRatio,
      ).then(
        (drawn) {
          if (mounted) setState(() => _groupIcons[key] = drawn);
        },
        // Si no es pot dibuixar, es torna a provar en el proper redibuix.
        onError: (Object _) {
          _drawingGroupIcons.remove(key);
        },
      );
    }
    return BitmapDescriptor.defaultMarkerWithHue(
      HSVColor.fromColor(colors.primary).hue,
    );
  }

  void _showSamePlace(List<Activity> activities) {
    if (activities.isEmpty) return;
    activities.sort((a, b) => a.startsAt.compareTo(b.startsAt));
    _showSheet(
      tall: true,
      (context) => _SamePlaceSheet(
        activities: activities,
        onSelected: (id) {
          Navigator.of(context).pop();
          widget.onActivitySelected(id);
        },
      ),
    );
  }

  Future<void> _reportVisibleArea() async {
    final controller = _controller;
    if (widget.onVisibleAreaChanged == null || controller == null) return;
    final region = await controller.getVisibleRegion();
    final area = requestableArea(
      _toGeoPoint(region.southwest),
      _toGeoPoint(region.northeast),
    );
    if (!mounted || area == null) return;
    widget.onVisibleAreaChanged?.call(area);
  }

  @override
  Widget build(BuildContext context) {
    final located = [
      for (final activity in widget.activities)
        if (activity.location != null) activity,
    ];
    final withoutLocation = widget.activities.length - located.length;
    final selected = located.where((a) => a.id == _selectedId).firstOrNull;
    final groups = _groupsFor(widget.activities);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final overlay = selected == null ? 0.0 : _cardHeight + _cardMargin;
    final location = widget.userLocation;
    final userPosition = location?.position;
    final userDot = theme.extension<UserLocationTheme>()?.dot ?? colors.primary;
    final userIcon = userPosition == null
        ? null
        : _userLocationIconFor(userDot, colors.surface);

    // Una pestanya amagada té els tickers aturats (MainShell).
    if (TickerMode.valuesOf(context).enabled) _hasBeenVisible = true;

    return Stack(
      children: [
        Positioned.fill(
          child: Semantics(
            label: context.l10n.actMapLabel,
            child: LayoutBuilder(
              builder: (context, constraints) => !_hasBeenVisible
                  ? const SizedBox.expand()
                  : GoogleMap(
                      // Fosc amb el tema fosc (#347); amb el clar, el de Google.
                      style: Theme.of(context).extension<MapStyleTheme>()?.json,
                      initialCameraPosition: CameraPosition(
                        target: _toLatLng(cataloniaCenter),
                        zoom: _initialZoom,
                      ),
                      // Es pot allunyar fins a veure el món sencer, però no més: el
                      // món no es repeteix ni queden franges grises.
                      minMaxZoomPreference: MinMaxZoomPreference(
                        minimumZoomFor(constraints.biggest),
                        null,
                      ),
                      // Ni més enllà dels pols: a la web, Google deixaria passar i
                      // es veuria gris a dalt o a baix.
                      cameraTargetBounds: cameraLimitsFor(
                        defaultTargetPlatform,
                      ),
                      onMapCreated: (controller) {
                        _controller = controller;
                        if (_pendingFocus case final point?) {
                          _pendingFocus = null;
                          _focusAround(point);
                        }
                        _reportVisibleArea();
                      },
                      onCameraMove: (position) => _cameraZoom = position.zoom,
                      onCameraIdle: () {
                        if (_cameraZoom != _zoom) {
                          setState(() => _zoom = _cameraZoom);
                        }
                        _reportVisibleArea();
                      },
                      onTap: (_) {
                        _onMapTap();
                      },
                      // Amb un panell a sobre, el mapa no es mou: a la web, si no,
                      // la roda i els arrossegaments hi arribarien igualment.
                      scrollGesturesEnabled: _isInteractive,
                      zoomGesturesEnabled: _isInteractive,
                      rotateGesturesEnabled: _isInteractive,
                      tiltGesturesEnabled: _isInteractive,
                      // Els grups els fa l'app (activity_map_groups.dart) i no Google,
                      // perquè siguin iguals a la web i al mòbil i amb els colors de
                      // l'app.
                      markers: {
                        for (final group in groups)
                          if (group.isSingle)
                            Marker(
                              markerId: MarkerId(group.id),
                              position: _toLatLng(group.center),
                              consumeTapEvents: true,
                              icon: AssetMapBitmap(
                                activityMarkerAssets[activityMarkerKind(
                                  group.activities.single,
                                )]!,
                                width: 36,
                              ),
                              onTap: () =>
                                  _onMarkerTap(group.activities.single),
                            )
                          else
                            Marker(
                              markerId: MarkerId(group.id),
                              position: _toLatLng(group.center),
                              anchor: const Offset(0.5, 0.5),
                              // Per sobre dels marcadors sols que hi pugui haver a prop.
                              zIndexInt: 1,
                              consumeTapEvents: true,
                              icon: _groupIcon(
                                mapGroupLabel(group.activities.length),
                                colors,
                              ),
                              onTap: () => _onGroupTap(group),
                            ),
                        // L'app dibuixa on és la persona en lloc de Google, perquè a
                        // la web Google no ho fa.
                        if (userPosition != null && userIcon != null)
                          Marker(
                            markerId: const MarkerId(userLocationMarkerId),
                            position: _toLatLng(userPosition.point),
                            anchor: const Offset(0.5, 0.5),
                            // Per sota dels marcadors i dels grups (#313): el
                            // marcador de sobre és el que rep el toc, i el punt
                            // no ha de deixar sense resposta el grup on és la
                            // persona.
                            zIndexInt: -1,
                            consumeTapEvents: true,
                            icon: userIcon,
                          ),
                      },
                      circles: {
                        if (userPosition != null)
                          Circle(
                            circleId: const CircleId(userLocationMarkerId),
                            center: _toLatLng(userPosition.point),
                            radius: userPosition.accuracyMeters,
                            fillColor: userDot.withValues(alpha: 0.15),
                            strokeColor: userDot.withValues(alpha: 0.4),
                            strokeWidth: 1,
                          ),
                      },
                      myLocationButtonEnabled: false,
                      mapToolbarEnabled: false,
                      zoomControlsEnabled: false,
                      // A la web, Google posa el control de càmera (fletxes i +/−) a
                      // baix a la dreta, sota «Crear activitat»: el pugem a dalt.
                      webCameraControlPosition:
                          WebCameraControlPosition.rightTop,
                    ),
            ),
          ),
        ),
        // La llegenda puja suaument per sobre de la targeta quan n'hi ha.
        AnimatedPositioned(
          duration: mapOverlayAnimationDuration,
          curve: _overlayCurve,
          left: 12,
          bottom: overlay == 0 ? _legendBottom : overlay + _cardMargin,
          child: _LegendChip(
            onPressed: () => _showSheet(
              (context) => _LegendSheet(
                withoutLocation: withoutLocation,
                userDot: location == null ? null : userDot,
              ),
            ),
          ),
        ),
        if (location != null)
          AnimatedPositioned(
            duration: mapOverlayAnimationDuration,
            curve: _overlayCurve,
            right: 16,
            // Puja per sobre de la targeta quan n'hi ha, com la llegenda.
            bottom: overlay == 0
                ? _locationButtonBottom
                : overlay + _cardMargin,
            child: _MyLocationButton(
              isLocating: location.isLocating,
              isLocated: userPosition != null,
              onPressed: _locate,
            ),
          ),
        Positioned(
          left: _cardMargin,
          right: _cardMargin,
          bottom: _cardMargin,
          // La targeta entra i surt des de baix.
          child: AnimatedSwitcher(
            duration: mapOverlayAnimationDuration,
            switchInCurve: _overlayCurve,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween(
                  begin: const Offset(0, 0.3),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            ),
            child: selected == null
                ? const SizedBox.shrink()
                : _SizeReporter(
                    key: ValueKey(selected.id),
                    onChanged: _onCardSize,
                    child: _MapActivityCard(
                      activity: selected,
                      preferredCategories: widget.preferredCategories,
                      participationAction: widget.participationActionBuilder
                          ?.call(selected),
                      onClose: _clearSelection,
                      onOpen: () => widget.onActivitySelected(selected.id),
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  static LatLng _toLatLng(GeoPoint point) =>
      LatLng(point.latitude, point.longitude);

  static GeoPoint _toGeoPoint(LatLng point) =>
      GeoPoint(latitude: point.latitude, longitude: point.longitude);
}

class _LegendChip extends StatelessWidget {
  const _LegendChip({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return ActionChip(
      onPressed: onPressed,
      avatar: Icon(Icons.info_outline, size: 18, color: colors.primary),
      label: Text(context.l10n.actLegend),
      backgroundColor: colors.surface,
      side: BorderSide(color: colors.outlineVariant),
      shape: const StadiumBorder(),
    );
  }
}

/// Botó rodó per anar on és la persona, com el de Google Maps. Mentre la
/// busca, mostra que hi està treballant.
class _MyLocationButton extends StatelessWidget {
  const _MyLocationButton({
    required this.isLocating,
    required this.isLocated,
    required this.onPressed,
  });

  final bool isLocating;
  final bool isLocated;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Material(
      color: colors.surface,
      shape: CircleBorder(side: BorderSide(color: colors.outlineVariant)),
      elevation: 3,
      child: IconButton(
        onPressed: isLocating ? null : onPressed,
        tooltip: context.l10n.mapMyLocation,
        iconSize: 24,
        padding: const EdgeInsets.all(12),
        color: colors.primary,
        disabledColor: colors.primary,
        icon: isLocating
            ? const SizedBox.square(
                dimension: 24,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              )
            : Icon(isLocated ? Icons.my_location : Icons.location_searching),
      ),
    );
  }
}

class _LegendSheet extends StatelessWidget {
  const _LegendSheet({required this.withoutLocation, this.userDot});

  final int withoutLocation;

  /// Color del punt «ets aquí», si el mapa el pot mostrar.
  final Color? userDot;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Widget row(ActivityMarkerKind kind, String label) => ListTile(
      leading: Image.asset(activityMarkerAssets[kind]!, width: 28),
      title: Text(label),
    );

    // En un mòbil petit o amb la lletra gran no hi cap sencera: es desplaça
    // en lloc de quedar tallada sota la barra (#315).
    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(
                context.l10n.actLegend,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            row(ActivityMarkerKind.official, context.l10n.actLegendOfficial),
            row(ActivityMarkerKind.external, context.l10n.actLegendExternal),
            row(ActivityMarkerKind.community, context.l10n.actLegendCommunity),
            row(ActivityMarkerKind.friend, context.l10n.actLegendFriend),
            ListTile(
              leading: CircleAvatar(
                radius: 14,
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: theme.colorScheme.onPrimary,
                child: const Text('3', style: TextStyle(fontSize: 12)),
              ),
              title: Text(context.l10n.actLegendCluster),
            ),
            if (userDot case final dot?)
              ListTile(
                leading: SizedBox(
                  width: 28,
                  child: Center(
                    child: Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        color: dot,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: theme.colorScheme.surface,
                          width: 3,
                        ),
                      ),
                    ),
                  ),
                ),
                title: Text(context.l10n.mapYouAreHere),
              ),
            if (withoutLocation > 0)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
                child: Text(
                  context.l10n.actWithoutLocation(withoutLocation),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

/// Activitats d'un grup que són totes al mateix lloc, per triar-ne una.
// TODO(DP-034): disseny sense mockup.
class _SamePlaceSheet extends StatelessWidget {
  const _SamePlaceSheet({required this.activities, required this.onSelected});

  final List<Activity> activities;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      child: ConstrainedBox(
        // Amb moltes activitats, la llista es desplaça i deixa veure el mapa.
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.7,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 4),
              child: Text(
                context.l10n.actInThisPlace(activities.length),
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (activityLocationLabel(activities.first) case final location
                when location.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                child: Text(
                  location,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: activities.length,
                itemBuilder: (context, index) {
                  final activity = activities[index];
                  return ListTile(
                    leading: Image.asset(
                      activityMarkerAssets[activityMarkerKind(activity)]!,
                      width: 28,
                      excludeFromSemantics: true,
                    ),
                    title: Text(activity.title),
                    subtitle: Text(
                      formatActivityWhen(activity, includeDate: true),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => onSelected(activity.id),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

/// Targeta inferior del marcador seleccionat (fig. 7). Tocar-la a qualsevol
/// lloc obre l'activitat.
class _MapActivityCard extends StatelessWidget {
  const _MapActivityCard({
    required this.activity,
    required this.onClose,
    required this.onOpen,
    this.participationAction,
    this.preferredCategories = const [],
  });

  final Activity activity;

  /// Per apuntar-s'hi des del mapa. Sense, la targeta porta «Veure activitat».
  final Widget? participationAction;
  final Iterable<String> preferredCategories;
  final VoidCallback onClose;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final creator = activity.creator;
    final source = creator != null
        ? Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  context.l10n.actPublishedByName(creator.name),
                  style: theme.textTheme.bodySmall,
                ),
              ),
              if (creator.isFriend) ...[
                const SizedBox(width: 6),
                const FriendshipBadge(),
              ],
            ],
          )
        : ActivitySourceLabel(activity: activity);

    return Card(
      margin: EdgeInsets.zero,
      elevation: 4,
      color: colors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: colors.outlineVariant),
      ),
      // Els botons de dins (tancar, apuntar-s'hi) fan la seva acció. Per al
      // lector de pantalla, el títol és el botó per obrir-la.
      child: InkWell(
        onTap: onOpen,
        excludeFromSemantics: true,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: ActivityImage(
                      activity: activity,
                      width: 88,
                      height: 88,
                      excludeFromSemantics: true,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ActivityCategoriesSummary(
                          categories: activity.categories,
                          preferredCategories: preferredCategories,
                        ),
                        InkWell(
                          onTap: onOpen,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 48),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    activity.title,
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                ),
                                const Icon(Icons.chevron_right, size: 20),
                              ],
                            ),
                          ),
                        ),
                        if (activityLocationLabel(activity) case final location
                            when location.isNotEmpty) ...[
                          ActivityInformationRow(
                            icon: Icons.location_on_outlined,
                            text: location,
                          ),
                          const SizedBox(height: 4),
                        ],
                        ActivityInformationRow(
                          icon: Icons.calendar_today_outlined,
                          // Amb el dia i el mes, com la resta de targetes
                          // (#344): «Dimecres» sol podria ser qualsevol.
                          text: formatActivityWhen(
                            activity,
                            includeDayMonth: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: onClose,
                    tooltip: context.l10n.close,
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: switch (participationAction) {
                  final action? => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [source, const SizedBox(height: 8), action],
                  ),
                  null => Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      source,
                      FilledButton.icon(
                        onPressed: onOpen,
                        iconAlignment: IconAlignment.end,
                        icon: const Icon(Icons.chevron_right, size: 20),
                        label: Text(context.l10n.actViewActivity),
                      ),
                    ],
                  ),
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Avisa de la mida del fill després de cada canvi, per saber quant ocupa la
/// targeta (la seva alçada depèn del text i de la mida de la lletra).
class _SizeReporter extends SingleChildRenderObjectWidget {
  const _SizeReporter({super.key, required this.onChanged, super.child});

  final ValueChanged<Size> onChanged;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSizeReporter(onChanged);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderSizeReporter renderObject,
  ) {
    renderObject.onChanged = onChanged;
  }
}

class _RenderSizeReporter extends RenderProxyBox {
  _RenderSizeReporter(this.onChanged);

  ValueChanged<Size> onChanged;
  Size? _lastSize;

  @override
  void performLayout() {
    super.performLayout();
    if (size == _lastSize) return;
    _lastSize = size;
    final reported = size;
    // No es pot canviar l'estat durant el layout: s'avisa després del frame.
    WidgetsBinding.instance.addPostFrameCallback((_) => onChanged(reported));
  }
}

/// El que fa diferent el dibuix d'un grup.
typedef _GroupIconKey = ({
  String label,
  Color fill,
  Color textColor,
  Color border,
  double devicePixelRatio,
});

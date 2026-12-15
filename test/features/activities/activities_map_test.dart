import 'dart:convert';

import 'package:aprop/app/theme/app_theme.dart';
import 'package:aprop/features/activities/data/activity_json_mapper.dart';
import 'package:aprop/features/activities/data/demo_activity_repository.dart';
import 'package:aprop/features/activities/models/activity.dart';
import 'package:aprop/features/activities/models/geo_bounds.dart';
import 'package:aprop/features/activities/models/geo_point.dart';
import 'package:aprop/features/activities/models/user_position.dart';
import 'package:aprop/features/activities/presentation/screens/activities_screen.dart';
import 'package:aprop/features/activities/presentation/view_models/activities_map_view_model.dart';
import 'package:aprop/features/activities/presentation/view_models/activities_view_model.dart';
import 'package:aprop/features/activities/presentation/view_models/enrollment_view_model.dart';
import 'package:aprop/features/activities/presentation/view_models/user_location_view_model.dart';
import 'package:aprop/features/activities/presentation/widgets/activities_map.dart';
import 'package:aprop/features/activities/presentation/widgets/activity_map_groups.dart';
import 'package:aprop/features/activities/repositories/user_location_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'fake_activity_map_repository.dart';
import 'fake_activity_repository.dart';
import 'fake_enrollment_repository.dart';
import 'fake_user_location_repository.dart';
import 'talaia_event_fixture.dart';

void main() {
  late List<String> opened;
  late List<String> openedFromMap;
  late List<double> overlays;

  Future<void> pumpInici(
    WidgetTester tester, {
    List<Activity>? activities,
    ActivitiesMapViewModel? mapViewModel,
    UserLocationViewModel? userLocation,
    Set<String> enrolled = const {},
    bool googleMapsAvailable = true,
    ValueNotifier<bool>? tabVisible,
    ThemeData? theme,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    opened = [];
    openedFromMap = [];
    overlays = [];

    final repository = activities == null
        ? DemoActivityRepository()
        : (FakeActivityRepository()..activities = activities);
    final viewModel = ActivitiesViewModel(repository: repository)..load();
    final enrollments = EnrollmentViewModel(
      userId: 'test-user',
      repository: FakeEnrollmentRepository()..emit('test-user', enrolled),
    )..load();
    addTearDown(viewModel.dispose);
    addTearDown(enrollments.dispose);

    await tester.pumpWidget(
      MaterialApp(
        theme: theme ?? AppTheme.light,
        home: Scaffold(
          // Com una pestanya de MainShell: amagada, té els tickers aturats.
          body: ValueListenableBuilder<bool>(
            valueListenable: tabVisible ?? ValueNotifier(true),
            builder: (context, visible, child) =>
                TickerMode(enabled: visible, child: child!),
            child: ActivitiesScreen(
              viewModel: viewModel,
              enrollmentViewModel: enrollments,
              onActivitySelected: opened.add,
              onMapOverlayChanged: overlays.add,
              mapViewModel: mapViewModel,
              onMapActivitySelected: openedFromMap.add,
              userLocationViewModel: userLocation,
              googleMapsAvailable: googleMapsAvailable,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Des de la #274 la pantalla ja obre amb el mapa: no cal canviar de vista.

  GoogleMap map(WidgetTester tester) =>
      tester.widget<GoogleMap>(find.byType(GoogleMap));

  Marker marker(WidgetTester tester, String id) =>
      map(tester).markers.singleWhere((m) => m.markerId.value == id);

  testWidgets('Obre directament el mapa, sense canvi a la llista', (
    tester,
  ) async {
    await pumpInici(tester);

    expect(find.byType(GoogleMap), findsOneWidget);
    expect(find.text('Llista'), findsNothing);
    expect(find.byKey(const ValueKey('map-search')), findsNothing);
    expect(
      find.byKey(const ValueKey('activities-filter-dates')),
      findsOneWidget,
    );
  });

  testWidgets(
    'Amb la pestanya amagada no es crea el mapa de Google fins que es veu (DP-109)',
    (tester) async {
      final visible = ValueNotifier(false);
      addTearDown(visible.dispose);
      await pumpInici(tester, tabVisible: visible);

      expect(find.byType(GoogleMap), findsNothing);

      visible.value = true;
      await tester.pumpAndSettle();
      expect(find.byType(GoogleMap), findsOneWidget);

      // Tornar a amagar la pestanya no el destrueix: conserva on era.
      visible.value = false;
      await tester.pumpAndSettle();
      expect(find.byType(GoogleMap), findsOneWidget);
    },
  );

  testWidgets('Sense Google Maps, en lloc del mapa surt la llista (CA3)', (
    tester,
  ) async {
    await pumpInici(tester, googleMapsAvailable: false);

    expect(find.byType(GoogleMap), findsNothing);
    expect(find.text('Jazz al parc'), findsOneWidget);
    // Els filtres continuen a dalt.
    expect(
      find.byKey(const ValueKey('activities-filter-dates')),
      findsOneWidget,
    );
  });

  testWidgets('Cada activitat té el seu marcador, agrupable i del seu tipus', (
    tester,
  ) async {
    await pumpInici(tester);

    expect(map(tester).markers, hasLength(3));
    // A la web, el control de càmera no queda sota «Crear activitat».
    expect(
      map(tester).webCameraControlPosition,
      WebCameraControlPosition.rightTop,
    );
    // Els grups els fa l'app, no Google: a la web i al mòbil són iguals.
    expect(map(tester).clusterManagers, isEmpty);
    expect(map(tester).markers.map((m) => m.markerId.value).toSet(), {
      'demo-jazz',
      'demo-exhibition',
      'demo-theatre',
    });

    String asset(String id) =>
        (marker(tester, id).icon as AssetMapBitmap).assetName;
    expect(asset('demo-jazz'), 'assets/icons/marker_official.png');
    // Teatre sota les estrelles el publica Laia Soler, que és amiga.
    expect(asset('demo-theatre'), 'assets/icons/marker_friend.png');
  });

  testWidgets('#111: Talaia has a star pin, source preview and legend', (
    tester,
  ) async {
    final external = activityFromJson(talaiaEvent());
    await pumpInici(tester, activities: [external]);
    expect(activityMarkerKind(external), ActivityMarkerKind.external);
    expect(
      (marker(tester, external.id).icon as AssetMapBitmap).assetName,
      'assets/icons/marker_external.png',
    );
    marker(tester, external.id).onTap!();
    await tester.pumpAndSettle();
    expect(find.text('Extern'), findsOneWidget);
    expect(find.text('Font: Talaia'), findsOneWidget);
    expect(find.text('Barcelona'), findsOneWidget);
    expect(find.textContaining('Generalitat'), findsNothing);
    await tester.tap(find.byTooltip('Tancar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Llegenda'));
    await tester.pumpAndSettle();
    expect(find.text('Extern · Talaia'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('#111: a mixed same-place cluster keeps both activities', (
    tester,
  ) async {
    final external = activityFromJson(talaiaEvent());
    final official = activityFromJson({
      ...talaiaEvent(id: 402),
      'categories': ['agenda:categories/musica'],
      'title': 'Concert de prova',
    });
    await pumpInici(tester, activities: [external, official]);
    expect(map(tester).markers, hasLength(1));
    map(tester).markers.single.onTap!();
    await tester.pumpAndSettle();
    expect(find.text(external.title), findsOneWidget);
    expect(find.text(official.title), findsOneWidget);
    await tester.tap(find.text(external.title));
    await tester.pumpAndSettle();
    expect(opened, [external.id]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('#315: la llegenda deixa a la vista el logotip de Google', (
    tester,
  ) async {
    await pumpInici(tester);

    // Google posa el logotip a baix a l'esquerra, on hi ha la llegenda: el
    // botó ha de quedar per sobre (el logotip i el seu marge fan uns 30 px).
    final mapBottom = tester.getBottomLeft(find.byType(GoogleMap)).dy;
    final legend = find.ancestor(
      of: find.text('Llegenda'),
      matching: find.byType(ActionChip),
    );
    expect(
      mapBottom - tester.getBottomLeft(legend).dy,
      greaterThanOrEqualTo(36),
    );
  });

  testWidgets('#315: en una pantalla petita, la llegenda es pot desplaçar', (
    tester,
  ) async {
    await pumpInici(tester);
    // Un mòbil petit o amb la lletra gran: la llegenda no hi cap sencera.
    tester.view.physicalSize = const Size(390, 560);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Llegenda'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // L'última fila no es queda tallada: s'hi arriba desplaçant el panell.
    final last = find.text('Diverses activitats a prop: toca per veure-les');
    await tester.ensureVisible(last);
    await tester.pumpAndSettle();
    expect(tester.getBottomLeft(last).dy, lessThanOrEqualTo(560));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Tocar un marcador mostra la targeta, que obre la fitxa', (
    tester,
  ) async {
    await pumpInici(tester);

    marker(tester, 'demo-theatre').onTap!();
    await tester.pumpAndSettle();

    expect(find.text('Teatre sota les estrelles'), findsOneWidget);
    expect(find.text('Publicat per Laia Soler'), findsOneWidget);
    expect(find.text('Amistat'), findsOneWidget);

    // El mapa avisa de quant ocupa la targeta, per apartar-hi els botons, i
    // la llegenda queda per sobre de la targeta.
    final cardTop = tester.getTopLeft(find.byType(Card).last).dy;
    final mapBottom = tester.getBottomLeft(find.byType(GoogleMap)).dy;
    expect(overlays.last, closeTo(mapBottom - cardTop, 1));
    expect(tester.getBottomLeft(find.text('Llegenda')).dy, lessThan(cardTop));

    // Qualsevol lloc de la targeta obre la fitxa, no només el títol.
    await tester.tap(find.text('Publicat per Laia Soler'));
    expect(opened, ['demo-theatre']);
    await tester.tap(find.text('Teatre sota les estrelles'));
    expect(opened, ['demo-theatre', 'demo-theatre']);

    // Des de la targeta es pot apuntar sense obrir la fitxa.
    final card = find.byType(Card).last;
    await tester.tap(
      find.descendant(of: card, matching: find.text('M’hi apunto')),
    );
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: card, matching: find.text('Apuntat')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: card, matching: find.text('Desapunta’m')),
      findsOneWidget,
    );
    expect(opened, hasLength(2));

    // A la web, el mapa també rep el clic fet a la targeta: no l'ha de tancar.
    map(tester).onTap!(const LatLng(41.4, 2.1));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Tancar'), findsOneWidget);
    // Tampoc obre el marcador que hi hagi just darrere de la targeta.
    marker(tester, 'demo-jazz').onTap!();
    await tester.pumpAndSettle();
    expect(find.text('Teatre sota les estrelles'), findsOneWidget);
    expect(find.text('Jazz al parc'), findsNothing);

    await tester.tap(find.byTooltip('Tancar'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Tancar'), findsNothing);
    // En tancar-la, els botons tornen a baix.
    expect(overlays.last, 0);
  });

  testWidgets('Amb un panell a sobre, el mapa no es mou ni respon', (
    tester,
  ) async {
    await pumpInici(tester);
    bool locked() => !map(tester).scrollGesturesEnabled;
    expect(locked(), isFalse);

    // Panell de dates (l'obre Inici).
    await tester.tap(find.byKey(const ValueKey('activities-filter-dates')));
    await tester.pumpAndSettle();
    expect(locked(), isTrue);
    expect(map(tester).zoomGesturesEnabled, isFalse);
    marker(tester, 'demo-theatre').onTap!();
    await tester.pumpAndSettle();
    expect(find.text('Teatre sota les estrelles'), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(locked(), isFalse);

    // Panell de categories.
    await tester.tap(
      find.byKey(const ValueKey('activities-filter-categories')),
    );
    await tester.pumpAndSettle();
    expect(locked(), isTrue);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(locked(), isFalse);

    // Llegenda (l'obre el mapa).
    await tester.tap(find.text('Llegenda'));
    await tester.pumpAndSettle();
    expect(locked(), isTrue);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(locked(), isFalse);

    // Un toc al mapa just després d'un clic a sobre seu es pren pel mateix
    // clic (DP-045): la persona no toca tan de pressa.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 600)),
    );
    marker(tester, 'demo-theatre').onTap!();
    await tester.pumpAndSettle();
    expect(find.text('Teatre sota les estrelles'), findsOneWidget);
  });

  testWidgets('La targeta del marcador diu si ja hi estàs apuntat', (
    tester,
  ) async {
    await pumpInici(tester, enrolled: {'demo-theatre'});

    marker(tester, 'demo-theatre').onTap!();
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(Card).last,
        matching: find.text('Apuntat'),
      ),
      findsOneWidget,
    );

    marker(tester, 'demo-jazz').onTap!();
    await tester.pumpAndSettle();
    expect(find.text('Jazz al parc'), findsWidgets);
    expect(
      find.descendant(
        of: find.byType(Card).last,
        matching: find.text('Apuntat'),
      ),
      findsNothing,
    );
  });

  testWidgets('La targeta mostra el dia i el mes, no només el dia de la '
      'setmana (#344)', (tester) async {
    await pumpInici(tester);

    marker(tester, 'demo-jazz').onTap!();
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(Card).last,
        matching: find.textContaining('Dissabte 26 de setembre'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('Amb el tema fosc el mapa també és fosc; amb el clar, el de '
      'Google (#347)', (tester) async {
    await pumpInici(tester);
    expect(map(tester).style, isNull);

    await pumpInici(tester, theme: AppTheme.dark);
    final style = map(tester).style;
    expect(style, isNotNull);
    final rules = (jsonDecode(style!) as List).cast<Map<String, Object?>>();
    expect(rules.firstWhere((rule) => rule['featureType'] == null)['stylers'], [
      {'color': '#3a4044'},
    ]);
    expect(rules.any((rule) => rule['featureType'] == 'water'), isTrue);
  });

  testWidgets('Tocar el mapa tanca la targeta', (tester) async {
    await pumpInici(tester);

    marker(tester, 'demo-jazz').onTap!();
    await tester.pumpAndSettle();
    expect(find.byTooltip('Tancar'), findsOneWidget);

    map(tester).onTap!(const LatLng(41.5, 2.0));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Tancar'), findsNothing);
  });

  group('Grups de marcadors', () {
    Activity at(String id, String title, GeoPoint location, int day) =>
        Activity(
          id: id,
          title: title,
          category: 'Música',
          municipality: 'Girona',
          startsAt: DateTime(2026, 11, day, 19),
          imageAsset: '',
          source: ActivitySource.culturalAgenda,
          location: location,
        );
    const auditori = GeoPoint(latitude: 41.98, longitude: 2.81);

    Marker group(WidgetTester tester) =>
        map(tester).markers
            .singleWhere((m) => m.markerId.value.startsWith('grup:'));

    testWidgets(
      'Si són al mateix lloc, en mostra la llista per data i obre la fitxa',
      (tester) async {
        await pumpInici(
          tester,
          activities: [
            at('cor', 'Cor Maragall', auditori, 8),
            at('orgue', 'Concert d’orgue', auditori, 7),
            at('lluny', 'Lluny d’aquí', cataloniaCenter, 9),
          ],
        );

        // Un sol marcador per a les dues de l'auditori, i el sol a part.
        expect(map(tester).markers.map((m) => m.markerId.value).toSet(), {
          'grup:cor:2',
          'lluny',
        });
        group(tester).onTap!();
        await tester.pumpAndSettle();

        expect(find.text('2 activitats en aquest lloc'), findsOneWidget);
        expect(find.byTooltip('Tancar'), findsNothing);
        expect(
          tester.getTopLeft(find.text('Concert d’orgue')).dy,
          lessThan(tester.getTopLeft(find.text('Cor Maragall')).dy),
        );
        await tester.tap(find.text('Concert d’orgue'));
        await tester.pumpAndSettle();
        expect(opened, ['orgue']);

        // Un marcador sol continua mostrant la seva targeta.
        // Un toc al mapa just després d'un clic a sobre seu es pren pel mateix
        // clic (DP-045): la persona no toca tan de pressa.
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 600)),
        );
        marker(tester, 'lluny').onTap!();
        await tester.pumpAndSettle();
        expect(find.byTooltip('Tancar'), findsOneWidget);
      },
    );

    testWidgets('Si són escampats, no obre cap llista i tanca la targeta', (
      tester,
    ) async {
      await pumpInici(
        tester,
        activities: [
          // Dos llocs de Barcelona a uns quants carrers: amb el zoom inicial
          // es tapen, però no són el mateix lloc.
          at(
            'a',
            'Plaça',
            const GeoPoint(latitude: 41.3881, longitude: 2.1874),
            8,
          ),
          at(
            'b',
            'Teatre',
            const GeoPoint(latitude: 41.40, longitude: 2.16),
            9,
          ),
          // Lleida: prou lluny de Barcelona per no ajuntar-s'hi.
          at(
            'lluny',
            'Lluny d’aquí',
            const GeoPoint(latitude: 41.6176, longitude: 0.6200),
            10,
          ),
        ],
      );
      marker(tester, 'lluny').onTap!();
      await tester.pumpAndSettle();
      expect(find.byTooltip('Tancar'), findsOneWidget);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 600)),
      );

      // S'hi apropa el mapa (a les proves no n'hi ha).
      group(tester).onTap!();
      await tester.pumpAndSettle();

      expect(find.textContaining('activitats en aquest lloc'), findsNothing);
      expect(find.byTooltip('Tancar'), findsNothing);
    });

    testWidgets('En apropar el mapa, el grup es separa', (tester) async {
      await pumpInici(
        tester,
        activities: [
          at(
            'a',
            'Plaça',
            const GeoPoint(latitude: 41.3881, longitude: 2.1874),
            8,
          ),
          at(
            'b',
            'Teatre',
            const GeoPoint(latitude: 41.40, longitude: 2.16),
            9,
          ),
        ],
      );
      expect(map(tester).markers.map((m) => m.markerId.value), ['grup:a:2']);

      // Els grups es refan quan el mapa s'acaba de moure, no a cada pas.
      map(tester).onCameraMove!(
        const CameraPosition(target: LatLng(41.39, 2.17), zoom: 14),
      );
      await tester.pump();
      expect(map(tester).markers.map((m) => m.markerId.value), ['grup:a:2']);
      map(tester).onCameraIdle!();
      await tester.pump();
      expect(map(tester).markers.map((m) => m.markerId.value).toSet(), {
        'a',
        'b',
      });
    });
  });

  test('Uns metres de diferència són el mateix lloc; uns carrers, no', () {
    GeoBounds around(double degrees) => GeoBounds(
      southWest: const GeoPoint(latitude: 41.3881, longitude: 2.1874),
      northEast: GeoPoint(
        latitude: 41.3881 + degrees,
        longitude: 2.1874 + degrees,
      ),
    );

    expect(isSamePlace(around(0)), isTrue);
    expect(isSamePlace(around(0.0001)), isTrue);
    expect(isSamePlace(around(0.001)), isFalse);
  });

  testWidgets('Les activitats sense ubicació no surten i la llegenda ho diu', (
    tester,
  ) async {
    final withLocation = (await DemoActivityRepository().getActivityById(
      'demo-jazz',
    ))!;
    final withoutLocation = Activity(
      id: 'no-location',
      title: 'Sense lloc',
      category: 'Música',
      municipality: 'Poble',
      startsAt: DateTime(2026, 11, 1, 19),
      imageAsset: 'assets/images/jazz_al_parc.jpg',
      source: ActivitySource.community,
    );
    await pumpInici(tester, activities: [withLocation, withoutLocation]);

    expect(map(tester).markers.map((m) => m.markerId.value), ['demo-jazz']);

    await tester.tap(find.text('Llegenda'));
    await tester.pumpAndSettle();
    expect(find.text('Activitat de l’Agenda Cultural'), findsOneWidget);
    expect(find.text('Publicada per una amistat'), findsOneWidget);
    expect(
      find.text('1 activitat no té ubicació i no surt al mapa.'),
      findsOneWidget,
    );
  });

  group('Filtre de municipis (DP-104)', () {
    Future<void> openMunicipalities(WidgetTester tester) async {
      // La fila de xips es desplaça: en un mòbil estret, és l'últim.
      final chip = find.byKey(
        const ValueKey('activities-filter-municipalities'),
      );
      await tester.ensureVisible(chip);
      await tester.pumpAndSettle();
      await tester.tap(chip);
      await tester.pumpAndSettle();
    }

    Finder option(String name) =>
        find.byKey(ValueKey('activity-filter-municipality-$name'));

    testWidgets('Triar un municipi deixa al mapa només les seves activitats', (
      tester,
    ) async {
      await pumpInici(tester);
      expect(find.text('Municipis'), findsOneWidget);

      await openMunicipalities(tester);
      for (final name in ['Barcelona', 'Girona', 'Tarragona']) {
        expect(option(name), findsOneWidget);
      }
      // Cadascun amb les activitats que té a la zona.
      expect(find.text('1 activitat'), findsNWidgets(3));
      await tester.tap(option('Girona'));
      await tester.pumpAndSettle();
      expect(find.text('1 municipi seleccionat'), findsOneWidget);
      await tester.tap(find.text('Aplicar'));
      await tester.pumpAndSettle();

      expect(map(tester).markers.map((m) => m.markerId.value), [
        'demo-exhibition',
      ]);
      // El xip diu quin municipi hi ha triat.
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('activities-filter-municipalities')),
          matching: find.text('Girona'),
        ),
        findsOneWidget,
      );

      // Amb la fila desplaçada fins al final, el botó de netejar es veu sencer.
      final clear = tester.getRect(
        find.byKey(const ValueKey('activities-filter-clear')),
      );
      expect(clear.left, greaterThanOrEqualTo(0));
      expect(clear.right, lessThanOrEqualTo(390));

      // En tornar-lo a obrir, el triat continua marcat i es pot treure.
      await openMunicipalities(tester);
      expect(tester.widget<CheckboxListTile>(option('Girona')).value, isTrue);
      await tester.tap(find.text('Netejar'));
      await tester.tap(find.text('Aplicar'));
      await tester.pumpAndSettle();
      expect(map(tester).markers, hasLength(3));
    });

    testWidgets('La cerca deixa només els municipis que hi coincideixen', (
      tester,
    ) async {
      await pumpInici(tester);
      await openMunicipalities(tester);

      await tester.enterText(
        find.byKey(const ValueKey('activity-filter-municipality-search')),
        'TÀRR',
      );
      await tester.pumpAndSettle();
      expect(option('Tarragona'), findsOneWidget);
      expect(option('Girona'), findsNothing);

      await tester.enterText(
        find.byKey(const ValueKey('activity-filter-municipality-search')),
        'Lleida',
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Cap municipi coincideix amb la cerca.'),
        findsOneWidget,
      );
    });

    testWidgets('Amb molts municipis, primer els que tenen més activitats', (
      tester,
    ) async {
      Activity at(String id, String municipality) => Activity(
        id: id,
        title: id,
        category: 'Activitat',
        municipality: municipality,
        startsAt: DateTime(2026, 11, 7),
        imageAsset: '',
        source: ActivitySource.culturalAgenda,
        location: const GeoPoint(latitude: 41.39, longitude: 2.17),
      );
      final towns = [for (var i = 1; i <= 10; i++) 'Poble $i'];
      final repository = FakeActivityMapRepository()
        ..activities = [
          for (final town in towns) at(town, town),
          // Badalona en té tres: surt la primera.
          for (var i = 0; i < 3; i++) at('badalona-$i', 'Badalona'),
        ];
      final mapViewModel = ActivitiesMapViewModel(repository: repository);
      addTearDown(mapViewModel.dispose);
      await pumpInici(tester, mapViewModel: mapViewModel);
      await mapViewModel.loadArea(
        const GeoBounds(
          southWest: GeoPoint(latitude: 41.3, longitude: 2.0),
          northEast: GeoPoint(latitude: 41.5, longitude: 2.3),
        ),
      );
      await tester.pumpAndSettle();
      await openMunicipalities(tester);

      final shown = find.byWidgetPredicate(
        (widget) =>
            widget is CheckboxListTile &&
            '${widget.key}'.contains('activity-filter-municipality-'),
      );
      // Els 8 primers: Badalona i, empatats, per ordre de nom.
      expect(shown, findsNWidgets(8));
      expect(
        tester.getTopLeft(option('Badalona')).dy,
        lessThan(tester.getTopLeft(option('Poble 1')).dy),
      );
      expect(find.text('3 activitats'), findsOneWidget);
      expect(option('Poble 9'), findsNothing);

      // La cerca troba també els que no es veuen.
      final search = find.byKey(
        const ValueKey('activity-filter-municipality-search'),
      );
      await tester.enterText(search, 'poble 9');
      await tester.pumpAndSettle();
      expect(option('Poble 9'), findsOneWidget);
      await tester.tap(option('Poble 9'));
      await tester.enterText(search, '');
      await tester.pumpAndSettle();
      // El triat continua a la vista encara que no sigui dels primers.
      expect(option('Poble 9'), findsOneWidget);
      expect(shown, findsNWidgets(9));

      final more = find.byKey(
        const ValueKey('activity-filter-municipality-more'),
      );
      await tester.ensureVisible(more);
      await tester.pumpAndSettle();
      expect(find.text("Mostra'n 2 més"), findsOneWidget);
      await tester.tap(more);
      await tester.pumpAndSettle();
      expect(more, findsNothing);
      expect(shown, findsNWidgets(11));
    });

    testWidgets('Amb el backend, surten els municipis de la zona carregada', (
      tester,
    ) async {
      Activity at(String id, String municipality) => Activity(
        id: id,
        title: id,
        category: 'Activitat',
        municipality: municipality,
        startsAt: DateTime(2026, 11, 7),
        imageAsset: '',
        source: ActivitySource.culturalAgenda,
        location: const GeoPoint(latitude: 41.39, longitude: 2.17),
      );
      final repository = FakeActivityMapRepository()
        ..activities = [
          at('bcn', 'Barcelona'),
          at('badalona', 'Badalona'),
          at('sense', ''),
        ];
      final mapViewModel = ActivitiesMapViewModel(repository: repository);
      addTearDown(mapViewModel.dispose);
      await pumpInici(tester, mapViewModel: mapViewModel);

      // Abans de carregar cap zona no n'hi ha cap.
      await openMunicipalities(tester);
      expect(
        find.text(
          'No hi ha municipis a la zona del mapa. '
          'Mou-lo o allunya’l per veure’n més.',
        ),
        findsOneWidget,
      );
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      await mapViewModel.loadArea(
        const GeoBounds(
          southWest: GeoPoint(latitude: 41.3, longitude: 2.0),
          northEast: GeoPoint(latitude: 41.5, longitude: 2.3),
        ),
      );
      await tester.pumpAndSettle();
      await openMunicipalities(tester);
      expect(option('Badalona'), findsOneWidget);
      expect(option('Barcelona'), findsOneWidget);
      await tester.tap(option('Badalona'));
      await tester.tap(find.text('Aplicar'));
      await tester.pumpAndSettle();

      expect(map(tester).markers.map((m) => m.markerId.value), ['badalona']);
      // Filtrar per municipi no torna a demanar la zona.
      expect(repository.requestedAreas, hasLength(1));
    });
  });

  group('Amb el backend', () {
    const area = GeoBounds(
      southWest: GeoPoint(latitude: 41.3, longitude: 2.0),
      northEast: GeoPoint(latitude: 41.5, longitude: 2.2),
    );
    final concert = Activity(
      id: '1282',
      title: 'Música a la plaça',
      category: 'Activitat',
      municipality: 'Barcelona',
      startsAt: DateTime(2026, 11, 7),
      imageAsset: '',
      source: ActivitySource.culturalAgenda,
      location: const GeoPoint(latitude: 41.39, longitude: 2.17),
    );

    late FakeActivityMapRepository repository;

    Future<ActivitiesMapViewModel> pumpWithBackend(WidgetTester tester) async {
      repository = FakeActivityMapRepository()..activities = [concert];
      final mapViewModel = ActivitiesMapViewModel(repository: repository);
      addTearDown(mapViewModel.dispose);
      await pumpInici(tester, mapViewModel: mapViewModel);
      return mapViewModel;
    }

    testWidgets('El mapa mostra les activitats de la zona i obre la fitxa', (
      tester,
    ) async {
      final mapViewModel = await pumpWithBackend(tester);
      // Ho fa el mapa en obrir-se i en moure'l; a les proves no hi ha mapa.
      await mapViewModel.loadArea(area);
      await tester.pumpAndSettle();

      // Les de la zona, no les de demostració de la llista.
      expect(map(tester).markers.map((m) => m.markerId.value), ['1282']);

      marker(tester, '1282').onTap!();
      await tester.pumpAndSettle();
      expect(find.text('Font: Agenda Cultural · Generalitat'), findsOneWidget);

      await tester.tap(find.text('Font: Agenda Cultural · Generalitat'));
      expect(openedFromMap, ['1282']);
      expect(opened, isEmpty);
    });

    testWidgets('Si la zona no es pot carregar, es pot tornar a provar', (
      tester,
    ) async {
      final mapViewModel = await pumpWithBackend(tester);
      repository.loadArea = (_) => Future.error(Exception('sense xarxa'));
      await mapViewModel.loadArea(area);
      await tester.pumpAndSettle();

      expect(
        find.text(
          'No hem pogut carregar les activitats d’aquesta zona. '
          'Torna-ho a provar.',
        ),
        findsOneWidget,
      );
      expect(map(tester).markers, isEmpty);

      repository.loadArea = null;
      await tester.tap(find.text('Tornar-ho a provar'));
      await tester.pumpAndSettle();

      expect(find.text('Tornar-ho a provar'), findsNothing);
      expect(map(tester).markers.map((m) => m.markerId.value), ['1282']);
    });
  });

  group('La meva ubicació', () {
    const here = UserPosition(
      point: GeoPoint(latitude: 41.3874, longitude: 2.1686),
      accuracyMeters: 30,
    );

    late FakeUserLocationRepository repository;

    Future<UserLocationViewModel> pumpWithLocation(
      WidgetTester tester, {
      LocationAccess access = LocationAccess.denied,
    }) async {
      repository = FakeUserLocationRepository(access: access);
      final userLocation = UserLocationViewModel(repository: repository);
      addTearDown(userLocation.dispose);
      await pumpInici(tester, userLocation: userLocation);
      return userLocation;
    }

    Future<void> tapLocate(WidgetTester tester) async {
      await tester.tap(find.byTooltip('La meva ubicació'));
      await tester.pumpAndSettle();
    }

    testWidgets('Sense ubicació, el mapa no té el botó', (tester) async {
      await pumpInici(tester);

      expect(find.byTooltip('La meva ubicació'), findsNothing);
    });

    testWidgets('El botó puja per sobre de la targeta i després torna a baix', (
      tester,
    ) async {
      await pumpWithLocation(tester);
      final button = find.byTooltip('La meva ubicació');
      final mapBottom = tester.getBottomLeft(find.byType(GoogleMap)).dy;
      final resting = tester.getBottomLeft(button).dy;
      expect(resting, lessThan(mapBottom));

      marker(tester, 'demo-jazz').onTap!();
      await tester.pumpAndSettle();
      final cardTop = tester.getTopLeft(find.byType(Card).last).dy;
      expect(tester.getBottomLeft(button).dy, lessThan(cardTop));

      await tester.tap(find.byTooltip('Tancar'));
      await tester.pumpAndSettle();
      expect(tester.getBottomLeft(button).dy, resting);
    });

    testWidgets('El mapa no deixa allunyar-se més enllà del món sencer', (
      tester,
    ) async {
      await pumpInici(tester);

      final size = tester.getSize(find.byType(GoogleMap));
      expect(map(tester).minMaxZoomPreference.minZoom, minimumZoomFor(size));
      // Nor past the poles, where the web map would show grey.
      final bounds = map(tester).cameraTargetBounds.bounds!;
      expect(bounds.northeast.latitude, closeTo(85.05, 0.01));
      expect(bounds.southwest.latitude, closeTo(-85.05, 0.01));
    });

    testWidgets('Amb el permís, el mapa mostra on ets amb la precisió', (
      tester,
    ) async {
      await pumpWithLocation(tester, access: LocationAccess.granted);
      repository.positions.add(here);
      await tester.pumpAndSettle();

      final circle = map(tester).circles.single;
      expect(circle.circleId.value, userLocationMarkerId);
      expect(circle.center, const LatLng(41.3874, 2.1686));
      expect(circle.radius, 30);

      // El punt és una imatge dibuixada per l'app, també a la web.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
      expect(
        map(tester).markers.map((m) => m.markerId.value),
        contains(userLocationMarkerId),
      );

      await tester.tap(find.text('Llegenda'));
      await tester.pumpAndSettle();
      expect(find.text('On ets tu'), findsOneWidget);
    });

    testWidgets('#313: el punt «ets aquí» no tapa els grups ni els marcadors', (
      tester,
    ) async {
      await pumpWithLocation(tester, access: LocationAccess.granted);
      repository.positions.add(here);
      await tester.pumpAndSettle();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();

      // Al mapa, el marcador de més amunt és el que rep el toc: el punt ha
      // de quedar per sota perquè el grup on és la persona es pugui obrir.
      final markers = map(tester).markers;
      final user = markers.singleWhere(
        (m) => m.markerId.value == userLocationMarkerId,
      );
      final others = markers.where((m) => m != user);
      expect(others, isNotEmpty);
      for (final marker in others) {
        expect(user.zIndexInt, lessThan(marker.zIndexInt));
      }
    });

    testWidgets('Si en obrir el mapa es denega, el botó ho torna a demanar', (
      tester,
    ) async {
      await pumpWithLocation(tester);
      // Opening the map already asked once (and the person said no).
      await tester.pumpAndSettle();
      expect(repository.requests, 1);
      repository.answer = LocationAccess.granted;

      await tester.tap(find.byTooltip('La meva ubicació'));
      await tester.pump();
      repository.positions.add(here);
      await tester.pumpAndSettle();

      expect(repository.requests, 2);
      expect(map(tester).circles.single.center, const LatLng(41.3874, 2.1686));
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('Si el permís es denega, ho explica', (tester) async {
      await pumpWithLocation(tester);
      repository.answer = LocationAccess.denied;

      await tapLocate(tester);

      expect(
        find.text(
          'Per veure on ets, cal que permetis que AProp! faci servir la teva '
          'ubicació.',
        ),
        findsOneWidget,
      );
      expect(map(tester).circles, isEmpty);
    });

    testWidgets('Denegat per sempre, porta a la configuració', (tester) async {
      await pumpWithLocation(tester, access: LocationAccess.deniedForever);

      await tapLocate(tester);
      expect(
        find.text(
          'Has denegat l’accés a la ubicació. Pots activar-lo a la '
          'configuració.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Configuració'));
      expect(repository.appSettingsOpened, 1);
    });

    testWidgets('A la web, explica com permetre-ho al navegador', (
      tester,
    ) async {
      await pumpWithLocation(tester, access: LocationAccess.deniedForever);
      repository.canOpenSettings = false;

      await tapLocate(tester);

      expect(
        find.text(
          'El navegador no deixa veure on ets. Pots permetre-ho des de la '
          'icona del costat de l’adreça.',
        ),
        findsOneWidget,
      );
      expect(find.text('Configuració'), findsNothing);
    });

    testWidgets('Amb la ubicació del mòbil desactivada, ofereix activar-la', (
      tester,
    ) async {
      await pumpWithLocation(tester, access: LocationAccess.serviceDisabled);

      await tapLocate(tester);
      expect(
        find.text('La ubicació del dispositiu està desactivada.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Activar'));
      expect(repository.locationSettingsOpened, 1);
    });
  });

  test('El tipus de marcador depèn de la font i de l’amistat', () {
    Activity community({required bool friend}) => Activity(
      id: 'c',
      title: 'C',
      category: 'Teatre',
      municipality: 'Vic',
      startsAt: DateTime(2026, 11, 1),
      imageAsset: 'a.jpg',
      source: ActivitySource.community,
      location: cataloniaCenter,
      creator: ActivityCreator(name: 'Pol', isFriend: friend),
    );

    expect(
      activityMarkerKind(community(friend: false)),
      ActivityMarkerKind.community,
    );
    expect(
      activityMarkerKind(community(friend: true)),
      ActivityMarkerKind.friend,
    );
  });

  group('Zoom en obrir el mapa', () {
    test('El zoom mínim fa que el món ompli el mapa', () {
      // A phone: the height decides; the world is 256 dp at zoom 0.
      expect(minimumZoomFor(const Size(390, 844)), closeTo(1.72, 0.01));
      // A wide browser window: the width decides.
      expect(minimumZoomFor(const Size(1920, 900)), closeTo(2.91, 0.01));
      expect(minimumZoomFor(const Size(200, 200)), 0);
    });

    test('El requadre de 5 km envolta la persona', () {
      final bounds = boundsAround(
        const GeoPoint(latitude: 41.3874, longitude: 2.1686),
        5000,
      );

      // About 0.045° of latitude and 0.06° of longitude at Barcelona.
      expect(bounds.southWest.latitude, closeTo(41.3425, 0.001));
      expect(bounds.northEast.latitude, closeTo(41.4323, 0.001));
      expect(bounds.southWest.longitude, closeTo(2.1087, 0.001));
      expect(bounds.northEast.longitude, closeTo(2.2285, 0.001));
    });
  });
}

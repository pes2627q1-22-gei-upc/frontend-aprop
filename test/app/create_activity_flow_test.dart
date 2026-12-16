import 'package:aprop/app/aprop_app.dart';
import 'package:aprop/features/activities/data/demo_activity_repository.dart';
import 'package:aprop/features/activities/models/new_activity.dart';
import 'package:aprop/features/activities/models/activity.dart';
import 'package:aprop/features/activities/models/geo_point.dart';
import 'package:aprop/features/auth/data/demo_auth_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'app_navigation.dart';

void main() {
  testWidgets(
    'Crea una activitat des d’Inici, n’obre la fitxa i surt a la llista',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final auth = DemoAuthRepository();
      await auth.signIn(usernameOrEmail: 'laiasoler', password: 'Aprop2026!');
      final catalogue = DemoActivityRepository();
      await tester.pumpWidget(
        APropApp(authRepository: auth, activityRepository: catalogue),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Crear activitat'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, 'Crea una activitat'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextField, 'Títol'),
        'Concert a la plaça',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Descripció'),
        'Una nit de música',
      );
      await tester.tap(find.bySemanticsLabel('Música'));
      await tester.pumpAndSettle();
      final form = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(
        find.text('Tria la data i l’hora'),
        200,
        scrollable: form,
      );
      await tester.tap(find.text('Tria la data i l’hora'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Fet'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Municipi (opcional)'),
        'Vic',
      );
      // La portada per defecte ja és vàlida: no cal triar-ne cap.
      await tester.scrollUntilVisible(
        find.text('Publica'),
        200,
        scrollable: form,
      );
      await tester.tap(find.text('Publica'));
      await tester.pumpAndSettle();

      // La fitxa substitueix el formulari i la creadora hi està apuntada.
      expect(find.widgetWithText(AppBar, 'Activitat'), findsOneWidget);
      expect(find.text('Concert a la plaça'), findsOneWidget);
      expect(find.text('Gratuït'), findsOneWidget);
      expect(find.text('Apuntat'), findsOneWidget);
      expect(
        (await catalogue.getActivityById('demo-created-1'))!.creator!.userId,
        'demo-laiasoler',
      );

      await tester.tap(find.byTooltip('Tornar enrere'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, 'Crea una activitat'), findsNothing);
      // Surt al mapa, a Vic (#274: ja no hi ha llista).
      await openMapTab(tester);
      await zoomMapTo(tester, const LatLng(41.9301, 2.2549), 14);
      expect(markerIds(tester), contains('demo-created-1'));
      await tapMarker(tester, 'demo-created-1');
      expect(find.text('Concert a la plaça'), findsOneWidget);
      await closeMapCard(tester);
      expect(tester.takeException(), isNull);
      await tester.tap(find.widgetWithText(NavigationDestination, 'Perfil'));
      await tester.pumpAndSettle();
      final profileScroll = find.descendant(
        of: find.byKey(const PageStorageKey('profile-scroll')),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Scrollable &&
              widget.axisDirection == AxisDirection.down,
        ),
      );
      await tester.scrollUntilVisible(
        find.text('Creats per mi'),
        200,
        scrollable: profileScroll,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Creats per mi'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Concert a la plaça'),
        200,
        scrollable: profileScroll,
      );
      expect(find.text('Concert a la plaça'), findsOneWidget);
    },
  );

  testWidgets('Qui l’ha creada l’edita des de la fitxa', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final auth = DemoAuthRepository();
    await auth.signIn(usernameOrEmail: 'laiasoler', password: 'Aprop2026!');
    final catalogue = DemoActivityRepository();
    final soon = DateTime.now().add(const Duration(days: 3));
    await catalogue.createActivity(
      NewActivity(
        title: 'Concert a la plaça',
        description: 'Una nit de música',
        categories: ['Música'],
        startsAt: DateTime(soon.year, soon.month, soon.day, 19),
        imageAsset: 'assets/images/jazz_al_parc.jpg',
        creator: const ActivityCreator(
          name: 'Laia Soler',
          userId: 'demo-laiasoler',
          isFriend: false,
        ),
        location: const GeoPoint(latitude: 41.9301, longitude: 2.2549),
      ),
    );
    await tester.pumpWidget(
      APropApp(authRepository: auth, activityRepository: catalogue),
    );
    await tester.pumpAndSettle();
    await openMapTab(tester);

    // Una activitat oficial no es pot editar.
    await tapMarker(tester, 'demo-jazz');
    await tester.tap(find.text('Jazz al parc'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Edita l’activitat'), findsNothing);
    await tester.tap(find.byTooltip('Tornar enrere'));
    await tester.pumpAndSettle();
    await closeMapCard(tester);

    // La de la creadora s'obre des del seu marcador, a Vic.
    await zoomMapTo(tester, const LatLng(41.9301, 2.2549), 14);
    await tapMarker(tester, 'demo-created-1');
    await tester.tap(find.text('Concert a la plaça'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Edita l’activitat'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppBar, 'Edita l’activitat'), findsOneWidget);
    final title = find.widgetWithText(TextField, 'Títol');
    expect(
      tester.widget<TextField>(title).controller!.text,
      'Concert a la plaça',
    );
    await tester.enterText(title, 'Concert al parc');
    await tester.scrollUntilVisible(
      find.text('Desa els canvis'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('Desa els canvis'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Desa els canvis'));
    await tester.pumpAndSettle();

    // Torna a la fitxa, ja amb el títol nou.
    expect(find.widgetWithText(AppBar, 'Activitat'), findsOneWidget);
    expect(find.text('Concert al parc'), findsOneWidget);
    expect(
      (await catalogue.getActivityById('demo-created-1'))!.title,
      'Concert al parc',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Editar des de «Creats per mi» actualitza la llista en tornar (Issue #389)',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final auth = DemoAuthRepository();
      await auth.signIn(usernameOrEmail: 'laiasoler', password: 'Aprop2026!');
      final catalogue = DemoActivityRepository();
      final soon = DateTime.now().add(const Duration(days: 3));
      await catalogue.createActivity(
        NewActivity(
          title: 'Concert a la plaça',
          description: 'Una nit de música',
          categories: ['Música'],
          startsAt: DateTime(soon.year, soon.month, soon.day, 19),
          imageAsset: 'assets/images/jazz_al_parc.jpg',
          creator: const ActivityCreator(
            name: 'Laia Soler',
            userId: 'demo-laiasoler',
            isFriend: false,
          ),
          location: const GeoPoint(latitude: 41.9301, longitude: 2.2549),
        ),
      );
      await tester.pumpWidget(
        APropApp(authRepository: auth, activityRepository: catalogue),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(NavigationDestination, 'Perfil'));
      await tester.pumpAndSettle();
      final profileScroll = find.descendant(
        of: find.byKey(const PageStorageKey('profile-scroll')),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Scrollable &&
              widget.axisDirection == AxisDirection.down,
        ),
      );
      await tester.scrollUntilVisible(
        find.text('Creats per mi'),
        200,
        scrollable: profileScroll,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Creats per mi'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Concert a la plaça'),
        200,
        scrollable: profileScroll,
      );
      await tester.tap(find.text('Concert a la plaça'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Edita l’activitat'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Títol'),
        'Concert al parc',
      );
      await tester.scrollUntilVisible(
        find.text('Desa els canvis'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('Desa els canvis'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Desa els canvis'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Tornar enrere'));
      await tester.pumpAndSettle();

      // De nou al perfil, sense canviar de pestanya: ja surt el títol nou.
      await tester.scrollUntilVisible(
        find.text('Concert al parc'),
        200,
        scrollable: profileScroll,
      );
      expect(find.text('Concert al parc'), findsOneWidget);
      expect(find.text('Concert a la plaça'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );
}

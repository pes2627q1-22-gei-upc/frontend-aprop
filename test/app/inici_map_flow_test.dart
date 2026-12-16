import 'package:aprop/app/aprop_app.dart';
import 'package:aprop/features/auth/data/demo_auth_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'app_navigation.dart';

void main() {
  testWidgets('#317: el botó «Assistent» és a Inici però no tapa el Mapa', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final auth = DemoAuthRepository();
    await auth.signIn(usernameOrEmail: 'laiasoler', password: 'Aprop2026!');
    await tester.pumpWidget(APropApp(authRepository: auth));
    await tester.pumpAndSettle();

    expect(
      find.widgetWithText(FloatingActionButton, 'Assistent'),
      findsOneWidget,
    );

    await openMapTab(tester);
    expect(find.byType(FloatingActionButton), findsNothing);

    // La targeta d'un marcador s'obre i es pot tancar com sempre.
    final map = tester.widget<GoogleMap>(find.byType(GoogleMap));
    map.markers.singleWhere((m) => m.markerId.value == 'demo-jazz').onTap!();
    await tester.pumpAndSettle();
    expect(find.byTooltip('Tancar'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

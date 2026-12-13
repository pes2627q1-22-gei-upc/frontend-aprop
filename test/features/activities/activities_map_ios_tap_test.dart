import 'package:aprop/app/theme/app_theme.dart';
import 'package:aprop/features/activities/data/demo_activity_repository.dart';
import 'package:aprop/features/activities/presentation/widgets/activities_map.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_maps_flutter_platform_interface/google_maps_flutter_platform_interface.dart';

void main() {
  testWidgets('An iOS map touch selects a marker and opens its activity', (
    tester,
  ) async {
    final previous = GoogleMapsFlutterPlatform.instance;
    GoogleMapsFlutterPlatform.instance = _IosMapPlatform();
    addTearDown(() => GoogleMapsFlutterPlatform.instance = previous);
    final activities = await DemoActivityRepository().getActivities();
    final opened = <String>[];

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: ActivitiesMap(
            activities: activities,
            onActivitySelected: opened.add,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // The native SDK delivers its marker callback after Flutter receives
    // pointer-up. The iOS render surface must not count as an overlay tap.
    await tester.tapAt(tester.getCenter(find.byType(GoogleMap)));
    tester
        .widget<GoogleMap>(find.byType(GoogleMap))
        .markers
        .singleWhere((marker) => marker.markerId.value == 'demo-jazz')
        .onTap!();
    await tester.pumpAndSettle();

    expect(find.text('Jazz al parc'), findsOneWidget);
    await tester.tap(find.text('Jazz al parc'));
    expect(opened, ['demo-jazz']);
  });
}

/// Exercise Flutter's real iOS hit-test surface without creating a native SDK.
class _IosMapPlatform extends GoogleMapsFlutterPlatform {
  @override
  Widget buildViewWithConfiguration(
    int creationId,
    PlatformViewCreatedCallback onPlatformViewCreated, {
    required MapWidgetConfiguration widgetConfiguration,
    MapConfiguration mapConfiguration = const MapConfiguration(),
    MapObjects mapObjects = const MapObjects(),
  }) => const _IosMapSurface();
}

class _IosMapSurface extends LeafRenderObjectWidget {
  const _IosMapSurface();

  @override
  RenderUiKitView createRenderObject(BuildContext context) => RenderUiKitView(
    viewController: _IosViewController(),
    hitTestBehavior: PlatformViewHitTestBehavior.opaque,
    gestureRecognizers: const {},
  );
}

class _IosViewController extends Fake implements UiKitViewController {
  @override
  int get id => 0;

  @override
  Future<void> acceptGesture() async {}

  @override
  Future<void> rejectGesture() async {}
}

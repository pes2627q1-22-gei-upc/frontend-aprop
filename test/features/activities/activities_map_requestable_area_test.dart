import 'package:aprop/features/activities/models/geo_bounds.dart';
import 'package:aprop/features/activities/models/geo_point.dart';
import 'package:aprop/features/activities/presentation/widgets/activities_map.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// DP-109: el mapa no ha de demanar al backend zones que rebutja (400) ni
/// quedar tancat al Pacífic a iOS.
void main() {
  GeoPoint point(double latitude, double longitude) =>
      GeoPoint(latitude: latitude, longitude: longitude);

  test('Una zona normal es demana tal com és', () {
    expect(
      requestableArea(point(41.3, 2.0), point(41.5, 2.3)),
      GeoBounds(southWest: point(41.3, 2.0), northEast: point(41.5, 2.3)),
    );
  });

  test('Si no són números, no es demana res', () {
    expect(requestableArea(point(double.nan, 2.0), point(41.5, 2.3)), isNull);
    expect(
      requestableArea(point(41.3, 2.0), point(41.5, double.infinity)),
      isNull,
    );
  });

  test('Abans que el mapa tingui mida (un sol punt) no es demana res', () {
    expect(requestableArea(point(41.4, 2.1), point(41.4, 2.1)), isNull);
  });

  test('Amb la latitud del revés no es demana res', () {
    expect(requestableArea(point(41.5, 2.0), point(41.3, 2.3)), isNull);
  });

  test('Si travessa la longitud 180°, es demanen totes les longituds', () {
    expect(
      requestableArea(point(-60, 150), point(60, -150)),
      GeoBounds(southWest: point(-60, -180), northEast: point(60, 180)),
    );
  });

  test('Les coordenades fora de rang es retallen', () {
    expect(
      requestableArea(point(-95, -200), point(95, 200)),
      GeoBounds(southWest: point(-90, -180), northEast: point(90, 180)),
    );
  });

  group('Límits de la càmera (DP-109)', () {
    test(
      'A iOS la càmera no té límit: el món sencer la tancaria al Pacífic',
      () {
        expect(
          cameraLimitsFor(TargetPlatform.iOS),
          CameraTargetBounds.unbounded,
        );
      },
    );

    test('A Android i a la web, el límit és el món sencer', () {
      for (final platform in [TargetPlatform.android, TargetPlatform.windows]) {
        final bounds = cameraLimitsFor(platform).bounds!;
        expect(bounds.southwest.longitude, lessThan(-179));
        expect(bounds.northeast.longitude, greaterThan(179));
      }
    });
  });
}

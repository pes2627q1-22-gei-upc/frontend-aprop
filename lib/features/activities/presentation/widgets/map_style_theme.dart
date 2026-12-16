import 'dart:convert';

import 'package:flutter/material.dart';

/// Colors del mapa de Google quan l'app fa servir el tema fosc (#347). Els dona
/// AppTheme; amb el tema clar no n'hi ha i el mapa conserva l'estil de Google.
class MapStyleTheme extends ThemeExtension<MapStyleTheme> {
  const MapStyleTheme({
    required this.land,
    required this.water,
    required this.road,
    required this.park,
    required this.label,
    required this.labelHalo,
    required this.border,
  });

  final Color land;
  final Color water;
  final Color road;
  final Color park;
  final Color label;
  final Color labelHalo;
  final Color border;

  /// L'estil en el JSON que espera `GoogleMap.style`.
  String get json => jsonEncode([
    _rule(element: 'geometry', color: land),
    _rule(element: 'labels.text.fill', color: label),
    _rule(element: 'labels.text.stroke', color: labelHalo),
    _rule(feature: 'administrative', element: 'geometry.stroke', color: border),
    _rule(feature: 'poi.park', element: 'geometry', color: park),
    _rule(feature: 'road', element: 'geometry', color: road),
    _rule(feature: 'road', element: 'geometry.stroke', color: border),
    _rule(feature: 'transit', element: 'geometry', color: road),
    _rule(feature: 'water', element: 'geometry', color: water),
  ]);

  static Map<String, Object> _rule({
    String? feature,
    required String element,
    required Color color,
  }) => {
    'featureType': ?feature,
    'elementType': element,
    'stylers': [
      {'color': _hex(color)},
    ],
  };

  static String _hex(Color color) =>
      '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

  @override
  MapStyleTheme copyWith({
    Color? land,
    Color? water,
    Color? road,
    Color? park,
    Color? label,
    Color? labelHalo,
    Color? border,
  }) => MapStyleTheme(
    land: land ?? this.land,
    water: water ?? this.water,
    road: road ?? this.road,
    park: park ?? this.park,
    label: label ?? this.label,
    labelHalo: labelHalo ?? this.labelHalo,
    border: border ?? this.border,
  );

  @override
  MapStyleTheme lerp(covariant MapStyleTheme? other, double t) {
    if (other == null) return this;
    return MapStyleTheme(
      land: Color.lerp(land, other.land, t)!,
      water: Color.lerp(water, other.water, t)!,
      road: Color.lerp(road, other.road, t)!,
      park: Color.lerp(park, other.park, t)!,
      label: Color.lerp(label, other.label, t)!,
      labelHalo: Color.lerp(labelHalo, other.labelHalo, t)!,
      border: Color.lerp(border, other.border, t)!,
    );
  }
}

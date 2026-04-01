import 'package:flutter/painting.dart';

class CelestialObject {
  CelestialObject({
    required this.name,
    required this.type,
    required this.description,
    required this.baseRaDeg,
    required this.baseDecDeg,
    required this.raSpeedDegPerHour,
  });

  final String name;
  final String type;
  final String description;
  final double baseRaDeg;
  final double baseDecDeg;
  final double raSpeedDegPerHour;

  factory CelestialObject.fromJson(Map<String, dynamic> json) {
    return CelestialObject(
      name: json['name'] as String,
      type: json['type'] as String,
      description: json['description'] as String,
      baseRaDeg: (json['baseRaDeg'] as num).toDouble(),
      baseDecDeg: (json['baseDecDeg'] as num).toDouble(),
      raSpeedDegPerHour: (json['raSpeedDegPerHour'] as num).toDouble(),
    );
  }
}

class RenderedCelestialObject {
  RenderedCelestialObject({
    required this.source,
    required this.screenOffset,
    required this.radius,
  });

  final CelestialObject source;
  final Offset screenOffset;
  final double radius;
}

class EquatorialPosition {
  EquatorialPosition({required this.raDeg, required this.decDeg});
  final double raDeg;
  final double decDeg;
}

class HorizontalPosition {
  HorizontalPosition({required this.altitudeDeg, required this.azimuthDeg});
  final double altitudeDeg;
  final double azimuthDeg;
}


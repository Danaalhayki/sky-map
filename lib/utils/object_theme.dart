import 'package:flutter/material.dart';

/// Returns the accent colour used for a celestial object type in list/UI contexts.
Color typeColor(String type) {
  switch (type) {
    case 'star':
      return Colors.amber;
    case 'moon':
      return Colors.white;
    case 'planet':
      return Colors.tealAccent;
    default:
      return Colors.purpleAccent;
  }
}

/// Returns the canvas drawing radius (in logical pixels) for each object type.
double radiusForType(String type) {
  switch (type) {
    case 'star':
      return 7;
    case 'moon':
      return 6;
    case 'planet':
      return 5;
    case 'constellation':
      return 4;
    default:
      return 4;
  }
}


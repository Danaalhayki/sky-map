import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/celestial_object.dart';

class SkyPainter extends CustomPainter {
  SkyPainter({required this.objects});

  final List<RenderedCelestialObject> objects;

  @override
  void paint(Canvas canvas, Size size) {
    // Background
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFF020A19));

    // Faint star field dots
    _drawStarField(canvas, size);

    for (final obj in objects) {
      _drawObject(canvas, obj);
      _drawLabel(canvas, obj);
    }
  }

  void _drawStarField(Canvas canvas, Size size) {
    final rng = math.Random(42);
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.25);
    for (var i = 0; i < 120; i++) {
      final x = rng.nextDouble() * size.width;
      final y = rng.nextDouble() * size.height;
      canvas.drawCircle(Offset(x, y), rng.nextDouble() * 0.8 + 0.3, paint);
    }
  }

  void _drawObject(Canvas canvas, RenderedCelestialObject obj) {
    final name = obj.source.name;
    final type = obj.source.type;
    final center = obj.screenOffset;
    final r = obj.radius;

    switch (name) {
      case 'Sun':
        _drawSun(canvas, center, r);
      case 'Moon':
        _drawMoon(canvas, center, r);
      case 'Mercury':
        _drawPlanetGradient(canvas, center, r, const Color(0xFF9E9E9E), const Color(0xFF616161));
      case 'Venus':
        _drawPlanetGradient(canvas, center, r, const Color(0xFFFFF176), const Color(0xFFE6A817));
      case 'Earth':
        _drawPlanetGradient(canvas, center, r, const Color(0xFF29B6F6), const Color(0xFF1B5E20));
      case 'Mars':
        _drawPlanetGradient(canvas, center, r, const Color(0xFFEF5350), const Color(0xFFB71C1C));
      case 'Jupiter':
        _drawJupiter(canvas, center, r);
      case 'Saturn':
        _drawSaturn(canvas, center, r);
      case 'Uranus':
        _drawPlanetGradient(canvas, center, r, const Color(0xFF80DEEA), const Color(0xFF00838F));
      case 'Neptune':
        _drawPlanetGradient(canvas, center, r, const Color(0xFF5C6BC0), const Color(0xFF1A237E));
      default:
        if (type == 'constellation') {
          _drawConstellation(canvas, center, r);
        } else {
          _drawPlanetGradient(canvas, center, r, Colors.white54, Colors.white24);
        }
    }
  }

  void _drawSun(Canvas canvas, Offset center, double r) {
    // Outer glow
    canvas.drawCircle(
      center,
      r * 2.2,
      Paint()
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8)
        ..color = const Color(0xFFFFA726).withValues(alpha: 0.35),
    );
    // Body
    final gradient = RadialGradient(colors: [const Color(0xFFFFF9C4), const Color(0xFFFFA726), const Color(0xFFE65100)]);
    canvas.drawCircle(center, r, Paint()..shader = gradient.createShader(Rect.fromCircle(center: center, radius: r)));
  }

  void _drawMoon(Canvas canvas, Offset center, double r) {
    final gradient = RadialGradient(
      center: const Alignment(-0.3, -0.3),
      colors: [const Color(0xFFECEFF1), const Color(0xFF90A4AE), const Color(0xFF546E7A)],
    );
    canvas.drawCircle(center, r, Paint()..shader = gradient.createShader(Rect.fromCircle(center: center, radius: r)));
    // Shadow crescent
    canvas.drawCircle(
      center + Offset(r * 0.3, 0),
      r * 0.85,
      Paint()..color = const Color(0xFF020A19).withValues(alpha: 0.6),
    );
  }

  void _drawPlanetGradient(Canvas canvas, Offset center, double r, Color light, Color dark) {
    final gradient = RadialGradient(
      center: const Alignment(-0.4, -0.4),
      colors: [light, dark],
    );
    canvas.drawCircle(center, r, Paint()..shader = gradient.createShader(Rect.fromCircle(center: center, radius: r)));
  }

  void _drawJupiter(Canvas canvas, Offset center, double r) {
    _drawPlanetGradient(canvas, center, r, const Color(0xFFFFCC80), const Color(0xFF8D6E63));
    // Bands
    final bandPaint = Paint()
      ..color = const Color(0xFFBCAAA4).withValues(alpha: 0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.25;
    canvas.drawArc(Rect.fromCircle(center: center, radius: r * 0.55), 0, math.pi * 2, false, bandPaint);
  }

  void _drawSaturn(Canvas canvas, Offset center, double r) {
    // Ring (ellipse behind planet)
    final ringRect = Rect.fromCenter(center: center, width: r * 3.2, height: r * 0.9);
    canvas.drawOval(ringRect, Paint()..color = const Color(0xFFD4A843).withValues(alpha: 0.5));
    // Planet body
    _drawPlanetGradient(canvas, center, r, const Color(0xFFFFE082), const Color(0xFFAF8E3F));
    // Ring front
    final ringFront = Rect.fromCenter(center: center + Offset(0, r * 0.18), width: r * 3.2, height: r * 0.55);
    canvas.drawOval(ringFront, Paint()..color = const Color(0xFFD4A843).withValues(alpha: 0.45));
  }

  void _drawConstellation(Canvas canvas, Offset center, double r) {
    canvas.drawCircle(
      center,
      r,
      Paint()
        ..color = const Color(0xFF53F9D8).withValues(alpha: 0.7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    canvas.drawCircle(center, r * 0.35, Paint()..color = const Color(0xFF53F9D8));
  }

  // Radius used for the small per-label icon badges.
  static const double _iconR = 8.0;

  void _drawLabel(Canvas canvas, RenderedCelestialObject obj) {
    _drawLabelIcon(canvas, obj);
    final textPainter = TextPainter(
      text: TextSpan(
        text: obj.source.name,
        style: const TextStyle(color: Colors.white, fontSize: 10, shadows: [Shadow(blurRadius: 4, color: Colors.black)]),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(canvas, obj.screenOffset + Offset(obj.radius + 3, -obj.radius));
  }

  /// Draws a small icon using the same per-object style, positioned just to
  /// the left of the name label and vertically centred with the 10 px text.
  void _drawLabelIcon(Canvas canvas, RenderedCelestialObject obj) {
    // Top-left corner of the text (mirrors _drawLabel's paint offset).
    final labelTopLeft = obj.screenOffset + Offset(obj.radius + 3, -obj.radius);
    // Centre the icon vertically with the 10 px font.
    final iconCenter = Offset(labelTopLeft.dx - _iconR - 2, labelTopLeft.dy + 5);

    final name = obj.source.name;
    final type = obj.source.type;

    switch (name) {
      case 'Sun':
        _drawSun(canvas, iconCenter, _iconR);
      case 'Moon':
        _drawMoon(canvas, iconCenter, _iconR);
      case 'Mercury':
        _drawPlanetGradient(canvas, iconCenter, _iconR, const Color(0xFF9E9E9E), const Color(0xFF616161));
      case 'Venus':
        _drawPlanetGradient(canvas, iconCenter, _iconR, const Color(0xFFFFF176), const Color(0xFFE6A817));
      case 'Earth':
        _drawPlanetGradient(canvas, iconCenter, _iconR, const Color(0xFF29B6F6), const Color(0xFF1B5E20));
      case 'Mars':
        _drawPlanetGradient(canvas, iconCenter, _iconR, const Color(0xFFEF5350), const Color(0xFFB71C1C));
      case 'Jupiter':
        _drawJupiter(canvas, iconCenter, _iconR);
      case 'Saturn':
        _drawSaturn(canvas, iconCenter, _iconR);
      case 'Uranus':
        _drawPlanetGradient(canvas, iconCenter, _iconR, const Color(0xFF80DEEA), const Color(0xFF00838F));
      case 'Neptune':
        _drawPlanetGradient(canvas, iconCenter, _iconR, const Color(0xFF5C6BC0), const Color(0xFF1A237E));
      default:
        if (type == 'constellation') {
          _drawConstellation(canvas, iconCenter, _iconR);
        } else {
          _drawPlanetGradient(canvas, iconCenter, _iconR, Colors.white54, Colors.white24);
        }
    }
  }

  @override
  bool shouldRepaint(covariant SkyPainter oldDelegate) => oldDelegate.objects != objects;
}


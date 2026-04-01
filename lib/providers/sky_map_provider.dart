import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../models/celestial_object.dart';
import '../utils/object_theme.dart';

class SkyMapProvider extends ChangeNotifier {
  static const double _fovHorizontalDeg = 80.0;
  static const double _fovVerticalDeg = 60.0;
  static const Duration _frameStep = Duration(milliseconds: 100);
  static final DateTime _epoch = DateTime.utc(2026, 1, 1);

  List<CelestialObject> _allObjects = [];
  List<RenderedCelestialObject> renderedObjects = [];
  List<CelestialObject> get allObjects => _allObjects;

  Position? _position;
  double _headingDeg = 0;
  double _pitchDeg = 0;
  double _rollDeg = 0;
  Size _canvasSize = Size.zero;

  StreamSubscription<Position>? _locationSubscription;
  StreamSubscription<AccelerometerEvent>? _accelerometerSubscription;
  StreamSubscription<MagnetometerEvent>? _magnetometerSubscription;
  Timer? _frameTimer;

  String statusLine = 'Initializing sensors...';

  Future<void> initialize() async {
    await _loadObjectsFromFile();
    await _startLocation();
    _startSensors();
    _frameTimer = Timer.periodic(_frameStep, (_) => _updateFrame());
    _updateFrame();
  }

  Future<void> _loadObjectsFromFile() async {
    final raw = await rootBundle.loadString('assets/data/celestial_objects.json');
    final list = (jsonDecode(raw) as List<dynamic>).cast<Map<String, dynamic>>();
    _allObjects = list.map(CelestialObject.fromJson).toList();
  }

  Future<void> _startLocation() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      statusLine = 'Location service disabled.';
      notifyListeners();
      return;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      statusLine = 'Location permission denied.';
      notifyListeners();
      return;
    }

    _position = await Geolocator.getCurrentPosition();
    _locationSubscription = Geolocator.getPositionStream().listen((position) {
      _position = position;
    });
  }

  void _startSensors() {
    _accelerometerSubscription = accelerometerEventStream().listen((event) {
      final x = event.x;
      final y = event.y;
      final z = event.z;
      _pitchDeg = math.atan2(-x, math.sqrt(y * y + z * z)) * 180 / math.pi;
      _rollDeg = math.atan2(y, z) * 180 / math.pi;
    });

    _magnetometerSubscription = magnetometerEventStream().listen((event) {
      _headingDeg = (math.atan2(event.y, event.x) * 180 / math.pi + 360) % 360;
    });
  }

  void setCanvasSize(Size size) {
    if (_canvasSize == size) return;
    _canvasSize = size;
    _updateFrame();
  }

  void _updateFrame() {
    if (_canvasSize == Size.zero || _allObjects.isEmpty) return;
    final nowUtc = DateTime.now().toUtc();
    final lat = _position?.latitude ?? 0;
    final lon = _position?.longitude ?? 0;

    final visible = <RenderedCelestialObject>[];
    for (final object in _allObjects) {
      final eq = _equatorialForObject(object, nowUtc);
      final horizontal = _equatorialToHorizontal(eq.raDeg, eq.decDeg, nowUtc, lat, lon);
      final projection = _projectHorizontalToScreen(horizontal.azimuthDeg, horizontal.altitudeDeg);
      if (projection != null) {
        visible.add(RenderedCelestialObject(
          source: object,
          screenOffset: projection,
          radius: radiusForType(object.type),
        ));
      }
    }

    renderedObjects = visible;
    statusLine =
        'Lat: ${lat.toStringAsFixed(4)}, Lon: ${lon.toStringAsFixed(4)} | '
        'Heading: ${_headingDeg.toStringAsFixed(1)}°, '
        'Pitch: ${_pitchDeg.toStringAsFixed(1)}°, Roll: ${_rollDeg.toStringAsFixed(1)}° | '
        'Objects visible: ${renderedObjects.length}';
    notifyListeners();
  }

  CelestialObject? findObjectAt(Offset tap) {
    for (final object in renderedObjects.reversed) {
      final distance = (tap - object.screenOffset).distance;
      if (distance <= object.radius + 10) return object.source;
    }
    return null;
  }

  EquatorialPosition _equatorialForObject(CelestialObject object, DateTime nowUtc) {
    if (object.name == 'Sun') return _approxSunPosition(nowUtc);
    final hours = nowUtc.difference(_epoch).inMinutes / 60.0;
    final ra = (object.baseRaDeg + object.raSpeedDegPerHour * hours) % 360;
    return EquatorialPosition(raDeg: ra, decDeg: object.baseDecDeg);
  }

  EquatorialPosition _approxSunPosition(DateTime utcDate) {
    final dayOfYear = utcDate.difference(DateTime.utc(utcDate.year, 1, 1)).inDays + 1;
    final gamma = (2 * math.pi / 365) * (dayOfYear - 1 + (utcDate.hour - 12) / 24);
    final eqTime = 229.18 *
        (0.000075 +
            0.001868 * math.cos(gamma) -
            0.032077 * math.sin(gamma) -
            0.014615 * math.cos(2 * gamma) -
            0.040849 * math.sin(2 * gamma));
    final decl = 0.006918 -
        0.399912 * math.cos(gamma) +
        0.070257 * math.sin(gamma) -
        0.006758 * math.cos(2 * gamma) +
        0.000907 * math.sin(2 * gamma) -
        0.002697 * math.cos(3 * gamma) +
        0.00148 * math.sin(3 * gamma);
    final minutes = utcDate.hour * 60 + utcDate.minute + utcDate.second / 60;
    final trueSolarTime = (minutes + eqTime) % 1440;
    var hourAngle = trueSolarTime / 4 - 180;
    if (hourAngle < -180) hourAngle += 360;
    final ra = (280.46 + 0.9856474 * dayOfYear - hourAngle) % 360;
    return EquatorialPosition(raDeg: ra, decDeg: decl * 180 / math.pi);
  }

  HorizontalPosition _equatorialToHorizontal(
    double raDeg,
    double decDeg,
    DateTime utc,
    double latitudeDeg,
    double longitudeDeg,
  ) {
    final jd = _julianDate(utc);
    final d = jd - 2451545.0;
    final gmst = 18.697374558 + 24.06570982441908 * d;
    final lstDeg = ((gmst % 24) * 15 + longitudeDeg) % 360;
    final haDeg = _normalize180(lstDeg - raDeg);

    final lat = _toRad(latitudeDeg);
    final dec = _toRad(decDeg);
    final ha = _toRad(haDeg);

    final sinAlt = math.sin(dec) * math.sin(lat) +
        math.cos(dec) * math.cos(lat) * math.cos(ha);
    final alt = math.asin(sinAlt);

    final y = -math.sin(ha);
    final x = math.tan(dec) * math.cos(lat) - math.sin(lat) * math.cos(ha);
    final az = math.atan2(y, x);

    return HorizontalPosition(
      altitudeDeg: _toDeg(alt),
      azimuthDeg: (_toDeg(az) + 360) % 360,
    );
  }

  Offset? _projectHorizontalToScreen(double azDeg, double altDeg) {
    final relativeAz = _normalize180(azDeg - _headingDeg);
    final relativeAlt = altDeg - _pitchDeg;

    if (relativeAz.abs() > _fovHorizontalDeg / 2 ||
        relativeAlt.abs() > _fovVerticalDeg / 2) {
      return null;
    }

    final x = (relativeAz / _fovHorizontalDeg + 0.5) * _canvasSize.width;
    final y = (0.5 - relativeAlt / _fovVerticalDeg) * _canvasSize.height;
    return Offset(x, y);
  }

  double _julianDate(DateTime utc) {
    final year = utc.year;
    final month = utc.month;
    final day = utc.day + (utc.hour + (utc.minute + (utc.second / 60)) / 60) / 24;

    var y = year;
    var m = month;
    if (m <= 2) {
      y -= 1;
      m += 12;
    }
    final a = y ~/ 100;
    final b = 2 - a + (a ~/ 4);
    return (365.25 * (y + 4716)).floorToDouble() +
        (30.6001 * (m + 1)).floorToDouble() +
        day +
        b -
        1524.5;
  }

  double _toRad(double deg) => deg * math.pi / 180.0;
  double _toDeg(double rad) => rad * 180.0 / math.pi;

  double _normalize180(double value) {
    var v = (value + 180) % 360;
    if (v < 0) v += 360;
    return v - 180;
  }

  @override
  void dispose() {
    _frameTimer?.cancel();
    _locationSubscription?.cancel();
    _accelerometerSubscription?.cancel();
    _magnetometerSubscription?.cancel();
    super.dispose();
  }
}


import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import 'package:sensors_plus/sensors_plus.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => SkyMapProvider()..initialize(),
      child: const SkyMapApp(),
    ),
  );
}

class SkyMapApp extends StatefulWidget {
  const SkyMapApp({super.key});

  @override
  State<SkyMapApp> createState() => _SkyMapAppState();
}

class _SkyMapAppState extends State<SkyMapApp> {
  ThemeMode _themeMode = ThemeMode.dark;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sky',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: _buildTheme(Brightness.light),
      darkTheme: _buildTheme(Brightness.dark),
      home: SkyMapScreen(
        isDark: _themeMode == ThemeMode.dark,
        onToggleTheme: () {
          setState(() {
            _themeMode =
                _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
          });
        },
      ),
    );
  }

  ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return ThemeData(
      brightness: brightness,
      scaffoldBackgroundColor: isDark ? const Color(0xFF0B1120) : const Color(0xFFF2F5FB),
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF3182F6),
        brightness: brightness,
      ),
      cardTheme: CardThemeData(
        color: isDark ? const Color(0xFF0A1730) : Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }
}

class SkyMapScreen extends StatefulWidget {
  const SkyMapScreen({
    super.key,
    required this.isDark,
    required this.onToggleTheme,
  });

  final bool isDark;
  final VoidCallback onToggleTheme;

  @override
  State<SkyMapScreen> createState() => _SkyMapScreenState();
}

class _SkyMapScreenState extends State<SkyMapScreen> {
  int _navIndex = 0;
  CelestialObject? _selectedObject;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final panel = widget.isDark ? const Color(0xFF081226) : Colors.white;
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isCompact = screenWidth < 1000;
    final isPhone = screenWidth < 700;

    return Consumer<SkyMapProvider>(
      builder: (context, sky, _) {
        final selected = _selectedObject ?? sky.renderedObjects.firstOrNull?.source;

        return Scaffold(
          body: SafeArea(
            child: Padding(
              padding: EdgeInsets.all(isPhone ? 8 : 16),
              child: Row(
                children: [
                  _SideRail(
                    selected: _navIndex,
                    isDark: widget.isDark,
                    compact: isPhone,
                    onChanged: (value) {
                      setState(() {
                        _selectedObject = null;
                        _navIndex = value;
                      });
                    },
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: panel,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: widget.isDark ? Colors.white10 : Colors.black12,
                        ),
                      ),
                      padding: EdgeInsets.all(isPhone ? 10 : 16),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  _selectedObject == null ? 'Sky' : _selectedObject!.name,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: isPhone ? 22 : 28,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              IconButton(
                                onPressed: widget.onToggleTheme,
                                icon: Icon(
                                  widget.isDark ? Icons.wb_sunny_outlined : Icons.dark_mode_outlined,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                width: 32,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF2090FF),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                alignment: Alignment.center,
                                child: const Text('1', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Expanded(
                            child: _selectedObject != null
                                ? _ObjectDetailsView(
                                    object: _selectedObject!,
                                    isDark: widget.isDark,
                                    isCompact: isCompact,
                                    onBack: () => setState(() => _selectedObject = null),
                                    related: sky.renderedObjects.map((e) => e.source).where((e) => e.name != _selectedObject!.name).take(3).toList(),
                                  )
                                : _buildBodyForTab(
                                    context,
                                    sky,
                                    selected,
                                    scheme,
                                    isCompact: isCompact,
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBodyForTab(
    BuildContext context,
    SkyMapProvider sky,
    CelestialObject? selected,
    ColorScheme scheme,
    {required bool isCompact}
  ) {
    switch (_navIndex) {
      case 1:
        return _CalibrationView(isDark: widget.isDark, isCompact: isCompact);
      case 2:
        return _LibraryView(
          isDark: widget.isDark,
          objects: sky.allObjects,
          onOpen: (value) => setState(() => _selectedObject = value),
        );
      default:
        return _SkyHomeView(
          isDark: widget.isDark,
          isCompact: isCompact,
          selectedObject: selected,
          statusLine: sky.statusLine,
          rendered: sky.renderedObjects,
          onTapSky: (position) {
            final hit = sky.findObjectAt(position);
            if (hit != null) {
              setState(() => _selectedObject = hit);
            }
          },
          onOpenDetails: () {
            if (selected != null) setState(() => _selectedObject = selected);
          },
          onSelectFeatured: (name) {
            final match = sky.allObjects.where((o) => o.name == name).firstOrNull;
            if (match != null) setState(() => _selectedObject = match);
          },
          onSetPreviewSize: sky.setCanvasSize,
        );
    }
  }
}

class _SideRail extends StatelessWidget {
  const _SideRail({
    required this.selected,
    required this.isDark,
    required this.compact,
    required this.onChanged,
  });

  final int selected;
  final bool isDark;
  final bool compact;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: compact ? 62 : 72,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0A1730) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? Colors.white10 : Colors.black12),
      ),
      child: Column(
        children: [
          const SizedBox(height: 20),
          _RailButton(icon: Icons.public, label: 'Sky', selected: selected == 0, onTap: () => onChanged(0)),
          _RailButton(icon: Icons.schedule, label: 'Tonight', selected: selected == 1, onTap: () => onChanged(1)),
          _RailButton(icon: Icons.grid_view_outlined, label: 'Library', selected: selected == 2, onTap: () => onChanged(2)),
          const Spacer(),
          if (!compact)
            const Padding(
              padding: EdgeInsets.only(bottom: 14),
              child: RotatedBox(quarterTurns: 1, child: Text('Coming in phase 2', style: TextStyle(fontSize: 10, color: Colors.white54))),
            ),
        ],
      ),
    );
  }
}

class _RailButton extends StatelessWidget {
  const _RailButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF1F8CFF).withValues(alpha: 0.18) : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              Icon(icon, size: 20, color: selected ? const Color(0xFF1F8CFF) : Theme.of(context).iconTheme.color),
              const SizedBox(height: 4),
              Text(label, style: TextStyle(fontSize: 10, fontWeight: selected ? FontWeight.w700 : FontWeight.w500)),
            ],
          ),
        ),
      ),
    );
  }
}

class _SkyHomeView extends StatelessWidget {
  const _SkyHomeView({
    required this.isDark,
    required this.isCompact,
    required this.selectedObject,
    required this.statusLine,
    required this.rendered,
    required this.onTapSky,
    required this.onOpenDetails,
    required this.onSelectFeatured,
    required this.onSetPreviewSize,
  });

  final bool isDark;
  final bool isCompact;
  final CelestialObject? selectedObject;
  final String statusLine;
  final List<RenderedCelestialObject> rendered;
  final ValueChanged<Offset> onTapSky;
  final VoidCallback onOpenDetails;
  final ValueChanged<String> onSelectFeatured;
  final ValueChanged<Size> onSetPreviewSize;

  @override
  Widget build(BuildContext context) {
    final caption = selectedObject?.description ?? 'Point your phone at the sky and start learning faster.';
    final detailsCard = Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF1F8CFF).withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(30),
              ),
              child: const Text('ASTRA', style: TextStyle(letterSpacing: 1.1, fontWeight: FontWeight.w700, fontSize: 10)),
            ),
            const SizedBox(height: 10),
            Text(
              selectedObject?.name ?? 'Point your phone at the sky and start learning faster.',
              style: TextStyle(fontSize: isCompact ? 26 : 34, fontWeight: FontWeight.w800, height: 0.95),
            ),
            const SizedBox(height: 12),
            Text(caption, style: const TextStyle(height: 1.35)),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _smallPill('Live View', active: true),
                _smallPill('Southwest'),
                _smallPill('Zenith'),
                _smallPill('Constellations On'),
              ],
            ),
            const Spacer(),
            Text(statusLine, style: const TextStyle(fontSize: 11, color: Colors.white70)),
          ],
        ),
      ),
    );
    final previewCard = SizedBox(
      width: isCompact ? double.infinity : 360,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Live sky preview', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
              const SizedBox(height: 10),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      onSetPreviewSize(Size(constraints.maxWidth, constraints.maxHeight));
                      return GestureDetector(
                        onTapDown: (d) => onTapSky(d.localPosition),
                        child: CustomPaint(
                          painter: SkyPainter(objects: rendered),
                          child: const SizedBox.expand(),
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ElevatedButton(onPressed: onOpenDetails, child: const Text('Open details')),
                  OutlinedButton(
                    onPressed: () => onSelectFeatured('Mercury'),
                    child: const Text('Calibration guide'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (isCompact) {
      return Column(
        children: [
          Expanded(child: detailsCard),
          const SizedBox(height: 12),
          Expanded(child: previewCard),
        ],
      );
    }
    return Row(
      children: [
        Expanded(child: detailsCard),
        const SizedBox(width: 14),
        previewCard,
      ],
    );
  }

  Widget _smallPill(String label, {bool active = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: active ? const Color(0xFF1F8CFF) : Colors.white10,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(label, style: TextStyle(color: active ? Colors.white : Colors.white70, fontSize: 11, fontWeight: FontWeight.w600)),
    );
  }
}

class _CalibrationView extends StatelessWidget {
  const _CalibrationView({required this.isDark, required this.isCompact});

  final bool isDark;
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Calibration', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        const Text('Sensor setup will live here in the production app. This preview explains the flow.'),
        const SizedBox(height: 16),
        Expanded(
          child: isCompact
              ? ListView(
                  scrollDirection: Axis.horizontal,
                  children: const [
                    SizedBox(width: 240, child: _StepCard(step: 'STEP 1', title: 'Location', body: 'Astra uses your position to decide which objects appear above you.', compact: true)),
                    SizedBox(width: 12),
                    SizedBox(width: 240, child: _StepCard(step: 'STEP 2', title: 'Motion', body: 'Device movement and orientation drive the sky map as you tilt and rotate the phone.', compact: true)),
                    SizedBox(width: 12),
                    SizedBox(width: 240, child: _StepCard(step: 'STEP 3', title: 'Compass', body: 'Compass data keeps the map aligned with the horizon for live use.', compact: true)),
                  ],
                )
              : Row(
                  children: const [
                    Expanded(child: _StepCard(step: 'STEP 1', title: 'Location', body: 'Astra uses your position to decide which objects appear above you.', compact: false)),
                    SizedBox(width: 12),
                    Expanded(child: _StepCard(step: 'STEP 2', title: 'Motion', body: 'Device movement and orientation drive the sky map as you tilt and rotate the phone.', compact: false)),
                    SizedBox(width: 12),
                    Expanded(child: _StepCard(step: 'STEP 3', title: 'Compass', body: 'Compass data keeps the map aligned with the horizon for live use.', compact: false)),
                  ],
                ),
        ),
      ],
    );
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard({required this.step, required this.title, required this.body, required this.compact});

  final String step;
  final String title;
  final String body;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(step, style: const TextStyle(fontSize: 11, letterSpacing: 1, color: Colors.lightBlueAccent, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            Text(title, style: TextStyle(fontSize: compact ? 22 : 28, fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            Expanded(child: Text(body, style: const TextStyle(height: 1.35))),
          ],
        ),
      ),
    );
  }
}

class _LibraryView extends StatelessWidget {
  const _LibraryView({
    required this.isDark,
    required this.objects,
    required this.onOpen,
  });

  final bool isDark;
  final List<CelestialObject> objects;
  final ValueChanged<CelestialObject> onOpen;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      itemCount: objects.length,
      separatorBuilder: (_, index) => const SizedBox(height: 8),
      itemBuilder: (_, index) {
        final object = objects[index];
        return Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: _typeColor(object.type).withValues(alpha: 0.2),
              child: Icon(Icons.circle, color: _typeColor(object.type), size: 12),
            ),
            title: Text(object.name, style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle: Text(object.description, maxLines: 1, overflow: TextOverflow.ellipsis),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => onOpen(object),
          ),
        );
      },
    );
  }

  Color _typeColor(String type) {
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
}

class _ObjectDetailsView extends StatelessWidget {
  const _ObjectDetailsView({
    required this.object,
    required this.isDark,
    required this.isCompact,
    required this.onBack,
    required this.related,
  });

  final CelestialObject object;
  final bool isDark;
  final bool isCompact;
  final VoidCallback onBack;
  final List<CelestialObject> related;

  @override
  Widget build(BuildContext context) {
    final facts = _factsFor(object);
    if (isCompact) {
      return SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(
              height: 360,
              child: _detailsMainCard(context),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 260,
              child: _factsCard(facts),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 220,
              child: _relatedCard(),
            ),
          ],
        ),
      );
    }
    return Row(
      children: [
        Expanded(child: _detailsMainCard(context)),
        const SizedBox(width: 12),
        SizedBox(
          width: 320,
          child: Column(
            children: [
              Expanded(child: _factsCard(facts)),
              const SizedBox(height: 12),
              Expanded(child: _relatedCard()),
            ],
          ),
        ),
      ],
    );
  }

  Widget _detailsMainCard(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconButton(onPressed: onBack, icon: const Icon(Icons.arrow_back)),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    object.name,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: isCompact ? 26 : 32, fontWeight: FontWeight.w800),
                  ),
                ),
                const Icon(Icons.refresh),
              ],
            ),
            const SizedBox(height: 10),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: isDark ? Colors.black : const Color(0xFF0A1426),
                  borderRadius: BorderRadius.circular(24),
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _smallPill(object.type.toUpperCase(), active: false),
                    const SizedBox(height: 12),
                    Text(object.description, style: TextStyle(fontSize: isCompact ? 17 : 20, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _factsCard(Map<String, String> facts) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Quick facts', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            const Text('These facts are static UI content for phase 1 and map to live data later.'),
            const SizedBox(height: 12),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: facts.entries
                      .map(
                        (entry) => Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white10,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Text(entry.key, style: const TextStyle(color: Colors.white70)),
                              const Spacer(),
                              Text(entry.value, style: const TextStyle(fontWeight: FontWeight.w700)),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _relatedCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Related objects', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: related
                      .map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _smallPill(item.name, active: false),
                        ),
                      )
                      .toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _smallPill(String label, {required bool active}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: active ? const Color(0xFF1F8CFF) : Colors.white10,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(label, style: TextStyle(color: active ? Colors.white : Colors.white70, fontSize: 11, fontWeight: FontWeight.w600)),
    );
  }

  Map<String, String> _factsFor(CelestialObject object) {
    if (object.name == 'Mercury') {
      return {'Order': '1st planet', 'Year length': '88 days', 'Moons': '0'};
    }
    if (object.name == 'Venus') {
      return {'Order': '2nd planet', 'Year length': '225 days', 'Moons': '0'};
    }
    if (object.name == 'Mars') {
      return {'Order': '4th planet', 'Year length': '687 days', 'Moons': '2'};
    }
    return {'Type': object.type, 'RA': '${object.baseRaDeg} deg', 'Dec': '${object.baseDecDeg} deg'};
  }
}

class SkyPainter extends CustomPainter {
  SkyPainter({required this.objects});

  final List<RenderedCelestialObject> objects;

  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()..color = const Color(0xFF020A19);
    canvas.drawRect(Offset.zero & size, bg);

    final horizonPaint = Paint()
      ..color = Colors.white24
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      math.min(size.width, size.height) * 0.45,
      horizonPaint,
    );

    for (final object in objects) {
      final p = Paint()..color = _colorForType(object.source.type);
      canvas.drawCircle(object.screenOffset, object.radius, p);
      final textPainter = TextPainter(
        text: TextSpan(
          text: object.source.name,
          style: const TextStyle(color: Colors.white, fontSize: 10),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      textPainter.paint(
        canvas,
        object.screenOffset + Offset(object.radius + 3, -object.radius),
      );
    }
  }

  Color _colorForType(String type) {
    switch (type) {
      case 'star':
        return Colors.yellowAccent;
      case 'moon':
        return const Color(0xFFEDE6FF);
      case 'planet':
        return const Color(0xFF5EC8FF);
      case 'constellation':
        return const Color(0xFF53F9D8);
      default:
        return Colors.white;
    }
  }

  @override
  bool shouldRepaint(covariant SkyPainter oldDelegate) {
    return oldDelegate.objects != objects;
  }
}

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
      // Simple heading estimation from magnetometer vector.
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
      final horizontal = _equatorialToHorizontal(
        eq.raDeg,
        eq.decDeg,
        nowUtc,
        lat,
        lon,
      );
      final projection = _projectHorizontalToScreen(
        horizontal.azimuthDeg,
        horizontal.altitudeDeg,
      );
      if (projection != null) {
        visible.add(
          RenderedCelestialObject(
            source: object,
            screenOffset: projection,
            radius: _radiusForType(object.type),
          ),
        );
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
      if (distance <= object.radius + 10) {
        return object.source;
      }
    }
    return null;
  }

  EquatorialPosition _equatorialForObject(CelestialObject object, DateTime nowUtc) {
    if (object.name == 'Sun') {
      return _approxSunPosition(nowUtc);
    }
    final hours = nowUtc.difference(_epoch).inMinutes / 60.0;
    final ra = (object.baseRaDeg + object.raSpeedDegPerHour * hours) % 360;
    return EquatorialPosition(raDeg: ra, decDeg: object.baseDecDeg);
  }

  EquatorialPosition _approxSunPosition(DateTime utcDate) {
    final dayOfYear =
        utcDate.difference(DateTime.utc(utcDate.year, 1, 1)).inDays + 1;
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

  double _radiusForType(String type) {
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

  double _julianDate(DateTime utc) {
    final year = utc.year;
    final month = utc.month;
    final day = utc.day +
        (utc.hour + (utc.minute + (utc.second / 60)) / 60) / 24;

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

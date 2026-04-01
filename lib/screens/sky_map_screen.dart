import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/celestial_object.dart';
import '../providers/sky_map_provider.dart';
import '../widgets/object_details_view.dart';
import '../widgets/side_rail.dart';
import '../widgets/sky_home_view.dart';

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
                  SideRail(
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
                          _Header(
                            title: _selectedObject == null ? 'Sky' : _selectedObject!.name,
                            isDark: widget.isDark,
                            isPhone: isPhone,
                            onToggleTheme: widget.onToggleTheme,
                          ),
                          const SizedBox(height: 14),
                          Expanded(
                            child: _selectedObject != null
                                ? ObjectDetailsView(
                                    object: _selectedObject!,
                                    isDark: widget.isDark,
                                    isCompact: isCompact,
                                    onBack: () => setState(() => _selectedObject = null),
                                  )
                                : _buildBodyForTab(sky, selected, isCompact: isCompact),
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

  Widget _buildBodyForTab(SkyMapProvider sky, CelestialObject? selected, {required bool isCompact}) {
    return SkyHomeView(
          isDark: widget.isDark,
          isCompact: isCompact,
          selectedObject: selected,
          statusLine: sky.statusLine,
          rendered: sky.renderedObjects,
          onTapSky: (position) {
            final hit = sky.findObjectAt(position);
            if (hit != null) setState(() => _selectedObject = hit);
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

class _Header extends StatelessWidget {
  const _Header({
    required this.title,
    required this.isDark,
    required this.isPhone,
    required this.onToggleTheme,
  });

  final String title;
  final bool isDark;
  final bool isPhone;
  final VoidCallback onToggleTheme;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: isPhone ? 22 : 28, fontWeight: FontWeight.w700),
          ),
        ),
        IconButton(
          onPressed: onToggleTheme,
          icon: Icon(isDark ? Icons.wb_sunny_outlined : Icons.dark_mode_outlined),
        ),
        const SizedBox(width: 8),
        Container(
          width: 32,
          height: 40,
          decoration: BoxDecoration(color: const Color(0xFF2090FF), borderRadius: BorderRadius.circular(10)),
          alignment: Alignment.center,
          child: const Text('1', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        ),
      ],
    );
  }
}


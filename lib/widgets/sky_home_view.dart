import 'package:flutter/material.dart';

import '../models/celestial_object.dart';
import 'sky_painter.dart';

class SkyHomeView extends StatefulWidget {
  const SkyHomeView({
    super.key,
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
  State<SkyHomeView> createState() => _SkyHomeViewState();
}

class _SkyHomeViewState extends State<SkyHomeView> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final caption = widget.selectedObject?.description ?? 'Point your phone at the sky and start learning faster.';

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
              child: const Text('Sky Map', style: TextStyle(letterSpacing: 1.1, fontWeight: FontWeight.w700, fontSize: 10)),
            ),
            const SizedBox(height: 10),
            Text(
              widget.selectedObject?.name ?? 'Point your phone at the sky and start learning faster.',
              style: TextStyle(fontSize: widget.isCompact ? 26 : 34, fontWeight: FontWeight.w800, height: 0.95),
            ),
            const SizedBox(height: 12),
            Text(caption, style: const TextStyle(height: 1.35)),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                GestureDetector(
                  onTap: () => setState(() => _expanded = !_expanded),
                  child: _pill('Live View', active: true),
                ),
              ],
            ),
            const Spacer(),
            Text(widget.statusLine, style: const TextStyle(fontSize: 11, color: Colors.white70)),
          ],
        ),
      ),
    );

    final previewCard = SizedBox(
      width: widget.isCompact ? double.infinity : 360,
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
                      widget.onSetPreviewSize(Size(constraints.maxWidth, constraints.maxHeight));
                      return GestureDetector(
                        onTapDown: (d) => widget.onTapSky(d.localPosition),
                        child: CustomPaint(
                          painter: SkyPainter(objects: widget.rendered),
                          child: const SizedBox.expand(),
                        ),
                      );
                    },
                  ),
                ),
              ),

            ],
          ),
        ),
      ),
    );

    if (_expanded) {
      final expandedView = Card(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  widget.onSetPreviewSize(Size(constraints.maxWidth, constraints.maxHeight));
                  return GestureDetector(
                    onTapDown: (d) {
                      setState(() => _expanded = false);
                      widget.onTapSky(d.localPosition);
                    },
                    child: CustomPaint(
                      painter: SkyPainter(objects: widget.rendered),
                      child: const SizedBox.expand(),
                    ),
                  );
                },
              ),
              Positioned(
                top: 8,
                left: 8,
                child: SafeArea(
                  child: IconButton(
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.black45,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => setState(() => _expanded = false),
                  ),
                ),
              ),
            ],
          ),
        ),
      );

      return widget.isCompact
          ? expandedView
          : Row(children: [Expanded(child: expandedView)]);
    }

    if (widget.isCompact) {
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

  Widget _pill(String label, {bool active = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: active ? const Color(0xFF1F8CFF) : Colors.white10,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        label,
        style: TextStyle(color: active ? Colors.white : Colors.white70, fontSize: 11, fontWeight: FontWeight.w600),
      ),
    );
  }
}


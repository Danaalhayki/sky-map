import 'package:flutter/material.dart';

import '../models/celestial_object.dart';

class ObjectDetailsView extends StatelessWidget {
  const ObjectDetailsView({
    super.key,
    required this.object,
    required this.isDark,
    required this.isCompact,
    required this.onBack,
    });

  final CelestialObject object;
  final bool isDark;
  final bool isCompact;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return _mainCard(context);
  }

  Widget _mainCard(BuildContext context) {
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
                    _pill(object.type.toUpperCase()),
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

  Widget _pill(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(18)),
      child: Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w600)),
    );
  }

}


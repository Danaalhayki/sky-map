import 'package:flutter/material.dart';

import '../models/celestial_object.dart';
import '../utils/object_theme.dart';

class LibraryView extends StatelessWidget {
  const LibraryView({
    super.key,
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
      separatorBuilder: (context, index) => const SizedBox(height: 8),
      itemBuilder: (_, index) {
        final object = objects[index];
        final color = typeColor(object.type);
        return Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: color.withValues(alpha: 0.2),
              child: Icon(Icons.circle, color: color, size: 12),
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
}


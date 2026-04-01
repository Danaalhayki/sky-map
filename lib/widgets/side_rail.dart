import 'package:flutter/material.dart';

class SideRail extends StatelessWidget {
  const SideRail({
    super.key,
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
          RailButton(icon: Icons.public, label: 'Sky', selected: selected == 0, onTap: () => onChanged(0)),
          const Spacer(),
          if (!compact)
            const Padding(
              padding: EdgeInsets.only(bottom: 14),
              child: RotatedBox(
                quarterTurns: 1,
                child: Text('Coming in phase 2', style: TextStyle(fontSize: 10, color: Colors.white54)),
              ),
            ),
        ],
      ),
    );
  }
}

class RailButton extends StatelessWidget {
  const RailButton({
    super.key,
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


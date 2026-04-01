import 'package:flutter/material.dart';

class CalibrationView extends StatelessWidget {
  const CalibrationView({super.key, required this.isDark, required this.isCompact});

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
                    SizedBox(width: 240, child: StepCard(step: 'STEP 1', title: 'Location', body: 'Astra uses your position to decide which objects appear above you.', compact: true)),
                    SizedBox(width: 12),
                    SizedBox(width: 240, child: StepCard(step: 'STEP 2', title: 'Motion', body: 'Device movement and orientation drive the sky map as you tilt and rotate the phone.', compact: true)),
                    SizedBox(width: 12),
                    SizedBox(width: 240, child: StepCard(step: 'STEP 3', title: 'Compass', body: 'Compass data keeps the map aligned with the horizon for live use.', compact: true)),
                  ],
                )
              : Row(
                  children: const [
                    Expanded(child: StepCard(step: 'STEP 1', title: 'Location', body: 'Astra uses your position to decide which objects appear above you.', compact: false)),
                    SizedBox(width: 12),
                    Expanded(child: StepCard(step: 'STEP 2', title: 'Motion', body: 'Device movement and orientation drive the sky map as you tilt and rotate the phone.', compact: false)),
                    SizedBox(width: 12),
                    Expanded(child: StepCard(step: 'STEP 3', title: 'Compass', body: 'Compass data keeps the map aligned with the horizon for live use.', compact: false)),
                  ],
                ),
        ),
      ],
    );
  }
}

class StepCard extends StatelessWidget {
  const StepCard({
    super.key,
    required this.step,
    required this.title,
    required this.body,
    required this.compact,
  });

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


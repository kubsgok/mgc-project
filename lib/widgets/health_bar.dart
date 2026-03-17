import 'package:flutter/material.dart';

class HealthBar extends StatelessWidget {
  final double health; // 0–100

  const HealthBar({super.key, required this.health});

  @override
  Widget build(BuildContext context) {
    final fraction = (health / 100).clamp(0.0, 1.0);
    final color = fraction >= 0.7
        ? Colors.green
        : fraction >= 0.4
            ? Colors.amber
            : Colors.red;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('Health', style: Theme.of(context).textTheme.labelMedium),
            const Spacer(),
            Text('${health.toStringAsFixed(0)}%',
                style: Theme.of(context).textTheme.labelMedium),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: fraction,
            backgroundColor: color.withOpacity(0.2),
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 8,
          ),
        ),
      ],
    );
  }
}

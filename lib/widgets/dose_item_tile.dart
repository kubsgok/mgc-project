import 'package:flutter/material.dart';
import '../providers/today_doses_provider.dart';

class DoseItemTile extends StatelessWidget {
  final DoseStatus dose;
  final VoidCallback? onTap;

  const DoseItemTile({super.key, required this.dose, this.onTap});

  @override
  Widget build(BuildContext context) {
    final taken = dose.taken;
    return ListTile(
      leading: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: taken
            ? const Icon(Icons.check_circle, color: Colors.green, key: ValueKey('done'))
            : Icon(Icons.radio_button_unchecked,
                color: Theme.of(context).colorScheme.outline,
                key: const ValueKey('undone')),
      ),
      title: Text(
        dose.medication.name,
        style: TextStyle(
          decoration: taken ? TextDecoration.lineThrough : null,
          color: taken ? Theme.of(context).colorScheme.outline : null,
        ),
      ),
      subtitle: Text(dose.medication.scheduleTime.label),
      trailing: taken
          ? null
          : TextButton(
              onPressed: onTap,
              child: const Text('Take'),
            ),
      onTap: taken ? null : onTap,
    );
  }
}

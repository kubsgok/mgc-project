import 'package:flutter/material.dart';
import '../models/medication_model.dart';

class TimeSlotSelector extends StatelessWidget {
  final ScheduleTime selected;
  final ValueChanged<ScheduleTime> onChanged;

  const TimeSlotSelector({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      children: ScheduleTime.values.map((slot) {
        final isSelected = slot == selected;
        return ChoiceChip(
          label: Text(slot.label),
          selected: isSelected,
          onSelected: (_) => onChanged(slot),
          selectedColor: Theme.of(context).colorScheme.primaryContainer,
        );
      }).toList(),
    );
  }
}

import 'package:flutter/material.dart';
import '../models/medication_model.dart';
import 'time_slot_selector.dart';

class MedicationFormData {
  String name;
  ScheduleTime scheduleTime;

  MedicationFormData({this.name = '', this.scheduleTime = ScheduleTime.morning});

  bool get isValid => name.trim().isNotEmpty;
}

class MedicationForm extends StatefulWidget {
  final MedicationFormData data;
  final VoidCallback? onRemove;

  const MedicationForm({super.key, required this.data, this.onRemove});

  @override
  State<MedicationForm> createState() => _MedicationFormState();
}

class _MedicationFormState extends State<MedicationForm> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.data.name);
    _controller.addListener(() {
      widget.data.name = _controller.text;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      labelText: 'Medication name',
                      border: OutlineInputBorder(),
                    ),
                    textCapitalization: TextCapitalization.words,
                  ),
                ),
                if (widget.onRemove != null) ...[
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.remove_circle_outline),
                    color: Colors.red,
                    onPressed: widget.onRemove,
                  ),
                ],
              ],
            ),
            const SizedBox(height: 12),
            TimeSlotSelector(
              selected: widget.data.scheduleTime,
              onChanged: (slot) =>
                  setState(() => widget.data.scheduleTime = slot),
            ),
          ],
        ),
      ),
    );
  }
}

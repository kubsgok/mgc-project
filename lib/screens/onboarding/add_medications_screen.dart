import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../models/medication_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/firestore_provider.dart';
import '../../providers/notification_provider.dart';
import '../../providers/user_provider.dart';
import '../../utils/constants.dart';
import '../../widgets/medication_form.dart';

class AddMedicationsScreen extends ConsumerStatefulWidget {
  const AddMedicationsScreen({super.key});

  @override
  ConsumerState<AddMedicationsScreen> createState() =>
      _AddMedicationsScreenState();
}

class _AddMedicationsScreenState extends ConsumerState<AddMedicationsScreen> {
  final _medications = <MedicationFormData>[MedicationFormData()];
  bool _saving = false;

  void _addMedication() {
    if (_medications.length >= kMaxMedications) return;
    setState(() => _medications.add(MedicationFormData()));
  }

  void _removeMedication(int index) {
    setState(() => _medications.removeAt(index));
  }

  Future<void> _done() async {
    final valid = _medications.where((m) => m.isValid).toList();
    if (valid.isEmpty) return;

    setState(() => _saving = true);
    try {
      final auth = ref.read(authProvider).valueOrNull;
      if (auth == null) return;
      final firestore = ref.read(firestoreServiceProvider);
      final notifications = ref.read(notificationServiceProvider);
      final user = ref.read(userProvider).valueOrNull;
      final petName = user?.petName ?? 'Your pet';
      const uuid = Uuid();

      // Request notification permission (warm context — user just named pet)
      await notifications.requestPermissions();

      for (final formData in valid) {
        final med = MedicationModel(
          id: uuid.v4(),
          userId: auth.uid,
          name: formData.name.trim(),
          scheduleTime: formData.scheduleTime,
        );
        await firestore.addMedication(med);
        await notifications.scheduleDaily(med, petName);
      }

      if (mounted) context.go('/home');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final canAddMore = _medications.length < kMaxMedications;
    final hasValid = _medications.any((m) => m.isValid);

    return Scaffold(
      appBar: AppBar(title: const Text('Your medications')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Add the medications you take daily.',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 16),
              ...List.generate(_medications.length, (i) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: MedicationForm(
                    data: _medications[i],
                    onRemove:
                        _medications.length > 1 ? () => _removeMedication(i) : null,
                  ),
                );
              }),
              if (canAddMore)
                TextButton.icon(
                  onPressed: _addMedication,
                  icon: const Icon(Icons.add),
                  label: const Text('Add another'),
                ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _saving || !hasValid ? null : _done,
                child: _saving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Done'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

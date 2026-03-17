import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../providers/firestore_provider.dart';
import '../../utils/constants.dart';

class PetNameScreen extends ConsumerStatefulWidget {
  const PetNameScreen({super.key});

  @override
  ConsumerState<PetNameScreen> createState() => _PetNameScreenState();
}

class _PetNameScreenState extends ConsumerState<PetNameScreen> {
  final _controller = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _controller.text.trim();
    if (name.isEmpty) return;

    setState(() => _saving = true);
    try {
      final auth = ref.read(authProvider).valueOrNull;
      if (auth == null) return;
      final firestore = ref.read(firestoreServiceProvider);
      await firestore.setPetName(auth.uid, name);
      if (mounted) context.go('/onboarding/medications');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = _controller.text.trim();
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              const Text(
                '🐾',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 64),
              ),
              const SizedBox(height: 24),
              Text(
                'Meet your new pet companion!',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                'Give your pet a name. Their health will reflect how well you take your medications.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 32),
              TextField(
                controller: _controller,
                maxLength: kPetNameMaxLength,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Pet name',
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => setState(() {}),
                onSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 16),
              ListenableBuilder(
                listenable: _controller,
                builder: (context, _) {
                  final label = _controller.text.trim().isEmpty
                      ? "Let's go!"
                      : 'Meet ${_controller.text.trim()}!';
                  return FilledButton(
                    onPressed: _saving || _controller.text.trim().isEmpty
                        ? null
                        : _submit,
                    child: _saving
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(label),
                  );
                },
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}

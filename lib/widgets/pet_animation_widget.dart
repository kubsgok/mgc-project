import 'package:flutter/material.dart';
import 'package:rive/rive.dart';
import '../models/pet_state.dart';
import '../utils/constants.dart';

class PetAnimationWidget extends StatefulWidget {
  final PetState petState;
  final bool triggerHappy;

  const PetAnimationWidget({
    super.key,
    required this.petState,
    this.triggerHappy = false,
  });

  @override
  State<PetAnimationWidget> createState() => _PetAnimationWidgetState();
}

class _PetAnimationWidgetState extends State<PetAnimationWidget> {
  SMINumber? _healthInput;
  SMITrigger? _happyTrigger;
  StateMachineController? _controller;

  void _onRiveInit(Artboard artboard) {
    final controller = StateMachineController.fromArtboard(
      artboard,
      kRiveStateMachineName,
    );
    if (controller == null) return;
    artboard.addController(controller);
    _controller = controller;
    _healthInput =
        controller.findInput<double>(kRiveHealthInputName) as SMINumber?;
    _happyTrigger =
        controller.findInput<bool>(kRiveHappyTriggerName) as SMITrigger?;
    _updateHealthInput();
  }

  void _updateHealthInput() {
    final healthValue = switch (widget.petState) {
      PetState.happy => 80.0,
      PetState.sad => 55.0,
      PetState.sick => 20.0,
    };
    _healthInput?.value = healthValue;
  }

  @override
  void didUpdateWidget(PetAnimationWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.petState != widget.petState) {
      _updateHealthInput();
    }
    if (!oldWidget.triggerHappy && widget.triggerHappy) {
      _happyTrigger?.fire();
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Use RiveAnimation if the asset exists; otherwise show placeholder.
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.4,
      child: _buildContent(),
    );
  }

  Widget _buildContent() {
    // Try to load Rive asset. Falls back to animated placeholder.
    try {
      return RiveAnimation.asset(
        'assets/animations/pet.riv',
        onInit: _onRiveInit,
        fit: BoxFit.contain,
      );
    } catch (_) {
      return _Placeholder(state: widget.petState);
    }
  }
}

/// Shown when the Rive asset is not yet available.
class _Placeholder extends StatelessWidget {
  final PetState state;
  const _Placeholder({required this.state});

  @override
  Widget build(BuildContext context) {
    final emoji = switch (state) {
      PetState.happy => '😸',
      PetState.sad => '😿',
      PetState.sick => '🤒',
    };
    final label = switch (state) {
      PetState.happy => 'Happy',
      PetState.sad => 'Sad',
      PetState.sick => 'Sick',
    };
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      child: Column(
        key: ValueKey(state),
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 80)),
          const SizedBox(height: 8),
          Text(label, style: Theme.of(context).textTheme.titleMedium),
        ],
      ),
    );
  }
}

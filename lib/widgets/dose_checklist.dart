import 'package:flutter/material.dart';
import '../providers/today_doses_provider.dart';
import 'dose_item_tile.dart';

class DoseChecklist extends StatelessWidget {
  final List<DoseStatus> doses;
  final void Function(DoseStatus dose) onDoseTaken;

  const DoseChecklist({
    super.key,
    required this.doses,
    required this.onDoseTaken,
  });

  @override
  Widget build(BuildContext context) {
    if (doses.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(
          child: Text(
            'No medications scheduled for today.',
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: doses.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, i) {
        final dose = doses[i];
        return DoseItemTile(
          dose: dose,
          onTap: dose.taken ? null : () => onDoseTaken(dose),
        );
      },
    );
  }
}

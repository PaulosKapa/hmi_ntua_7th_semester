import 'package:flutter/material.dart';

import '../models/stage.dart';
import '../theme/app_spacing.dart';
import 'stage_row.dart';

/// Το component Stage List: όλα τα στάδια, με βάση το [current] του χρήστη.
class StageList extends StatelessWidget {
  const StageList({super.key, required this.current});

  final Stage current;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s,
      children: [
        for (final stage in Stage.values)
          StageRow(stage: stage, state: _stateOf(stage)),
      ],
    );
  }

  StageRowState _stateOf(Stage stage) {
    if (stage == current) return StageRowState.current;
    return stage.index < current.index
        ? StageRowState.unlocked
        : StageRowState.locked;
  }
}

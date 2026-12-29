import 'package:flutter/material.dart';

import '../models/stage.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'avatar.dart';
import 'lock_icon.dart';
import 'status_icon.dart';

enum StageRowState {
  unlocked(AppColors.background, AppColors.primary, 1),
  current(AppColors.healthyContainer, AppColors.primaryDark, 2),
  locked(AppColors.surface, AppColors.border, 1);

  const StageRowState(this.color, this.borderColor, this.borderWidth);

  final Color color;
  final Color borderColor;
  final double borderWidth;
}

/// Το component Stage Row: ένα στάδιο με το avatar και τους πόντους του.
class StageRow extends StatelessWidget {
  const StageRow({super.key, required this.stage, required this.state});

  final Stage stage;
  final StageRowState state;

  @override
  Widget build(BuildContext context) {
    // Ο αναγνώστης οθόνης διαβάζει όλη τη γραμμή μαζί.
    return MergeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: state.color,
          border: Border.all(
            color: state.borderColor,
            width: state.borderWidth,
          ),
          borderRadius: BorderRadius.circular(AppRadius.m),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.m),
          child: Row(
            spacing: AppSpacing.m,
            children: [
              ExcludeSemantics(
                child: Opacity(
                  opacity: state == StageRowState.locked ? 0.4 : 1,
                  child: Avatar(stage: stage, size: 48),
                ),
              ),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.xs,
                  children: [
                    Text(
                      'ΣΤΑΔΙΟ ${stage.number}',
                      style: AppTextStyles.label,
                    ),
                    Text(
                      stage.title,
                      style: AppTextStyles.body
                          .copyWith(color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
              Text(
                '${stage.requiredPoints} πόντοι',
                style:
                    AppTextStyles.label.copyWith(color: AppColors.textMuted),
              ),
              _icon,
            ],
          ),
        ),
      ),
    );
  }

  Widget get _icon => switch (state) {
        StageRowState.unlocked => Semantics(
            label: 'Ολοκληρωμένο',
            child: const StatusIcon(
              StatusIconShape.check,
              color: AppColors.primaryDark,
              size: 24,
            ),
          ),
        StageRowState.current => Semantics(
            label: 'Τρέχον στάδιο',
            child: const StatusIcon(
              StatusIconShape.star,
              color: AppColors.primaryDark,
              size: 24,
            ),
          ),
        StageRowState.locked => const LockIcon(),
      };
}

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// Το component Point Chip: οι πόντοι που κέρδισε ο χρήστης.
/// Με πόντους: "+20 πόντοι" σε σκούρο πράσινο. Χωρίς: "0 πόντοι" σε κόκκινο.
class PointChip extends StatelessWidget {
  const PointChip({super.key, required this.points}) : assert(points >= 0);

  final int points;

  @override
  Widget build(BuildContext context) {
    final earned = points > 0;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: earned ? AppColors.primaryDark : AppColors.unhealthy,
        borderRadius: BorderRadius.circular(AppRadius.m),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.m,
          vertical: AppSpacing.xs,
        ),
        child: Text(
          earned ? '+$points πόντοι' : '0 πόντοι',
          style: AppTextStyles.label.copyWith(color: AppColors.background),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'app_bar_back_button.dart';

/// Το component App Bar: η πράσινη μπάρα στην κορυφή κάθε οθόνης.
class CeleryAppBar extends StatelessWidget {
  /// Τύπος Home: "CELERY" και οι πόντοι του χρήστη (οθόνη 01).
  const CeleryAppBar.home({super.key, required int this.points})
      : title = 'CELERY',
        onBack = null;

  /// Τύπος Back: βελάκι επιστροφής και τίτλος οθόνης (οθόνες 02-08).
  const CeleryAppBar.back({
    super.key,
    required this.title,
    required VoidCallback this.onBack,
  }) : points = null;

  final String title;
  final int? points;
  final VoidCallback? onBack;

  /// Ίδιο πλάτος αριστερά και δεξιά, ώστε ο τίτλος να μένει στο κέντρο.
  static const double _sideWidth = 88;

  @override
  Widget build(BuildContext context) {
    final points = this.points;
    final onBack = this.onBack;
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.m),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        spacing: AppSpacing.m,
        children: [
          SizedBox(
            width: _sideWidth,
            child:
                onBack == null ? null : AppBarBackButton(onPressed: onBack),
          ),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style:
                    AppTextStyles.title.copyWith(color: AppColors.primaryDark),
              ),
            ),
          ),
          SizedBox(
            width: _sideWidth,
            child: points == null ? null : _Points(points),
          ),
        ],
      ),
    );
  }
}

class _Points extends StatelessWidget {
  const _Points(this.points);

  final int points;

  @override
  Widget build(BuildContext context) {
    // Μικραίνει μόνο αν ο αριθμός δεν χωρά (από 1000 πόντους και πάνω).
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerRight,
      child: Text(
        '$points ΠΟΝΤΟΙ',
        style: AppTextStyles.label.copyWith(color: AppColors.primaryDark),
      ),
    );
  }
}

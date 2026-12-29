import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// Το component Info Label: σύντομη πληροφορία σε μία γραμμή,
/// π.χ. "Σύνολο: 140 πόντοι".
class InfoLabel extends StatelessWidget {
  const InfoLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: AppTextStyles.label.copyWith(color: AppColors.primaryDark),
    );
  }
}

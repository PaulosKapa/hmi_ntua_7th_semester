import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Τα 5 text styles του Figma (title/bold, heading/medium, label/medium,
/// body/regular, caption/regular). Διάκενο 0 και αυτόματο ύψος γραμμής, ώστε
/// να μην εφαρμόζονται οι τιμές του Material.
class AppTextStyles {
  AppTextStyles._();

  static const String fontFamily = 'Inter';

  static const TextStyle title = TextStyle(
    fontFamily: fontFamily,
    fontSize: 24,
    fontWeight: FontWeight.w700,
    letterSpacing: 0,
    height: kTextHeightNone,
    color: AppColors.text,
  );

  static const TextStyle heading = TextStyle(
    fontFamily: fontFamily,
    fontSize: 20,
    fontWeight: FontWeight.w500,
    letterSpacing: 0,
    height: kTextHeightNone,
    color: AppColors.text,
  );

  static const TextStyle label = TextStyle(
    fontFamily: fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    letterSpacing: 0,
    height: kTextHeightNone,
    color: AppColors.text,
  );

  static const TextStyle body = TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    height: kTextHeightNone,
    color: AppColors.text,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: fontFamily,
    fontSize: 10,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    height: kTextHeightNone,
    color: AppColors.textMuted,
  );
}

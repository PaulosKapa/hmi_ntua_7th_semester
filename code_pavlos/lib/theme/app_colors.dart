import 'package:flutter/material.dart';

/// Χρώματα της εφαρμογής, ίδια με τη συλλογή "Celery Tokens" του Figma.
class AppColors {
  AppColors._();

  // Βασικά
  static const Color primary = Color(0xFFA2DB83);
  static const Color primaryDark = Color(0xFF1F4A30);
  static const Color onPrimary = Color(0xFF1F4A30);
  static const Color buttonPressed = Color(0xFF7DB862);
  static const Color buttonLabel = onPrimary;

  // Φόντα και επιφάνειες
  static const Color appBackground = Color(0xFFDDE3D0);
  static const Color background = Color(0xFFEDFFE2);
  static const Color surface = Color(0xFFC8C8C8);
  static const Color border = Color(0xFFC8C8C8);

  // Κείμενο
  static const Color text = Color(0xFF2D2D2D);
  static const Color textMuted = Color(0xFF5D6965);

  // Αποτέλεσμα τροφής
  static const Color healthy = Color(0xFF4CAF50);
  static const Color healthyContainer = Color(0xFF8FD694);
  static const Color unhealthy = Color(0xFFEF5F5F);
  static const Color unhealthyContainer = Color(0xFFFF9A8F);

  // Ακύρωση
  static const Color cancel = Color(0xFFD34D4D);
  static const Color cancelText = Color(0xFFFFFFFF);
  static const Color secondaryDark = Color(0xFF3B0606);

  // Ανενεργά κουμπιά (#1D1B20 με 10% αδιαφάνεια)
  static const Color disabled = Color(0x1A1D1B20);
}

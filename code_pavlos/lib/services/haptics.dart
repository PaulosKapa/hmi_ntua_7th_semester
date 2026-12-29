import 'package:flutter/foundation.dart';
import 'package:vibration/vibration.dart';

/// Τα μοτίβα δόνησης της εφαρμογής, ένα για κάθε είδος αποτελέσματος.
///
/// [pattern]: παύση και παλμός εναλλάξ, σε ms. [intensities]: η ένταση κάθε
/// τμήματος, 0 έως 255.
enum Haptics {
  /// Υγιεινή τροφή και επιτυχημένο check-in: 1 ελαφρύς, σύντομος παλμός.
  success([0, 60], [0, 100]),

  /// Μη υγιεινή τροφή: 2 έντονοι παλμοί.
  unhealthy([0, 250, 150, 250], [0, 255, 0, 255]),

  /// Σφάλμα NFC: 3 σύντομοι παλμοί.
  error([0, 80, 100, 80, 100, 80], [0, 180, 0, 180, 0, 180]);

  const Haptics(this.pattern, this.intensities);

  final List<int> pattern;
  final List<int> intensities;

  /// Σε συσκευή χωρίς δόνηση δεν κάνει τίποτα.
  Future<void> play() async {
    try {
      if (!await Vibration.hasVibrator()) return;
      await Vibration.vibrate(pattern: pattern, intensities: intensities);
    } catch (error) {
      debugPrint('Δόνηση: $error');
    }
  }
}

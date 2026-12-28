import '../models/user_progress.dart';

/// Κρατά τις παλιές κλήσεις των οθονών gym και results, πάνω στο [UserProgress].
class Loader {
  static Future<double> loadPoints() async =>
      UserProgress.instance.points.toDouble();

  static Future<void> savePoints(double points) =>
      UserProgress.instance.setPoints(points.round());
}

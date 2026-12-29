import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'stage.dart';

/// Τα δεδομένα του χρήστη, κοινά για όλες τις οθόνες. Αποθηκεύονται στο κινητό.
///
/// Ανάγνωση: `UserProgress.instance.points`. Για να ανανεώνεται μόνη της μια
/// οθόνη, τύλιξέ την σε `ListenableBuilder(listenable: UserProgress.instance)`.
class UserProgress extends ChangeNotifier {
  UserProgress({DateTime Function()? now}) : _now = now ?? DateTime.now;

  static final UserProgress instance = UserProgress();

  static const int healthyFoodPoints = 10;
  static const int checkInPoints = 20;

  static const String _pointsKey = 'user_points';
  static const String _visitsKey = 'gym_visits';
  static const String _scansKey = 'scans';
  static const String _scansDayKey = 'scans_day';

  final DateTime Function() _now;

  // Αρχικά δεδομένα επίδειξης, ίδια με το prototype.
  int _points = 120;
  int _gymVisits = 2;
  int _scans = 3;
  String? _scansDay;

  int get points => _points;
  int get gymVisits => _gymVisits;

  /// Μηδενίζεται κάθε νέα μέρα.
  int get scansToday => _scansDay == _today ? _scans : 0;

  Stage get stage => Stage.forPoints(_points);

  /// Πρόοδος προς το επόμενο στάδιο, 0 έως 1 (π.χ. 120/200 = 0,6).
  double get progress {
    final next = stage.next;
    return next == null ? 1 : _points / next.requiredPoints;
  }

  /// Η ετικέτα κάτω από το δαχτυλίδι προόδου. Στο τελευταίο στάδιο δεν
  /// υπάρχει επόμενος στόχος, οπότε δείχνει μόνο τους πόντους.
  String get progressLabel {
    final next = stage.next;
    final points = next == null ? '$_points' : '$_points/${next.requiredPoints}';
    return 'ΣΤΑΔΙΟ ${stage.number} - $points ΠΟΝΤΟΙ';
  }

  String get _today {
    final d = _now();
    return '${d.year}-${d.month}-${d.day}';
  }

  /// Καλείται μία φορά, πριν το runApp.
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _points = prefs.getInt(_pointsKey) ?? _points;
    _gymVisits = prefs.getInt(_visitsKey) ?? _gymVisits;
    _scans = prefs.getInt(_scansKey) ?? _scans;
    _scansDay = prefs.getString(_scansDayKey);
    if (_scansDay == null) {
      _scansDay = _today;
      await _save();
    }
    notifyListeners();
  }

  /// Επιτυχημένο check-in στο γυμναστήριο.
  Future<void> recordCheckIn() {
    _gymVisits++;
    return setPoints(_points + checkInPoints);
  }

  /// Σάρωση τροφής. Επιστρέφει τους πόντους που κέρδισε ο χρήστης.
  Future<int> recordScan({required bool healthy}) async {
    final earned = healthy ? healthyFoodPoints : 0;
    _scans = scansToday + 1;
    _scansDay = _today;
    await setPoints(_points + earned);
    return earned;
  }

  Future<void> setPoints(int value) {
    _points = value;
    notifyListeners();
    return _save();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_pointsKey, _points);
    await prefs.setInt(_visitsKey, _gymVisits);
    await prefs.setInt(_scansKey, _scans);
    if (_scansDay != null) await prefs.setString(_scansDayKey, _scansDay!);
  }
}

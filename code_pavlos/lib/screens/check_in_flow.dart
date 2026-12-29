import 'package:flutter/material.dart';

import '../models/user_progress.dart';
import '../services/gym_check_in.dart';
import 'app_route.dart';
import 'check_in_success_screen.dart';
import 'nfc_error_screen.dart';
import 'nfc_waiting_screen.dart';

/// Η ροή του check-in: 05 → 06 ή 07, και 06 → 05.
///
/// Κάθε οθόνη παίρνει τη θέση της προηγούμενης, οπότε το Χ και το βελάκι
/// επιστρέφουν πάντα στην οθόνη που ξεκίνησε το check-in.
class CheckInFlow {
  const CheckInFlow({
    required this.user,
    required this.onShowProgress,
    this.createCheckIn = GymCheckIn.new,
  });

  final UserProgress user;

  /// Το κουμπί "Δες την εξέλιξη" της 07.
  final void Function(BuildContext context) onShowProgress;

  final GymCheckIn Function() createCheckIn;

  Future<void> start(BuildContext context) =>
      Navigator.push(context, AppRoute<void>(builder: _waiting));

  Widget _waiting(BuildContext context) => NfcWaitingScreen(
        checkIn: createCheckIn(),
        onResult: (result) => result == CheckInResult.success
            ? _succeed(context)
            : _fail(context, result),
      );

  /// Οι πόντοι καταγράφονται εδώ, μία φορά για κάθε κάρτα που διαβάστηκε.
  void _succeed(BuildContext context) {
    user.recordCheckIn();
    final total = user.points;
    _replace(
      context,
      (context) => CheckInSuccessScreen(
        earnedPoints: UserProgress.checkInPoints,
        totalPoints: total,
        onShowProgress: () => onShowProgress(context),
      ),
    );
  }

  void _fail(BuildContext context, CheckInResult result) => _replace(
        context,
        (context) => NfcErrorScreen(
          result: result,
          onRetry: () => _replace(context, _waiting),
        ),
      );

  void _replace(BuildContext context, WidgetBuilder builder) =>
      Navigator.pushReplacement(
        context,
        AppRoute<void>(builder: builder, entrance: RouteEntrance.fade),
      );
}

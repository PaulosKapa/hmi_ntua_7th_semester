import 'package:flutter/material.dart';

import '../services/gym_check_in.dart';
import 'app_route.dart';
import 'gym.dart';
import 'nfc_error_screen.dart';
import 'nfc_waiting_screen.dart';

/// Η ροή του check-in: 05 → 06 ή 07, και 06 → 05.
///
/// Κάθε οθόνη παίρνει τη θέση της προηγούμενης, οπότε το Χ και το βελάκι
/// επιστρέφουν πάντα στην οθόνη που ξεκίνησε το check-in.
class CheckInFlow {
  const CheckInFlow({this.createCheckIn = GymCheckIn.new});

  final GymCheckIn Function() createCheckIn;

  Future<void> start(BuildContext context) =>
      Navigator.push(context, AppRoute<void>(builder: _waiting));

  Widget _waiting(BuildContext context) => NfcWaitingScreen(
        checkIn: createCheckIn(),
        onResult: (result) => _replace(
          context,
          (context) => result == CheckInResult.success
              ? const Gym(error: false)
              : NfcErrorScreen(
                  result: result,
                  onRetry: () => _replace(context, _waiting),
                ),
        ),
      );

  void _replace(BuildContext context, WidgetBuilder builder) =>
      Navigator.pushReplacement(
        context,
        AppRoute<void>(builder: builder, entrance: RouteEntrance.fade),
      );
}

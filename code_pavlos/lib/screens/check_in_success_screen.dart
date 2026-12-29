import 'package:flutter/material.dart';

import '../services/haptics.dart';
import '../widgets/celery_app_bar.dart';
import '../widgets/info_label.dart';
import '../widgets/nfc_indicator.dart';
import '../widgets/point_chip.dart';
import '../widgets/screen_layout.dart';
import '../widgets/text_action_button.dart';

/// Οθόνη 07: η επίσκεψη καταγράφηκε. Ανοίγει με 1 ελαφρύ παλμό.
class CheckInSuccessScreen extends StatefulWidget {
  const CheckInSuccessScreen({
    super.key,
    required this.earnedPoints,
    required this.totalPoints,
    required this.onShowProgress,
  });

  final int earnedPoints;

  /// Οι πόντοι του χρήστη μαζί με αυτούς που μόλις κέρδισε.
  final int totalPoints;

  final VoidCallback onShowProgress;

  @override
  State<CheckInSuccessScreen> createState() => _CheckInSuccessScreenState();
}

class _CheckInSuccessScreenState extends State<CheckInSuccessScreen> {
  @override
  void initState() {
    super.initState();
    Haptics.success.play();
  }

  @override
  Widget build(BuildContext context) {
    return ScreenLayout(
      appBar: CeleryAppBar.back(
        title: 'Check-in',
        onBack: () => Navigator.pop(context),
      ),
      children: [
        const Spacer(flex: 164),
        const NfcIndicator(state: NfcState.success),
        const Spacer(flex: 63),
        PointChip(points: widget.earnedPoints),
        const SizedBox(height: 8),
        InfoLabel('Σύνολο: ${widget.totalPoints} πόντοι'),
        const Spacer(flex: 172),
        TextActionButton(
          label: 'Δες την εξέλιξη',
          onPressed: widget.onShowProgress,
        ),
        const Spacer(flex: 117),
      ],
    );
  }
}

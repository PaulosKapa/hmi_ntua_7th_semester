import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/user_progress.dart';
import '../theme/app_spacing.dart';
import '../widgets/avatar.dart';
import '../widgets/celery_app_bar.dart';
import '../widgets/celery_navigation_bar.dart';
import '../widgets/info_label.dart';
import '../widgets/level_progress.dart';
import '../widgets/screen_layout.dart';
import '../widgets/stage_list.dart';
import 'app_route.dart';

/// Οθόνη 08: η εξέλιξη του χαρακτήρα και τα στάδια.
///
/// Ανοίγει πάντα πάνω από την αρχική, οπότε το βελάκι, η καρτέλα "Αρχική" και
/// το σύρσιμο του avatar απλώς την κλείνουν.
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key, required this.user});

  final UserProgress user;

  /// Η μετάβαση προς την 08, από την 01 και την 07.
  static Route<void> route(UserProgress user) => AppRoute<void>(
        builder: (_) => ProgressScreen(user: user),
        entrance: RouteEntrance.fade,
        slidesOut: false,
      );

  static const double _bottomMargin = 43;

  @override
  Widget build(BuildContext context) {
    void goHome() => Navigator.pop(context);
    final systemBar = MediaQuery.paddingOf(context).bottom;

    return ScreenLayout(
      appBar: CeleryAppBar.back(title: 'Εξέλιξη', onBack: goHome),
      children: [
        Expanded(
          child: _FillOrScroll(
            child: ListenableBuilder(
              listenable: user,
              builder: (context, _) => Column(
                children: [
                  const Spacer(flex: 46),
                  LevelProgress(
                    progress: user.progress,
                    child: GestureDetector(
                      onPanStart: (_) => goHome(),
                      excludeFromSemantics: true,
                      child: Avatar(stage: user.stage, size: 140),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.m),
                  InfoLabel(user.progressLabel),
                  const Spacer(flex: 29),
                  StageList(current: user.stage),
                  const Spacer(flex: 85),
                ],
              ),
            ),
          ),
        ),
        CeleryNavigationBar(
          active: NavTab.progress,
          onSelected: (_) => goHome(),
        ),
        SizedBox(height: math.max(_bottomMargin, systemBar + AppSpacing.s)),
      ],
    );
  }
}

/// Γεμίζει το διαθέσιμο ύψος. Αν το περιεχόμενο δεν χωρά, κάνει κύλιση.
class _FillOrScroll extends StatelessWidget {
  const _FillOrScroll({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: IntrinsicHeight(child: child),
        ),
      ),
    );
  }
}

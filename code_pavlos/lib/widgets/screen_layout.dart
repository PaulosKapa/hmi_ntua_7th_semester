import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';

/// Κοινή διάταξη οθόνης: App Bar επάνω και από κάτω το περιεχόμενο.
///
/// Οι θέσεις του Figma είναι για οθόνη 412×917. Τα κενά ορίζονται με
/// `Spacer(flex: ύψος στο Figma)`, ώστε να μικραίνουν ή να μεγαλώνουν
/// αναλογικά στις άλλες οθόνες.
class ScreenLayout extends StatelessWidget {
  const ScreenLayout({super.key, required this.appBar, required this.children});

  final Widget appBar;
  final List<Widget> children;

  static const double _appBarTop = 40;

  @override
  Widget build(BuildContext context) {
    // Αν η μπάρα κατάστασης του κινητού είναι ψηλή, το App Bar κατεβαίνει.
    final statusBar = MediaQuery.paddingOf(context).top;
    final top = math.max(_appBarTop, statusBar + AppSpacing.s);
    return Scaffold(
      body: Padding(
        padding: EdgeInsets.only(
          top: top,
          left: AppSpacing.screen,
          right: AppSpacing.screen,
        ),
        child: Column(children: [appBar, ...children]),
      ),
    );
  }
}

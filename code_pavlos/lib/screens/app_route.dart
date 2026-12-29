import 'package:flutter/material.dart';

/// Η μετάβαση με την οποία εμφανίζεται μια οθόνη, όπως στο prototype.
enum RouteEntrance {
  /// Μπαίνει από δεξιά (01 → 02, 01 → 05).
  slide,

  /// Εμφανίζεται σταδιακά (05 → 06, 05 → 07, 06 → 05, 01 → 08, 07 → 08).
  fade,
}

/// Μετάβαση 0,3 δευτερολέπτων. Στην επιστροφή η οθόνη φεύγει προς τα δεξιά,
/// ή σβήνει σταδιακά αν το [slidesOut] είναι false.
class AppRoute<T> extends PageRouteBuilder<T> {
  AppRoute({
    required WidgetBuilder builder,
    RouteEntrance entrance = RouteEntrance.slide,
    bool slidesOut = true,
  }) : super(
          pageBuilder: (context, _, _) => builder(context),
          transitionDuration: const Duration(milliseconds: 300),
          reverseTransitionDuration: const Duration(milliseconds: 300),
          transitionsBuilder: (context, animation, _, child) {
            final leaving = animation.status == AnimationStatus.reverse;
            final curved = animation.drive(
              CurveTween(curve: leaving ? Curves.easeIn : Curves.easeOut),
            );
            // Ίδια δομή και στις δύο περιπτώσεις, για να μη χάνεται η
            // κατάσταση της οθόνης όταν αλλάζει η μετάβαση.
            final slides =
                leaving ? slidesOut : entrance == RouteEntrance.slide;
            return SlideTransition(
              position: slides
                  ? curved.drive(
                      Tween(begin: const Offset(1, 0), end: Offset.zero),
                    )
                  : const AlwaysStoppedAnimation(Offset.zero),
              child: FadeTransition(
                opacity: slides ? const AlwaysStoppedAnimation(1) : curved,
                child: child,
              ),
            );
          },
        );
}

import 'package:flutter/material.dart';
import 'package:klean_app/ui/theme/theme.dart';

class KleanPageTransitionBuilder extends PageTransitionsBuilder {
  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final tween = Tween(
      begin: const Offset(1.0, 0.0), // Start from right
      end: Offset.zero,
    ).chain(CurveTween(curve: Curves.easeInOut));

    return SlideTransition(
      position: animation.drive(tween),
      child: FadeTransition(opacity: animation, child: child),
    );
  }
}

class AnimationUtils {
  static const int transitionSpeed = 500; //ms

  ////
  /// Slide given screen from bottom to top
  ///
  static Route<T> createBottomToTopRoute<T>(Widget screen) {
    const begin = Offset(0.0, 1.0);
    const end = Offset(0.0, 0.0);
    return _createAnimatedRoute(screen, begin, end);
  }

  ////
  /// Slide given screen from top to bottom
  ///
  static Route<T> createTopToBottomRoute<T>(Widget screen) {
    const begin = Offset(0.0, -1.0); // Start from top
    const end = Offset(0.0, 0.0); // Move to normal position
    return _createAnimatedRoute(screen, begin, end);
  }

  ////
  /// Slide given screen from right to left
  ///
  static Route<T> createRightToLeftRoute<T>(Widget screen) {
    const begin = Offset(1.0, 0.0); // Start from right
    const end = Offset(0.0, 0.0); // Move to normal position
    return _createAnimatedRoute(screen, begin, end);
  }

  static Route<T> _createAnimatedRoute<T>(
    Widget screen,
    Offset begin,
    Offset end,
  ) {
    return PageRouteBuilder<T>(
      transitionDuration: const Duration(
        milliseconds: transitionSpeed,
      ), // Animation speed
      pageBuilder: (context, animation, secondaryAnimation) => screen,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final tween = Tween(
          begin: begin,
          end: end,
        ).chain(CurveTween(curve: Curves.easeInOut));

        return SlideTransition(position: animation.drive(tween), child: child);
      },
    );
  }

  ////
  /// Slide given screen from top to a fixed height (not fullscreen)
  ///
  static Route<T> createTopSheetRoute<T>(
    Widget screen, {
    double maxHeightFactor = 0.5,
  }) {
    return PageRouteBuilder<T>(
      opaque: false, // Allows previous screen to be visible
      transitionDuration: const Duration(milliseconds: transitionSpeed),
      pageBuilder: (context, animation, secondaryAnimation) {
        return GestureDetector(
          onTap: () => Navigator.pop(context), // Close when tapping outside
          child: Scaffold(
            backgroundColor: KleanColors.scrim.withValues(
              alpha: 0.5,
            ), // Semi-transparent overlay
            body: Align(
              alignment: Alignment.topCenter,
              child: FractionallySizedBox(
                widthFactor: 1, // Full width
                heightFactor: maxHeightFactor, // Customizable height
                child: Material(
                  color: KleanColors.surface,
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(20),
                  ),
                  child: screen, // Embed your custom content
                ),
              ),
            ),
          ),
        );
      },
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final tween = Tween(
          begin: const Offset(0, -1),
          end: Offset.zero,
        ).chain(CurveTween(curve: Curves.easeInOut));

        return SlideTransition(position: animation.drive(tween), child: child);
      },
    );
  }
}

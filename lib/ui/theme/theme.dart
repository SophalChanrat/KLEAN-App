import 'package:flutter/material.dart';
import 'package:klean_app/utils/animation.dart';

class KleanColors {
  static const Color primary = Color(0xFFFFC107);

  static const Color backgroundAccent = Color(0xFFEDEDED);

  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);
  static const Color inactive = Color(0xFFD9D9D9);

  static const Color textWhite = Colors.white;
}

///
/// Definition of App text styles.
///
class KleanTextStyles {
  static const TextStyle heading = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w500,
  );

  static const TextStyle body = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
  );

  static const TextStyle label = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
  );

  static const TextStyle button = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
  );
}

///
/// Definition of App spacings, in pixels.
/// Bascially small (S), medium (m), large (l), extra large (x), extra extra large (xxl)
///
class KleanSpacings {
  static const double xs = 8;
  static const double s = 12;
  static const double m = 16;
  static const double l = 24;
  static const double xl = 32;
  static const double xxl = 40;

  static const double radius = 16;
  static const double radiusLarge = 24;
}

ThemeData kleanTheme = ThemeData(
  fontFamily: 'Poppins',
  scaffoldBackgroundColor: Colors.white,
  pageTransitionsTheme: PageTransitionsTheme(
    builders: {
      TargetPlatform.android: KleanPageTransitionBuilder(),
      TargetPlatform.iOS: KleanPageTransitionBuilder(),
      TargetPlatform.macOS: KleanPageTransitionBuilder(),
      TargetPlatform.windows: KleanPageTransitionBuilder(),
      TargetPlatform.linux: KleanPageTransitionBuilder(),
    },
  ),
);

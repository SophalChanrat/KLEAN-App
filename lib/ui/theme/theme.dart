import 'package:flutter/material.dart';
import 'package:klean_app/utils/animation.dart';

class KleanColors {
  static const Color primary = Color(0xFFFFC107);

  /// A darker step of [primary], for marks that sit on a light surface where
  /// [primary] itself is too pale to read.
  static const Color primaryStrong = Color(0xFFF5B400);

  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFF5F5F5);
  static const Color backgroundAccent = Color(0xFFEDEDED);

  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF757575);
  static const Color textWhite = Color(0xFFFFFFFF);
  static const Color inactive = Color(0xFFD9D9D9);

  static const Color success = Color(0xFF46D369);
  static const Color successSurface = Color(0xFFCDEFD1);
  static const Color warning = Color(0xFFFF9800);

  /// Material's red is 3.7:1 on white; this is 5.0:1, so it is legible as text.
  static const Color danger = Color(0xFFD32F2F);

  /// Both are opaque black and only ever used through `withValues(alpha:)`.
  /// They are separate names because shadows and scrims move independently.
  static const Color shadow = Color(0xFF000000);
  static const Color scrim = Color(0xFF000000);

  static const Color facebookBrand = Color(0xFF1877F2);
}

/// Categorical, not semantic: these only have to differ from one another, so
/// they are named for their hue. Never reach for one to mean danger or success.
class KleanCategoryColors {
  static const Color deepOrange = Color(0xFFFF5722);
  static const Color red = Color(0xFFF44336);
  static const Color lightBlue = Color(0xFF03A9F4);
  static const Color orange = Color(0xFFFF9800);
  static const Color green = Color(0xFF4CAF50);
  static const Color pink = Color(0xFFE91E63);
  static const Color pinkAccent = Color(0xFFFF4081);

  static const Color fallback = KleanColors.primary;
}

/// Promotion card palettes, cycled by index.
class KleanPromoPalette {
  const KleanPromoPalette(this.gradient, this.badge, this.imageTint);

  final List<Color> gradient;
  final Color badge;
  final Color imageTint;

  static const List<KleanPromoPalette> values = [
    KleanPromoPalette(
      [Color(0xFFFFD89B), Color(0xFFFF9A3C)],
      Color(0xFFF57C00),
      Color(0xFFFFC78A),
    ),
    KleanPromoPalette(
      [Color(0xFFFFE7C6), Color(0xFFFFB04C)],
      Color(0xFFF39C12),
      Color(0xFFFFD8A4),
    ),
    KleanPromoPalette(
      [Color(0xFFFFD5C2), Color(0xFFFF7B54)],
      Color(0xFFF05A28),
      Color(0xFFFFB59D),
    ),
  ];

  static KleanPromoPalette forIndex(int index) =>
      values[index.abs() % values.length];
}

/// Badge colours for the special-offers list, cycled by index.
class KleanOfferBadgeColors {
  static const List<Color> values = [
    Color(0xFFFF4848),
    Color(0xFF00CBE5),
    Color(0xFFFF9533),
  ];

  static Color forIndex(int index) => values[index.abs() % values.length];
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
  scaffoldBackgroundColor: KleanColors.surface,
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

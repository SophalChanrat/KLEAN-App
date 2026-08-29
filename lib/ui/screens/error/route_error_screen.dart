import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:klean_app/router/app_router.dart';
import 'package:klean_app/ui/theme/theme.dart';

/// Shown when a route cannot be built: an unknown path, or a route reached
/// without the `extra` payload its screen requires.
///
/// The second case happens on any entry that did not originate from an in-app
/// push carrying that payload -- a deep link, a cold start restored to the
/// route, or a hot restart. Rendering this beats the `TypeError` that an
/// unguarded `state.extra as T` throws inside a route builder, which the app
/// cannot catch.
class RouteErrorScreen extends StatelessWidget {
  const RouteErrorScreen({super.key, this.location, this.detail});

  /// The path that failed, when known. Shown only in debug builds.
  final String? location;

  /// What was missing or malformed, for the debug caption.
  final String? detail;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(KleanSpacings.l),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.explore_off_outlined,
                  size: 56,
                  color: KleanColors.textSecondary,
                ),
                const SizedBox(height: KleanSpacings.m),
                Text(
                  'We could not open that page',
                  style: KleanTextStyles.body.copyWith(
                    color: KleanColors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: KleanSpacings.xs),
                Text(
                  'The link may be out of date. Try again from the home screen.',
                  style: KleanTextStyles.label.copyWith(
                    color: KleanColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                if (kDebugCaption(location, detail) case final caption?) ...[
                  const SizedBox(height: KleanSpacings.m),
                  Text(
                    caption,
                    style: KleanTextStyles.label.copyWith(
                      color: KleanColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
                const SizedBox(height: KleanSpacings.l),
                FilledButton(
                  onPressed: () => context.go(AppRouter.home),
                  child: const Text('Go to home'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Debug-only diagnostic line. Returns null in release so a malformed deep
/// link never shows internals to a user.
String? kDebugCaption(String? location, String? detail) {
  bool inDebug = false;
  assert(() {
    inDebug = true;
    return true;
  }());
  if (!inDebug) return null;

  final parts = [
    if (location != null && location.isNotEmpty) location,
    if (detail != null && detail.isNotEmpty) detail,
  ];
  return parts.isEmpty ? null : parts.join(' — ');
}

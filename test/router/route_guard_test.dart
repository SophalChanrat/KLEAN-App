import 'package:flutter_test/flutter_test.dart';
import 'package:klean_app/core/auth/auth_status.dart';
import 'package:klean_app/router/app_router.dart';
import 'package:klean_app/router/route_guard.dart';

/// Every location the router can be asked for.
const _allLocations = <String>[
  AppRouter.start,
  AppRouter.onboarding,
  AppRouter.login,
  AppRouter.signup,
  AppRouter.emailVerification,
  AppRouter.home,
  AppRouter.explore,
  AppRouter.chatbot,
  AppRouter.favourite,
  AppRouter.profile,
  AppRouter.food,
  AppRouter.menu,
  AppRouter.addReview,
  AppRouter.review,
  AppRouter.restaurantList,
  AppRouter.specialOffers,
  AppRouter.restaurantLocation,
  AppRouter.restaurantMap,
  AppRouter.userPreferences,
  // the one parameterised route
  '/restaurant-details/abc123',
];

void main() {
  group('routeGuard', () {
    test('unknown status has no opinion anywhere', () {
      // Firebase restores persistence asynchronously, so currentUser is null
      // for a signed-in user during this window. Redirecting on it would
      // bounce every returning user to login on every cold start.
      for (final location in _allLocations) {
        expect(
          routeGuard(status: AuthStatus.unknown, location: location),
          isNull,
          reason: 'unknown should not redirect $location',
        );
      }
    });

    test('signed out reaches only the auth screens', () {
      const publicWhenSignedOut = {
        AppRouter.start,
        AppRouter.onboarding,
        AppRouter.login,
        AppRouter.signup,
      };

      for (final location in _allLocations) {
        final result = routeGuard(
          status: AuthStatus.signedOut,
          location: location,
        );
        if (publicWhenSignedOut.contains(location)) {
          expect(result, isNull, reason: '$location should be reachable');
        } else {
          expect(
            result,
            AppRouter.login,
            reason: '$location must not be reachable signed out',
          );
        }
      }
    });

    test('unverified is confined to the verification screen', () {
      for (final location in _allLocations) {
        final result = routeGuard(
          status: AuthStatus.unverified,
          location: location,
        );
        if (location == AppRouter.emailVerification ||
            location == AppRouter.start) {
          expect(result, isNull);
        } else {
          expect(result, AppRouter.emailVerification, reason: location);
        }
      }
    });

    test(
      'signed in is pushed off the auth screens, allowed everywhere else',
      () {
        const authScreens = {
          AppRouter.onboarding,
          AppRouter.login,
          AppRouter.signup,
          AppRouter.emailVerification,
        };

        for (final location in _allLocations) {
          final result = routeGuard(
            status: AuthStatus.signedIn,
            location: location,
          );
          expect(
            result,
            authScreens.contains(location) ? AppRouter.home : isNull,
            reason: location,
          );
        }
      },
    );

    // The failure mode a build cannot catch: two rules that each redirect into
    // the other. Following the guard from any start point must terminate.
    test('never loops, from any location in any state', () {
      for (final status in AuthStatus.values) {
        for (final start in _allLocations) {
          var location = start;
          final seen = <String>{location};

          for (var hop = 0; hop < 10; hop++) {
            final next = routeGuard(status: status, location: location);
            if (next == null) break;

            expect(
              seen.add(next),
              isTrue,
              reason:
                  'loop in $status: ${seen.join(' -> ')} -> $next '
                  '(started at $start)',
            );
            location = next;
          }

          expect(
            routeGuard(status: status, location: location),
            isNull,
            reason: '$status did not settle starting from $start',
          );
        }
      }
    });

    test('splash is never redirected — it does its own routing', () {
      for (final status in AuthStatus.values) {
        expect(
          routeGuard(status: status, location: AppRouter.start),
          isNull,
          reason: '$status redirected away from splash',
        );
      }
    });
  });

  group('status transitions', () {
    // The guard settling for a fixed status is not enough: the bug that bit
    // here was the status never changing. authStateChanges fires only on
    // sign-in/sign-out, so a mid-session email verification left the user
    // pinned to `unverified` and bounced off /home forever.
    test('verifying an email unblocks the app', () {
      expect(
        routeGuard(
          status: AuthStatus.unverified,
          location: AppRouter.emailVerification,
        ),
        isNull,
      );

      // ...user taps the link, reload() runs, notifier recomputes.
      expect(
        routeGuard(status: AuthStatus.signedIn, location: AppRouter.home),
        isNull,
        reason: 'a freshly verified user must be able to reach home',
      );
      expect(
        routeGuard(
          status: AuthStatus.signedIn,
          location: AppRouter.emailVerification,
        ),
        AppRouter.home,
        reason: 'and must not be left sitting on the verification screen',
      );
    });

    test('signing out from anywhere lands on login', () {
      expect(
        routeGuard(status: AuthStatus.signedOut, location: AppRouter.profile),
        AppRouter.login,
      );
    });
  });
}

import 'package:klean_app/core/auth/auth_status.dart';
import 'package:klean_app/router/app_router.dart';

/// Routes reachable without a session.
const Set<String> _publicRoutes = {
  AppRouter.onboarding,
  AppRouter.login,
  AppRouter.signup,
};

/// Where a signed-in-but-unverified user is allowed to be.
const Set<String> _unverifiedRoutes = {AppRouter.emailVerification};

/// Returns the path to redirect to, or null to allow [location].
///
/// Pure so the whole matrix is testable without Firebase or a widget tree —
/// a redirect loop is the failure mode a build cannot catch.
String? routeGuard({required AuthStatus status, required String location}) {
  // Splash owns `/` and does its own routing, including the revoked-token
  // check. Redirecting it here would race that.
  if (location == AppRouter.start) return null;

  switch (status) {
    // Persistence not read yet — no opinion, or we bounce signed-in users out
    // of the app on every launch.
    case AuthStatus.unknown:
      return null;

    case AuthStatus.signedOut:
      return _publicRoutes.contains(location) ? null : AppRouter.login;

    case AuthStatus.unverified:
      return _unverifiedRoutes.contains(location)
          ? null
          : AppRouter.emailVerification;

    case AuthStatus.signedIn:
      // Nothing to do on an auth screen once you are in.
      final isAuthScreen =
          _publicRoutes.contains(location) ||
          _unverifiedRoutes.contains(location);
      return isAuthScreen ? AppRouter.home : null;
  }
}

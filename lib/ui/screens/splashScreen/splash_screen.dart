import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../constants/app_assets.dart';
import '../../../router/app_router.dart';

/// Keeps the logo on screen for at least this long so a fast auth check does
/// not make it flash. It is a floor, not a fixed wait -- a slow check is still
/// allowed to take longer.
const Duration _minimumSplashDuration = Duration(seconds: 2);

/// Where this launch should land, plus anything that route needs passed as
/// `extra` (only AppRouter.emailVerification uses it, and it requires a
/// non-null String).
typedef _Destination = (String path, Object? extra);

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    // Both start now so they overlap; awaiting them in turn lands on whichever
    // finishes last.
    final destination = _resolveDestination();
    final minimumWait = Future<void>.delayed(_minimumSplashDuration);

    final (path, extra) = await destination;
    await minimumWait;

    if (!mounted) return;
    context.go(path, extra: extra);
  }

  /// Works out where this launch should land.
  ///
  /// Reads the session from `authStateChanges().first` rather than
  /// `currentUser`, because Firebase restores a persisted session
  /// asynchronously after `initializeApp()` -- `currentUser` can still be null
  /// at this point for a user who is in fact signed in, which would bounce
  /// them to onboarding on every cold start.
  Future<_Destination> _resolveDestination() async {
    final User? user;
    try {
      // The timeout is a guard against hanging on the splash forever; the
      // stream normally emits as soon as persistence has been read.
      user = await FirebaseAuth.instance.authStateChanges().first.timeout(
        const Duration(seconds: 10),
      );
    } catch (_) {
      // Nothing usable to route on; let the user sign in again.
      return (AppRouter.onboarding, null);
    }

    // No stored session.
    if (user == null) return (AppRouter.onboarding, null);
    try {
      await user.getIdToken(true).timeout(const Duration(seconds: 10));
    } on FirebaseAuthException catch (e) {

      if (e.code != 'network-request-failed') {
        await FirebaseAuth.instance.signOut();
        return (AppRouter.onboarding, null);
      }
    } catch (_) {
      // Timed out or some non-auth failure -- same reasoning: keep the session.
    }


    if (!user.emailVerified) {
      final email = user.email;
      if (email == null || email.isEmpty) return (AppRouter.onboarding, null);
      return (AppRouter.emailVerification, email);
    }
    return (AppRouter.home, null);
  }

  @override
  Widget build(BuildContext context) {
    return Image.asset(AppAssets.splashScreen, fit: BoxFit.contain);

  }
}

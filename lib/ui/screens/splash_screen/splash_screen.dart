import 'package:firebase_auth/firebase_auth.dart';
import 'package:klean_app/core/logging/app_log.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../router/app_router.dart';
import 'package:klean_app/ui/theme/theme.dart';

const Duration _minimumSplashDuration = Duration(seconds: 2);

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

    final path = await destination;
    await minimumWait;

    if (!mounted) return;
    context.go(path);
  }

  /// Works out where this launch should land.
  ///
  /// Reads the session from `authStateChanges().first` rather than
  /// `currentUser`, because Firebase restores a persisted session
  /// asynchronously after `initializeApp()` -- `currentUser` can still be null
  /// at this point for a user who is in fact signed in, which would bounce
  /// them to onboarding on every cold start.
  Future<String> _resolveDestination() async {
    final User? user;
    try {
      user = await FirebaseAuth.instance.authStateChanges().first.timeout(
        const Duration(seconds: 10),
      );
    } catch (e) {
      AppLog.w('_resolveDestination failed', e);
      // Nothing usable to route on; let the user sign in again.
      return AppRouter.onboarding;
    }

    // No stored session.
    if (user == null) return AppRouter.onboarding;
    try {
      await user.getIdToken(true).timeout(const Duration(seconds: 10));
    } on FirebaseAuthException catch (e) {
      if (e.code != 'network-request-failed') {
        await FirebaseAuth.instance.signOut();
        return AppRouter.onboarding;
      }
    } catch (e) {
      AppLog.w('_resolveDestination failed', e);
      // Timed out or some non-auth failure -- same reasoning: keep the session.
    }

    // The screen reads the address off the session; no payload needed.
    if (!user.emailVerified) return AppRouter.emailVerification;
    return AppRouter.home;
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      // Set your desired color here
      backgroundColor: KleanColors.surface,
    );
  }
}

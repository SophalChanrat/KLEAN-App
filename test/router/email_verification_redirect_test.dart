import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:klean_app/router/app_router.dart';
import 'package:klean_app/router/router.dart';

/// Builds a GoRouterState carrying [extra], the way go_router does when a
/// route-level redirect fires.
GoRouterState _stateWith(Object? extra) => GoRouterState(
  // The configuration is never touched by emailVerificationRedirect.
  RouteConfiguration(
    ValueNotifier<RoutingConfig>(
      RoutingConfig(
        routes: [
          GoRoute(path: '/', builder: (_, _) => const SizedBox.shrink()),
        ],
      ),
    ),
    navigatorKey: GlobalKey<NavigatorState>(),
  ),
  uri: Uri.parse(AppRouter.emailVerification),
  matchedLocation: AppRouter.emailVerification,
  fullPath: AppRouter.emailVerification,
  pathParameters: const {},
  pageKey: const ValueKey('email-verification'),
  extra: extra,
);

void main() {
  group('emailVerificationRedirect', () {
    test('allows the route when a usable email is passed', () {
      expect(
        _stateWith('someone@example.com').let(emailVerificationRedirect),
        isNull,
      );
    });

    test('sends the user to login when no extra is passed', () {
      expect(_stateWith(null).let(emailVerificationRedirect), AppRouter.login);
    });

    test('sends the user to login when extra is blank', () {
      expect(_stateWith('   ').let(emailVerificationRedirect), AppRouter.login);
    });

    test('sends the user to login when extra is the wrong type', () {
      // A deep link or a stale push could carry anything at all. Before this
      // guard, the builder did `state.extra as String`, which threw a
      // TypeError inside the route builder that the app could not catch.
      expect(_stateWith(42).let(emailVerificationRedirect), AppRouter.login);
      expect(
        _stateWith(<String, dynamic>{
          'email': 'a@b.com',
        }).let(emailVerificationRedirect),
        AppRouter.login,
      );
    });
  });

  group('go_router contract', () {
    testWidgets('extra reaches a route-level redirect', (tester) async {
      // The guard above is only load-bearing if go_router actually populates
      // state.extra when it evaluates a route-level redirect -- it runs during
      // match evaluation, not during build. This pins that behaviour so a
      // go_router upgrade that changed it would fail here rather than silently
      // bouncing every sign-up to /login.
      Object? seenByRedirect;
      var builderRan = false;

      final router = GoRouter(
        initialLocation: '/start',
        routes: [
          GoRoute(
            path: '/start',
            builder: (_, _) => const Scaffold(body: Text('start')),
          ),
          GoRoute(
            path: '/guarded',
            redirect: (_, state) {
              seenByRedirect = state.extra;
              return null;
            },
            builder: (_, _) {
              builderRan = true;
              return const Scaffold(body: Text('guarded'));
            },
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      router.push('/guarded', extra: 'someone@example.com');
      await tester.pumpAndSettle();

      expect(seenByRedirect, 'someone@example.com');
      expect(builderRan, isTrue);
    });
  });
}

extension<T> on T {
  R let<R>(R Function(T) f) => f(this);
}

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:klean_app/data/repository/auth_repository.dart';

enum AuthStatus {
  /// Firebase has not yet restored persistence. Distinct from signedOut on
  /// purpose: `currentUser` is null during this window even for a signed-in
  /// user, so treating the two the same bounces returning users to login on
  /// every cold start.
  unknown,
  signedOut,
  unverified,
  signedIn,
}

class AuthStatusNotifier extends ValueNotifier<AuthStatus> {
  AuthStatusNotifier({AuthRepository? repository}) : super(AuthStatus.unknown) {
    final repo = repository ?? AuthRepository();
    _subscription = repo.authStateChanges.listen((user) {
      value = switch (user) {
        null => AuthStatus.signedOut,
        _ when !user.emailVerified => AuthStatus.unverified,
        _ => AuthStatus.signedIn,
      };
    });
  }

  late final StreamSubscription<Object?> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

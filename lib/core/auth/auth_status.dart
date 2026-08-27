import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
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
  AuthStatusNotifier({AuthRepository? repository})
    : _repository = repository ?? AuthRepository(),
      super(AuthStatus.unknown) {
    // userChanges, not authStateChanges: the latter fires only on sign-in and
    // sign-out, so a user who verifies their email mid-session would stay
    // `unverified` and be bounced back to the verification screen forever.
    _subscription = _repository.userChanges.listen(_apply);
  }

  final AuthRepository _repository;
  late final StreamSubscription<Object?> _subscription;

  /// Recomputes from the current session. Call after [User.reload] so the
  /// guard sees a freshly verified email without waiting on a stream.
  void refresh() => _apply(_repository.currentUser);

  void _apply(User? user) {
    value = switch (user) {
      null => AuthStatus.signedOut,
      _ when !user.emailVerified => AuthStatus.unverified,
      _ => AuthStatus.signedIn,
    };
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

import 'package:firebase_auth/firebase_auth.dart';
import 'package:klean_app/services/auth.dart';

/// The only public surface for authentication. Nothing outside lib/data should
/// reach past this to [Auth] — one seam keeps it mockable in tests.
class AuthRepository {
  final Auth _authService;

  AuthRepository({Auth? authService}) : _authService = authService ?? Auth();

  User? get currentUser => _authService.currentUser;

  Stream<User?> get authStateChanges => _authService.authStateChanges;

  /// Superset of authStateChanges that also fires on user-property updates
  /// such as reload() — needed to notice an email becoming verified.
  Stream<User?> get userChanges => _authService.userChanges;

  Future<String> currentUserName() => _authService.getCurrentUserName();

  Future<String?> currentUserAvatarUrl() =>
      _authService.getCurrentUserAvatarUrl();

  Future<void> loginWithEmail(String email, String password) {
    return _authService.signInWithEmailAndPassword(email, password);
  }

  Future<void> signUpWithEmail(
    String email,
    String password, {
    String? username,
  }) {
    return _authService.signUpWithEmailAndPassword(
      email,
      password,
      username: username,
    );
  }

  Future<void> loginWithGoogle() {
    return _authService.signInWithGoogle();
  }

  Future<void> loginWithFacebook() {
    return _authService.signInWithFacebook();
  }

  Future<void> linkGoogleProvider() {
    return _authService.linkWithGoogle();
  }

  Future<void> linkFacebookProvider() {
    return _authService.linkWithFacebook();
  }

  Future<void> resendVerificationEmail() {
    return _authService.resendEmailVerification();
  }

  Future<bool> isEmailVerified() {
    return _authService.refreshAndCheckEmailVerified();
  }

  Future<void> logout() {
    return _authService.signOut();
  }
}

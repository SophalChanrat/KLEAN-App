import 'package:klean_app/services/auth.dart';

class AuthRepository {
  final Auth _authService;

  AuthRepository({Auth? authService}) : _authService = authService ?? Auth();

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

import 'package:klean_app/services/auth.dart';

class AuthRepository {
  final Auth _authService;

  AuthRepository({Auth? authService}) : _authService = authService ?? Auth();

  Future<void> loginWithEmail(String email, String password) {
    return _authService.signInWithEmailAndPassword(email, password);
  }

  Future<void> loginWithGoogle() {
    return _authService.signInWithGoogle();
  }

  Future<void> loginWithFacebook() {
    return _authService.signInWithFacebook();
  }
}

import 'package:flutter/material.dart';
import 'package:klean_app/data/repository/auth_repository.dart';

class LoginViewModel extends ChangeNotifier {
  final AuthRepository _authRepository;

  LoginViewModel({AuthRepository? authRepository})
      : _authRepository = authRepository ?? AuthRepository();

  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  String _mapError(Object error) {
    final text = error.toString();

    if (text.contains('network-request-failed')) {
      return 'No internet connection. Please try again.';
    }
    if (text.contains('invalid-credential')) {
      return 'Invalid email or password.';
    }
    if (text.contains('user-not-found')) {
      return 'No account found for this email.';
    }
    if (text.contains('wrong-password')) {
      return 'Invalid email or password.';
    }
    if (text.contains('email-not-verified')) {
      return 'Please verify your email first.';
    }

    return text.replaceFirst('Exception: ', '');
  }

  Future<bool> loginWithEmail(String email, String password) async {
    if (_isLoading) {
      return false;
    }

    _setLoading(true);
    _setError(null);

    try {
      await _authRepository.loginWithEmail(email, password);
      return true;
    } catch (error) {
      _setError(_mapError(error));
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> loginWithGoogle() async {
    if (_isLoading) {
      return false;
    }

    _setLoading(true);
    _setError(null);

    try {
      await _authRepository.loginWithGoogle();
      return true;
    } catch (error) {
      _setError(_mapError(error));
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> loginWithFacebook() async {
    if (_isLoading) {
      return false;
    }

    _setLoading(true);
    _setError(null);

    try {
      await _authRepository.loginWithFacebook();
      return true;
    } catch (error) {
      _setError(_mapError(error));
      return false;
    } finally {
      _setLoading(false);
    }
  }
}

import 'package:flutter/material.dart';
import 'package:klean_app/data/repository/auth_repository.dart';

class SignupViewModel extends ChangeNotifier {
  final AuthRepository _authRepository;

  SignupViewModel({AuthRepository? authRepository})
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

    if (text.contains('email-already-in-use')) {
      return 'This email is already registered.';
    }
    if (text.contains('invalid-email')) {
      return 'Please enter a valid email address.';
    }
    if (text.contains('weak-password')) {
      return 'Password is too weak. Use at least 6 characters.';
    }
    if (text.contains('network-request-failed')) {
      return 'No internet connection. Please try again.';
    }

    return text.replaceFirst('Exception: ', '');
  }

  Future<bool> signUpWithEmail({
    required String username,
    required String email,
    required String password,
  }) async {
    if (_isLoading) {
      return false;
    }

    _setLoading(true);
    _setError(null);

    try {
      await _authRepository.signUpWithEmail(
        email,
        password,
        username: username,
      );
      return true;
    } catch (error) {
      _setError(_mapError(error));
      return false;
    } finally {
      _setLoading(false);
    }
  }
}

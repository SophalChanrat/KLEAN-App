import 'package:flutter/material.dart';
import 'package:klean_app/data/repository/auth_repository.dart';

class EmailVerificationViewModel extends ChangeNotifier {
  final AuthRepository _authRepository;

  EmailVerificationViewModel({AuthRepository? authRepository})
      : _authRepository = authRepository ?? AuthRepository();

  bool _isLoading = false;
  String? _errorMessage;
  String? _infoMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get infoMessage => _infoMessage;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  void _setInfo(String? message) {
    _infoMessage = message;
    notifyListeners();
  }

  String _mapError(Object error) {
    final text = error.toString();

    if (text.contains('network-request-failed')) {
      return 'No internet connection. Please try again.';
    }

    return text.replaceFirst('Exception: ', '');
  }

  Future<bool> checkVerificationStatus({
    bool showNotVerifiedInfo = true,
  }) async {
    if (_isLoading) {
      return false;
    }

    _setLoading(true);
    _setError(null);
    _setInfo(null);

    try {
      final isVerified = await _authRepository.isEmailVerified();
      if (!isVerified && showNotVerifiedInfo) {
        _setInfo('Email is still not verified. Please check your inbox.');
      }
      return isVerified;
    } catch (error) {
      _setError(_mapError(error));
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> resendVerificationEmail() async {
    if (_isLoading) {
      return false;
    }

    _setLoading(true);
    _setError(null);
    _setInfo(null);

    try {
      await _authRepository.resendVerificationEmail();
      _setInfo('Verification email sent again. Please check your inbox.');
      return true;
    } catch (error) {
      _setError(_mapError(error));
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() {
    return _authRepository.logout();
  }
}

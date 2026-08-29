import 'package:flutter/foundation.dart';
import 'package:klean_app/core/logging/app_log.dart';
import 'package:klean_app/data/repository/auth_repository.dart';
import 'package:klean_app/models/user_preference_model.dart';
import 'package:klean_app/services/recommendation.dart';

class UserPreferencesViewModel extends ChangeNotifier {
  UserPreferencesViewModel({
    RecommendationService? recommendationService,
    AuthRepository? authRepository,
  }) : _service = recommendationService ?? RecommendationService(),
       _auth = authRepository ?? AuthRepository();

  final RecommendationService _service;
  final AuthRepository _auth;

  final Set<String> selectedCuisines = {};
  final Set<String> selectedAmbience = {};
  final Set<String> selectedFeatures = {};

  String budgetTier = 'medium';
  double maxDistance = 5;

  bool _isLoading = true;
  bool _isSaving = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;

  bool get hasRequiredSelections =>
      selectedCuisines.isNotEmpty && selectedAmbience.isNotEmpty;

  Future<void> load() async {
    final user = _auth.currentUser;
    if (user == null) {
      _isLoading = false;
      notifyListeners();
      return;
    }

    try {
      final existing = await _service.getUserPreference(user.uid);
      if (existing != null) {
        selectedCuisines
          ..clear()
          ..addAll(existing.preferredCuisines);
        selectedAmbience
          ..clear()
          ..addAll(existing.preferredAmbience);
        selectedFeatures
          ..clear()
          ..addAll(existing.favoriteFeatures);
        budgetTier = existing.budgetTier;
        maxDistance = existing.maxDistance;
      }
    } catch (e, s) {
      // Not fatal, but the user is about to overwrite whatever is stored with
      // an empty form, so this is worth seeing.
      AppLog.w('could not load existing preferences', e, s);
      _errorMessage = 'We could not load your saved preferences.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void toggle(Set<String> target, String value) {
    target.contains(value) ? target.remove(value) : target.add(value);
    notifyListeners();
  }

  void setBudgetTier(String value) {
    budgetTier = value;
    notifyListeners();
  }

  void setMaxDistance(double value) {
    maxDistance = value;
    notifyListeners();
  }

  /// True when the preference was saved and the caller should navigate on.
  Future<bool> save() async {
    if (_isSaving) return false;

    final user = _auth.currentUser;
    if (user == null) {
      _errorMessage = 'Please sign in again and try saving.';
      notifyListeners();
      return false;
    }

    if (!hasRequiredSelections) {
      _errorMessage = 'Please select at least one cuisine and one vibe.';
      notifyListeners();
      return false;
    }

    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _service.saveUserPreference(
        UserPreference(
          userId: user.uid,
          preferredCuisines: selectedCuisines.toList(),
          preferredAmbience: selectedAmbience.toList(),
          budgetTier: budgetTier,
          favoriteFeatures: selectedFeatures.toList(),
          maxDistance: maxDistance,
        ),
      );
      return true;
    } catch (e, s) {
      AppLog.w('failed to save preferences', e, s);
      _errorMessage = _mapSaveError(e);
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  static String _mapSaveError(Object error) {
    final text = error.toString().toLowerCase();
    if (text.contains('permission-denied')) {
      return 'Permission denied while saving. Please sign out and sign in again.';
    }
    if (text.contains('unavailable') || text.contains('network')) {
      return 'No internet connection. Please try again.';
    }
    return 'We could not save your preferences. Please try again.';
  }
}

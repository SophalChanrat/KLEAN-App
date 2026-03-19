import 'package:flutter/material.dart';
import 'package:klean_app/data/repository/restuarant_repository.dart';

class AddReviewViewModel extends ChangeNotifier {
  final RestaurantRepository _repository;

  bool _isSubmitting = false;
  String? _errorMessage;

  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;

  AddReviewViewModel({RestaurantRepository? repository})
      : _repository = repository ?? RestaurantRepository();

  Future<bool> submitReview({
    required String restaurantId,
    required int rating,
    required String comment,
  }) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.addReview(
        restaurantId: restaurantId,
        rating: rating,
        comment: comment.trim(),
      );
      return true;
    } catch (e) {
      _errorMessage = 'Failed to post review: ${e.toString()}';
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }
}

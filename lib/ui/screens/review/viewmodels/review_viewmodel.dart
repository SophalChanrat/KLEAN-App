import 'package:flutter/material.dart';
import 'package:klean_app/data/repository/restuarant_repository.dart';
import 'package:klean_app/models/review.dart';

class ReviewViewModel extends ChangeNotifier {
  final RestaurantRepository _repository;
  final String restaurantId;

  List<Review> _reviews = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Review> get reviews => _reviews;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  double get averageRating {
    if (_reviews.isEmpty) return 0.0;
    final sum = _reviews.fold<int>(0, (total, item) => total + item.rating);
    return sum / _reviews.length;
  }

  List<double> get starDistribution {
    if (_reviews.isEmpty) return const [0, 0, 0, 0, 0];

    final counts = List<int>.filled(5, 0);
    for (final review in _reviews) {
      final rating = review.rating.clamp(1, 5);
      counts[5 - rating] += 1;
    }

    return counts.map((c) => c / _reviews.length).toList();
  }

  ReviewViewModel(
    this.restaurantId, {
    RestaurantRepository? repository,
  }) : _repository = repository ?? RestaurantRepository() {
    fetchReviews();
  }

  Future<void> fetchReviews() async {
    if (restaurantId.isEmpty) {
      _reviews = [];
      _errorMessage = 'Restaurant ID is missing.';
      notifyListeners();
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _reviews = await _repository.getReviewsByRestaurant(restaurantId);
    } catch (_) {
      _errorMessage = 'Failed to load reviews. Please try again.';
      _reviews = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}

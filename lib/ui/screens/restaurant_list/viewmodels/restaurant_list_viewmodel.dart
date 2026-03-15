import 'package:flutter/material.dart';
import 'package:klean_app/data/repository/restuarant_repository.dart';
import 'package:klean_app/models/restaurant.dart';

class RestaurantListViewModel extends ChangeNotifier {
  final RestaurantRepository _repository = RestaurantRepository();

  List<Restaurant> _restaurants = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Restaurant> get restaurants => _restaurants;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchRestaurantsByCategory(String category) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _restaurants = await _repository.getRestaurantsByCategory(category);
    } catch (e) {
      _errorMessage = 'Failed to load restaurants. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}

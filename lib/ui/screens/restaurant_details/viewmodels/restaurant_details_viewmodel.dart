import 'package:flutter/material.dart';
import 'package:klean_app/data/repository/restuarant_repository.dart';
import 'package:klean_app/models/menu.dart';
import 'package:klean_app/models/restaurant.dart';
import 'package:klean_app/models/review.dart';

class RestaurantDetailsViewModel extends ChangeNotifier {
  final RestaurantRepository _repository = RestaurantRepository();
  final String restaurantId;

  Restaurant? _restaurant;
  List<Menu> _menus = [];
  List<Review> _reviews = [];
  bool _isLoading = false;
  String? _errorMessage;

  Restaurant? get restaurant => _restaurant;
  List<Menu> get menus => _menus;
  List<Review> get reviews => _reviews;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  RestaurantDetailsViewModel(this.restaurantId) {
    fetchAll();
  }

  Future<void> fetchAll() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _repository.getRestaurantById(restaurantId),
        _repository.getMenuByRestaurant(restaurantId),
        _repository.getReviewsByRestaurant(restaurantId),
      ]);

      _restaurant = results[0] as Restaurant?;
      _menus = results[1] as List<Menu>;
      _reviews = results[2] as List<Review>;
    } catch (e) {
      _errorMessage = 'Failed to load restaurant details. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}

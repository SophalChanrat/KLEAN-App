import 'package:flutter/material.dart';
import 'package:klean_app/data/repository/restuarant_repository.dart';
import 'package:klean_app/models/restaurant.dart';

class RestaurantListViewModel extends ChangeNotifier {
  final RestaurantRepository _repository = RestaurantRepository();

  List<Restaurant> _restaurants = [];
  bool _isLoading = false;
  String? _errorMessage;
  final Set<String> _favouriteUids = {};

  List<Restaurant> get restaurants => _restaurants;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  bool isFavourite(String? uid) => uid != null && _favouriteUids.contains(uid);

  void toggleFavourite(String? uid) {
    if (uid == null) return;
    if (_favouriteUids.contains(uid)) {
      _favouriteUids.remove(uid);
    } else {
      _favouriteUids.add(uid);
    }
    notifyListeners();
  }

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

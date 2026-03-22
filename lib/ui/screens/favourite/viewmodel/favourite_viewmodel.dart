import 'package:flutter/material.dart';
import 'package:klean_app/models/restaurant.dart';

class FavouriteViewModel extends ChangeNotifier {
  final List<Restaurant> _favouriteRestaurants = [];
  final List<Map<String, dynamic>> _favouriteMenus = [];

  List<Restaurant> get favouriteRestaurants => _favouriteRestaurants;
  List<Map<String, dynamic>> get favouriteMenus => _favouriteMenus;

  bool isRestaurantFavourite(Restaurant restaurant) {
    return _favouriteRestaurants.any((r) => r.uid == restaurant.uid);
  }

  void toggleRestaurantFavourite(Restaurant restaurant) {
    if (isRestaurantFavourite(restaurant)) {
      _favouriteRestaurants.removeWhere((r) => r.uid == restaurant.uid);
    } else {
      _favouriteRestaurants.add(restaurant);
    }
    notifyListeners();
  }

  bool isMenuFavourite(Map<String, dynamic> menu) {
    return _favouriteMenus.any((m) => m['name'] == menu['name']);
  }

  void toggleMenuFavourite(Map<String, dynamic> menu) {
    if (isMenuFavourite(menu)) {
      _favouriteMenus.removeWhere((m) => m['name'] == menu['name']);
    } else {
      _favouriteMenus.add(menu);
    }
    notifyListeners();
  }
}

import 'package:flutter/material.dart';
import 'package:klean_app/data/repository/restuarant_repository.dart';
import 'package:klean_app/models/category.dart';

class CategoryRowViewModel extends ChangeNotifier {
  final RestaurantRepository _repository;

  CategoryRowViewModel({RestaurantRepository? repository})
      : _repository = repository ?? RestaurantRepository() {
    fetchCategories();
  }

  List<Category> _categories = [];
  bool _isLoading = true;
  String? _errorMessage;

  List<Category> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchCategories() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final fetched = await _repository.getCategories();
      _categories = fetched
          .map(
            (category) => Category(
              name: category.name,
              assetPath: _assetForCategory(category.name),
              imageUrl: category.imageUrl,
            ),
          )
          .toList();
    } catch (_) {
      _errorMessage = 'Unable to load categories.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  String _assetForCategory(String categoryName) {
    switch (categoryName.toLowerCase()) {
      case 'burger':
        return 'assets/images/burger.png';
      case 'pizza':
        return 'assets/images/pizza.png';
      case 'asian':
        return 'assets/images/asian.png';
      case 'khmer':
      case 'khmer food':
      case 'khmer foods':
        return 'assets/images/khmer_foods.png';
      case 'coffee':
        return 'assets/images/coffee.png';
      case 'western':
        return 'assets/images/western.png';
      default:
        return 'assets/images/restaurant_test.png';
    }
  }
}
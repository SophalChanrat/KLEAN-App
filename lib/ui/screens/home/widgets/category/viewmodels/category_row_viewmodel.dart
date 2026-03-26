import 'package:flutter/material.dart';
import 'package:klean_app/models/category.dart';

class CategoryRowViewModel extends ChangeNotifier {
  static const List<String> _categoryOptions = [
    'BBQ',
    'Buffet',
    'Café',
    'Chinese',
    'Fast Food',
    'Fine Dining',
    'Italian',
    'Japanese',
    'Khmer',
    'Korean',
    'Seafood',
    'Vegetarian',
  ];

  CategoryRowViewModel() {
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
      _categories = _categoryOptions
          .map(
            (name) => Category(
              name: name,
              assetPath: _assetForCategory(name),
              imageUrl: null,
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
      case 'bbq':
      case 'buffet':
      case 'chinese':
      case 'fast food':
      case 'fine dining':
      case 'italian':
      case 'japanese':
      case 'korean':
      case 'seafood':
      case 'vegetarian':
        return 'assets/images/asian.png';
      case 'khmer':
        return 'assets/images/khmer_foods.png';
      case 'cafe':
      case 'café':
      case 'coffee':
        return 'assets/images/coffee.png';
      default:
        return 'assets/images/restaurant_test.png';
    }
  }
}
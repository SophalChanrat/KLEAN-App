import 'package:flutter/material.dart';
import 'package:klean_app/core/logging/app_log.dart';
import 'package:klean_app/models/category_model.dart';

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
    } catch (e) {
      AppLog.w('fetchCategories failed', e);
      _errorMessage = 'Unable to load categories.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  String _assetForCategory(String categoryName) {
    switch (categoryName.toLowerCase()) {
      case 'bbq':
        return 'assets/images/bbq.png';
      case 'buffet':
        return 'assets/images/buffet.png';
      case 'chinese':
        return 'assets/images/chinese.jpg';
      case 'fast food':
        return 'assets/images/pizza.png';
      case 'fine dining':
        return 'assets/images/fine_dining.jpg';
      case 'italian':
        return 'assets/images/italian.jpg';
      case 'japanese':
        return 'assets/images/japanese.jpg';
      case 'korean':
        return 'assets/images/korean.jpg';
      case 'seafood':
        return 'assets/images/seafood.jpg';
      case 'vegetarian':
        return 'assets/images/vegeterian.jpg';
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

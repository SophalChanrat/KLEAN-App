import 'dart:async';

import 'package:flutter/material.dart';
import 'package:klean_app/core/logging/app_log.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:klean_app/data/repository/restaurant_repository.dart';
import 'package:klean_app/models/restaurant_model.dart';
import 'package:klean_app/services/location_service.dart';

class FavouriteViewModel extends ChangeNotifier {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final RestaurantRepository _repository;
  final LocationService _locationService;

  final List<Restaurant> _favouriteRestaurants = [];
  final List<Map<String, dynamic>> _favouriteMenus = [];
  final Map<String, String> _restaurantFavoriteIdByRestaurantId = {};
  final Map<String, String> _menuFavoriteIdByKey = {};
  final Map<String, double> _distanceByRestaurantId = {};
  final Map<String, double> _ratingByRestaurantId = {};
  late final StreamSubscription<User?> _authSubscription;

  bool _isLoading = false;
  String? _errorMessage;
  int _loadRevision = 0;

  FavouriteViewModel({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance,
      _repository = RestaurantRepository(),
      _locationService = LocationService() {
    _authSubscription = _auth.authStateChanges().listen((_) {
      loadFavourites();
    });
    loadFavourites();
  }

  List<Restaurant> get favouriteRestaurants => _favouriteRestaurants;
  List<Map<String, dynamic>> get favouriteMenus => _favouriteMenus;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  double ratingForRestaurant(String? restaurantId, {double fallback = 0.0}) {
    final id = (restaurantId ?? '').trim();
    if (id.isEmpty) return fallback;
    return _ratingByRestaurantId[id] ?? fallback;
  }

  double distanceForRestaurant(String? restaurantId) {
    final id = (restaurantId ?? '').trim();
    if (id.isEmpty) return 0.0;
    return _distanceByRestaurantId[id] ?? 0.0;
  }

  Future<void> loadFavourites() async {
    final revision = ++_loadRevision;
    final user = _auth.currentUser;
    if (user == null) {
      _favouriteRestaurants.clear();
      _favouriteMenus.clear();
      _restaurantFavoriteIdByRestaurantId.clear();
      _menuFavoriteIdByKey.clear();
      _distanceByRestaurantId.clear();
      _ratingByRestaurantId.clear();
      _errorMessage = null;
      notifyListeners();
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('favorites')
          .get();

      final nextRestaurants = <Restaurant>[];
      final nextMenus = <Map<String, dynamic>>[];
      final nextRestaurantFavIds = <String, String>{};
      final nextMenuFavIds = <String, String>{};
      final seenRestaurantIds = <String>{};
      final seenMenuKeys = <String>{};

      for (final doc in snapshot.docs) {
        final data = doc.data();
        final type = (data['type'] ?? '').toString().trim().toLowerCase();

        if (type == 'restaurant') {
          final restaurantId =
              _asNullableString(
                data['restaurant_id'] ?? data['restaurantId'] ?? data['uid'],
              ) ??
              '';
          if (restaurantId.isEmpty || !seenRestaurantIds.add(restaurantId)) {
            continue;
          }

          nextRestaurantFavIds[restaurantId] = doc.id;
          final liveRestaurant = await _repository.getRestaurantById(
            restaurantId,
          );
          if (liveRestaurant != null) {
            nextRestaurants.add(liveRestaurant);
          } else {
            nextRestaurants.add(
              Restaurant(
                uid: restaurantId,
                name: (data['name'] ?? 'Restaurant').toString(),
                address: (data['address'] ?? '').toString(),
                phone: (data['phone'] ?? '').toString(),
                description: (data['description'] ?? '').toString(),
                latitude: _asNullableDouble(data['latitude']),
                longitude: _asNullableDouble(data['longitude']),
                coverImageUrl: (data['image_url'] ?? data['imageUrl'] ?? '')
                    .toString(),
                cuisineType: _asNullableString(
                  data['cuisine_type'] ?? data['cuisineType'],
                ),
                affordability: _asNullableString(data['affordability']),
                avgSetPrice: _asNullableString(
                  data['avg_set_price'] ?? data['avgSetPrice'],
                ),
                avgRating: _asNullableDouble(
                  data['avg_rating'] ?? data['avgRating'],
                ),
              ),
            );
          }
          continue;
        }

        if (type == 'menu') {
          final menu = <String, dynamic>{
            'favoriteId': doc.id,
            'name': (data['name'] ?? 'Menu').toString(),
            'shortDescription': (data['short_description'] ?? '').toString(),
            'rating': _asNullableDouble(data['rating']) ?? 0.0,
            'discountedPrice': (data['discounted_price'] ?? '0').toString(),
            'originalPrice': _asNullableString(data['original_price']),
            'imageUrl':
                (data['image_url'] ?? 'assets/images/restaurant_test.png')
                    .toString(),
            'color': data['color'],
            'restaurantId': _asNullableString(data['restaurant_id']),
            'menuId': _asNullableString(data['menu_id']),
            'price':
                _asNullableDouble(data['price']) ??
                _asNullableDouble(data['discounted_price']) ??
                0.0,
          };

          final key = _menuKey(menu);
          if (key.isEmpty || !seenMenuKeys.add(key)) {
            continue;
          }

          nextMenuFavIds[key] = doc.id;
          nextMenus.add(menu);
        }
      }

      if (revision != _loadRevision) {
        return;
      }

      _favouriteRestaurants
        ..clear()
        ..addAll(nextRestaurants);
      _favouriteMenus
        ..clear()
        ..addAll(nextMenus);
      _restaurantFavoriteIdByRestaurantId
        ..clear()
        ..addAll(nextRestaurantFavIds);
      _menuFavoriteIdByKey
        ..clear()
        ..addAll(nextMenuFavIds);

      await _refreshRestaurantStats(nextRestaurants);
    } catch (e, st) {
      AppLog.w('failed to load favourites', e, st);
      _errorMessage = 'Could not load your favourites';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  bool isRestaurantFavourite(Restaurant restaurant) {
    final restaurantId = (restaurant.uid ?? '').trim();
    if (restaurantId.isEmpty) return false;
    return _restaurantFavoriteIdByRestaurantId.containsKey(restaurantId);
  }

  Future<void> toggleRestaurantFavourite(Restaurant restaurant) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final restaurantId = (restaurant.uid ?? '').trim();
    if (restaurantId.isEmpty) return;

    final favoritesRef = _firestore
        .collection('users')
        .doc(user.uid)
        .collection('favorites');

    if (isRestaurantFavourite(restaurant)) {
      final favoriteId = _restaurantFavoriteIdByRestaurantId[restaurantId];
      if (favoriteId == null || favoriteId.isEmpty) return;

      _restaurantFavoriteIdByRestaurantId.remove(restaurantId);
      _favouriteRestaurants.removeWhere((r) => r.uid == restaurantId);
      notifyListeners();

      try {
        await favoritesRef.doc(favoriteId).delete();
      } catch (e, st) {
        AppLog.w('failed to remove favourite, rolling back', e, st);
        _restaurantFavoriteIdByRestaurantId[restaurantId] = favoriteId;
        _favouriteRestaurants.add(restaurant);
        notifyListeners();
      }
    } else {
      final docRef = favoritesRef.doc('restaurant_$restaurantId');
      final payload = <String, dynamic>{
        'favorite_id': docRef.id,
        'user_id': user.uid,
        'type': 'restaurant',
        'restaurant_id': restaurantId,
        'name': restaurant.name,
        'address': restaurant.address,
        'phone': restaurant.phone,
        'description': restaurant.description,
        'latitude': restaurant.latitude,
        'longitude': restaurant.longitude,
        'image_url': restaurant.coverImageUrl ?? '',
        'cuisine_type': restaurant.cuisineType ?? '',
        'affordability': restaurant.affordability ?? '',
        'avg_set_price': restaurant.avgSetPrice ?? '',
        'avg_rating': restaurant.avgRating ?? 0.0,
        'created_at': FieldValue.serverTimestamp(),
      };

      _restaurantFavoriteIdByRestaurantId[restaurantId] = docRef.id;
      if (!_favouriteRestaurants.any((r) => r.uid == restaurantId)) {
        _favouriteRestaurants.add(restaurant);
      }
      notifyListeners();

      try {
        await docRef.set(payload);
      } catch (e, st) {
        AppLog.w('failed to add favourite, rolling back', e, st);
        _restaurantFavoriteIdByRestaurantId.remove(restaurantId);
        _favouriteRestaurants.removeWhere((r) => r.uid == restaurantId);
        notifyListeners();
      }
    }
  }

  bool isMenuFavourite(Map<String, dynamic> menu) {
    return _menuFavoriteIdByKey.containsKey(_menuKey(menu));
  }

  Future<void> toggleMenuFavourite(Map<String, dynamic> menu) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final key = _menuKey(menu);
    if (key.isEmpty) return;

    final favoritesRef = _firestore
        .collection('users')
        .doc(user.uid)
        .collection('favorites');

    if (isMenuFavourite(menu)) {
      final favoriteId = _menuFavoriteIdByKey[key];
      if (favoriteId == null || favoriteId.isEmpty) return;

      _menuFavoriteIdByKey.remove(key);
      _favouriteMenus.removeWhere((m) => _menuKey(m) == key);
      notifyListeners();

      try {
        await favoritesRef.doc(favoriteId).delete();
      } catch (e, st) {
        AppLog.w('failed to remove menu favourite, rolling back', e, st);
        _menuFavoriteIdByKey[key] = favoriteId;
        _favouriteMenus.add(menu);
        notifyListeners();
      }
    } else {
      final docId = 'menu_${key.replaceAll('/', '_')}';
      final docRef = favoritesRef.doc(docId);
      final payload = <String, dynamic>{
        'favorite_id': docRef.id,
        'user_id': user.uid,
        'type': 'menu',
        'restaurant_id': _asNullableString(menu['restaurantId']) ?? '',
        'menu_id': _asNullableString(menu['menuId']) ?? '',
        'name': (menu['name'] ?? 'Menu').toString(),
        'short_description': (menu['shortDescription'] ?? '').toString(),
        'rating': _asNullableDouble(menu['rating']) ?? 0.0,
        'price':
            _asNullableDouble(menu['price']) ??
            _asNullableDouble(menu['discountedPrice']) ??
            0.0,
        'discounted_price': (menu['discountedPrice'] ?? '').toString(),
        'original_price': _asNullableString(menu['originalPrice']) ?? '',
        'image_url': (menu['imageUrl'] ?? '').toString(),
        'color': menu['color'] is Color
            ? (menu['color'] as Color).toARGB32()
            : menu['color'],
        'created_at': FieldValue.serverTimestamp(),
      };

      _menuFavoriteIdByKey[key] = docRef.id;
      final nextMenu = {
        ...menu,
        'favoriteId': docRef.id,
        'price':
            _asNullableDouble(menu['price']) ??
            _asNullableDouble(menu['discountedPrice']) ??
            0.0,
      };
      _favouriteMenus.removeWhere((m) => _menuKey(m) == key);
      _favouriteMenus.add(nextMenu);
      notifyListeners();

      try {
        await docRef.set(payload);
      } catch (e, st) {
        AppLog.w('failed to add menu favourite, rolling back', e, st);
        _menuFavoriteIdByKey.remove(key);
        _favouriteMenus.removeWhere((m) => _menuKey(m) == key);
        notifyListeners();
      }
    }
  }

  String _menuKey(Map<String, dynamic> menu) {
    final menuId = _asNullableString(menu['menuId']) ?? '';
    final restaurantId = _asNullableString(menu['restaurantId']) ?? '';
    if (menuId.isNotEmpty && restaurantId.isNotEmpty) {
      return 'menu:$restaurantId:$menuId';
    }

    final name = (menu['name'] ?? '').toString().trim().toLowerCase();
    if (name.isEmpty) return '';
    return 'name:$restaurantId:$name';
  }

  String? _asNullableString(dynamic value) {
    if (value == null) return null;
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }

  double? _asNullableDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '');
  }

  /// Recomputes each favourite's rating from its reviews subcollection.
  ///
  /// TODO(C-1): delete this once the onReviewWrite trigger is deployed --
  /// see docs/patches/on-review-write.js. Until then it is the only thing
  /// producing a correct rating anywhere in the app, because the aggregate on
  /// the restaurant document is stale (the client write that maintained it was
  /// always denied by firestore.rules:13). Removing it now would swap a
  /// correct number for a stale one.
  ///
  /// It is also expensive: one getReviewsByRestaurant per favourite, each of
  /// which runs up to three ID-resolution queries plus two subcollection
  /// reads. Deleting it is the fix for M-4 as well.
  Future<void> _refreshRestaurantStats(List<Restaurant> restaurants) async {
    _distanceByRestaurantId.clear();
    _ratingByRestaurantId.clear();

    final coordinate = await _locationService.getCurrentCoordinate();

    for (final restaurant in restaurants) {
      final id = (restaurant.uid ?? '').trim();
      if (id.isEmpty) continue;

      var rating = restaurant.avgRating ?? 0.0;
      try {
        final reviews = await _repository.getReviewsByRestaurant(id);
        if (reviews.isNotEmpty) {
          final total = reviews.fold<double>(
            0.0,
            (acc, review) => acc + review.rating.toDouble(),
          );
          rating = total / reviews.length;
        }
      } catch (e) {
        AppLog.d('rating recompute failed, keeping fallback', e);
      }

      _ratingByRestaurantId[id] = rating.isFinite && rating > 0 ? rating : 0.0;

      final distance = coordinate == null
          ? 0.0
          : (restaurant.distanceTo(coordinate.latitude, coordinate.longitude) ??
                0.0);
      _distanceByRestaurantId[id] = distance.isFinite && distance > 0
          ? distance
          : 0.0;
    }
  }

  @override
  void dispose() {
    try {
      _authSubscription.cancel();
    } catch (e) {
      AppLog.d('auth subscription already closed', e);
      // Ignore subscription cleanup issues during teardown.
    }
    super.dispose();
  }
}

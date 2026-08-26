import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:klean_app/models/category.dart';
import 'package:klean_app/models/menu.dart';
import 'package:klean_app/models/promotion.dart';
import 'package:klean_app/models/restaurant.dart';
import 'package:klean_app/models/review.dart';

class RestaurantRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String _normalizeSearch(String input) {
    return input.trim().toLowerCase();
  }

  // ── Restaurants ──────────────────────────────────────────────────────────

  /// Fetch all restaurants.
  Future<List<Restaurant>> getRestaurants() async {
    final snapshot = await _firestore.collection('restaurants').get();
    return snapshot.docs
        .map((doc) => Restaurant.fromMap({...doc.data(), 'uid': doc.id}))
        .toList();
  }

  /// Fetch a single restaurant by its Firestore document ID.
  Future<Restaurant?> getRestaurantById(String id) async {
    final doc = await _firestore.collection('restaurants').doc(id).get();
    if (!doc.exists) return null;
    return Restaurant.fromMap({...doc.data()!, 'uid': doc.id});
  }

  /// Stream of all restaurants (real-time updates).
  Stream<List<Restaurant>> streamRestaurants() {
    return _firestore
        .collection('restaurants')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Restaurant.fromMap({...doc.data(), 'uid': doc.id}))
              .toList(),
        );
  }

  /// Fetch available categories from restaurant documents.
  ///
  /// We intentionally derive categories from live restaurant data so tapping a
  /// category always leads to a real, non-empty filter (when data exists).
  Future<List<Category>> getCategories() async {
    final snapshot = await _firestore.collection('restaurants').get();

    final Map<String, String> normalizedNameByLower = {};
    for (final doc in snapshot.docs) {
      final raw = doc.data();
      final categoryName = _asString(raw['category'] ?? raw['cuisineType']);
      if (categoryName == null) continue;

      final normalized = categoryName.trim();
      if (normalized.isEmpty) continue;

      normalizedNameByLower.putIfAbsent(
        normalized.toLowerCase(),
        () => normalized,
      );
    }

    final sortedNames = normalizedNameByLower.values.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));

    return sortedNames.map((name) => Category(name: name)).toList();
  }

  Future<List<Restaurant>> getRestaurantsByCategory(String category) async {
    // Fetch all and filter locally so we support both old and new schema keys
    // (`cuisineType` and `category`) and avoid missing restaurants.
    final allRestaurants = await getRestaurants();
    final desired = category.trim().toLowerCase();

    return allRestaurants.where((restaurant) {
      final current = restaurant.cuisineType?.trim().toLowerCase();
      return current == desired;
    }).toList();
  }

  Future<List<Restaurant>> searchRestaurantsByKeyword(
    String keyword, {
    int limit = 20,
  }) async {
    final normalizedKeyword = _normalizeSearch(keyword);
    if (normalizedKeyword.isEmpty) return const [];

    final restaurants = await getRestaurants();
    final matches = restaurants.where((restaurant) {
      final name = _normalizeSearch(restaurant.name);
      final category = _normalizeSearch(restaurant.cuisineType ?? '');
      final address = _normalizeSearch(restaurant.address);

      return name.contains(normalizedKeyword) ||
          category.contains(normalizedKeyword) ||
          address.contains(normalizedKeyword);
    }).toList();

    if (limit <= 0 || matches.length <= limit) {
      return matches;
    }

    return matches.take(limit).toList();
  }

  // ── Menus ─────────────────────────────────────────────────────────────────

  /// Fetch all menu items for a given restaurant.
  Future<List<Menu>> getMenuByRestaurant(String restaurantId) async {
    // New schema uses `menu_items`; keep fallback for older `menus` path.
    final menuItemsSnapshot = await _firestore
        .collection('restaurants')
        .doc(restaurantId)
        .collection('menu_items')
        .get();

    if (menuItemsSnapshot.docs.isNotEmpty) {
      return menuItemsSnapshot.docs
          .map((doc) => Menu.fromMap({...doc.data(), 'menu_id': doc.id}))
          .toList();
    }

    final legacySnapshot = await _firestore
        .collection('restaurants')
        .doc(restaurantId)
        .collection('menus')
        .get();

    return legacySnapshot.docs
        .map((doc) => Menu.fromMap({...doc.data(), 'menu_id': doc.id}))
        .toList();
  }

  Future<List<Menu>> searchFoodsByKeyword(
    String keyword, {
    int limit = 20,
  }) async {
    final normalizedKeyword = _normalizeSearch(keyword);
    if (normalizedKeyword.isEmpty) return const [];

    final results = <Menu>[];

    Future<void> _appendFromCollectionGroup(String collectionName) async {
      final snapshot = await _firestore.collectionGroup(collectionName).get();
      for (final doc in snapshot.docs) {
        final data = doc.data();
        final itemName = _normalizeSearch(
          (data['item_name'] ?? data['itemName'] ?? data['name'] ?? '')
              .toString(),
        );
        final description = _normalizeSearch(
          (data['description'] ?? '').toString(),
        );
        final category = _normalizeSearch((data['category'] ?? '').toString());

        final shouldInclude =
            itemName.contains(normalizedKeyword) ||
            description.contains(normalizedKeyword) ||
            category.contains(normalizedKeyword);
        if (!shouldInclude) continue;

        final restaurantId =
            doc.reference.parent.parent?.id ??
            (data['restaurant_id']?.toString()) ??
            (data['restaurantId']?.toString());
        results.add(
          Menu.fromMap({
            ...data,
            'menu_id': doc.id,
            'restaurant_id': restaurantId,
          }),
        );

        if (limit > 0 && results.length >= limit) {
          return;
        }
      }
    }

    try {
      await _appendFromCollectionGroup('menu_items');
    } catch (_) {
      // Continue to legacy fallback.
    }

    if (limit <= 0 || results.length < limit) {
      try {
        await _appendFromCollectionGroup('menus');
      } catch (_) {
        // Ignore legacy fallback errors.
      }
    }

    final deduped = <String, Menu>{};
    for (final item in results) {
      final key = '${item.restaurantId ?? ''}|${item.menuId ?? ''}';
      deduped[key] = item;
    }

    final merged = deduped.values.toList();
    if (limit <= 0 || merged.length <= limit) {
      return merged;
    }

    return merged.take(limit).toList();
  }

  /// Stream menu items for a given restaurant (real-time updates).
  Stream<List<Menu>> streamMenuByRestaurant(String restaurantId) {
    return _firestore
        .collection('restaurants')
        .doc(restaurantId)
        .collection('menu_items')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Menu.fromMap({...doc.data(), 'menu_id': doc.id}))
              .toList(),
        );
  }

  // ── Promotions ────────────────────────────────────────────────────────────

  /// Fetch all promotions for a given restaurant.
  Future<List<Promotion>> getPromotionsByRestaurant(String restaurantId) async {
    final snapshot = await _firestore
        .collection('restaurants')
        .doc(restaurantId)
        .collection('promotions')
        .get();

    return snapshot.docs
        .map(
          (doc) => Promotion.fromMap({
            ...doc.data(),
            'promotion_id': doc.id,
            'restaurant_id': restaurantId,
          }),
        )
        .toList();
  }

  /// Fetch promotions across all restaurants ordered by latest update.
  Future<List<Promotion>> getLatestPromotions({int? limit}) async {
    final restaurantsSnapshot = await _firestore
        .collection('restaurants')
        .get();
    final List<Promotion> promotions = [];

    for (final restaurantDoc in restaurantsSnapshot.docs) {
      try {
        final promoSnapshot = await _firestore
            .collection('restaurants')
            .doc(restaurantDoc.id)
            .collection('promotions')
            .get();

        for (final promoDoc in promoSnapshot.docs) {
          promotions.add(
            Promotion.fromMap({
              ...promoDoc.data(),
              'promotion_id': promoDoc.id,
              'restaurant_id': restaurantDoc.id,
            }),
          );
        }
      } catch (_) {
        // Skip malformed/blocked subcollections and continue with others.
      }
    }

    promotions.sort((a, b) {
      final aDate = a.updatedAt ?? a.createdAt ?? a.startDate ?? a.endDate;
      final bDate = b.updatedAt ?? b.createdAt ?? b.startDate ?? b.endDate;

      if (aDate == null && bDate == null) return 0;
      if (aDate == null) return 1;
      if (bDate == null) return -1;
      return bDate.compareTo(aDate);
    });

    if (limit == null || limit <= 0 || promotions.length <= limit) {
      return promotions;
    }

    return promotions.take(limit).toList();
  }

  // ── Reviews ───────────────────────────────────────────────────────────────

  /// Fetch all reviews for a given restaurant.
  Future<List<Review>> getReviewsByRestaurant(String restaurantId) async {
    final lookup = restaurantId.trim();
    if (lookup.isEmpty) return const [];

    Future<List<Review>> readRestaurantSubcollection(String docId) async {
      try {
        final ordered = await _firestore
            .collection('restaurants')
            .doc(docId)
            .collection('reviews')
            .orderBy('rating', descending: true)
            .get();

        if (ordered.docs.isNotEmpty) {
          return ordered.docs
              .map(
                (doc) => Review.fromMap({...doc.data(), 'review_id': doc.id}),
              )
              .toList();
        }
      } catch (_) {
        // Fallback to unordered read below.
      }

      try {
        final raw = await _firestore
            .collection('restaurants')
            .doc(docId)
            .collection('reviews')
            .get();

        return raw.docs
            .map((doc) => Review.fromMap({...doc.data(), 'review_id': doc.id}))
            .toList();
      } catch (_) {
        return const [];
      }
    }

    Future<List<String>> resolveRestaurantDocIds(String input) async {
      final ids = <String>{input};

      try {
        final doc = await _firestore.collection('restaurants').doc(input).get();
        if (doc.exists) {
          ids.add(doc.id);
        }
      } catch (_) {
        // Keep best-effort IDs.
      }

      try {
        final uidMatches = await _firestore
            .collection('restaurants')
            .where('uid', isEqualTo: input)
            .limit(5)
            .get();
        for (final doc in uidMatches.docs) {
          ids.add(doc.id);
        }
      } catch (_) {
        // Keep best-effort IDs.
      }

      try {
        final legacyUidMatches = await _firestore
            .collection('restaurants')
            .where('restaurant_uid', isEqualTo: input)
            .limit(5)
            .get();
        for (final doc in legacyUidMatches.docs) {
          ids.add(doc.id);
        }
      } catch (_) {
        // Keep best-effort IDs.
      }

      return ids.toList(growable: false);
    }

    final lookupIds = await resolveRestaurantDocIds(lookup);

    for (final id in lookupIds) {
      final reviews = await readRestaurantSubcollection(id);
      if (reviews.isNotEmpty) {
        return reviews;
      }
    }

    // Root `reviews` is blocked by current Firestore rules; stop at subcollection paths.
    return const [];
  }

  /// Stream reviews for a given restaurant (real-time updates).
  Stream<List<Review>> streamReviewsByRestaurant(String restaurantId) {
    return _firestore
        .collection('restaurants')
        .doc(restaurantId)
        .collection('reviews')
        .orderBy('rating', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (doc) => Review.fromMap({...doc.data(), 'review_id': doc.id}),
              )
              .toList(),
        );
  }

  /// Add a new review for a given restaurant.
  Future<void> addReview({
    required String restaurantId,
    required int rating,
    required String comment,
  }) async {
    final now = FieldValue.serverTimestamp();
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('You must be logged in to post a review.');
    }

    final userDoc = await _firestore.collection('users').doc(user.uid).get();
    final userData = userDoc.data() ?? <String, dynamic>{};
    final userName =
        _asString(userData['username']) ??
        _asString(userData['name']) ??
        user.displayName ??
        user.email ??
        'Anonymous';
    final userAvatarUrl = _firstNonEmptyString([
      _asString(userData['avatar_url']),
      _asString(userData['avatarUrl']),
      _asString(userData['profile_image']),
      _asString(userData['profileImage']),
      _asString(userData['photo_url']),
      _asString(userData['photoUrl']),
      _asString(user.photoURL),
    ]);

    final restaurantRef = _firestore
        .collection('restaurants')
        .doc(restaurantId);
    final reviewRef = restaurantRef.collection('reviews').doc();

    final payload = <String, dynamic>{
      'review_id': reviewRef.id,
      'restaurant_id': restaurantId,
      'user_id': user.uid,
      'userId': user.uid,
      'user_name': userName,
      'userName': userName,
      'rating': rating,
      'comment': comment,
      'created_at': now,
      'updated_at': now,
    };

    if (userAvatarUrl != null) {
      payload['user_avatar'] = userAvatarUrl;
      payload['userAvatar'] = userAvatarUrl;
    }

    // Always write review first (allowed for authenticated users by rules).
    await reviewRef.set(payload);

    // Best effort: update aggregate fields on restaurant document.
    // This may fail for non-owners due to security rules; review creation should still succeed.
    try {
      final reviewsSnapshot = await restaurantRef.collection('reviews').get();
      final ratings = reviewsSnapshot.docs
          .map((d) => _asDouble(d.data()['rating']))
          .whereType<double>()
          .toList();

      if (ratings.isNotEmpty) {
        final total = ratings.fold<double>(0, (sum, v) => sum + v);
        final newAvg = double.parse(
          (total / ratings.length).toStringAsFixed(2),
        );

        await restaurantRef.set({
          'avgRating': newAvg,
          'reviewCount': ratings.length,
          'updated_at': now,
        }, SetOptions(merge: true));
      }
    } catch (_) {
      // Ignore aggregate update failures to avoid blocking review posting.
    }
  }

  /// Fetch reviews for a specific menu item under a restaurant.
  Future<List<Review>> getReviewsByMenu({
    required String restaurantId,
    required String menuId,
  }) async {
    Future<List<Review>> _readFromCollection(String menuCollection) async {
      try {
        final ordered = await _firestore
            .collection('restaurants')
            .doc(restaurantId)
            .collection(menuCollection)
            .doc(menuId)
            .collection('reviews')
            .orderBy('rating', descending: true)
            .get();

        if (ordered.docs.isNotEmpty) {
          return ordered.docs
              .map(
                (doc) => Review.fromMap({...doc.data(), 'review_id': doc.id}),
              )
              .toList();
        }

        final raw = await _firestore
            .collection('restaurants')
            .doc(restaurantId)
            .collection(menuCollection)
            .doc(menuId)
            .collection('reviews')
            .get();

        return raw.docs
            .map((doc) => Review.fromMap({...doc.data(), 'review_id': doc.id}))
            .toList();
      } catch (_) {
        return const [];
      }
    }

    final menuItemsReviews = await _readFromCollection('menu_items');
    if (menuItemsReviews.isNotEmpty) return menuItemsReviews;

    final legacyMenuReviews = await _readFromCollection('menus');
    if (legacyMenuReviews.isNotEmpty) return legacyMenuReviews;

    return const [];
  }

  /// Add a review for a specific menu item and update menu food_rating aggregate.
  Future<void> addMenuReview({
    required String restaurantId,
    required String menuId,
    required int rating,
    required String comment,
  }) async {
    final now = FieldValue.serverTimestamp();
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('You must be logged in to post a review.');
    }

    final userDoc = await _firestore.collection('users').doc(user.uid).get();
    final userData = userDoc.data() ?? <String, dynamic>{};
    final userName =
        _asString(userData['username']) ??
        _asString(userData['name']) ??
        user.displayName ??
        user.email ??
        'Anonymous';
    final userAvatarUrl = _firstNonEmptyString([
      _asString(userData['avatar_url']),
      _asString(userData['avatarUrl']),
      _asString(userData['profile_image']),
      _asString(userData['profileImage']),
      _asString(userData['photo_url']),
      _asString(userData['photoUrl']),
      _asString(user.photoURL),
    ]);

    Future<DocumentReference<Map<String, dynamic>>> _resolveMenuRef() async {
      final menuItemsRef = _firestore
          .collection('restaurants')
          .doc(restaurantId)
          .collection('menu_items')
          .doc(menuId);

      final menuItemsDoc = await menuItemsRef.get();
      if (menuItemsDoc.exists) return menuItemsRef;

      final legacyMenusRef = _firestore
          .collection('restaurants')
          .doc(restaurantId)
          .collection('menus')
          .doc(menuId);

      final legacyDoc = await legacyMenusRef.get();
      if (legacyDoc.exists) return legacyMenusRef;

      // Default to current schema even if menu doc is missing.
      return menuItemsRef;
    }

    final menuRef = await _resolveMenuRef();
    final reviewRef = menuRef.collection('reviews').doc();

    final payload = <String, dynamic>{
      'review_id': reviewRef.id,
      'restaurant_id': restaurantId,
      'menu_id': menuId,
      'menuId': menuId,
      'user_id': user.uid,
      'userId': user.uid,
      'user_name': userName,
      'userName': userName,
      'rating': rating,
      'comment': comment,
      'created_at': now,
      'updated_at': now,
    };

    if (userAvatarUrl != null) {
      payload['user_avatar'] = userAvatarUrl;
      payload['userAvatar'] = userAvatarUrl;
    }

    await reviewRef.set(payload);

    try {
      final reviewsSnapshot = await menuRef.collection('reviews').get();
      final ratings = reviewsSnapshot.docs
          .map((d) => _asDouble(d.data()['rating']))
          .whereType<double>()
          .toList();

      if (ratings.isNotEmpty) {
        final total = ratings.fold<double>(0, (sum, v) => sum + v);
        final avg = double.parse((total / ratings.length).toStringAsFixed(2));

        await menuRef.set({
          'food_rating': avg,
          'foodReviewCount': ratings.length,
          'updated_at': now,
        }, SetOptions(merge: true));
      }
    } catch (_) {
      // Ignore aggregate update failures to avoid blocking review posting.
    }
  }

  static int? _asInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  static double? _asDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  static String? _asString(dynamic value) {
    if (value == null) return null;
    final text = value.toString().trim();
    if (text.isEmpty) return null;
    return text;
  }

  static String? _firstNonEmptyString(List<String?> values) {
    for (final value in values) {
      final trimmed = value?.trim();
      if (trimmed != null && trimmed.isNotEmpty) {
        return trimmed;
      }
    }
    return null;
  }
}

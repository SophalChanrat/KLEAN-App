import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:klean_app/models/menu.dart';
import 'package:klean_app/models/promotion.dart';
import 'package:klean_app/models/restaurant.dart';
import 'package:klean_app/models/review.dart';

class RestaurantRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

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
    return _firestore.collection('restaurants').snapshots().map(
          (snapshot) => snapshot.docs
              .map((doc) =>
                  Restaurant.fromMap({...doc.data(), 'uid': doc.id}))
              .toList(),
        );
  }
  Future<List<Restaurant>> getRestaurantsByCategory(String category) async {
    final snapshot = await _firestore
        .collection('restaurants')
        .where('category', isEqualTo: category)
        .get();
    return snapshot.docs
        .map((doc) => Restaurant.fromMap({...doc.data(), 'uid': doc.id}))
        .toList();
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

  /// Stream menu items for a given restaurant (real-time updates).
  Stream<List<Menu>> streamMenuByRestaurant(String restaurantId) {
    return _firestore
        .collection('restaurants')
        .doc(restaurantId)
      .collection('menu_items')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Menu.fromMap({...doc.data(), 'menu_id': doc.id}))
            .toList());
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
      .map((doc) => Promotion.fromMap({...doc.data(), 'promotion_id': doc.id}))
      .toList();
    }

  // ── Reviews ───────────────────────────────────────────────────────────────

  /// Fetch all reviews for a given restaurant.
  Future<List<Review>> getReviewsByRestaurant(String restaurantId) async {
    try {
      final snapshot = await _firestore
        .collection('restaurants')
        .doc(restaurantId)
        .collection('reviews')
        .orderBy('rating', descending: true)
        .get();

      return snapshot.docs
        .map((doc) => Review.fromMap({...doc.data(), 'review_id': doc.id}))
        .toList();
    } catch (_) {
      final snapshot = await _firestore
        .collection('restaurants')
        .doc(restaurantId)
        .collection('reviews')
        .get();

      return snapshot.docs
        .map((doc) => Review.fromMap({...doc.data(), 'review_id': doc.id}))
        .toList();
    }
  }

  /// Stream reviews for a given restaurant (real-time updates).
  Stream<List<Review>> streamReviewsByRestaurant(String restaurantId) {
    return _firestore
        .collection('restaurants')
        .doc(restaurantId)
        .collection('reviews')
        .orderBy('rating', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) =>
                Review.fromMap({...doc.data(), 'review_id': doc.id}))
            .toList());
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

    final restaurantRef = _firestore.collection('restaurants').doc(restaurantId);
    final reviewRef = restaurantRef.collection('reviews').doc();

    // Always write review first (allowed for authenticated users by rules).
    await reviewRef.set({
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
    });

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
        final newAvg = double.parse((total / ratings.length).toStringAsFixed(2));

        await restaurantRef.set(
          {
            'avgRating': newAvg,
            'reviewCount': ratings.length,
            'updated_at': now,
          },
          SetOptions(merge: true),
        );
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
}

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:klean_app/core/logging/app_log.dart';
import 'package:flutter/material.dart';
import 'package:klean_app/data/repository/restaurant_repository.dart';
import 'package:klean_app/models/review_model.dart';

class ReviewViewModel extends ChangeNotifier {
  final RestaurantRepository _repository;
  final FirebaseFirestore _firestore;
  final String restaurantId;

  List<Review> _reviews = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Review> get reviews => _reviews;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  double get averageRating {
    if (_reviews.isEmpty) return 0.0;
    final sum = _reviews.fold<int>(0, (total, item) => total + item.rating);
    return sum / _reviews.length;
  }

  List<double> get starDistribution {
    if (_reviews.isEmpty) return const [0, 0, 0, 0, 0];

    final counts = List<int>.filled(5, 0);
    for (final review in _reviews) {
      final rating = review.rating.clamp(1, 5);
      counts[5 - rating] += 1;
    }

    return counts.map((c) => c / _reviews.length).toList();
  }

  ReviewViewModel(
    this.restaurantId, {
    RestaurantRepository? repository,
    FirebaseFirestore? firestore,
  }) : _repository = repository ?? RestaurantRepository(),
       _firestore = firestore ?? FirebaseFirestore.instance {
    fetchReviews();
  }

  Future<void> fetchReviews() async {
    if (restaurantId.isEmpty) {
      _reviews = [];
      _errorMessage = 'Restaurant ID is missing.';
      notifyListeners();
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final fetchedReviews = await _repository.getReviewsByRestaurant(
        restaurantId,
      );
      _reviews = await _hydrateReviewerAvatars(fetchedReviews);
    } catch (e) {
      AppLog.w('fetchReviews failed', e);
      _errorMessage = 'Failed to load reviews. Please try again.';
      _reviews = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<List<Review>> _hydrateReviewerAvatars(List<Review> reviews) async {
    final missingAvatarUserIds = reviews
        .where((review) {
          final hasAvatar = review.userAvatarUrl?.trim().isNotEmpty ?? false;
          final userId = review.userId?.trim();
          return !hasAvatar && userId != null && userId.isNotEmpty;
        })
        .map((review) => review.userId!.trim())
        .toSet();

    if (missingAvatarUserIds.isEmpty) {
      return reviews;
    }

    final avatarByUserId = <String, String>{};

    for (final userId in missingAvatarUserIds) {
      try {
        final userDoc = await _firestore.collection('users').doc(userId).get();
        final data = userDoc.data();
        if (data == null) {
          continue;
        }

        final avatar = _firstNonEmptyString([
          data['avatar_url']?.toString(),
          data['avatarUrl']?.toString(),
          data['profile_image']?.toString(),
          data['profileImage']?.toString(),
          data['photo_url']?.toString(),
          data['photoUrl']?.toString(),
          data['image_url']?.toString(),
          data['image']?.toString(),
        ]);

        if (avatar != null) {
          avatarByUserId[userId] = avatar;
        }
      } catch (e) {
        AppLog.w('fetchReviews failed', e);
        // Keep review loading resilient when profile lookups fail.
      }
    }

    if (avatarByUserId.isEmpty) {
      return reviews;
    }

    return reviews.map((review) {
      final hasAvatar = review.userAvatarUrl?.trim().isNotEmpty ?? false;
      if (hasAvatar) {
        return review;
      }

      final userId = review.userId?.trim();
      if (userId == null || userId.isEmpty) {
        return review;
      }

      final resolvedAvatar = avatarByUserId[userId];
      if (resolvedAvatar == null || resolvedAvatar.isEmpty) {
        return review;
      }

      return Review(
        reviewId: review.reviewId,
        restaurantId: review.restaurantId,
        userId: review.userId,
        userName: review.userName,
        userAvatarUrl: resolvedAvatar,
        rating: review.rating,
        comment: review.comment,
        createdAt: review.createdAt,
      );
    }).toList();
  }

  String? _firstNonEmptyString(List<String?> values) {
    for (final value in values) {
      final trimmed = value?.trim();
      if (trimmed != null && trimmed.isNotEmpty) {
        return trimmed;
      }
    }
    return null;
  }
}

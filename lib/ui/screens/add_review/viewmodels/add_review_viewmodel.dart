import 'package:flutter/material.dart';
import 'package:klean_app/core/logging/app_log.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:klean_app/data/repository/restuarant_repository.dart';
import 'package:klean_app/data/repository/auth_repository.dart';

class AddReviewViewModel extends ChangeNotifier {
  final RestaurantRepository _repository;
  final AuthRepository _authService;
  final FirebaseFirestore _firestore;

  bool _isSubmitting = false;
  String? _errorMessage;
  bool _isLoadingReviewer = false;
  String _reviewerName = 'User';
  String? _reviewerAvatarUrl;

  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;
  bool get isLoadingReviewer => _isLoadingReviewer;
  String get reviewerName => _reviewerName;
  String? get reviewerAvatarUrl => _reviewerAvatarUrl;

  AddReviewViewModel({
    RestaurantRepository? repository,
    AuthRepository? authRepository,
  }) : _repository = repository ?? RestaurantRepository(),
       _authService = authRepository ?? AuthRepository(),
       _firestore = FirebaseFirestore.instance;

  Future<void> loadCurrentUserProfile() async {
    _isLoadingReviewer = true;
    notifyListeners();

    try {
      final user = _authService.currentUser;

      if (user == null) {
        _reviewerName = 'Guest';
        _reviewerAvatarUrl = null;
        return;
      }

      final resolvedName = await _authService.currentUserName();
      _reviewerName = resolvedName.trim().isEmpty ? 'User' : resolvedName;

      _reviewerAvatarUrl = _firstNonEmptyString([
        user.photoURL,
        await _avatarUrlFromUserDoc(user),
      ]);
    } catch (e) {
      AppLog.w('loadCurrentUserProfile failed', e);
      _reviewerName = 'User';
      _reviewerAvatarUrl = null;
    } finally {
      _isLoadingReviewer = false;
      notifyListeners();
    }
  }

  Future<String?> _avatarUrlFromUserDoc(User user) async {
    try {
      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      final data = userDoc.data();
      if (data == null) {
        return null;
      }

      return _firstNonEmptyString([
        data['avatar_url']?.toString(),
        data['avatarUrl']?.toString(),
        data['profile_image']?.toString(),
        data['profileImage']?.toString(),
        data['photo_url']?.toString(),
        data['photoUrl']?.toString(),
        data['image_url']?.toString(),
        data['image']?.toString(),
      ]);
    } catch (e) {
      AppLog.w('_avatarUrlFromUserDoc failed', e);
      return null;
    }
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

  Future<bool> submitReview({
    required String restaurantId,
    String? menuId,
    required int rating,
    required String comment,
  }) async {
    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (menuId != null && menuId.trim().isNotEmpty) {
        await _repository.addMenuReview(
          restaurantId: restaurantId,
          menuId: menuId.trim(),
          rating: rating,
          comment: comment.trim(),
        );
      } else {
        await _repository.addReview(
          restaurantId: restaurantId,
          rating: rating,
          comment: comment.trim(),
        );
      }
      return true;
    } catch (e) {
      _errorMessage = 'Failed to post review: ${e.toString()}';
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }
}

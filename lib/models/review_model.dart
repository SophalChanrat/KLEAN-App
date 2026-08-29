class Review {
  final String? reviewId;
  final String? restaurantId;
  final String? userId;
  final String? userName;
  final String? userAvatarUrl;
  final int rating;
  final String comment;
  final DateTime? createdAt;

  const Review({
    this.reviewId,
    this.restaurantId,
    this.userId,
    this.userName,
    this.userAvatarUrl,
    required this.rating,
    required this.comment,
    this.createdAt,
  });

  factory Review.fromMap(Map<String, dynamic> map) {
    return Review(
      reviewId: _parseString(map['review_id'] ?? map['reviewId']),
      restaurantId: _parseString(map['restaurant_id'] ?? map['restaurantId']),
      userId: _parseString(map['user_id'] ?? map['userId']),
      userName: _parseString(map['user_name'] ?? map['userName']),
      userAvatarUrl: _parseString(
        map['user_avatar'] ??
            map['userAvatar'] ??
            map['avatar_url'] ??
            map['avatarUrl'] ??
            map['photo_url'] ??
            map['photoUrl'] ??
            map['image_url'] ??
            map['image'],
      ),
      rating:
          _parseRating(
            map['rating'] ??
                map['stars'] ??
                map['score'] ??
                map['food_rating'] ??
                map['foodRating'],
          ) ??
          0,
      comment: (map['comment'] ?? '').toString(),
      createdAt: _parseDateTime(map['created_at'] ?? map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'review_id': reviewId,
      'restaurant_id': restaurantId,
      'user_id': userId,
      'user_name': userName,
      'user_avatar': userAvatarUrl,
      'rating': rating,
      'comment': comment,
      'created_at': createdAt,
    };
  }

  static String? _parseString(dynamic value) {
    if (value == null) return null;
    return value.toString();
  }

  static int? _parseRating(dynamic value) {
    final parsed = _parseDouble(value);
    if (parsed == null) return null;

    final clamped = parsed.clamp(0.0, 5.0);
    return clamped.round();
  }

  static double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is num) return value.toDouble();
    if (value is String) {
      final trimmed = value.trim();
      if (trimmed.isEmpty) return null;

      final direct = double.tryParse(trimmed);
      if (direct != null) return direct;

      final normalized = trimmed.replaceAll(',', '.');
      final extracted = RegExp(r'-?\d+(\.\d+)?').firstMatch(normalized);
      if (extracted != null) {
        return double.tryParse(extracted.group(0)!);
      }
    }

    return null;
  }

  static DateTime? _parseDateTime(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;

    final typeName = value.runtimeType.toString();
    if (typeName == 'Timestamp') {
      final dynamic date = (value as dynamic).toDate();
      if (date is DateTime) return date;
    }

    if (value is int) {
      return DateTime.fromMillisecondsSinceEpoch(value);
    }

    return DateTime.tryParse(value.toString());
  }
}

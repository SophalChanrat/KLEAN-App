class Review {
  final int? reviewId;
  final int? restaurantId;
  final int? userId;
  final int rating;
  final String comment;

  const Review({
    this.reviewId,
    this.restaurantId,
    this.userId,
    required this.rating,
    required this.comment,
  });

  factory Review.fromMap(Map<String, dynamic> map) {
    return Review(
      reviewId: map['review_id'] as int?,
      restaurantId: map['restaurant_id'] as int?,
      userId: map['user_id'] as int?,
      rating: (map['rating'] as int?) ?? 0,
      comment: (map['comment'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'review_id': reviewId,
      'restaurant_id': restaurantId,
      'user_id': userId,
      'rating': rating,
      'comment': comment,
    };
  }
}

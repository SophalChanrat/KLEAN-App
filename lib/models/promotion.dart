enum PromotionStatus {
  active,
  expired,
  schedule,
}

class Promotion {
  final int? promotionId;
  final int? restaurantId;
  final String title;
  final String description;
  final DateTime? startDate;
  final DateTime? endDate;
  final PromotionStatus status;

  const Promotion({
    this.promotionId,
    this.restaurantId,
    required this.title,
    required this.description,
    required this.startDate,
    required this.endDate,
    required this.status,
  });

  factory Promotion.fromMap(Map<String, dynamic> map) {
    return Promotion(
      promotionId: map['promotion_id'] as int?,
      restaurantId: map['restaurant_id'] as int?,
      title: (map['title'] ?? '').toString(),
      description: (map['description'] ?? '').toString(),
      startDate: _parseDateTime(map['start_date']),
      endDate: _parseDateTime(map['end_date']),
      status: _parseStatus(map['status']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'promotion_id': promotionId,
      'restaurant_id': restaurantId,
      'title': title,
      'description': description,
      'start_date': startDate,
      'end_date': endDate,
      'status': status.name,
    };
  }

  static DateTime? _parseDateTime(dynamic value) {
    if (value == null) {
      return null;
    }
    if (value is DateTime) {
      return value;
    }
    if (value is int) {
      return DateTime.fromMillisecondsSinceEpoch(value);
    }
    return DateTime.tryParse(value.toString());
  }

  static PromotionStatus _parseStatus(dynamic value) {
    final raw = (value ?? '').toString().toLowerCase();
    switch (raw) {
      case 'active':
        return PromotionStatus.active;
      case 'expired':
        return PromotionStatus.expired;
      case 'schedule':
        return PromotionStatus.schedule;
      default:
        return PromotionStatus.active;
    }
  }
}

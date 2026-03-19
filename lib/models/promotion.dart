import 'package:cloud_firestore/cloud_firestore.dart';

enum PromotionStatus {
  active,
  expired,
  schedule,
}

class Promotion {
  final String? promotionId;
  final String? restaurantId;
  final String? menuItemId;
  final String title;
  final String description;
  final double? discountPercentage;
  final String? promotionType;
  final DateTime? startDate;
  final DateTime? endDate;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final PromotionStatus status;

  const Promotion({
    this.promotionId,
    this.restaurantId,
    this.menuItemId,
    required this.title,
    required this.description,
    this.discountPercentage,
    this.promotionType,
    required this.startDate,
    required this.endDate,
    this.createdAt,
    this.updatedAt,
    required this.status,
  });

  factory Promotion.fromMap(Map<String, dynamic> map) {
    return Promotion(
      promotionId: _parseString(map['promotion_id'] ?? map['promotionId']),
      restaurantId: _parseString(map['restaurant_id'] ?? map['restaurantId']),
      menuItemId: _parseString(map['menu_item_id'] ?? map['menuItemId']),
      title: (map['title'] ?? '').toString(),
      description: (map['description'] ?? '').toString(),
      discountPercentage:
          _parseDouble(map['discount_percentage'] ?? map['discountPercentage']),
      promotionType: _parseString(map['promotion_type'] ?? map['promotionType']),
      startDate: _parseDateTime(map['start_date'] ?? map['startDate']),
      endDate: _parseDateTime(map['end_date'] ?? map['endDate']),
      createdAt: _parseDateTime(map['created_at'] ?? map['createdAt']),
      updatedAt: _parseDateTime(map['updated_at'] ?? map['updatedAt']),
      status: _parseStatus(map['status']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'promotion_id': promotionId,
      'restaurant_id': restaurantId,
      'menu_item_id': menuItemId,
      'title': title,
      'description': description,
      'discount_percentage': discountPercentage,
      'promotion_type': promotionType,
      'start_date': startDate,
      'end_date': endDate,
      'created_at': createdAt,
      'updated_at': updatedAt,
      'status': status.name,
    };
  }

  static DateTime? _parseDateTime(dynamic value) {
        if (value is Timestamp) {
          return value.toDate();
        }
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

  static String? _parseString(dynamic value) {
    if (value == null) return null;
    return value.toString();
  }

  static double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }

  static PromotionStatus _parseStatus(dynamic value) {
    final raw = (value ?? '').toString().toLowerCase();
    switch (raw) {
      case 'active':
        return PromotionStatus.active;
      case 'expired':
        return PromotionStatus.expired;
      case 'schedule':
      case 'scheduled':
        return PromotionStatus.schedule;
      default:
        return PromotionStatus.active;
    }
  }
}

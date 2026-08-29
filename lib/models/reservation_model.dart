class Reservation {
  final int? reservationId;
  final int? restaurantId;
  final int? userId;
  final DateTime? dateTime;
  final String status;
  final String description;

  const Reservation({
    this.reservationId,
    this.restaurantId,
    this.userId,
    required this.dateTime,
    required this.status,
    required this.description,
  });

  factory Reservation.fromMap(Map<String, dynamic> map) {
    return Reservation(
      reservationId: map['reservation_id'] as int?,
      restaurantId: map['restaurant_id'] as int?,
      userId: map['user_id'] as int?,
      dateTime: _parseDateTime(map['date_time']),
      status: (map['status'] ?? '').toString(),
      description: (map['description'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'reservation_id': reservationId,
      'restaurant_id': restaurantId,
      'user_id': userId,
      'date_time': dateTime,
      'status': status,
      'description': description,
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
}

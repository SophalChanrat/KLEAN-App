class OpeningHour {
  final int? openHourId;
  final int? restaurantId;
  final String dayOfWeek;
  final DateTime? openTime;
  final DateTime? closeTime;

  const OpeningHour({
    this.openHourId,
    this.restaurantId,
    required this.dayOfWeek,
    required this.openTime,
    required this.closeTime,
  });

  factory OpeningHour.fromMap(Map<String, dynamic> map) {
    return OpeningHour(
      openHourId: map['open_hour_id'] as int?,
      restaurantId: map['restaurant_id'] as int?,
      dayOfWeek: (map['dayOfWeek'] ?? '').toString(),
      openTime: _parseDateTime(map['open_time']),
      closeTime: _parseDateTime(map['close_time']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'open_hour_id': openHourId,
      'restaurant_id': restaurantId,
      'dayOfWeek': dayOfWeek,
      'open_time': openTime,
      'close_time': closeTime,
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

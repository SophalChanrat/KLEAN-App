class OpeningHour {
  final int? openHourId;
  final int? restaurantId;
  final String dayOfWeek;
  final DateTime? openTime;
  final DateTime? closeTime;
  final String? openingHours;

  const OpeningHour({
    this.openHourId,
    this.restaurantId,
    required this.dayOfWeek,
    required this.openTime,
    required this.closeTime,
    this.openingHours,
  });

  factory OpeningHour.fromMap(Map<String, dynamic> map) {
    return OpeningHour(
      openHourId: map['open_hour_id'] as int?,
      restaurantId: map['restaurant_id'] as int?,
      dayOfWeek: (map['dayOfWeek'] ?? '').toString(),
      openTime: _parseDateTime(map['open_time']),
      closeTime: _parseDateTime(map['close_time']),
      openingHours:
          _asString(map['openingHours']) ?? _asString(map['opening_hours']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'open_hour_id': openHourId,
      'restaurant_id': restaurantId,
      'dayOfWeek': dayOfWeek,
      'open_time': openTime,
      'close_time': closeTime,
      'openingHours': openingHours,
    };
  }

  String get displayHours {
    if (openingHours != null && openingHours!.trim().isNotEmpty) {
      return openingHours!;
    }
    if (openTime != null && closeTime != null) {
      final open = _toHm(openTime!);
      final close = _toHm(closeTime!);
      return '$open - $close';
    }
    return '';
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

  static String? _asString(dynamic value) {
    if (value == null) return null;
    final text = value.toString().trim();
    if (text.isEmpty) return null;
    return text;
  }

  static String _toHm(DateTime value) {
    final hour = value.hour.toString().padLeft(2, '0');
    final minute = value.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}

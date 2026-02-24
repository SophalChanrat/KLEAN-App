enum MediaType {
  photo,
  video,
}

class Media {
  final int? mediaId;
  final int? restaurantId;
  final String mediaUrl;
  final MediaType type;
  final int? menuId;

  const Media({
    this.mediaId,
    this.restaurantId,
    required this.mediaUrl,
    required this.type,
    this.menuId,
  });

  factory Media.fromMap(Map<String, dynamic> map) {
    return Media(
      mediaId: map['media_id'] as int?,
      restaurantId: map['restaurant_id'] as int?,
      mediaUrl: (map['media_url'] ?? '').toString(),
      type: _parseType(map['type']),
      menuId: map['menu_id'] as int?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'media_id': mediaId,
      'restaurant_id': restaurantId,
      'media_url': mediaUrl,
      'type': type.name,
      'menu_id': menuId,
    };
  }

  static MediaType _parseType(dynamic value) {
    final raw = (value ?? '').toString().toLowerCase();
    switch (raw) {
      case 'video':
        return MediaType.video;
      case 'photo':
      default:
        return MediaType.photo;
    }
  }
}

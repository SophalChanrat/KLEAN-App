import 'package:flutter/material.dart';
import 'package:klean_app/ui/theme/theme.dart';

class RestaurantImage extends StatelessWidget {
  final Color color;
  final String imageUrl;

  const RestaurantImage({
    super.key,
    required this.imageUrl,
    required this.color,
  });

  bool get _isNetwork => imageUrl.startsWith('http');

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border(left: BorderSide(color: color, width: 6)),
        borderRadius: BorderRadius.circular(KleanSpacings.radiusLarge),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(KleanSpacings.radiusLarge),
        child: _isNetwork
            ? Image.network(
                imageUrl,
                fit: BoxFit.cover,
                width: 140,
                height: 140,
                errorBuilder: (_, __, ___) => _placeholder(),
              )
            : Image.asset(
                imageUrl,
                fit: BoxFit.cover,
                width: 140,
                height: 140,
                errorBuilder: (_, __, ___) => _placeholder(),
              ),
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      width: 140,
      height: 140,
      color: color.withOpacity(0.2),
      child: Icon(Icons.restaurant, color: color, size: 40),
    );
  }
}

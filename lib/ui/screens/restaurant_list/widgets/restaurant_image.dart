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

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border(left: BorderSide(color: color, width: 6)),
        borderRadius: BorderRadius.circular(KleanSpacings.radiusLarge),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(KleanSpacings.radiusLarge),
        child: Image.asset(
          imageUrl,
          fit: BoxFit.cover,
          width: 140,
          height: 140,
        ),
      ),
    );
  }
}

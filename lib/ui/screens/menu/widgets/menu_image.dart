import 'package:flutter/material.dart';
import 'package:klean_app/ui/theme/theme.dart';

class MenuImage extends StatelessWidget {
  final Color color;
  final String imageUrl;

  const MenuImage({super.key, required this.imageUrl, required this.color});

  @override
  Widget build(BuildContext context) {
    final bool isNetwork = imageUrl.startsWith('http');

    return Container(
      decoration: BoxDecoration(
        border: Border(left: BorderSide(color: color, width: 6)),
        borderRadius: BorderRadius.circular(KleanSpacings.radiusLarge),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(KleanSpacings.radiusLarge),
        child: isNetwork
            ? Image.network(
                imageUrl,
                fit: BoxFit.cover,
                width: 140,
                height: 140,
                errorBuilder: (_, __, ___) => Image.asset(
                  'assets/images/restaurant_test.png',
                  fit: BoxFit.cover,
                  width: 140,
                  height: 140,
                ),
              )
            : Image.asset(
                imageUrl,
                fit: BoxFit.cover,
                width: 140,
                height: 140,
                errorBuilder: (_, __, ___) => Image.asset(
                  'assets/images/restaurant_test.png',
                  fit: BoxFit.cover,
                  width: 140,
                  height: 140,
                ),
              ),
      ),
    );
  }
}

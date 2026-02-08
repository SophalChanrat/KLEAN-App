import 'package:flutter/material.dart';
import 'package:klean_app/ui/theme/theme.dart';

class CircleImage extends StatelessWidget {
  final String imageUrl;
  final double size;

  const CircleImage({super.key, required this.imageUrl, this.size = 40});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: KleanColors.textPrimary, width: 1.5),
      ),
      width: size,
      height: size,
      child: ClipOval(child: Image.network(imageUrl, fit: BoxFit.cover)),
    );
  }
}
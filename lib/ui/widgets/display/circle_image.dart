import 'package:flutter/material.dart';
import 'package:klean_app/ui/theme/theme.dart';

class CircleImage extends StatelessWidget {
  final String imageUrl;
  final double size;
  final List<Widget>? overlay;

  const CircleImage({
    super.key,
    required this.imageUrl,
    this.size = 40,
    this.overlay,
  });

  @override
  Widget build(BuildContext context) {
    final circle = Container(
      decoration: BoxDecoration(
        color: KleanColors.surface,
        shape: BoxShape.circle,
        border: Border.all(color: KleanColors.textPrimary, width: 2),
        boxShadow: [
          BoxShadow(
            color: KleanColors.shadow.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      width: size,
      height: size,
      child: ClipOval(child: Image.asset(imageUrl, fit: BoxFit.cover)),
    );

    if (overlay != null && overlay!.isNotEmpty) {
      return Stack(clipBehavior: Clip.none, children: [circle, ...overlay!]);
    }

    return circle;
  }
}

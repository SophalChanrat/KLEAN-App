import 'package:flutter/material.dart';
import 'package:klean_app/ui/theme/theme.dart';

class FavouriteButton extends StatelessWidget {
  final VoidCallback onPressed;
  final bool isFavourite;

  const FavouriteButton({
    super.key,
    required this.onPressed,
    required this.isFavourite,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: isFavourite ? KleanColors.primary : KleanColors.textSecondary,
          width: 1,
        ),
      ),
      child: IconButton(
        onPressed: onPressed,
        iconSize: 16,
        padding: const EdgeInsets.all(6),
        constraints: const BoxConstraints(),
        icon: Icon(
          isFavourite ? Icons.favorite : Icons.favorite_border,
          color: isFavourite ? KleanColors.primary : KleanColors.textSecondary,
        ),
      ),
    );
  }
}

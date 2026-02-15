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
    return IconButton(
      onPressed: onPressed,
      icon: Icon(
        isFavourite ? Icons.favorite : Icons.favorite_border,
        color: isFavourite ? KleanColors.primary : KleanColors.textSecondary,
      ),
    );
  }
}

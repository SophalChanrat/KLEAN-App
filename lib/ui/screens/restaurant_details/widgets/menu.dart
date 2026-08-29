import 'package:flutter/material.dart';
import 'package:klean_app/ui/theme/theme.dart';

class MenuCard extends StatelessWidget {
  final String itemName;
  final double price;
  final double? discountedPrice;
  final String? imageUrl;
  final VoidCallback? onTap;

  const MenuCard({
    super.key,
    required this.itemName,
    required this.price,
    this.discountedPrice,
    this.imageUrl,
    this.onTap,
  });

  bool get _isNetwork => imageUrl != null && imageUrl!.startsWith('http');

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(KleanSpacings.radius),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(KleanSpacings.radius),
            child: _isNetwork
                ? Image.network(
                    imageUrl!,
                    fit: BoxFit.cover,
                    height: 100,
                    errorBuilder: (_, _, _) => _placeholder(),
                  )
                : Image.asset(
                    'assets/images/pizza_res.png',
                    fit: BoxFit.cover,
                    height: 100,
                    errorBuilder: (_, _, _) => _placeholder(),
                  ),
          ),
          const SizedBox(height: KleanSpacings.s),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: KleanSpacings.s),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    itemName,
                    style: KleanTextStyles.label.copyWith(
                      color: KleanColors.textPrimary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                _buildPrice(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrice() {
    final discounted = discountedPrice;
    final hasDiscount = discounted != null && discounted < price;

    if (!hasDiscount) {
      return Text(
        '\$${price.toStringAsFixed(2)}',
        style: KleanTextStyles.label.copyWith(color: KleanColors.primary),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          '\$${price.toStringAsFixed(2)}',
          style: KleanTextStyles.label.copyWith(
            color: KleanColors.textSecondary,
            decoration: TextDecoration.lineThrough,
            fontSize: 11,
          ),
        ),
        Text(
          '\$${discounted.toStringAsFixed(2)}',
          style: KleanTextStyles.label.copyWith(
            color: KleanColors.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _placeholder() {
    return Container(
      height: 100,
      color: KleanColors.backgroundAccent,
      child: const Icon(Icons.fastfood, color: KleanColors.textSecondary),
    );
  }
}

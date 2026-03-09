import 'package:flutter/material.dart';
import 'package:klean_app/ui/theme/theme.dart';

class MenuCard extends StatelessWidget {
  final String itemName;
  final double price;
  final String? imageUrl;

  const MenuCard({
    super.key,
    required this.itemName,
    required this.price,
    this.imageUrl,
  });

  bool get _isNetwork => imageUrl != null && imageUrl!.startsWith('http');

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(KleanSpacings.radius),
          child: _isNetwork
              ? Image.network(
                  imageUrl!,
                  fit: BoxFit.cover,
                  height: 100,
                  errorBuilder: (_, __, ___) => _placeholder(),
                )
              : Image.asset(
                  'assets/images/pizza_res.png',
                  fit: BoxFit.cover,
                  height: 100,
                  errorBuilder: (_, __, ___) => _placeholder(),
                ),
        ),
        SizedBox(height: KleanSpacings.s),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: KleanSpacings.s),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  itemName,
                  style: KleanTextStyles.label.copyWith(color: KleanColors.textPrimary),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                '\$${price.toStringAsFixed(2)}',
                style: KleanTextStyles.label.copyWith(color: KleanColors.primary),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _placeholder() {
    return Container(
      height: 100,
      color: Colors.grey[200],
      child: const Icon(Icons.fastfood, color: Colors.grey),
    );
  }
}
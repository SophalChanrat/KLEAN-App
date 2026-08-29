import 'package:flutter/material.dart';
import 'package:klean_app/models/special_offer.dart';
import 'package:klean_app/ui/theme/theme.dart';

/// Card palettes, cycled by SpecialOffer.paletteIndex.
class _OfferPalette {
  const _OfferPalette(this.gradient, this.badge, this.imageTint);

  final List<Color> gradient;
  final Color badge;
  final Color imageTint;

  static const List<_OfferPalette> values = [
    _OfferPalette(
      [Color(0xFFFFD89B), Color(0xFFFF9A3C)],
      Color(0xFFF57C00),
      Color(0xFFFFC78A),
    ),
    _OfferPalette(
      [Color(0xFFFFE7C6), Color(0xFFFFB04C)],
      Color(0xFFF39C12),
      Color(0xFFFFD8A4),
    ),
    _OfferPalette(
      [Color(0xFFFFD5C2), Color(0xFFFF7B54)],
      Color(0xFFF05A28),
      Color(0xFFFFB59D),
    ),
  ];

  static _OfferPalette forIndex(int index) =>
      values[index.abs() % values.length];
}

class SpecialOfferCard extends StatelessWidget {
  final SpecialOffer offer;

  const SpecialOfferCard({super.key, required this.offer});

  @override
  Widget build(BuildContext context) {
    final hasImage =
        offer.imageUrl != null && offer.imageUrl!.trim().isNotEmpty;
    final palette = _OfferPalette.forIndex(offer.paletteIndex);

    return ClipRRect(
      borderRadius: BorderRadius.circular(KleanSpacings.radiusLarge),
      child: Stack(
        children: [
          Positioned.fill(
            child: hasImage
                ? Image.network(offer.imageUrl!, fit: BoxFit.cover)
                : Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: palette.gradient,
                      ),
                    ),
                  ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.15),
                    Colors.black.withValues(alpha: 0.5),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(KleanSpacings.m),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  offer.title,
                  style: KleanTextStyles.heading.copyWith(
                    color: KleanColors.textWhite,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  offer.subtitle,
                  style: KleanTextStyles.label.copyWith(
                    color: KleanColors.textWhite.withValues(alpha: 0.9),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  offer.details,
                  style: KleanTextStyles.label.copyWith(
                    color: KleanColors.textWhite.withValues(alpha: 0.9),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            right: 16,
            top: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: palette.badge,
                borderRadius: BorderRadius.circular(30),
              ),
              child: Text(
                offer.price,
                style: KleanTextStyles.button.copyWith(
                  color: KleanColors.textWhite,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

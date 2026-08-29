import 'package:flutter/material.dart';
import 'package:klean_app/models/special_offer_model.dart';
import 'package:klean_app/ui/theme/theme.dart';

class SpecialOfferCard extends StatelessWidget {
  final SpecialOffer offer;

  const SpecialOfferCard({super.key, required this.offer});

  @override
  Widget build(BuildContext context) {
    final hasImage =
        offer.imageUrl != null && offer.imageUrl!.trim().isNotEmpty;
    final palette = KleanPromoPalette.forIndex(offer.paletteIndex);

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
                    KleanColors.scrim.withValues(alpha: 0.15),
                    KleanColors.scrim.withValues(alpha: 0.5),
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

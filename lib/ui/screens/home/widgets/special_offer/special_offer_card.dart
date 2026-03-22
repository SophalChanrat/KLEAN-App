import 'package:flutter/material.dart';
import 'package:klean_app/ui/theme/theme.dart';

class SpecialOfferItem {
  final String title;
  final String subtitle;
  final String price;
  final String details;
  final List<Color> gradient;
  final Color badgeColor;
  final Color imageTint;
  final String? restaurantId;
  final String? menuItemId;

  const SpecialOfferItem({
    required this.title,
    required this.subtitle,
    required this.price,
    required this.details,
    required this.gradient,
    required this.badgeColor,
    required this.imageTint,
    this.restaurantId,
    this.menuItemId,
  });
}

class SpecialOfferCard extends StatelessWidget {
  final SpecialOfferItem offer;

  const SpecialOfferCard({super.key, required this.offer});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(KleanSpacings.radiusLarge),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: offer.gradient,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(KleanSpacings.radiusLarge),
        child: Stack(
          children: [
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.all(KleanSpacings.m),
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            offer.title,
                            style: KleanTextStyles.heading.copyWith(
                              color: KleanColors.textPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            offer.subtitle,
                            style: KleanTextStyles.label.copyWith(
                              color: KleanColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            offer.details,
                            style: KleanTextStyles.label.copyWith(
                              color: KleanColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: KleanSpacings.s),
                    Expanded(
                      flex: 2,
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: Container(
                          height: 110,
                          width: 110,
                          decoration: BoxDecoration(
                            color: offer.imageTint,
                            borderRadius: BorderRadius.circular(56),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.08),
                                blurRadius: 14,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.restaurant,
                            color: KleanColors.textWhite.withOpacity(0.8),
                            size: 48,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              right: 16,
              top: 70,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: offer.badgeColor,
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
      ),
    );
  }
}

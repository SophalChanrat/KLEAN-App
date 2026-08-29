import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:klean_app/ui/theme/theme.dart';

class SpecialOfferCard extends StatelessWidget {
  final String name;
  final double rating;
  final double distance;
  final String priceRange;
  final String imageUrl;
  final Color badgeColor;
  final String discount;

  const SpecialOfferCard({
    super.key,
    required this.name,
    required this.rating,
    required this.distance,
    required this.priceRange,
    required this.imageUrl,
    required this.badgeColor,
    required this.discount,
  });

  String get _formattedRating {
    final safe = (!rating.isFinite || rating < 0) ? 0.0 : rating;
    return safe.toStringAsFixed(1);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Background card (Badge Color)
        Container(
          height: 120,
          decoration: BoxDecoration(
            color: badgeColor,
            borderRadius: BorderRadius.circular(KleanSpacings.radiusLarge),
            boxShadow: [
              BoxShadow(
                color: KleanColors.shadow.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              const Expanded(child: SizedBox()),
              SizedBox(
                width: 90,
                child: Center(
                  child: Text(
                    discount,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: KleanTextStyles.heading.copyWith(
                      color: KleanColors.textWhite,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        // Foreground card (White)
        Positioned(
          left: 0,
          top: 0,
          bottom: 0,
          right: 90, // Leave some space for the colored background to show
          child: Container(
            decoration: BoxDecoration(
              color: KleanColors.surface,
              borderRadius: BorderRadius.circular(KleanSpacings.radiusLarge),
              boxShadow: [
                BoxShadow(
                  color: KleanColors.shadow.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(2, 0),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Left: Image
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(KleanSpacings.radiusLarge),
                    bottomLeft: Radius.circular(KleanSpacings.radiusLarge),
                  ),
                  child: _buildImage(),
                ),
                const SizedBox(width: KleanSpacings.m),
                // Middle: Info
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: KleanSpacings.s,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          name,
                          style: KleanTextStyles.body.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: KleanSpacings.xs),
                        _buildInfoRow(
                          context,
                          FontAwesomeIcons.solidStar,
                          _formattedRating,
                        ),
                        const SizedBox(height: KleanSpacings.xs),
                        _buildInfoRow(
                          context,
                          FontAwesomeIcons.locationDot,
                          '${distance.toStringAsFixed(1)} Km',
                        ),
                        const SizedBox(height: KleanSpacings.xs),
                        _buildInfoRow(
                          context,
                          FontAwesomeIcons.dollarSign,
                          priceRange,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: KleanSpacings.m),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(BuildContext context, FaIconData icon, String text) {
    return Row(
      children: [
        SizedBox(
          width: 14,
          child: FaIcon(icon, size: 10, color: KleanColors.primary),
        ),
        const SizedBox(width: KleanSpacings.xs),
        Text(
          text,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: KleanColors.textPrimary,
            fontSize: 10,
          ),
        ),
      ],
    );
  }

  Widget _buildImage() {
    if (imageUrl.startsWith('http')) {
      return Image.network(
        imageUrl,
        width: 120,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Image.asset(
          'assets/images/restaurant_test.png',
          width: 120,
          fit: BoxFit.cover,
        ),
      );
    }

    return Image.asset(
      imageUrl,
      width: 120,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => Image.asset(
        'assets/images/restaurant_test.png',
        width: 120,
        fit: BoxFit.cover,
      ),
    );
  }
}

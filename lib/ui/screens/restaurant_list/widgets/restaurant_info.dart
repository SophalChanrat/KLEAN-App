import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:klean_app/ui/theme/theme.dart';

class RestaurantInfo extends StatelessWidget {
  final String name;
  final String shortDescription;
  final double rating;
  final double distance;
  final String priceRange;

  const RestaurantInfo({
    super.key,
    required this.name,
    required this.shortDescription,
    required this.rating,
    required this.distance,
    required this.priceRange,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            name,
            style: KleanTextStyles.body.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: KleanSpacings.xs),
          Text(
            shortDescription,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: KleanColors.textSecondary),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: KleanSpacings.s),
          _buildInfoRow(
            context,
            const Icon(
              Icons.star_rounded,
              size: 12,
              color: KleanColors.primary,
            ),
            _ratingText(rating),
          ),
          const SizedBox(height: KleanSpacings.xs),
          _buildInfoRow(
            context,
            const FaIcon(
              FontAwesomeIcons.locationDot,
              size: 12,
              color: KleanColors.primary,
            ),
            '${distance.toStringAsFixed(1)} Km',
          ),
          const SizedBox(height: KleanSpacings.xs),
          _buildInfoRow(
            context,
            const FaIcon(
              FontAwesomeIcons.dollarSign,
              size: 12,
              color: KleanColors.primary,
            ),
            priceRange,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, Widget icon, String text) {
    return Row(
      children: [
        SizedBox(width: 16, child: icon),
        const SizedBox(width: KleanSpacings.xs),
        Text(
          text,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: KleanColors.textPrimary),
        ),
      ],
    );
  }

  String _ratingText(double value) {
    if (!value.isFinite || value < 0) return '0.0';
    return value.toStringAsFixed(1);
  }
}

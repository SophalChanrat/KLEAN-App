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
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: KleanColors.textSecondary,
                ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: KleanSpacings.s),
          _buildInfoRow(context, FontAwesomeIcons.solidStar, '$rating'),
          const SizedBox(height: KleanSpacings.xs),
          _buildInfoRow(context, FontAwesomeIcons.locationDot, '$distance Km'),
          const SizedBox(height: KleanSpacings.xs),
          _buildInfoRow(context, FontAwesomeIcons.dollarSign, priceRange),
        ],
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, IconData icon, String text) {
    return Row(
      children: [
        SizedBox(
          width: 16,
          child: Icon(
            icon,
            size: 12,
            color: KleanColors.primary,
          ),
        ),
        const SizedBox(width: KleanSpacings.xs),
        Text(
          text,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: KleanColors.textPrimary,
              ),
        ),
      ],
    );
  }
}

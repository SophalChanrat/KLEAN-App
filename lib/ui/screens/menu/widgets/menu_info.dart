import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:klean_app/ui/theme/theme.dart';

class MenuInfo extends StatelessWidget {
  final String name;
  final String shortDescription;
  final double rating;
  final String price;
  final String? originalPrice;

  const MenuInfo({
    super.key,
    required this.name,
    required this.shortDescription,
    required this.rating,
    required this.price,
    this.originalPrice,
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
          _buildInfoRow(context, FontAwesomeIcons.solidStar, '$rating'),
          const SizedBox(height: KleanSpacings.xs),
          _buildPriceRow(context),
        ],
      ),
    );
  }

  Widget _buildPriceRow(BuildContext context) {
    if (originalPrice == null || originalPrice == price) {
      return _buildInfoRow(context, FontAwesomeIcons.dollarSign, price);
    }

    return Row(
      children: [
        const SizedBox(
          width: 16,
          child: FaIcon(
            FontAwesomeIcons.dollarSign,
            size: 12,
            color: KleanColors.primary,
          ),
        ),
        const SizedBox(width: KleanSpacings.xs),
        Text(
          originalPrice!,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: KleanColors.textSecondary,
            decoration: TextDecoration.lineThrough,
          ),
        ),
        const SizedBox(width: KleanSpacings.xs),
        Text(
          price,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: KleanColors.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(BuildContext context, FaIconData icon, String text) {
    return Row(
      children: [
        SizedBox(
          width: 16,
          child: FaIcon(icon, size: 12, color: KleanColors.primary),
        ),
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
}

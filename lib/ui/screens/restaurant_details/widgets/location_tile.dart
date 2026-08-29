import 'package:flutter/material.dart';
import 'package:klean_app/ui/theme/theme.dart';

class LocationTile extends StatelessWidget {
  const LocationTile({
    super.key,
    required this.distance,
    required this.address,
    this.onTap,
  });
  final double? distance;
  final String address;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final distanceText = distance == null
        ? 'Distance unavailable'
        : '${distance!.toStringAsFixed(1)} km';

    return ListTile(
      onTap: onTap,
      leading: const Icon(Icons.location_on, color: KleanColors.primary),
      title: Text(
        distanceText,
        style: KleanTextStyles.body.copyWith(
          color: KleanColors.textPrimary,
          fontWeight: FontWeight.bold,
        ),
      ),
      subtitle: Text(
        address,
        style: KleanTextStyles.label.copyWith(color: KleanColors.textSecondary),
      ),
      trailing: onTap == null
          ? null
          : const Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: KleanColors.textSecondary,
            ),
    );
  }
}

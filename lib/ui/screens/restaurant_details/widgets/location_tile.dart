import 'package:flutter/material.dart';
import 'package:klean_app/ui/theme/theme.dart';

class LocationTile extends StatelessWidget {
  const LocationTile({super.key, required this.distance, required this.address});
  final double distance;
  final String address;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(Icons.location_on, color: KleanColors.primary),
      title: Text("$distance km", style: KleanTextStyles.body.copyWith(color: KleanColors.textPrimary, fontWeight: FontWeight.bold)),
      subtitle: Text(address, style: KleanTextStyles.label.copyWith(color: KleanColors.textSecondary)),
    );
  }
}
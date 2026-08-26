import 'package:flutter/material.dart';
import 'package:klean_app/ui/screens/restaurant_location/widgets/map_image_view.dart';
import 'package:klean_app/ui/theme/theme.dart';

class LocationMapPreview extends StatelessWidget {
  const LocationMapPreview({
    super.key,
    required this.latitude,
    required this.longitude,
    required this.onTap,
  });

  final double latitude;
  final double longitude;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 130,
      width: double.infinity,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(KleanSpacings.radiusLarge),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: RestaurantGoogleMapView(
            latitude: latitude,
            longitude: longitude,
            interactive: false,
            zoom: 15,
            showMarker: true,
          ),
        ),
      ),
    );
  }
}

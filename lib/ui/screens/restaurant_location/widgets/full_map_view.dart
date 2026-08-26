import 'package:flutter/material.dart';
import 'package:klean_app/ui/screens/restaurant_location/widgets/map_image_view.dart';

class FullMapView extends StatelessWidget {
  const FullMapView({
    super.key,
    required this.latitude,
    required this.longitude,
  });

  final double latitude;
  final double longitude;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: RestaurantGoogleMapView(
            latitude: latitude,
            longitude: longitude,
            interactive: true,
            zoom: 16,
            showMarker: true,
          ),
        ),
      ],
    );
  }
}

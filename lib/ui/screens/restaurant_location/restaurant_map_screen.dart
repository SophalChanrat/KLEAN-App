import 'package:flutter/material.dart';
import 'package:klean_app/ui/screens/restaurant_location/widgets/full_map_view.dart';

class RestaurantMapScreen extends StatelessWidget {
  const RestaurantMapScreen({
    super.key,
    required this.restaurantName,
    required this.latitude,
    required this.longitude,
  });

  final String restaurantName;
  final double latitude;
  final double longitude;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: FullMapView(
                latitude: latitude,
                longitude: longitude,
              ),
            ),
            Positioned(
              top: 8,
              left: 8,
              child: IconButton(
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.close, size: 28),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
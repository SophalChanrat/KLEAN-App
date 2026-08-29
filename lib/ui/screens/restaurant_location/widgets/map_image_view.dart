import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:klean_app/ui/theme/theme.dart';

class RestaurantGoogleMapView extends StatelessWidget {
  const RestaurantGoogleMapView({
    super.key,
    required this.latitude,
    required this.longitude,
    required this.interactive,
    this.zoom = 15,
    this.showMarker = true,
  });

  final double latitude;
  final double longitude;
  final bool interactive;
  final double zoom;
  final bool showMarker;

  bool get _isSupportedPlatform {
    if (kIsWeb) {
      return true;
    }

    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
  }

  @override
  Widget build(BuildContext context) {
    if (!_isSupportedPlatform) {
      return Container(
        color: KleanColors.inactive,
        child: const Center(
          child: Icon(
            Icons.map_outlined,
            size: 52,
            color: KleanColors.textSecondary,
          ),
        ),
      );
    }

    final target = LatLng(latitude, longitude);

    return IgnorePointer(
      ignoring: !interactive,
      child: GoogleMap(
        initialCameraPosition: CameraPosition(target: target, zoom: zoom),
        markers: showMarker
            ? {
                Marker(
                  markerId: const MarkerId('restaurant_location'),
                  position: target,
                ),
              }
            : const <Marker>{},
        myLocationButtonEnabled: false,
        zoomControlsEnabled: interactive,
        scrollGesturesEnabled: interactive,
        zoomGesturesEnabled: interactive,
        rotateGesturesEnabled: interactive,
        tiltGesturesEnabled: interactive,
        mapToolbarEnabled: interactive,
      ),
    );
  }
}

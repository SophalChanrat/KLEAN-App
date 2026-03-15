import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:klean_app/router/app_router.dart';
import 'package:klean_app/ui/screens/restaurant_location/widgets/location_header.dart';
import 'package:klean_app/ui/screens/restaurant_location/widgets/location_info_tile.dart';
import 'package:klean_app/ui/screens/restaurant_location/widgets/location_map_preview.dart';
import 'package:klean_app/ui/theme/theme.dart';

class RestaurantLocationScreen extends StatelessWidget {
  const RestaurantLocationScreen({
    super.key,
    this.restaurantName = 'Vegan Restaurant',
    this.distanceLabel = '4 Km',
    this.address =
        'Corner of Street 55 & Street 456, Toul Tompoung, Phnom Penh',
    this.openingHours = 'Monday - Sunday   8:00am - 6:00pm',
    this.latitude = 11.5536,
    this.longitude = 104.9282,
  });

  final String restaurantName;
  final String distanceLabel;
  final String address;
  final String openingHours;
  final double latitude;
  final double longitude;

  void _openFullMap(BuildContext context) {
    context.push(
      AppRouter.restaurantMap,
      extra: {
        'restaurantName': restaurantName,
        'latitude': latitude,
        'longitude': longitude,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(KleanSpacings.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LocationHeader(
                title: restaurantName,
                onBack: () => context.pop(),
              ),
              const SizedBox(height: KleanSpacings.m),
              LocationMapPreview(
                latitude: latitude,
                longitude: longitude,
                onTap: () => _openFullMap(context),
              ),
              const SizedBox(height: KleanSpacings.m),
              LocationInfoTile(
                icon: Icons.location_on,
                title: distanceLabel,
                subtitle: address,
              ),
              const SizedBox(height: KleanSpacings.s),
              LocationInfoTile(
                icon: Icons.access_time_filled,
                title: 'Opening Hours',
                subtitle: openingHours,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

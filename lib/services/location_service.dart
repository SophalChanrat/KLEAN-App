import 'package:geolocator/geolocator.dart';
import 'package:klean_app/core/logging/app_log.dart';

class UserCoordinate {
  final double latitude;
  final double longitude;

  const UserCoordinate({required this.latitude, required this.longitude});
}

class LocationService {
  Future<UserCoordinate?> getCurrentCoordinate() async {
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }

      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return null;

      // Prefer a fresh fix for more accurate nearby distance.
      try {
        final position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: Duration(seconds: 10),
          ),
        );

        return UserCoordinate(
          latitude: position.latitude,
          longitude: position.longitude,
        );
      } catch (e) {
        AppLog.d('getCurrentCoordinate failed', e);
        // If fresh fix fails (slow GPS, timeout), fallback to last known.
      }

      final lastKnown = await Geolocator.getLastKnownPosition();
      if (lastKnown != null) {
        return UserCoordinate(
          latitude: lastKnown.latitude,
          longitude: lastKnown.longitude,
        );
      }

      return null;
    } catch (e) {
      AppLog.d('getCurrentCoordinate failed', e);
      return null;
    }
  }
}

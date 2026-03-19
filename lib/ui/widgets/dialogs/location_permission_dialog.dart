import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

Future<void> showLocationPermissionDialogIfNeeded(BuildContext context) async {
  final permission = await Geolocator.checkPermission();

  if (permission == LocationPermission.denied) {
    if (!context.mounted) return;

    final shouldRequest = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Allow Location Access'),
          content: const Text(
            'We use your location to calculate real distance to nearby restaurants.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Not now'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Allow'),
            ),
          ],
        );
      },
    );

    if (shouldRequest == true) {
      await Geolocator.requestPermission();
    }
    return;
  }

  if (permission == LocationPermission.deniedForever) {
    if (!context.mounted) return;

    final openSettings = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Location Permission Required'),
          content: const Text(
            'Location access is permanently denied. Please enable it in app settings to calculate distance.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Open Settings'),
            ),
          ],
        );
      },
    );

    if (openSettings == true) {
      await Geolocator.openAppSettings();
      await Geolocator.openLocationSettings();
    }
  }
}

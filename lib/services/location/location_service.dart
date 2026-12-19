import 'dart:async';

import 'package:geolocator/geolocator.dart';

class LocationDisabledException implements Exception {
  final String message;
  const LocationDisabledException(this.message);
  @override
  String toString() => message;
}

class LocationPermissionDeniedException implements Exception {
  final String message;
  final bool isPermanent;
  const LocationPermissionDeniedException(
    this.message, {
    this.isPermanent = false,
  });
  @override
  String toString() => message;
}

class LocationService {
  Future<Position> getCurrentLocation() async {
    // 1. Check if phone GPS/Location service is ON
    final serviceEnabled = await Geolocator.isLocationServiceEnabled().timeout(
      const Duration(seconds: 5),
      onTimeout: () => false,
    );

    if (!serviceEnabled) {
      throw const LocationDisabledException(
        'Phone Location (GPS) is OFF. Tap "Turn On GPS" to enable it.',
      );
    }

    // 2. Check & request runtime location permission
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw const LocationPermissionDeniedException(
          'Location permission denied. Tap "Grant Permission" to allow.',
        );
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw const LocationPermissionDeniedException(
        'Location permission permanently denied. Open App Settings to allow.',
        isPermanent: true,
      );
    }

    // 3. Fetch coordinates with strict timeout so UI never hangs
    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 8),
        ),
      );
    } catch (_) {
      final lastKnown = await Geolocator.getLastKnownPosition();
      if (lastKnown != null) {
        return lastKnown;
      }

      return await Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          distanceFilter: 0,
        ),
      ).first.timeout(
        const Duration(seconds: 8),
        onTimeout: () => throw Exception(
          'GPS signal weak indoors. Step near a window or tap Refresh.',
        ),
      );
    }
  }
}

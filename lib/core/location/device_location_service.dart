import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

class UserCoordinates {
  const UserCoordinates({
    required this.latitude,
    required this.longitude,
  });

  final double latitude;
  final double longitude;
}

enum DeviceLocationErrorType {
  servicesDisabled,
  permissionDenied,
  permissionDeniedForever,
}

class DeviceLocationException implements Exception {
  const DeviceLocationException(this.type);

  final DeviceLocationErrorType type;
}

class DeviceLocationService {
  const DeviceLocationService();

  Future<UserCoordinates> determineCurrentPosition() async {
    final enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) {
      throw const DeviceLocationException(
        DeviceLocationErrorType.servicesDisabled,
      );
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      throw const DeviceLocationException(
        DeviceLocationErrorType.permissionDenied,
      );
    }

    if (permission == LocationPermission.deniedForever) {
      throw const DeviceLocationException(
        DeviceLocationErrorType.permissionDeniedForever,
      );
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: _locationSettings(),
    );

    return UserCoordinates(
      latitude: position.latitude,
      longitude: position.longitude,
    );
  }

  Future<bool> openAppSettings() => Geolocator.openAppSettings();

  Future<bool> openLocationSettings() => Geolocator.openLocationSettings();
}

/// Plattform-spezifische Standort-Einstellungen für die GPS-Suche.
///
/// `timeLimit` verhindert einen endlosen Ladebildschirm, falls kein Fix kommt.
/// Auf Android erzwingt der Debug-Build den LocationManager: `adb emu geo fix`
/// aktualisiert nur den GPS-Provider, den der Fused-Provider im Emulator nicht
/// übernimmt – sonst kämen gesetzte Test-Positionen nie in der App an.
LocationSettings _locationSettings() {
  const accuracy = LocationAccuracy.high;
  const timeLimit = Duration(seconds: 12);
  switch (defaultTargetPlatform) {
    case TargetPlatform.android:
      return AndroidSettings(
        accuracy: accuracy,
        timeLimit: timeLimit,
        forceLocationManager: kDebugMode,
      );
    case TargetPlatform.iOS:
    case TargetPlatform.macOS:
      return AppleSettings(accuracy: accuracy, timeLimit: timeLimit);
    default:
      return const LocationSettings(accuracy: accuracy, timeLimit: timeLimit);
  }
}

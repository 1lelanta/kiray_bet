import 'package:geolocator/geolocator.dart';

/// Permission states exposed by the device location platform.
enum DeviceLocationPermission {
  denied,
  deniedForever,
  whileInUse,
  always,
  unableToDetermine,
}

/// Coordinates returned by the device.
class DevicePosition {
  const DevicePosition({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;
}

/// Boundary between our GPS service and the Geolocator plugin.
abstract interface class LocationPlatformAdapter {
  Future<bool> isLocationServiceEnabled();

  Future<DeviceLocationPermission> checkPermission();

  Future<DeviceLocationPermission> requestPermission();

  Future<DevicePosition> getCurrentPosition();

  Future<bool> openAppSettings();

  Future<bool> openLocationSettings();
}

/// Production implementation using Geolocator.
class GeolocatorPlatformAdapter implements LocationPlatformAdapter {
  DeviceLocationPermission _mapPermission(LocationPermission permission) {
    return switch (permission) {
      LocationPermission.denied => DeviceLocationPermission.denied,
      LocationPermission.deniedForever =>
        DeviceLocationPermission.deniedForever,
      LocationPermission.whileInUse => DeviceLocationPermission.whileInUse,
      LocationPermission.always => DeviceLocationPermission.always,
      LocationPermission.unableToDetermine =>
        DeviceLocationPermission.unableToDetermine,
    };
  }

  @override
  Future<bool> isLocationServiceEnabled() {
    return Geolocator.isLocationServiceEnabled();
  }

  @override
  Future<DeviceLocationPermission> checkPermission() async {
    final permission = await Geolocator.checkPermission();
    return _mapPermission(permission);
  }

  @override
  Future<DeviceLocationPermission> requestPermission() async {
    final permission = await Geolocator.requestPermission();
    return _mapPermission(permission);
  }

  @override
  Future<DevicePosition> getCurrentPosition() async {
    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 15),
      ),
    );

    return DevicePosition(
      latitude: position.latitude,
      longitude: position.longitude,
    );
  }

  @override
  Future<bool> openAppSettings() {
    return Geolocator.openAppSettings();
  }

  @override
  Future<bool> openLocationSettings() {
    return Geolocator.openLocationSettings();
  }
}

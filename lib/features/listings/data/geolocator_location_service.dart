import 'dart:async';

import 'package:geolocator/geolocator.dart';

import '../domain/location_coordinates.dart';
import '../domain/location_result.dart';
import '../domain/location_service.dart';
import 'location_platform_adapter.dart';

class GeolocatorLocationService implements LocationService {
  GeolocatorLocationService({LocationPlatformAdapter? adapter})
    : _adapter = adapter ?? GeolocatorPlatformAdapter();

  final LocationPlatformAdapter _adapter;

  @override
  Future<LocationResult> getCurrentLocation() async {
    try {
      final serviceEnabled = await _adapter.isLocationServiceEnabled();

      if (!serviceEnabled) {
        return LocationResult.serviceDisabled();
      }

      var permission = await _adapter.checkPermission();

      if (permission == DeviceLocationPermission.denied) {
        permission = await _adapter.requestPermission();
      }

      if (permission == DeviceLocationPermission.deniedForever) {
        return LocationResult.permanentlyDenied();
      }

      if (permission == DeviceLocationPermission.denied ||
          permission == DeviceLocationPermission.unableToDetermine) {
        return LocationResult.permissionDenied();
      }

      final position = await _adapter.getCurrentPosition();

      return LocationResult.success(
        LocationCoordinates(
          latitude: position.latitude,
          longitude: position.longitude,
        ),
      );
    } on TimeoutException {
      return LocationResult.timeout();
    } on LocationServiceDisabledException {
      return LocationResult.serviceDisabled();
    } catch (_) {
      return LocationResult.error();
    }
  }

  @override
  Future<bool> openAppSettings() async {
    try {
      return await _adapter.openAppSettings();
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> openLocationSettings() async {
    try {
      return await _adapter.openLocationSettings();
    } catch (_) {
      return false;
    }
  }
}

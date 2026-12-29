import 'location_result.dart';

abstract interface class LocationService {
  Future<LocationResult> getCurrentLocation();

  Future<bool> openAppSettings();

  Future<bool> openLocationSettings();
}

import 'location_coordinates.dart';

enum LocationStatus {
  success,
  permissionDenied,
  permanentlyDenied,
  serviceDisabled,
  timeout,
  error,
}

class LocationResult {
  const LocationResult._({required this.status, this.coordinates});

  final LocationStatus status;
  final LocationCoordinates? coordinates;

  factory LocationResult.success(LocationCoordinates coordinates) {
    return LocationResult._(
      status: LocationStatus.success,
      coordinates: coordinates,
    );
  }

  factory LocationResult.permissionDenied() {
    return const LocationResult._(status: LocationStatus.permissionDenied);
  }

  factory LocationResult.permanentlyDenied() {
    return const LocationResult._(status: LocationStatus.permanentlyDenied);
  }

  factory LocationResult.serviceDisabled() {
    return const LocationResult._(status: LocationStatus.serviceDisabled);
  }

  factory LocationResult.timeout() {
    return const LocationResult._(status: LocationStatus.timeout);
  }

  factory LocationResult.error() {
    return const LocationResult._(status: LocationStatus.error);
  }
}

import 'package:kiray_bet/features/listings/data/location_platform_adapter.dart';

class FakeLocationPlatformAdapter implements LocationPlatformAdapter {
  FakeLocationPlatformAdapter({
    this.serviceEnabled = true,
    this.currentPermission = DeviceLocationPermission.whileInUse,
    this.requestedPermission = DeviceLocationPermission.whileInUse,
    this.position = const DevicePosition(latitude: 8.995, longitude: 38.789),
    this.appSettingsOpened = true,
    this.locationSettingsOpened = true,
    this.positionError,
  });

  final bool serviceEnabled;
  final DeviceLocationPermission currentPermission;
  final DeviceLocationPermission requestedPermission;
  final DevicePosition position;
  final bool appSettingsOpened;
  final bool locationSettingsOpened;
  final Exception? positionError;

  int serviceChecks = 0;
  int permissionChecks = 0;
  int permissionRequests = 0;
  int positionRequests = 0;
  int appSettingsRequests = 0;
  int locationSettingsRequests = 0;

  @override
  Future<bool> isLocationServiceEnabled() async {
    serviceChecks++;
    return serviceEnabled;
  }

  @override
  Future<DeviceLocationPermission> checkPermission() async {
    permissionChecks++;
    return currentPermission;
  }

  @override
  Future<DeviceLocationPermission> requestPermission() async {
    permissionRequests++;
    return requestedPermission;
  }

  @override
  Future<DevicePosition> getCurrentPosition() async {
    positionRequests++;

    if (positionError != null) {
      throw positionError!;
    }

    return position;
  }

  @override
  Future<bool> openAppSettings() async {
    appSettingsRequests++;
    return appSettingsOpened;
  }

  @override
  Future<bool> openLocationSettings() async {
    locationSettingsRequests++;
    return locationSettingsOpened;
  }
}

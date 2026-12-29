import '../domain/location_result.dart';
import '../domain/location_service.dart';

class FakeLocationService implements LocationService {
  FakeLocationService({
    List<LocationResult> results = const [],
    this.appSettingsOpened = true,
    this.locationSettingsOpened = true,
  }) : _results = List.of(results);

  final List<LocationResult> _results;

  final bool appSettingsOpened;
  final bool locationSettingsOpened;

  int getCurrentLocationCalls = 0;
  int openAppSettingsCalls = 0;
  int openLocationSettingsCalls = 0;

  @override
  Future<LocationResult> getCurrentLocation() async {
    getCurrentLocationCalls++;

    if (_results.isEmpty) {
      return LocationResult.error();
    }

    return _results.removeAt(0);
  }

  @override
  Future<bool> openAppSettings() async {
    openAppSettingsCalls++;
    return appSettingsOpened;
  }

  @override
  Future<bool> openLocationSettings() async {
    openLocationSettingsCalls++;
    return locationSettingsOpened;
  }
}

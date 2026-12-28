import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/features/listings/data/fake_location_service.dart';
import 'package:kiray_bet/features/listings/domain/location_coordinates.dart';
import 'package:kiray_bet/features/listings/domain/location_result.dart';

void main() {
  group('FakeLocationService', () {
    test('returns the configured coordinates on success', () async {
      const coordinates = LocationCoordinates(
        latitude: 9.024,
        longitude: 38.805,
      );

      final service = FakeLocationService(
        results: [LocationResult.success(coordinates)],
      );

      final result = await service.getCurrentLocation();

      expect(result.status, LocationStatus.success);
      expect(result.coordinates?.latitude, 9.024);
      expect(result.coordinates?.longitude, 38.805);
      expect(service.getCurrentLocationCalls, 1);
    });

    test('simulates permission denied', () async {
      final service = FakeLocationService(
        results: [LocationResult.permissionDenied()],
      );

      final result = await service.getCurrentLocation();

      expect(result.status, LocationStatus.permissionDenied);
      expect(result.coordinates, isNull);
    });

    test('simulates permanently denied permission', () async {
      final service = FakeLocationService(
        results: [LocationResult.permanentlyDenied()],
      );

      final result = await service.getCurrentLocation();

      expect(result.status, LocationStatus.permanentlyDenied);
    });

    test('simulates disabled location services', () async {
      final service = FakeLocationService(
        results: [LocationResult.serviceDisabled()],
      );

      final result = await service.getCurrentLocation();

      expect(result.status, LocationStatus.serviceDisabled);
    });

    test('simulates a location timeout', () async {
      final service = FakeLocationService(results: [LocationResult.timeout()]);

      final result = await service.getCurrentLocation();

      expect(result.status, LocationStatus.timeout);
    });

    test('simulates a general location error', () async {
      final service = FakeLocationService(results: [LocationResult.error()]);

      final result = await service.getCurrentLocation();

      expect(result.status, LocationStatus.error);
    });

    test('returns an error when no results are configured', () async {
      final service = FakeLocationService();

      final result = await service.getCurrentLocation();

      expect(result.status, LocationStatus.error);
    });

    test('consumes configured results in order', () async {
      final service = FakeLocationService(
        results: [
          LocationResult.permissionDenied(),
          LocationResult.timeout(),
          LocationResult.success(
            const LocationCoordinates(latitude: 9.024, longitude: 38.805),
          ),
        ],
      );

      final first = await service.getCurrentLocation();
      final second = await service.getCurrentLocation();
      final third = await service.getCurrentLocation();

      expect(first.status, LocationStatus.permissionDenied);
      expect(second.status, LocationStatus.timeout);
      expect(third.status, LocationStatus.success);
      expect(service.getCurrentLocationCalls, 3);
    });

    test('opens application settings', () async {
      final service = FakeLocationService();

      final result = await service.openAppSettings();

      expect(result, isTrue);
      expect(service.openAppSettingsCalls, 1);
    });

    test('can simulate failure to open application settings', () async {
      final service = FakeLocationService(appSettingsOpened: false);

      final result = await service.openAppSettings();

      expect(result, isFalse);
    });

    test('opens location settings', () async {
      final service = FakeLocationService();

      final result = await service.openLocationSettings();

      expect(result, isTrue);
      expect(service.openLocationSettingsCalls, 1);
    });

    test('can simulate failure to open location settings', () async {
      final service = FakeLocationService(locationSettingsOpened: false);

      final result = await service.openLocationSettings();

      expect(result, isFalse);
    });
  });
}

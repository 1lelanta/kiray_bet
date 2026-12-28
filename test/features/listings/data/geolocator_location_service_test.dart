import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:kiray_bet/features/listings/data/geolocator_location_service.dart';
import 'package:kiray_bet/features/listings/data/location_platform_adapter.dart';
import 'package:kiray_bet/features/listings/domain/location_result.dart';

import 'fake_location_platform_adapter.dart';

void main() {
  group('GeolocatorLocationService', () {
    test('returns coordinates when permission is already granted', () async {
      final adapter = FakeLocationPlatformAdapter();
      final service = GeolocatorLocationService(adapter: adapter);

      final result = await service.getCurrentLocation();

      expect(result.status, LocationStatus.success);
      expect(result.coordinates?.latitude, 8.995);
      expect(result.coordinates?.longitude, 38.789);
      expect(adapter.positionRequests, 1);
      expect(adapter.permissionRequests, 0);
    });

    test('requests permission when permission is denied', () async {
      final adapter = FakeLocationPlatformAdapter(
        currentPermission: DeviceLocationPermission.denied,
        requestedPermission: DeviceLocationPermission.whileInUse,
      );
      final service = GeolocatorLocationService(adapter: adapter);

      final result = await service.getCurrentLocation();

      expect(result.status, LocationStatus.success);
      expect(adapter.permissionRequests, 1);
      expect(adapter.positionRequests, 1);
    });

    test('returns permissionDenied when user denies permission', () async {
      final adapter = FakeLocationPlatformAdapter(
        currentPermission: DeviceLocationPermission.denied,
        requestedPermission: DeviceLocationPermission.denied,
      );
      final service = GeolocatorLocationService(adapter: adapter);

      final result = await service.getCurrentLocation();

      expect(result.status, LocationStatus.permissionDenied);
      expect(adapter.positionRequests, 0);
    });

    test(
      'returns permanentlyDenied without requesting permission again',
      () async {
        final adapter = FakeLocationPlatformAdapter(
          currentPermission: DeviceLocationPermission.deniedForever,
        );
        final service = GeolocatorLocationService(adapter: adapter);

        final result = await service.getCurrentLocation();

        expect(result.status, LocationStatus.permanentlyDenied);
        expect(adapter.permissionRequests, 0);
        expect(adapter.positionRequests, 0);
      },
    );

    test('returns serviceDisabled when device location is disabled', () async {
      final adapter = FakeLocationPlatformAdapter(serviceEnabled: false);
      final service = GeolocatorLocationService(adapter: adapter);

      final result = await service.getCurrentLocation();

      expect(result.status, LocationStatus.serviceDisabled);
      expect(adapter.permissionChecks, 0);
      expect(adapter.positionRequests, 0);
    });

    test('returns timeout when location request times out', () async {
      final adapter = FakeLocationPlatformAdapter(
        positionError: TimeoutException('Location timed out'),
      );
      final service = GeolocatorLocationService(adapter: adapter);

      final result = await service.getCurrentLocation();

      expect(result.status, LocationStatus.timeout);
    });

    test(
      'returns serviceDisabled when location service becomes disabled',
      () async {
        final adapter = FakeLocationPlatformAdapter(
          positionError: LocationServiceDisabledException(),
        );
        final service = GeolocatorLocationService(adapter: adapter);

        final result = await service.getCurrentLocation();

        expect(result.status, LocationStatus.serviceDisabled);
      },
    );

    test('returns error when an unexpected exception occurs', () async {
      final adapter = FakeLocationPlatformAdapter(
        positionError: Exception('Unexpected GPS failure'),
      );
      final service = GeolocatorLocationService(adapter: adapter);

      final result = await service.getCurrentLocation();

      expect(result.status, LocationStatus.error);
    });

    test('opens app settings through the adapter', () async {
      final adapter = FakeLocationPlatformAdapter();
      final service = GeolocatorLocationService(adapter: adapter);

      final opened = await service.openAppSettings();

      expect(opened, isTrue);
      expect(adapter.appSettingsRequests, 1);
    });

    test('opens location settings through the adapter', () async {
      final adapter = FakeLocationPlatformAdapter();
      final service = GeolocatorLocationService(adapter: adapter);

      final opened = await service.openLocationSettings();

      expect(opened, isTrue);
      expect(adapter.locationSettingsRequests, 1);
    });
  });
}

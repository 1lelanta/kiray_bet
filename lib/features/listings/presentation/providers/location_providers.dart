import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/geolocator_location_service.dart';
import '../../domain/location_service.dart';

/// Provides the device location service.
///
/// Tests can override this provider with FakeLocationService.
final locationServiceProvider = Provider<LocationService>((ref) {
  return GeolocatorLocationService();
});

/// Lets widget and integration tests exercise map controls without network tiles.
final mapTilesEnabledProvider = Provider<bool>((ref) => true);

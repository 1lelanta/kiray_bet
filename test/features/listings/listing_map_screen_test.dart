import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/features/listings/data/fake_location_service.dart';
import 'package:kiray_bet/features/listings/data/in_memory_listing_repository.dart';
import 'package:kiray_bet/features/listings/domain/location_coordinates.dart';
import 'package:kiray_bet/features/listings/domain/location_result.dart';
import 'package:kiray_bet/features/listings/presentation/listing_strings.dart';
import 'package:kiray_bet/features/listings/presentation/providers/listing_data_providers.dart';
import 'package:kiray_bet/features/listings/presentation/providers/location_providers.dart';
import 'package:kiray_bet/features/listings/presentation/screens/listing_map_screen.dart';
import 'package:kiray_bet/features/listings/presentation/widgets/listing_card.dart';

void main() {
  testWidgets('map shows available listings for the selected sub-city', (
    tester,
  ) async {
    final repository = InMemoryListingRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          listingRepositoryProvider.overrideWith((ref) => repository),
        ],
        child: MaterialApp(home: ListingMapScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('2 bedroom home in Bole Atlas'), findsOneWidget);
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yeka').last);
    await tester.pumpAndSettle();

    final visibleCards = tester.widgetList<ListingCard>(
      find.byType(ListingCard),
    );
    expect(visibleCards, isNotEmpty);
    expect(
      visibleCards.every((card) => card.listing.subCity == 'Yeka'),
      isTrue,
    );
    expect(find.text('2 bedroom home in Bole Atlas'), findsNothing);
    expect(find.text(ListingStrings.nearMe), findsOneWidget);
  });

  testWidgets(
    'map displays an empty state when the repository has no listings',
    (tester) async {
      final repository = InMemoryListingRepository(initialListings: const []);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            listingRepositoryProvider.overrideWith((ref) => repository),
          ],
          child: MaterialApp(home: ListingMapScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(ListingStrings.empty), findsOneWidget);
    },
  );

  testWidgets('map omits listings with invalid or placeholder coordinates', (
    tester,
  ) async {
    final validListing = demoListings.first;
    final invalidListings = [
      validListing,
      validListing.copyWith(id: 'invalid-coordinate', latitude: double.nan),
      validListing.copyWith(
        id: 'placeholder-coordinate',
        latitude: 0,
        longitude: 0,
      ),
    ];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          listingRepositoryProvider.overrideWith(
            (ref) =>
                InMemoryListingRepository(initialListings: invalidListings),
          ),
        ],
        child: const MaterialApp(home: ListingMapScreen()),
      ),
    );
    await tester.pumpAndSettle();

    final markerLayer = tester.widget<MarkerLayer>(find.byType(MarkerLayer));
    expect(markerLayer.markers, hasLength(1));
    expect(markerLayer.markers.single.point.latitude, validListing.latitude);
    expect(markerLayer.markers.single.point.longitude, validListing.longitude);
  });

  testWidgets('Near me focuses the map on the current location', (
    tester,
  ) async {
    final locationService = FakeLocationService(
      results: [
        LocationResult.success(
          LocationCoordinates(latitude: 9.01, longitude: 38.76),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          listingRepositoryProvider.overrideWith(
            (ref) => InMemoryListingRepository(),
          ),
          locationServiceProvider.overrideWith((ref) => locationService),
        ],
        child: MaterialApp(home: ListingMapScreen()),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.byType(FlutterMap), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('map-near-me-button')));
    await tester.pumpAndSettle();

    expect(locationService.getCurrentLocationCalls, 1);
    expect(find.byIcon(Icons.my_location), findsNWidgets(2));
  });

  testWidgets('Near me sorts listings by distance and shows distances', (
    tester,
  ) async {
    final locationService = FakeLocationService(
      results: [
        LocationResult.success(
          LocationCoordinates(latitude: 9.024, longitude: 38.805),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          listingRepositoryProvider.overrideWith(
            (ref) => InMemoryListingRepository(),
          ),
          locationServiceProvider.overrideWith((ref) => locationService),
        ],
        child: const MaterialApp(home: ListingMapScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('map-near-me-button')));
    await tester.pumpAndSettle();

    final firstCard = tester.widget<ListingCard>(
      find.byType(ListingCard).first,
    );
    expect(firstCard.listing.id, 'yeka-01');
    expect(firstCard.distanceKm, 0);
    expect(find.text(ListingStrings.distanceAway(0)), findsOneWidget);
  });

  testWidgets('manual map selection centers and sorts nearby listings', (
    tester,
  ) async {
    final mapController = MapController();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          listingRepositoryProvider.overrideWith(
            (ref) => InMemoryListingRepository(),
          ),
        ],
        child: MaterialApp(
          home: ListingMapScreen(mapController: mapController),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final initialCenter = mapController.camera.center;
    await tester.tap(find.byKey(const ValueKey('map-choose-location-button')));
    await tester.pumpAndSettle();
    expect(find.text(ListingStrings.tapMapToChooseLocation), findsOneWidget);

    await tester.tapAt(tester.getCenter(find.byType(FlutterMap)));
    await tester.pumpAndSettle();

    expect(find.text(ListingStrings.tapMapToChooseLocation), findsNothing);
    expect(find.textContaining('km away'), findsWidgets);
    expect(
      mapController.camera.center.latitude,
      isNot(closeTo(initialCenter.latitude, 0.0001)),
    );
  });

  testWidgets('selecting a sub-city recenters the map to its listings', (
    tester,
  ) async {
    final mapController = MapController();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          listingRepositoryProvider.overrideWith(
            (ref) => InMemoryListingRepository(),
          ),
        ],
        child: MaterialApp(
          home: ListingMapScreen(mapController: mapController),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yeka').last);
    await tester.pumpAndSettle();

    final yekaListings = demoListings
        .where((listing) => listing.subCity == 'Yeka')
        .toList();
    final expectedLatitude =
        yekaListings
            .map((listing) => listing.latitude)
            .reduce((a, b) => a + b) /
        yekaListings.length;
    final expectedLongitude =
        yekaListings
            .map((listing) => listing.longitude)
            .reduce((a, b) => a + b) /
        yekaListings.length;
    expect(
      mapController.camera.center.latitude,
      closeTo(expectedLatitude, 0.001),
    );
    expect(
      mapController.camera.center.longitude,
      closeTo(expectedLongitude, 0.001),
    );
  });

  testWidgets('Near me explains when location permission is denied', (
    tester,
  ) async {
    final locationService = FakeLocationService(
      results: [LocationResult.permissionDenied()],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          listingRepositoryProvider.overrideWith(
            (ref) => InMemoryListingRepository(),
          ),
          locationServiceProvider.overrideWith((ref) => locationService),
        ],
        child: MaterialApp(home: ListingMapScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('map-near-me-button')));
    await tester.pumpAndSettle();

    expect(find.text(ListingStrings.locationPermissionDenied), findsOneWidget);
    expect(locationService.getCurrentLocationCalls, 1);
  });

  testWidgets('permanently denied permission offers Open Settings', (
    tester,
  ) async {
    final locationService = FakeLocationService(
      results: [LocationResult.permanentlyDenied()],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          listingRepositoryProvider.overrideWith(
            (ref) => InMemoryListingRepository(),
          ),
          locationServiceProvider.overrideWith((ref) => locationService),
        ],
        child: MaterialApp(home: ListingMapScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('map-near-me-button')));
    await tester.pumpAndSettle();

    expect(
      find.text(ListingStrings.locationPermissionPermanentlyDenied),
      findsOneWidget,
    );
    expect(find.text('Open settings'), findsOneWidget);

    await tester.tap(find.text('Open settings'));
    await tester.pumpAndSettle();

    expect(locationService.openAppSettingsCalls, 1);
  });

  testWidgets('disabled location services offers location settings', (
    tester,
  ) async {
    final locationService = FakeLocationService(
      results: [LocationResult.serviceDisabled()],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          listingRepositoryProvider.overrideWith(
            (ref) => InMemoryListingRepository(),
          ),
          locationServiceProvider.overrideWith((ref) => locationService),
        ],
        child: MaterialApp(home: ListingMapScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('map-near-me-button')));
    await tester.pumpAndSettle();

    expect(find.text(ListingStrings.locationServicesDisabled), findsOneWidget);
    expect(find.text(ListingStrings.enableLocationServices), findsOneWidget);

    await tester.tap(find.text(ListingStrings.enableLocationServices));
    await tester.pumpAndSettle();

    expect(locationService.openLocationSettingsCalls, 1);
  });

  testWidgets('Near me explains when getting location times out', (
    tester,
  ) async {
    final locationService = FakeLocationService(
      results: [LocationResult.timeout()],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          listingRepositoryProvider.overrideWith(
            (ref) => InMemoryListingRepository(),
          ),
          locationServiceProvider.overrideWith((ref) => locationService),
        ],
        child: MaterialApp(home: ListingMapScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('map-near-me-button')));
    await tester.pumpAndSettle();

    expect(find.text(ListingStrings.locationTimeout), findsOneWidget);
  });
}

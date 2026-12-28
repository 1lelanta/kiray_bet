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

    expect(find.text('1 bedroom home in Kotebe'), findsOneWidget);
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

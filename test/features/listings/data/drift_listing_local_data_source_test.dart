import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/core/database/app_database.dart';
import 'package:kiray_bet/core/database/database_providers.dart';
import 'package:kiray_bet/features/listings/data/drift_listing_local_data_source.dart';
import 'package:kiray_bet/features/listings/domain/listing.dart';
import 'package:kiray_bet/features/listings/presentation/providers/listing_cache_providers.dart';

Listing _listing(
  String id, {
  String ownerId = 'owner-1',
  String title = 'Two bedroom flat',
  DateTime? updatedAt,
}) {
  return Listing(
    id: id,
    ownerId: ownerId,
    title: title,
    description: 'Near the main road',
    monthlyRentBirr: 25000,
    depositMonths: 2,
    bedrooms: 2,
    bathrooms: 1,
    areaSqm: 85.5,
    subCity: 'Bole',
    neighbourhood: 'Bole Atlas',
    address: 'Street 12',
    latitude: 8.995,
    longitude: 38.789,
    amenities: const ['Parking', 'Water'],
    photoUrls: const ['placeholder://photo-1'],
    status: ListingStatus.rented,
    createdAt: DateTime(2026, 12, 1, 9, 30, 15, 123),
    updatedAt: updatedAt ?? DateTime(2026, 12, 2, 8),
  );
}

void main() {
  group('DriftListingLocalDataSource', () {
    late AppDatabase database;
    late DriftListingLocalDataSource dataSource;

    setUp(() {
      database = AppDatabase(NativeDatabase.memory());
      dataSource = DriftListingLocalDataSource(
        database.cachedListingsDao,
        clock: () => DateTime(2026, 12, 21),
      );
    });

    tearDown(() async {
      await database.close();
    });

    test('returns an empty cache before anything is stored', () async {
      expect(await dataSource.getCachedListings(), isEmpty);
      expect(await dataSource.getCachedListingById('listing-1'), isNull);
    });

    test('stores and retrieves listings with every field intact', () async {
      final listing = _listing('listing-1');

      await dataSource.cacheListings([listing]);

      expect(await dataSource.getCachedListings(), [listing]);
      expect(await dataSource.getCachedListingById('listing-1'), listing);
    });

    test('returns the most recently updated listings first', () async {
      final older = _listing('older', updatedAt: DateTime(2026, 1, 1));
      final newer = _listing('newer', updatedAt: DateTime(2026, 6, 1));

      await dataSource.cacheListings([older, newer]);

      expect(await dataSource.getCachedListings(), [newer, older]);
    });

    test('cacheListings replaces listings from the previous refresh', () async {
      await dataSource.cacheListings([_listing('stale'), _listing('kept')]);

      await dataSource.cacheListings([_listing('kept'), _listing('new')]);

      final ids = (await dataSource.getCachedListings()).map((l) => l.id);
      expect(ids.toSet(), {'kept', 'new'});
    });

    test('upsertListing adds a listing and updates a cached copy', () async {
      await dataSource.upsertListing(_listing('listing-1', title: 'Old'));
      await dataSource.upsertListing(_listing('listing-2'));
      await dataSource.upsertListing(_listing('listing-1', title: 'New'));

      expect(await dataSource.getCachedListings(), hasLength(2));
      expect(
        (await dataSource.getCachedListingById('listing-1'))!.title,
        'New',
      );
    });

    test('filters cached listings by owner', () async {
      await dataSource.cacheListings([
        _listing('a', ownerId: 'owner-1'),
        _listing('b', ownerId: 'owner-2'),
        _listing('c', ownerId: 'owner-2'),
      ]);

      final ids = (await dataSource.getCachedListingsByOwner('owner-2'))
          .map((l) => l.id);
      expect(ids.toSet(), {'b', 'c'});
    });

    test('removeListing and clear empty the cache', () async {
      await dataSource.cacheListings([_listing('a'), _listing('b')]);

      await dataSource.removeListing('a');
      expect((await dataSource.getCachedListings()).map((l) => l.id), ['b']);

      await dataSource.clear();
      expect(await dataSource.getCachedListings(), isEmpty);
    });

    test('records when each listing was cached', () async {
      await dataSource.upsertListing(_listing('listing-1'));

      final row = await database.cachedListingsDao.getById('listing-1');
      expect(row!.cachedAt, DateTime(2026, 12, 21));
    });
  });

  group('DriftListingLocalDataSource persistence', () {
    late Directory directory;
    late File file;

    setUp(() {
      directory = Directory.systemTemp.createTempSync('kiray_bet_cache');
      file = File('${directory.path}/${AppDatabase.fileName}');
    });

    tearDown(() {
      directory.deleteSync(recursive: true);
    });

    test(
      'cached listings survive closing and reopening the database',
      () async {
        final listing = _listing('listing-1');
        final first = AppDatabase(NativeDatabase(file));
        await DriftListingLocalDataSource(first.cachedListingsDao)
            .cacheListings([listing]);
        await first.close();

        final reopened = AppDatabase(NativeDatabase(file));
        addTearDown(reopened.close);
        final dataSource = DriftListingLocalDataSource(
          reopened.cachedListingsDao,
        );

        expect(await dataSource.getCachedListings(), [listing]);
        expect(await dataSource.getCachedListingsByOwner('owner-1'), [listing]);
      },
    );
  });

  test('listingLocalDataSourceProvider uses the app database', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final container = ProviderContainer(overrides: databaseOverrides(database));
    addTearDown(container.dispose);

    final dataSource = container.read(listingLocalDataSourceProvider);
    await dataSource.upsertListing(_listing('listing-1'));

    expect(dataSource, isA<DriftListingLocalDataSource>());
    expect(await database.cachedListingsDao.getById('listing-1'), isNotNull);
  });
}

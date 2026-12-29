import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/features/listings/data/cached_listing_repository.dart';
import 'package:kiray_bet/features/listings/data/in_memory_listing_repository.dart';
import 'package:kiray_bet/features/listings/domain/listing.dart';

import '../fake_listing_local_data_source.dart';

import 'package:kiray_bet/features/listings/data/listing_local_data_source.dart';

/// A remote source that can be switched off.
class _FlakyRemote extends InMemoryListingRepository {
  _FlakyRemote({super.initialListings});

  bool offline = false;

  void _check() {
    if (offline) throw Exception('network unreachable');
  }

  @override
  Future<List<Listing>> getAllListings() async {
    _check();
    return super.getAllListings();
  }

  @override
  Future<Listing?> getListingById(String id) async {
    _check();
    return super.getListingById(id);
  }

  @override
  Future<List<Listing>> getListingsByOwner(String ownerId) async {
    _check();
    return super.getListingsByOwner(ownerId);
  }

  @override
  Future<void> addListing(Listing listing) async {
    _check();
    return super.addListing(listing);
  }

  @override
  Future<void> updateListing(Listing listing) async {
    _check();
    return super.updateListing(listing);
  }

  @override
  Future<Listing> updateListingStatus(
    String listingId,
    ListingStatus status,
  ) async {
    _check();
    return super.updateListingStatus(listingId, status);
  }
}

/// A cache that always fails.
class _BrokenCache implements ListingLocalDataSource {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw Exception('disk full');
}

void main() {
  late _FlakyRemote remote;
  late FakeListingLocalDataSource cache;
  late List<bool> reads;
  late CachedListingRepository repository;

  final seeded = demoListings.take(5).toList();

  setUp(() {
    remote = _FlakyRemote(initialListings: seeded);
    cache = FakeListingLocalDataSource();
    reads = [];
    repository = CachedListingRepository(
      remote: remote,
      cache: cache,
      onRead: reads.add,
    );
  });

  group('while online', () {
    test('returns the remote listings and refreshes the cache', () async {
      final all = await repository.getAllListings();

      expect(all, hasLength(5));
      expect(await cache.getCachedListings(), hasLength(5));
      expect(reads, [false]);
    });

    test(
      'removes listings from the cache that the remote no longer has',
      () async {
        await repository.getAllListings();

        remote = _FlakyRemote(initialListings: seeded.take(2).toList());
        repository = CachedListingRepository(remote: remote, cache: cache);
        await repository.getAllListings();

        expect(await cache.getCachedListings(), hasLength(2));
      },
    );

    test('caches a listing that was read by ID', () async {
      final id = seeded.first.id;

      expect(await repository.getListingById(id), seeded.first);
      expect(await cache.getCachedListingById(id), seeded.first);
    });

    test('a missing listing is null and reports a live read', () async {
      expect(await repository.getListingById('missing'), isNull);
      expect(reads, [false]);
    });

    test('writes go to the remote and then to the cache', () async {
      final created = seeded.first.copyWith(id: 'created');

      await repository.addListing(created);

      expect(await remote.getListingById('created'), created);
      expect(await cache.getCachedListingById('created'), created);

      await repository.updateListing(created.copyWith(title: 'Changed'));

      expect((await cache.getCachedListingById('created'))?.title, 'Changed');

      final hidden = await repository.updateListingStatus(
        'created',
        ListingStatus.hidden,
      );

      expect(
        (await cache.getCachedListingById('created'))?.status,
        hidden.status,
      );
    });
  });

  group('while offline', () {
    test('serves the cached listings and says so', () async {
      await repository.getAllListings();
      remote.offline = true;

      final all = await repository.getAllListings();

      expect(all, hasLength(5));
      expect(reads, [false, true]);
    });

    test('rethrows the error when nothing is cached', () async {
      remote.offline = true;

      await expectLater(repository.getAllListings(), throwsException);
      expect(reads, isEmpty);
    });

    test('serves a cached listing by ID', () async {
      final id = seeded.first.id;
      await repository.getListingById(id);
      remote.offline = true;

      expect(await repository.getListingById(id), seeded.first);
      expect(reads.last, isTrue);
    });

    test('rethrows when the listing was never cached', () async {
      await repository.getAllListings();
      remote.offline = true;

      await expectLater(repository.getListingById('missing'), throwsException);
    });

    test('serves the cached listings of one owner', () async {
      await repository.getAllListings();
      remote.offline = true;

      final owner = seeded.first.ownerId;
      final mine = await repository.getListingsByOwner(owner);

      expect(mine, isNotEmpty);
      expect(mine.every((item) => item.ownerId == owner), isTrue);
      expect(reads.last, isTrue);
    });

    test('a failed write is rethrown and does not change the cache', () async {
      await repository.getAllListings();
      remote.offline = true;

      await expectLater(
        repository.addListing(seeded.first.copyWith(id: 'new')),
        throwsException,
      );
      expect(await cache.getCachedListingById('new'), isNull);
    });
  });

  group('with a broken cache', () {
    setUp(() {
      repository = CachedListingRepository(
        remote: remote,
        cache: _BrokenCache(),
        onRead: reads.add,
      );
    });

    test('reads still work', () async {
      expect(await repository.getAllListings(), hasLength(5));
      expect(await repository.getListingById(seeded.first.id), seeded.first);
    });

    test('writes still work', () async {
      await repository.addListing(seeded.first.copyWith(id: 'created'));

      expect(await remote.getListingById('created'), isNotNull);
    });

    test('offline reads fail with the original error', () async {
      remote.offline = true;

      await expectLater(repository.getAllListings(), throwsException);
    });
  });
}

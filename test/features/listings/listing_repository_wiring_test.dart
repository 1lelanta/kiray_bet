import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/core/firebase/firebase_providers.dart';
import 'package:kiray_bet/core/state/served_from_cache_provider.dart';
import 'package:kiray_bet/features/listings/data/cached_listing_repository.dart';
import 'package:kiray_bet/features/listings/data/in_memory_listing_repository.dart';
import 'package:kiray_bet/features/listings/data/listing_seeder.dart';
import 'package:kiray_bet/features/listings/presentation/providers/listing_data_providers.dart';
import 'package:kiray_bet/features/listings/presentation/providers/listing_providers.dart';
import 'package:kiray_bet/features/listings/presentation/providers/listing_cache_providers.dart';

import 'fake_listing_local_data_source.dart';

void main() {
  test('without Firebase the listings are kept in memory', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(
      container.read(listingRepositoryProvider),
      isA<InMemoryListingRepository>(),
    );
  });

  test('with Firestore the listings use the cached remote repository', () {
    final container = ProviderContainer(
      overrides: [
        firestoreProvider.overrideWithValue(FakeFirebaseFirestore()),
        listingLocalDataSourceProvider.overrideWithValue(
          FakeListingLocalDataSource(),
        ),
      ],
    );
    addTearDown(container.dispose);

    expect(
      container.read(listingRepositoryProvider),
      isA<CachedListingRepository>(),
    );
  });

  test('the screens receive the listings stored in Firestore', () async {
    final firestore = FakeFirebaseFirestore();
    await seedListingsIfEmpty(firestore, demoListings);

    final container = ProviderContainer(
      overrides: [
        firestoreProvider.overrideWithValue(firestore),
        listingLocalDataSourceProvider.overrideWithValue(
          FakeListingLocalDataSource(),
        ),
      ],
    );
    addTearDown(container.dispose);

    final all = await container.read(allListingsProvider.future);

    expect(all, hasLength(demoListings.length));
    expect(container.read(servedFromCacheProvider), isFalse);
  });
}

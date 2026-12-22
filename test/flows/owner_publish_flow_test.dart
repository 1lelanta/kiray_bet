import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/core/constants/demo_ids.dart';
import 'package:kiray_bet/core/database/app_database.dart';
import 'package:kiray_bet/core/database/database_providers.dart';
import 'package:kiray_bet/core/firebase/firebase_providers.dart';
import 'package:kiray_bet/core/state/served_from_cache_provider.dart';
import 'package:kiray_bet/features/authentication/presentation/providers/authentication_providers.dart';
import 'package:kiray_bet/features/listings/data/in_memory_listing_repository.dart';
import 'package:kiray_bet/features/listings/domain/listing.dart';
import 'package:kiray_bet/features/listings/presentation/providers/listing_data_providers.dart';
import 'package:kiray_bet/features/listings/presentation/providers/listing_providers.dart';

import 'support/switchable_firestore.dart';

void main() {
  test('a published listing is browsable and still readable offline', () async {
    final firestore = SwitchableFirestore();
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);

    ProviderContainer launch() {
      final container = ProviderContainer(
        overrides: [
          firestoreProvider.overrideWithValue(firestore),
          appDatabaseProvider.overrideWithValue(database),
        ],
      );
      addTearDown(container.dispose);
      return container;
    }

    // The owner publishes a listing.
    final owner = launch();
    await owner.read(currentUserProvider.future);
    await owner
        .read(currentUserProvider.notifier)
        .signIn(email: 'owner@kiray.demo', password: 'Demo1234');

    final listing = demoListings.first.copyWith(
      id: 'flow-home-1',
      ownerId: DemoIds.owner,
      title: 'Flow test home',
    );

    await owner.read(listingRepositoryProvider).addListing(listing);

    // It shows up on Browse and under My listings.
    final browse = await owner.read(allListingsProvider.future);
    final mine = await owner.read(currentOwnerListingsProvider.future);

    expect(browse.map((item) => item.id), contains('flow-home-1'));
    expect(mine.map((item) => item.id), ['flow-home-1']);

    // Later the phone has no connection: a new launch reads the saved copy.
    firestore.offline = true;

    final offline = launch();
    final saved = await offline
        .read(listingRepositoryProvider)
        .getListingById('flow-home-1');

    expect(saved?.title, 'Flow test home');
    expect(offline.read(servedFromCacheProvider), isTrue);
  });

  test('a listing that is hidden by an admin disappears from Browse', () async {
    final firestore = SwitchableFirestore();
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);

    final container = ProviderContainer(
      overrides: [
        firestoreProvider.overrideWithValue(firestore),
        appDatabaseProvider.overrideWithValue(database),
      ],
    );
    addTearDown(container.dispose);

    final repository = container.read(listingRepositoryProvider);
    await repository.addListing(demoListings.first.copyWith(id: 'flow-home-2'));

    expect(
      (await container.read(filteredListingsProvider.future)).map((l) => l.id),
      contains('flow-home-2'),
    );

    await repository.updateListingStatus('flow-home-2', ListingStatus.hidden);

    container.invalidate(allListingsProvider);

    expect(
      (await container.read(filteredListingsProvider.future)).map((l) => l.id),
      isNot(contains('flow-home-2')),
    );
  });
}

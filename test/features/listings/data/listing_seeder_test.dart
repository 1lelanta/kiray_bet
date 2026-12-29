import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/features/listings/data/firestore_listing_repository.dart';
import 'package:kiray_bet/features/listings/data/in_memory_listing_repository.dart';
import 'package:kiray_bet/features/listings/data/listing_seeder.dart';

void main() {
  test('fills an empty collection with the sample listings', () async {
    final firestore = FakeFirebaseFirestore();

    final count = await seedListingsIfEmpty(firestore, demoListings);

    expect(count, demoListings.length);
    expect(
      await FirestoreListingRepository(firestore).getAllListings(),
      hasLength(demoListings.length),
    );
  });

  test('does nothing when the collection already has listings', () async {
    final firestore = FakeFirebaseFirestore();
    final repository = FirestoreListingRepository(firestore);
    await repository.addListing(demoListings.first);

    final count = await seedListingsIfEmpty(firestore, demoListings);

    expect(count, 0);
    expect(await repository.getAllListings(), hasLength(1));
  });

  test('gives every seeded listing to the given owner', () async {
    final firestore = FakeFirebaseFirestore();

    await seedListingsIfEmpty(
      firestore,
      demoListings,
      ownerId: 'firebase-uid-7',
    );

    final seeded = await FirestoreListingRepository(firestore).getAllListings();

    expect(seeded, hasLength(demoListings.length));
    expect(
      seeded.every((listing) => listing.ownerId == 'firebase-uid-7'),
      isTrue,
    );
  });

  test('keeps the demo owner when no owner is given', () async {
    final firestore = FakeFirebaseFirestore();

    await seedListingsIfEmpty(firestore, demoListings, ownerId: '');

    final seeded = await FirestoreListingRepository(firestore).getAllListings();

    expect(
      seeded.map((listing) => listing.ownerId).toSet(),
      demoListings.map((listing) => listing.ownerId).toSet(),
    );
  });
}

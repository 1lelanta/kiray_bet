import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/core/constants/demo_ids.dart';
import 'package:kiray_bet/features/listings/data/firestore_listing_repository.dart';
import 'package:kiray_bet/features/listings/data/in_memory_listing_repository.dart';
import 'package:kiray_bet/features/listings/data/listing_firestore_mapper.dart';
import 'package:kiray_bet/features/listings/domain/listing.dart';

import 'listing_firestore_mapper_test.dart' show expectSameListing;

void main() {
  late FakeFirebaseFirestore firestore;
  late FirestoreListingRepository repository;

  final listing = demoListings.first;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    repository = FirestoreListingRepository(
      firestore,
      clock: () => DateTime.utc(2026, 12, 10, 9),
    );
  });

  test('has no listings at first', () async {
    expect(await repository.getAllListings(), isEmpty);
    expect(await repository.getListingById('missing'), isNull);
  });

  test('adds a listing and reads it back', () async {
    await repository.addListing(listing);

    expectSameListing((await repository.getListingById(listing.id))!, listing);
    expect(await repository.getAllListings(), hasLength(1));
  });

  test('stores the listing as a document with the listing ID', () async {
    await repository.addListing(listing);

    final document = await firestore
        .collection(listingsCollection)
        .doc(listing.id)
        .get();

    expect(document.exists, isTrue);
    expect(document.data()?['ownerId'], listing.ownerId);
  });

  test('refuses to add a listing twice', () async {
    await repository.addListing(listing);

    await expectLater(
      repository.addListing(listing),
      throwsA(isA<StateError>()),
    );
  });

  test('lists the newest listing first', () async {
    final older = listing.copyWith(id: 'older', createdAt: DateTime.utc(2025));
    final newer = listing.copyWith(id: 'newer', createdAt: DateTime.utc(2026));

    await repository.addListing(older);
    await repository.addListing(newer);

    final ids = (await repository.getAllListings()).map((item) => item.id);

    expect(ids, ['newer', 'older']);
  });

  test('lists only the listings of one owner', () async {
    await repository.addListing(
      listing.copyWith(id: 'a', ownerId: DemoIds.owner),
    );
    await repository.addListing(
      listing.copyWith(id: 'b', ownerId: 'other-owner'),
    );

    final mine = await repository.getListingsByOwner(DemoIds.owner);

    expect(mine.map((item) => item.id), ['a']);
  });

  test('updates a listing', () async {
    await repository.addListing(listing);

    await repository.updateListing(listing.copyWith(title: 'New title'));

    expect((await repository.getListingById(listing.id))?.title, 'New title');
  });

  test('refuses to update a listing that does not exist', () async {
    await expectLater(
      repository.updateListing(listing),
      throwsA(isA<StateError>()),
    );
  });

  test('changes the status and the update time', () async {
    await repository.addListing(listing);

    final updated = await repository.updateListingStatus(
      listing.id,
      ListingStatus.rented,
    );

    expect(updated.status, ListingStatus.rented);
    expect(updated.updatedAt, DateTime.utc(2026, 12, 10, 9));

    final stored = await repository.getListingById(listing.id);

    expect(stored?.status, ListingStatus.rented);
    expect(
      stored?.updatedAt.isAtSameMomentAs(DateTime.utc(2026, 12, 10, 9)),
      isTrue,
    );
  });

  test('refuses to change the status of a missing listing', () async {
    await expectLater(
      repository.updateListingStatus('missing', ListingStatus.hidden),
      throwsA(isA<StateError>()),
    );
  });

  test('skips a damaged document instead of failing', () async {
    await repository.addListing(listing);
    await firestore.collection(listingsCollection).doc('broken').set({
      'title': 'No other fields',
    });

    final all = await repository.getAllListings();

    expect(all.map((item) => item.id), [listing.id]);
  });
}

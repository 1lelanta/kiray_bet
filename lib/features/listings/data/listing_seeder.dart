import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/listing.dart';
import 'listing_firestore_mapper.dart';

/// Copies [listings] into the Firestore `listings` collection, but only when
/// the collection is empty. Returns how many listings were written.
///
/// Used once, in a debug run with `--dart-define=SEED_FIRESTORE=true`, to fill
/// a new Firebase project with the sample listings.
///
/// When [ownerId] is given, every seeded listing belongs to that user, so the
/// owner account can edit them under the security rules.
Future<int> seedListingsIfEmpty(
  FirebaseFirestore firestore,
  List<Listing> listings, {
  String? ownerId,
}) async {
  final collection = firestore.collection(listingsCollection);

  if ((await collection.limit(1).get()).docs.isNotEmpty) return 0;

  final batch = firestore.batch();

  for (final listing in listings) {
    final owned = (ownerId == null || ownerId.isEmpty)
        ? listing
        : listing.copyWith(ownerId: ownerId);

    batch.set(collection.doc(listing.id), listingToFirestore(owned));
  }

  await batch.commit();

  return listings.length;
}

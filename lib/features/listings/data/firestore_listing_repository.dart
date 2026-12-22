import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../domain/listing.dart';
import '../domain/listing_repository.dart';
import 'listing_firestore_mapper.dart';

/// [ListingRepository] on the Cloud Firestore `listings` collection.
///
/// Errors from Firestore (for example no connection) are not caught here: the
/// caller decides what to show. Rule violations that the in-memory repository
/// reports as a [StateError] (duplicate or unknown listing) are reported the
/// same way.
class FirestoreListingRepository implements ListingRepository {
  FirestoreListingRepository(
    FirebaseFirestore firestore, {
    DateTime Function()? clock,
  }) : _firestore = firestore,
       _clock = clock ?? DateTime.now;

  final FirebaseFirestore _firestore;
  final DateTime Function() _clock;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection(listingsCollection);

  @override
  Future<List<Listing>> getAllListings() async {
    final snapshot = await _collection.get();

    return List.unmodifiable(_read(snapshot.docs));
  }

  @override
  Future<Listing?> getListingById(String id) async {
    final snapshot = await _collection.doc(id).get();
    final data = snapshot.data();

    if (!snapshot.exists || data == null) return null;

    return listingFromFirestore(snapshot.id, data);
  }

  @override
  Future<List<Listing>> getListingsByOwner(String ownerId) async {
    final snapshot = await _collection
        .where('ownerId', isEqualTo: ownerId)
        .get();

    return List.unmodifiable(_read(snapshot.docs));
  }

  @override
  Future<void> addListing(Listing listing) async {
    final document = _collection.doc(listing.id);

    if ((await document.get()).exists) {
      throw StateError('A listing with ID ${listing.id} already exists.');
    }

    await document.set(listingToFirestore(listing));
  }

  @override
  Future<void> updateListing(Listing listing) async {
    final document = _collection.doc(listing.id);

    if (!(await document.get()).exists) {
      throw StateError('Listing ${listing.id} was not found.');
    }

    await document.set(listingToFirestore(listing));
  }

  @override
  Future<Listing> updateListingStatus(
    String listingId,
    ListingStatus status,
  ) async {
    final document = _collection.doc(listingId);
    final snapshot = await document.get();
    final data = snapshot.data();

    if (!snapshot.exists || data == null) {
      throw StateError('Listing $listingId was not found.');
    }

    final now = _clock();

    await document.update({
      'status': status.name,
      'updatedAt': Timestamp.fromDate(now),
    });

    return listingFromFirestore(
      snapshot.id,
      data,
    ).copyWith(status: status, updatedAt: now);
  }

  /// Newest first. A document that cannot be read is skipped, so one damaged
  /// listing does not hide all the others.
  List<Listing> _read(List<QueryDocumentSnapshot<Map<String, dynamic>>> docs) {
    final listings = <Listing>[];

    for (final doc in docs) {
      try {
        listings.add(listingFromFirestore(doc.id, doc.data()));
      } on FormatException catch (error) {
        debugPrint('Skipping an unreadable listing: ${error.message}');
      }
    }

    listings.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return listings;
  }
}

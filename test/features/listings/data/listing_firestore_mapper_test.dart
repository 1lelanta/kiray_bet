import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/features/listings/data/in_memory_listing_repository.dart';
import 'package:kiray_bet/features/listings/data/listing_firestore_mapper.dart';
import 'package:kiray_bet/features/listings/domain/listing.dart';

/// Firestore returns dates as local times, so compare the moments, not the
/// `DateTime` objects.
void expectSameListing(Listing actual, Listing expected) {
  expect(actual.createdAt.isAtSameMomentAs(expected.createdAt), isTrue);
  expect(actual.updatedAt.isAtSameMomentAs(expected.updatedAt), isTrue);
  expect(
    actual.copyWith(
      createdAt: expected.createdAt,
      updatedAt: expected.updatedAt,
    ),
    expected,
  );
}

void main() {
  final listing = demoListings.first;

  test('a listing survives the round trip through a Firestore document', () {
    final document = listingToFirestore(listing);

    expectSameListing(
      listingFromFirestore(listing.id, {...document}),
      listing,
    );
  });

  test('every seeded listing survives the round trip', () {
    for (final item in demoListings) {
      expectSameListing(
        listingFromFirestore(item.id, listingToFirestore(item)),
        item,
      );
    }
  });

  test('dates are stored as Firestore timestamps', () {
    final document = listingToFirestore(listing);

    expect(document['createdAt'], isA<Timestamp>());
    expect(document['updatedAt'], isA<Timestamp>());
    expect(document['status'], listing.status.name);
  });

  test('whole-number areas stored as integers are read as doubles', () {
    final document = {...listingToFirestore(listing), 'areaSqm': 88};

    expect(listingFromFirestore(listing.id, document).areaSqm, 88.0);
  });

  test('a missing optional list becomes empty', () {
    final document = {...listingToFirestore(listing)}..remove('photoUrls');

    expect(listingFromFirestore(listing.id, document).photoUrls, isEmpty);
  });

  test('rejects a missing required field', () {
    final document = {...listingToFirestore(listing)}..remove('title');

    expect(
      () => listingFromFirestore(listing.id, document),
      throwsFormatException,
    );
  });

  test('rejects fields of the wrong type', () {
    expect(
      () => listingFromFirestore(listing.id, {
        ...listingToFirestore(listing),
        'monthlyRentBirr': 'cheap',
      }),
      throwsFormatException,
    );
    expect(
      () => listingFromFirestore(listing.id, {
        ...listingToFirestore(listing),
        'createdAt': '2026-12-01',
      }),
      throwsFormatException,
    );
  });

  test('rejects an unknown status', () {
    expect(
      () => listingFromFirestore(listing.id, {
        ...listingToFirestore(listing),
        'status': 'sold',
      }),
      throwsFormatException,
    );
  });
}

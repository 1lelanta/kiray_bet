import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/listing.dart';

/// Name of the Firestore collection that holds the listings.
const listingsCollection = 'listings';

/// The Firestore document for [listing]. The document ID is `listing.id`.
Map<String, Object?> listingToFirestore(Listing listing) => {
  'ownerId': listing.ownerId,
  'title': listing.title,
  'description': listing.description,
  'monthlyRentBirr': listing.monthlyRentBirr,
  'depositMonths': listing.depositMonths,
  'bedrooms': listing.bedrooms,
  'bathrooms': listing.bathrooms,
  'areaSqm': listing.areaSqm,
  'subCity': listing.subCity,
  'neighbourhood': listing.neighbourhood,
  'address': listing.address,
  'latitude': listing.latitude,
  'longitude': listing.longitude,
  'amenities': listing.amenities,
  'photoUrls': listing.photoUrls,
  'status': listing.status.name,
  'createdAt': Timestamp.fromDate(listing.createdAt),
  'updatedAt': Timestamp.fromDate(listing.updatedAt),
};

/// Reads a listing from a Firestore document. Throws a [FormatException] when
/// a field is missing or has the wrong type.
Listing listingFromFirestore(String id, Map<String, dynamic> data) {
  String text(String key) {
    final value = data[key];
    if (value is String) return value;
    throw FormatException('Listing $id: field "$key" must be text.');
  }

  num number(String key) {
    final value = data[key];
    if (value is num) return value;
    throw FormatException('Listing $id: field "$key" must be a number.');
  }

  List<String> texts(String key) {
    final value = data[key];
    if (value == null) return const <String>[];
    if (value is List) return value.whereType<String>().toList();
    throw FormatException('Listing $id: field "$key" must be a list.');
  }

  DateTime moment(String key) {
    final value = data[key];
    if (value is Timestamp) return value.toDate();
    throw FormatException('Listing $id: field "$key" must be a timestamp.');
  }

  final statusName = text('status');
  final status = ListingStatus.values.where((s) => s.name == statusName);

  if (status.isEmpty) {
    throw FormatException('Listing $id: unknown status "$statusName".');
  }

  return Listing(
    id: id,
    ownerId: text('ownerId'),
    title: text('title'),
    description: text('description'),
    monthlyRentBirr: number('monthlyRentBirr').toInt(),
    depositMonths: number('depositMonths').toInt(),
    bedrooms: number('bedrooms').toInt(),
    bathrooms: number('bathrooms').toInt(),
    areaSqm: number('areaSqm').toDouble(),
    subCity: text('subCity'),
    neighbourhood: text('neighbourhood'),
    address: text('address'),
    latitude: number('latitude').toDouble(),
    longitude: number('longitude').toDouble(),
    amenities: texts('amenities'),
    photoUrls: texts('photoUrls'),
    status: status.first,
    createdAt: moment('createdAt'),
    updatedAt: moment('updatedAt'),
  );
}

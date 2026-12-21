import 'package:drift/drift.dart';

/// Listings cached from the remote source for offline browsing.
///
/// The full [Listing] is stored as JSON in [payload]; [ownerId] and
/// [updatedAt] are kept as columns so they can be queried directly.
@DataClassName('CachedListingRow')
class CachedListings extends Table {
  TextColumn get id => text()();
  TextColumn get ownerId => text()();
  TextColumn get payload => text()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get cachedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Listings a user has saved. The composite key keeps each user's
/// favourites separate and prevents duplicates.
@DataClassName('FavoriteRow')
class Favorites extends Table {
  TextColumn get userId => text()();
  TextColumn get listingId => text()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {userId, listingId};
}

/// One unfinished listing draft per owner, stored as JSON in [payload].
@DataClassName('ListingDraftRow')
class ListingDrafts extends Table {
  TextColumn get ownerId => text()();
  TextColumn get payload => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {ownerId};
}

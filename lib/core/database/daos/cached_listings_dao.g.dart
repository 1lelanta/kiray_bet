// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cached_listings_dao.dart';

// ignore_for_file: type=lint
mixin _$CachedListingsDaoMixin on DatabaseAccessor<AppDatabase> {
  $CachedListingsTable get cachedListings => attachedDatabase.cachedListings;
  CachedListingsDaoManager get managers => CachedListingsDaoManager(this);
}

class CachedListingsDaoManager {
  final _$CachedListingsDaoMixin _db;
  CachedListingsDaoManager(this._db);
  $$CachedListingsTableTableManager get cachedListings =>
      $$CachedListingsTableTableManager(
        _db.attachedDatabase,
        _db.cachedListings,
      );
}

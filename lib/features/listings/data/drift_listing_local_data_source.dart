import 'dart:convert';

import '../../../core/database/app_database.dart';
import '../../../core/database/daos/cached_listings_dao.dart';
import '../domain/listing.dart';
import 'listing_local_data_source.dart';

/// [ListingLocalDataSource] backed by the `cached_listings` Drift table.
///
/// Each listing is stored as JSON using the existing `Listing.toJson`, so
/// the cache always matches the domain model.
class DriftListingLocalDataSource implements ListingLocalDataSource {
  DriftListingLocalDataSource(this._dao, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final CachedListingsDao _dao;
  final DateTime Function() _clock;

  @override
  Future<void> cacheListings(List<Listing> listings) {
    final cachedAt = _clock();
    return _dao.replaceAll([
      for (final listing in listings) _toRow(listing, cachedAt),
    ]);
  }

  @override
  Future<void> upsertListing(Listing listing) {
    return _dao.upsert(_toRow(listing, _clock()));
  }

  @override
  Future<List<Listing>> getCachedListings() async {
    return _fromRows(await _dao.getAll());
  }

  @override
  Future<Listing?> getCachedListingById(String id) async {
    final row = await _dao.getById(id);
    return row == null ? null : _fromRow(row);
  }

  @override
  Future<List<Listing>> getCachedListingsByOwner(String ownerId) async {
    return _fromRows(await _dao.getByOwner(ownerId));
  }

  @override
  Future<void> removeListing(String id) => _dao.deleteById(id);

  @override
  Future<void> clear() => _dao.clear();

  CachedListingsCompanion _toRow(Listing listing, DateTime cachedAt) {
    return CachedListingsCompanion.insert(
      id: listing.id,
      ownerId: listing.ownerId,
      payload: jsonEncode(listing.toJson()),
      updatedAt: listing.updatedAt,
      cachedAt: cachedAt,
    );
  }

  Listing _fromRow(CachedListingRow row) {
    return Listing.fromJson(jsonDecode(row.payload) as Map<String, dynamic>);
  }

  List<Listing> _fromRows(List<CachedListingRow> rows) {
    return List.unmodifiable(rows.map(_fromRow));
  }
}

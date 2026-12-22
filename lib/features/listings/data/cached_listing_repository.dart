import '../domain/listing.dart';
import '../domain/listing_repository.dart';
import 'listing_local_data_source.dart';

/// Reads listings from a remote repository and keeps a local copy.
///
/// * A successful read refreshes the cache (write-through).
/// * When the remote source fails, the cached copy is served instead, and
///   [onRead] is told that the data came from the cache so the screens can
///   show an offline banner. With nothing cached the original error is
///   rethrown.
/// * Writes go to the remote source only, and the cache is updated after they
///   succeed. A write that fails is rethrown and leaves the cache untouched.
/// * A cache that fails never breaks a read or a write.
class CachedListingRepository implements ListingRepository {
  CachedListingRepository({
    required ListingRepository remote,
    required ListingLocalDataSource cache,
    void Function(bool servedFromCache)? onRead,
  }) : this._(remote, cache, onRead);

  CachedListingRepository._(this._remote, this._cache, this._onRead);

  final ListingRepository _remote;
  final ListingLocalDataSource _cache;
  final void Function(bool servedFromCache)? _onRead;

  @override
  Future<List<Listing>> getAllListings() async {
    try {
      final listings = await _remote.getAllListings();
      await _tryCache(() => _cache.cacheListings(listings));
      _onRead?.call(false);
      return listings;
    } catch (error) {
      final cached = await _readCache(_cache.getCachedListings);
      if (cached == null || cached.isEmpty) rethrow;
      _onRead?.call(true);
      return cached;
    }
  }

  @override
  Future<Listing?> getListingById(String id) async {
    try {
      final listing = await _remote.getListingById(id);
      if (listing != null) await _tryCache(() => _cache.upsertListing(listing));
      _onRead?.call(false);
      return listing;
    } catch (error) {
      final cached = await _readCache(() => _cache.getCachedListingById(id));
      if (cached == null) rethrow;
      _onRead?.call(true);
      return cached;
    }
  }

  @override
  Future<List<Listing>> getListingsByOwner(String ownerId) async {
    try {
      final listings = await _remote.getListingsByOwner(ownerId);
      for (final listing in listings) {
        await _tryCache(() => _cache.upsertListing(listing));
      }
      _onRead?.call(false);
      return listings;
    } catch (error) {
      final cached = await _readCache(
        () => _cache.getCachedListingsByOwner(ownerId),
      );
      if (cached == null || cached.isEmpty) rethrow;
      _onRead?.call(true);
      return cached;
    }
  }

  @override
  Future<void> addListing(Listing listing) async {
    await _remote.addListing(listing);
    await _tryCache(() => _cache.upsertListing(listing));
  }

  @override
  Future<void> updateListing(Listing listing) async {
    await _remote.updateListing(listing);
    await _tryCache(() => _cache.upsertListing(listing));
  }

  @override
  Future<Listing> updateListingStatus(
    String listingId,
    ListingStatus status,
  ) async {
    final updated = await _remote.updateListingStatus(listingId, status);
    await _tryCache(() => _cache.upsertListing(updated));
    return updated;
  }

  Future<void> _tryCache(Future<void> Function() action) async {
    try {
      await action();
    } catch (_) {
      // The cache is an optimisation; losing a write to it is harmless.
    }
  }

  Future<T?> _readCache<T>(Future<T?> Function() read) async {
    try {
      return await read();
    } catch (_) {
      return null;
    }
  }
}

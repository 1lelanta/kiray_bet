import '../domain/listing.dart';

/// Local (offline) cache of listings.
///
/// A cached listing repository can read from the remote source, store the
/// result here, and fall back to these methods when the remote source
/// fails. Writes can be mirrored here with [upsertListing].
abstract interface class ListingLocalDataSource {
  /// Replaces the whole cache with [listings].
  Future<void> cacheListings(List<Listing> listings);

  /// Adds [listing] to the cache, or replaces the cached copy with the
  /// same id.
  Future<void> upsertListing(Listing listing);

  /// All cached listings, most recently updated first.
  Future<List<Listing>> getCachedListings();

  /// The cached listing with [id], or `null` if it is not cached.
  Future<Listing?> getCachedListingById(String id);

  /// Cached listings owned by [ownerId], most recently updated first.
  Future<List<Listing>> getCachedListingsByOwner(String ownerId);

  /// Removes the cached listing with [id], if present.
  Future<void> removeListing(String id);

  /// Removes every cached listing.
  Future<void> clear();
}

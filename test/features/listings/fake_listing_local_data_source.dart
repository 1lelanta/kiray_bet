import 'package:kiray_bet/features/listings/data/listing_local_data_source.dart';
import 'package:kiray_bet/features/listings/domain/listing.dart';

/// A listing cache kept in memory, so tests need no database.
class FakeListingLocalDataSource implements ListingLocalDataSource {
  final Map<String, Listing> _items = {};

  @override
  Future<void> cacheListings(List<Listing> listings) async {
    _items
      ..clear()
      ..addAll({for (final item in listings) item.id: item});
  }

  @override
  Future<void> upsertListing(Listing listing) async =>
      _items[listing.id] = listing;

  @override
  Future<List<Listing>> getCachedListings() async => List.of(_items.values);

  @override
  Future<Listing?> getCachedListingById(String id) async => _items[id];

  @override
  Future<List<Listing>> getCachedListingsByOwner(String ownerId) async =>
      _items.values.where((item) => item.ownerId == ownerId).toList();

  @override
  Future<void> removeListing(String id) async => _items.remove(id);

  @override
  Future<void> clear() async => _items.clear();
}

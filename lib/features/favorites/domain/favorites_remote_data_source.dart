import 'favorite.dart';
import 'favorites_repository.dart';

/// The server-side copy of a user's favourites.
abstract interface class FavoritesRemoteDataSource {
  Future<List<Favorite>> fetch(String userId);

  Future<void> put(Favorite favorite);

  Future<void> delete({required String userId, required String listingId});
}

/// A [FavoritesRepository] that can bring itself in line with a server copy.
abstract interface class SyncableFavoritesRepository
    implements FavoritesRepository {
  /// Merges the favourites of [userId] on the device and on the server.
  /// Throws when the server cannot be reached.
  Future<void> sync(String userId);
}

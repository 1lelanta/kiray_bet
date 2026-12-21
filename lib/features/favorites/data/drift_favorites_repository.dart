import '../../../core/database/app_database.dart';
import '../../../core/database/daos/favorites_dao.dart';
import '../domain/favorite.dart';
import '../domain/favorites_repository.dart';

/// Production [FavoritesRepository] that keeps favourites in the local
/// Drift database, so they survive app restarts and work offline.
class DriftFavoritesRepository implements FavoritesRepository {
  DriftFavoritesRepository(this._dao);

  final FavoritesDao _dao;

  @override
  Future<void> add(Favorite favorite) {
    return _dao.addFavorite(
      FavoritesCompanion.insert(
        userId: favorite.userId,
        listingId: favorite.listingId,
        createdAt: favorite.createdAt,
      ),
    );
  }

  @override
  Future<void> remove({required String userId, required String listingId}) {
    return _dao.removeFavorite(userId: userId, listingId: listingId);
  }

  @override
  Future<List<Favorite>> listByUser(String userId) async {
    final rows = await _dao.favoritesForUser(userId);
    return List.unmodifiable(
      rows.map(
        (row) => Favorite(
          userId: row.userId,
          listingId: row.listingId,
          createdAt: row.createdAt,
        ),
      ),
    );
  }

  @override
  Future<bool> isFavorite({required String userId, required String listingId}) {
    return _dao.isFavorite(userId: userId, listingId: listingId);
  }
}

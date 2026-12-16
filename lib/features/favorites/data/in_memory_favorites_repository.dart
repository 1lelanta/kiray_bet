import '../domain/favorite.dart';
import '../domain/favorites_repository.dart';

class InMemoryFavoritesRepository implements FavoritesRepository {
  InMemoryFavoritesRepository({List<Favorite>? initialFavorites})
      : _favorites = [...?initialFavorites];

  final List<Favorite> _favorites;

  @override
  Future<void> add(Favorite favorite) async {
    if (await isFavorite(
      userId: favorite.userId,
      listingId: favorite.listingId,
    )) {
      return;
    }

    _favorites.add(favorite);
  }

  @override
  Future<void> remove({
    required String userId,
    required String listingId,
  }) async {
    _favorites.removeWhere(
      (favorite) =>
          favorite.userId == userId &&
          favorite.listingId == listingId,
    );
  }

  @override
  Future<List<Favorite>> listByUser(String userId) async {
    return List.unmodifiable(
      _favorites.where((favorite) => favorite.userId == userId),
    );
  }

  @override
  Future<bool> isFavorite({
    required String userId,
    required String listingId,
  }) async {
    return _favorites.any(
      (favorite) =>
          favorite.userId == userId &&
          favorite.listingId == listingId,
    );
  }
}

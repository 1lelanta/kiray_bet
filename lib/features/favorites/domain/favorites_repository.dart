import 'favorite.dart';

abstract interface class FavoritesRepository {
  Future<void> add(Favorite favorite);

  Future<void> remove({
    required String userId,
    required String listingId,
  });

  Future<List<Favorite>> listByUser(String userId);

  Future<bool> isFavorite({
    required String userId,
    required String listingId,
  });
}

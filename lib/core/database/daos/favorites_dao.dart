import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables.dart';

part 'favorites_dao.g.dart';

@DriftAccessor(tables: [Favorites])
class FavoritesDao extends DatabaseAccessor<AppDatabase>
    with _$FavoritesDaoMixin {
  FavoritesDao(super.attachedDatabase);

  /// Saves a favourite. Saving the same user and listing again keeps the
  /// original row, so the first saved time is preserved.
  Future<void> addFavorite(FavoritesCompanion row) async {
    await into(favorites).insert(row, mode: InsertMode.insertOrIgnore);
  }

  Future<void> removeFavorite({
    required String userId,
    required String listingId,
  }) async {
    await (delete(favorites)..where(
          (table) =>
              table.userId.equals(userId) & table.listingId.equals(listingId),
        ))
        .go();
  }

  /// The user's favourites, oldest first.
  Future<List<FavoriteRow>> favoritesForUser(String userId) {
    return (select(favorites)
          ..where((table) => table.userId.equals(userId))
          ..orderBy([(table) => OrderingTerm.asc(table.createdAt)]))
        .get();
  }

  Future<bool> isFavorite({
    required String userId,
    required String listingId,
  }) async {
    final row =
        await (select(favorites)..where(
              (table) =>
                  table.userId.equals(userId) &
                  table.listingId.equals(listingId),
            ))
            .getSingleOrNull();
    return row != null;
  }
}

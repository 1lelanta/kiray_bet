import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables.dart';

part 'cached_listings_dao.g.dart';

@DriftAccessor(tables: [CachedListings])
class CachedListingsDao extends DatabaseAccessor<AppDatabase>
    with _$CachedListingsDaoMixin {
  CachedListingsDao(super.attachedDatabase);

  /// Inserts the row, or replaces the cached row with the same id.
  Future<void> upsert(CachedListingsCompanion row) async {
    await into(cachedListings).insertOnConflictUpdate(row);
  }

  /// Replaces the whole cache with [rows] in a single transaction.
  Future<void> replaceAll(List<CachedListingsCompanion> rows) {
    return transaction(() async {
      await delete(cachedListings).go();
      await batch((batch) => batch.insertAll(cachedListings, rows));
    });
  }

  Future<List<CachedListingRow>> getAll() {
    return (select(
      cachedListings,
    )..orderBy([(table) => OrderingTerm.desc(table.updatedAt)])).get();
  }

  Future<CachedListingRow?> getById(String id) {
    return (select(
      cachedListings,
    )..where((table) => table.id.equals(id))).getSingleOrNull();
  }

  Future<List<CachedListingRow>> getByOwner(String ownerId) {
    return (select(cachedListings)
          ..where((table) => table.ownerId.equals(ownerId))
          ..orderBy([(table) => OrderingTerm.desc(table.updatedAt)]))
        .get();
  }

  Future<void> deleteById(String id) async {
    await (delete(cachedListings)..where((table) => table.id.equals(id))).go();
  }

  Future<void> clear() async {
    await delete(cachedListings).go();
  }
}

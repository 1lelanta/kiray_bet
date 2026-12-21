import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'daos/cached_listings_dao.dart';
import 'daos/favorites_dao.dart';
import 'daos/listing_drafts_dao.dart';
import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [CachedListings, Favorites, ListingDrafts],
  daos: [CachedListingsDao, FavoritesDao, ListingDraftsDao],
)
class AppDatabase extends _$AppDatabase {
  /// Opens the on-device database file. Tests pass their own [executor],
  /// for example `NativeDatabase.memory()`.
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  static const fileName = 'kiray_bet.sqlite';

  @override
  int get schemaVersion => 1;
}

QueryExecutor _openConnection() {
  return LazyDatabase(() async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File(p.join(directory.path, AppDatabase.fileName));
    return NativeDatabase.createInBackground(file);
  });
}

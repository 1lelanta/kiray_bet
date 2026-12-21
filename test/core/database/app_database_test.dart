import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/core/database/app_database.dart';
import 'package:kiray_bet/core/database/database_providers.dart';

void main() {
  late AppDatabase database;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await database.close();
  });

  test('uses schema version 1', () {
    expect(database.schemaVersion, 1);
  });

  test(
    'creates the cached_listings, favorites and listing_drafts tables',
    () async {
      final rows = await database
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type = 'table' "
            "AND name NOT LIKE 'sqlite_%' ORDER BY name",
          )
          .get();

      expect(rows.map((row) => row.read<String>('name')), [
        'cached_listings',
        'favorites',
        'listing_drafts',
      ]);
    },
  );

  test('exposes one DAO per table', () {
    expect(database.cachedListingsDao, isNotNull);
    expect(database.favoritesDao, isNotNull);
    expect(database.listingDraftsDao, isNotNull);
  });

  test('databaseOverrides provides the given database', () {
    final container = ProviderContainer(overrides: databaseOverrides(database));
    addTearDown(container.dispose);

    expect(container.read(appDatabaseProvider), same(database));
  });

  test('appDatabaseProvider fails clearly when not overridden', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(() => container.read(appDatabaseProvider), throwsA(anything));
  });
}

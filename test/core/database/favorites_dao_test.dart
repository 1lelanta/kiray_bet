import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/core/database/app_database.dart';
import 'package:kiray_bet/core/database/daos/favorites_dao.dart';

FavoritesCompanion _row(String userId, String listingId, DateTime createdAt) {
  return FavoritesCompanion.insert(
    userId: userId,
    listingId: listingId,
    createdAt: createdAt,
  );
}

void main() {
  late AppDatabase database;
  late FavoritesDao dao;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    dao = database.favoritesDao;
  });

  tearDown(() async {
    await database.close();
  });

  test('adds a favourite and lists it for the user', () async {
    await dao.addFavorite(_row('tenant-1', 'listing-1', DateTime(2026, 12, 1)));

    final rows = await dao.favoritesForUser('tenant-1');

    expect(rows, hasLength(1));
    expect(rows.single.listingId, 'listing-1');
    expect(rows.single.createdAt, DateTime(2026, 12, 1));
  });

  test(
    'adding the same favourite twice keeps one row and its first date',
    () async {
      await dao.addFavorite(
        _row('tenant-1', 'listing-1', DateTime(2026, 12, 1)),
      );
      await dao.addFavorite(
        _row('tenant-1', 'listing-1', DateTime(2026, 12, 9)),
      );

      final rows = await dao.favoritesForUser('tenant-1');

      expect(rows, hasLength(1));
      expect(rows.single.createdAt, DateTime(2026, 12, 1));
    },
  );

  test('lists favourites oldest first', () async {
    await dao.addFavorite(_row('tenant-1', 'newer', DateTime(2026, 12, 5)));
    await dao.addFavorite(_row('tenant-1', 'older', DateTime(2026, 12, 1)));

    final rows = await dao.favoritesForUser('tenant-1');

    expect(rows.map((row) => row.listingId), ['older', 'newer']);
  });

  test('keeps each user\'s favourites separate', () async {
    await dao.addFavorite(_row('tenant-1', 'listing-1', DateTime(2026, 12, 1)));
    await dao.addFavorite(_row('tenant-2', 'listing-2', DateTime(2026, 12, 1)));

    expect(
      (await dao.favoritesForUser('tenant-1')).map((row) => row.listingId),
      ['listing-1'],
    );
    expect(
      await dao.isFavorite(userId: 'tenant-2', listingId: 'listing-1'),
      isFalse,
    );
  });

  test('removes only the given user\'s favourite', () async {
    await dao.addFavorite(_row('tenant-1', 'listing-1', DateTime(2026, 12, 1)));
    await dao.addFavorite(_row('tenant-2', 'listing-1', DateTime(2026, 12, 1)));

    await dao.removeFavorite(userId: 'tenant-1', listingId: 'listing-1');

    expect(
      await dao.isFavorite(userId: 'tenant-1', listingId: 'listing-1'),
      isFalse,
    );
    expect(
      await dao.isFavorite(userId: 'tenant-2', listingId: 'listing-1'),
      isTrue,
    );
  });
}

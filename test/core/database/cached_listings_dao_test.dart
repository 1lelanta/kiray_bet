import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/core/database/app_database.dart';
import 'package:kiray_bet/core/database/daos/cached_listings_dao.dart';

CachedListingsCompanion _row(
  String id, {
  String ownerId = 'owner-1',
  String payload = '{}',
  DateTime? updatedAt,
}) {
  return CachedListingsCompanion.insert(
    id: id,
    ownerId: ownerId,
    payload: payload,
    updatedAt: updatedAt ?? DateTime(2026, 12, 1),
    cachedAt: DateTime(2026, 12, 21),
  );
}

void main() {
  late AppDatabase database;
  late CachedListingsDao dao;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    dao = database.cachedListingsDao;
  });

  tearDown(() async {
    await database.close();
  });

  test('inserts and reads a cached listing by id', () async {
    await dao.upsert(_row('listing-1', payload: '{"title":"A"}'));

    final row = await dao.getById('listing-1');

    expect(row, isNotNull);
    expect(row!.ownerId, 'owner-1');
    expect(row.payload, '{"title":"A"}');
    expect(await dao.getById('missing'), isNull);
  });

  test('upsert replaces the row with the same id', () async {
    await dao.upsert(_row('listing-1', payload: 'old'));
    await dao.upsert(_row('listing-1', payload: 'new'));

    final rows = await dao.getAll();

    expect(rows, hasLength(1));
    expect(rows.single.payload, 'new');
  });

  test('getAll returns the most recently updated listings first', () async {
    await dao.upsert(_row('older', updatedAt: DateTime(2026, 1, 1)));
    await dao.upsert(_row('newer', updatedAt: DateTime(2026, 6, 1)));

    final rows = await dao.getAll();

    expect(rows.map((row) => row.id), ['newer', 'older']);
  });

  test('getByOwner returns only that owner\'s listings', () async {
    await dao.upsert(_row('a', ownerId: 'owner-1'));
    await dao.upsert(_row('b', ownerId: 'owner-2'));

    final rows = await dao.getByOwner('owner-2');

    expect(rows.map((row) => row.id), ['b']);
  });

  test('replaceAll removes listings missing from the new set', () async {
    await dao.upsert(_row('stale'));

    await dao.replaceAll([_row('fresh-1'), _row('fresh-2')]);

    final ids = (await dao.getAll()).map((row) => row.id).toSet();
    expect(ids, {'fresh-1', 'fresh-2'});
  });

  test('deleteById and clear remove cached listings', () async {
    await dao.replaceAll([_row('a'), _row('b'), _row('c')]);

    await dao.deleteById('a');
    expect((await dao.getAll()).map((row) => row.id).toSet(), {'b', 'c'});

    await dao.clear();
    expect(await dao.getAll(), isEmpty);
  });

  test('stores the updated and cached timestamps', () async {
    await dao.upsert(_row('listing-1'));

    final row = await dao.getById('listing-1');

    expect(row!.cachedAt, DateTime(2026, 12, 21));
    expect(row.updatedAt, DateTime(2026, 12, 1));
  });
}

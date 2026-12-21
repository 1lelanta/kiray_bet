import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/core/database/app_database.dart';
import 'package:kiray_bet/core/database/daos/listing_drafts_dao.dart';

ListingDraftsCompanion _row(String ownerId, String payload) {
  return ListingDraftsCompanion.insert(
    ownerId: ownerId,
    payload: payload,
    updatedAt: DateTime(2026, 12, 21),
  );
}

void main() {
  late AppDatabase database;
  late ListingDraftsDao dao;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    dao = database.listingDraftsDao;
  });

  tearDown(() async {
    await database.close();
  });

  test('returns null when the owner has no draft', () async {
    expect(await dao.draftForOwner('owner-1'), isNull);
  });

  test('saves and reads an owner\'s draft', () async {
    await dao.saveDraft(_row('owner-1', '{"title":"Flat"}'));

    final row = await dao.draftForOwner('owner-1');

    expect(row, isNotNull);
    expect(row!.payload, '{"title":"Flat"}');
    expect(row.updatedAt, DateTime(2026, 12, 21));
  });

  test('saving again replaces the earlier draft', () async {
    await dao.saveDraft(_row('owner-1', 'first'));
    await dao.saveDraft(_row('owner-1', 'second'));

    expect((await dao.draftForOwner('owner-1'))!.payload, 'second');
  });

  test('drafts are kept per owner and deleted per owner', () async {
    await dao.saveDraft(_row('owner-1', 'one'));
    await dao.saveDraft(_row('owner-2', 'two'));

    await dao.deleteDraft('owner-1');

    expect(await dao.draftForOwner('owner-1'), isNull);
    expect((await dao.draftForOwner('owner-2'))!.payload, 'two');
  });
}

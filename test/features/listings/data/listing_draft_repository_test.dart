import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/core/database/app_database.dart';
import 'package:kiray_bet/core/database/database_providers.dart';
import 'package:kiray_bet/features/listings/data/drift_listing_draft_repository.dart';
import 'package:kiray_bet/features/listings/data/in_memory_listing_draft_repository.dart';
import 'package:kiray_bet/features/listings/domain/listing_draft.dart';
import 'package:kiray_bet/features/listings/domain/listing_draft_repository.dart';
import 'package:kiray_bet/features/listings/presentation/providers/listing_draft_providers.dart';

ListingDraft _draft(String ownerId, {String title = 'Sunny apartment'}) {
  return ListingDraft(
    ownerId: ownerId,
    title: title,
    description: 'Close to the main road',
    monthlyRent: '24000',
    depositMonths: '2',
    bedrooms: '2',
    bathrooms: '1',
    areaSqm: '72',
    subCity: 'Yeka',
    neighbourhood: 'Megenagna',
    address: 'Street 4',
    latitude: '9.024',
    longitude: '38.805',
    amenities: const ['Parking'],
    photoUrls: const ['placeholder://photo-1'],
    updatedAt: DateTime(2026, 12, 21, 9, 15, 30, 250),
  );
}

void _repositoryContract(
  String name,
  ListingDraftRepository Function() create,
) {
  group(name, () {
    late ListingDraftRepository repository;

    setUp(() {
      repository = create();
    });

    test('returns null when the owner has no draft', () async {
      expect(await repository.load('owner-1'), isNull);
    });

    test('saves and loads a draft with every field intact', () async {
      await repository.save(_draft('owner-1'));

      expect(await repository.load('owner-1'), _draft('owner-1'));
    });

    test('saving again replaces the earlier draft', () async {
      await repository.save(_draft('owner-1', title: 'First'));
      await repository.save(_draft('owner-1', title: 'Second'));

      expect((await repository.load('owner-1'))!.title, 'Second');
    });

    test('keeps drafts separate per owner and deletes per owner', () async {
      await repository.save(_draft('owner-1'));
      await repository.save(_draft('owner-2'));

      await repository.delete('owner-1');

      expect(await repository.load('owner-1'), isNull);
      expect(await repository.load('owner-2'), _draft('owner-2'));
    });
  });
}

void main() {
  _repositoryContract('InMemoryListingDraftRepository', () {
    return InMemoryListingDraftRepository();
  });

  late AppDatabase database;
  _repositoryContract('DriftListingDraftRepository', () {
    database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    return DriftListingDraftRepository(database.listingDraftsDao);
  });

  group('DriftListingDraftRepository restart recovery', () {
    late Directory directory;
    late File file;

    setUp(() {
      directory = Directory.systemTemp.createTempSync('kiray_bet_drafts');
      file = File('${directory.path}/${AppDatabase.fileName}');
    });

    tearDown(() {
      directory.deleteSync(recursive: true);
    });

    test('a saved draft is restored after reopening the database', () async {
      final first = AppDatabase(NativeDatabase(file));
      await DriftListingDraftRepository(first.listingDraftsDao)
          .save(_draft('owner-1'));
      await first.close();

      final reopened = AppDatabase(NativeDatabase(file));
      addTearDown(reopened.close);

      expect(
        await DriftListingDraftRepository(reopened.listingDraftsDao)
            .load('owner-1'),
        _draft('owner-1'),
      );
    });

    test('a discarded draft stays deleted after reopening', () async {
      final first = AppDatabase(NativeDatabase(file));
      final repository = DriftListingDraftRepository(first.listingDraftsDao);
      await repository.save(_draft('owner-1'));
      await repository.delete('owner-1');
      await first.close();

      final reopened = AppDatabase(NativeDatabase(file));
      addTearDown(reopened.close);

      expect(
        await DriftListingDraftRepository(reopened.listingDraftsDao)
            .load('owner-1'),
        isNull,
      );
    });
  });

  group('DriftListingDraftRepository load failures', () {
    test('reports a malformed stored draft payload', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      await db
          .into(db.listingDrafts)
          .insert(
            ListingDraftsCompanion.insert(
              ownerId: 'owner-1',
              payload: '{not-json',
              updatedAt: DateTime(2026, 12, 1),
            ),
          );
      final repository = DriftListingDraftRepository(db.listingDraftsDao);

      await expectLater(repository.load('owner-1'), throwsFormatException);
    });
  });

  group('production wiring', () {
    test('databaseOverrides makes Drift the draft repository', () {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final container = ProviderContainer(overrides: databaseOverrides(db));
      addTearDown(container.dispose);

      expect(
        container.read(listingDraftRepositoryProvider),
        isA<DriftListingDraftRepository>(),
      );
    });

    test('without overrides tests keep the in-memory repository', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(
        container.read(listingDraftRepositoryProvider),
        isA<InMemoryListingDraftRepository>(),
      );
    });
  });
}

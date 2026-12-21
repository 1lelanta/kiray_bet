import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/core/database/app_database.dart';
import 'package:kiray_bet/core/database/database_providers.dart';
import 'package:kiray_bet/features/favorites/data/drift_favorites_repository.dart';
import 'package:kiray_bet/features/favorites/data/in_memory_favorites_repository.dart';
import 'package:kiray_bet/features/favorites/domain/favorite.dart';
import 'package:kiray_bet/features/favorites/presentation/providers/favorites_providers.dart';

Favorite _favorite(String userId, String listingId, {DateTime? createdAt}) {
  return Favorite(
    userId: userId,
    listingId: listingId,
    createdAt: createdAt ?? DateTime(2026, 12, 21, 10),
  );
}

void main() {
  group('DriftFavoritesRepository', () {
    late AppDatabase database;
    late DriftFavoritesRepository repository;

    setUp(() {
      database = AppDatabase(NativeDatabase.memory());
      repository = DriftFavoritesRepository(database.favoritesDao);
    });

    tearDown(() async {
      await database.close();
    });

    test('adds and retrieves a favourite', () async {
      await repository.add(_favorite('tenant-1', 'listing-1'));

      final result = await repository.listByUser('tenant-1');

      expect(result, [_favorite('tenant-1', 'listing-1')]);
      expect(
        await repository.isFavorite(userId: 'tenant-1', listingId: 'listing-1'),
        isTrue,
      );
    });

    test('does not add duplicate favourites', () async {
      await repository.add(_favorite('tenant-1', 'listing-1'));
      await repository.add(_favorite('tenant-1', 'listing-1'));

      expect(await repository.listByUser('tenant-1'), hasLength(1));
    });

    test('removes a favourite', () async {
      await repository.add(_favorite('tenant-1', 'listing-1'));
      await repository.add(_favorite('tenant-1', 'listing-2'));

      await repository.remove(userId: 'tenant-1', listingId: 'listing-1');

      final result = await repository.listByUser('tenant-1');
      expect(result.map((favorite) => favorite.listingId), ['listing-2']);
      expect(
        await repository.isFavorite(userId: 'tenant-1', listingId: 'listing-1'),
        isFalse,
      );
    });

    test('removing a favourite that does not exist does nothing', () async {
      await repository.remove(userId: 'tenant-1', listingId: 'missing');

      expect(await repository.listByUser('tenant-1'), isEmpty);
    });

    test('keeps favourites isolated by user', () async {
      await repository.add(_favorite('tenant-1', 'listing-1'));
      await repository.add(_favorite('tenant-2', 'listing-1'));
      await repository.add(_favorite('tenant-2', 'listing-2'));

      await repository.remove(userId: 'tenant-2', listingId: 'listing-1');

      expect(
        (await repository.listByUser('tenant-1')).map((f) => f.listingId),
        ['listing-1'],
      );
      expect(
        (await repository.listByUser('tenant-2')).map((f) => f.listingId),
        ['listing-2'],
      );
      expect(
        await repository.isFavorite(userId: 'tenant-1', listingId: 'listing-2'),
        isFalse,
      );
    });
  });

  group('DriftFavoritesRepository persistence', () {
    late Directory directory;
    late File file;

    setUp(() {
      directory = Directory.systemTemp.createTempSync('kiray_bet_favorites');
      file = File('${directory.path}/${AppDatabase.fileName}');
    });

    tearDown(() {
      directory.deleteSync(recursive: true);
    });

    test('favourites survive closing and reopening the database', () async {
      final first = AppDatabase(NativeDatabase(file));
      final firstRepository = DriftFavoritesRepository(first.favoritesDao);
      await firstRepository.add(_favorite('tenant-1', 'listing-1'));
      await firstRepository.add(_favorite('tenant-2', 'listing-9'));
      await first.close();

      final reopened = AppDatabase(NativeDatabase(file));
      addTearDown(reopened.close);
      final reopenedRepository = DriftFavoritesRepository(
        reopened.favoritesDao,
      );

      expect(await reopenedRepository.listByUser('tenant-1'), [
        _favorite('tenant-1', 'listing-1'),
      ]);
      expect(
        await reopenedRepository.isFavorite(
          userId: 'tenant-2',
          listingId: 'listing-9',
        ),
        isTrue,
      );
    });

    test('a removed favourite stays removed after reopening', () async {
      final first = AppDatabase(NativeDatabase(file));
      final firstRepository = DriftFavoritesRepository(first.favoritesDao);
      await firstRepository.add(_favorite('tenant-1', 'listing-1'));
      await firstRepository.remove(userId: 'tenant-1', listingId: 'listing-1');
      await first.close();

      final reopened = AppDatabase(NativeDatabase(file));
      addTearDown(reopened.close);

      expect(
        await DriftFavoritesRepository(reopened.favoritesDao)
            .listByUser('tenant-1'),
        isEmpty,
      );
    });
  });

  group('production wiring', () {
    test('databaseOverrides makes Drift the favourites repository', () async {
      final database = AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final container = ProviderContainer(
        overrides: databaseOverrides(database),
      );
      addTearDown(container.dispose);

      final repository = container.read(favoritesRepositoryProvider);
      await repository.add(_favorite('tenant-1', 'listing-1'));

      expect(repository, isA<DriftFavoritesRepository>());
      expect(
        await database.favoritesDao.isFavorite(
          userId: 'tenant-1',
          listingId: 'listing-1',
        ),
        isTrue,
      );
    });

    test('without overrides tests keep the in-memory repository', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(
        container.read(favoritesRepositoryProvider),
        isA<InMemoryFavoritesRepository>(),
      );
    });
  });
}

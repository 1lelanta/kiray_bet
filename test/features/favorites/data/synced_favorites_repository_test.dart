import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/features/favorites/data/in_memory_favorites_repository.dart';
import 'package:kiray_bet/features/favorites/data/synced_favorites_repository.dart';
import 'package:kiray_bet/features/favorites/domain/favorite.dart';
import 'package:kiray_bet/features/favorites/domain/favorites_remote_data_source.dart';

/// A server copy in memory that can be switched off.
class _FakeRemote implements FavoritesRemoteDataSource {
  final Map<String, Favorite> stored = {};
  bool offline = false;

  String _key(String userId, String listingId) => '$userId/$listingId';

  void _check() {
    if (offline) throw Exception('network unreachable');
  }

  @override
  Future<List<Favorite>> fetch(String userId) async {
    _check();
    return stored.values.where((f) => f.userId == userId).toList();
  }

  @override
  Future<void> put(Favorite favorite) async {
    _check();
    stored[_key(favorite.userId, favorite.listingId)] = favorite;
  }

  @override
  Future<void> delete({
    required String userId,
    required String listingId,
  }) async {
    _check();
    stored.remove(_key(userId, listingId));
  }
}

Favorite _favorite(String listingId, {String userId = 'tenant-1'}) => Favorite(
  userId: userId,
  listingId: listingId,
  createdAt: DateTime.utc(2026, 12, 1),
);

void main() {
  late InMemoryFavoritesRepository local;
  late _FakeRemote remote;
  late SyncedFavoritesRepository repository;

  setUp(() {
    local = InMemoryFavoritesRepository();
    remote = _FakeRemote();
    repository = SyncedFavoritesRepository(local: local, remote: remote);
  });

  group('add and remove', () {
    test('add changes the device and the server', () async {
      await repository.add(_favorite('bole-01'));

      expect(await local.listByUser('tenant-1'), hasLength(1));
      expect(remote.stored, hasLength(1));
    });

    test('remove changes the device and the server', () async {
      await repository.add(_favorite('bole-01'));

      await repository.remove(userId: 'tenant-1', listingId: 'bole-01');

      expect(await local.listByUser('tenant-1'), isEmpty);
      expect(remote.stored, isEmpty);
    });

    test('reads come from the device', () async {
      await repository.add(_favorite('bole-01'));
      remote.offline = true;

      expect(await repository.listByUser('tenant-1'), hasLength(1));
      expect(
        await repository.isFavorite(userId: 'tenant-1', listingId: 'bole-01'),
        isTrue,
      );
    });

    test('add works offline and keeps the favourite on the device', () async {
      remote.offline = true;

      await repository.add(_favorite('bole-01'));

      expect(await local.listByUser('tenant-1'), hasLength(1));
      expect(remote.stored, isEmpty);
    });

    test('remove works offline on the device', () async {
      await repository.add(_favorite('bole-01'));
      remote.offline = true;

      await repository.remove(userId: 'tenant-1', listingId: 'bole-01');

      expect(await local.listByUser('tenant-1'), isEmpty);
    });
  });

  group('sync', () {
    test('copies server favourites that the device does not have', () async {
      await remote.put(_favorite('yeka-01'));

      await repository.sync('tenant-1');

      expect((await local.listByUser('tenant-1')).map((f) => f.listingId), [
        'yeka-01',
      ]);
    });

    test('copies device favourites that the server does not have', () async {
      remote.offline = true;
      await repository.add(_favorite('bole-01'));
      remote.offline = false;

      await repository.sync('tenant-1');

      expect(remote.stored.values.map((f) => f.listingId), ['bole-01']);
    });

    test('merges both sides without duplicates', () async {
      await local.add(_favorite('bole-01'));
      await local.add(_favorite('kirkos-01'));
      await remote.put(_favorite('kirkos-01'));
      await remote.put(_favorite('yeka-01'));

      await repository.sync('tenant-1');

      final onDevice = (await local.listByUser('tenant-1'))
          .map((f) => f.listingId)
          .toSet();

      expect(onDevice, {'bole-01', 'kirkos-01', 'yeka-01'});
      expect(remote.stored.values.map((f) => f.listingId).toSet(), {
        'bole-01',
        'kirkos-01',
        'yeka-01',
      });
      expect(await local.listByUser('tenant-1'), hasLength(3));
    });

    test('only touches the favourites of the given user', () async {
      await remote.put(_favorite('yeka-01', userId: 'tenant-2'));

      await repository.sync('tenant-1');

      expect(await local.listByUser('tenant-1'), isEmpty);
      expect(await local.listByUser('tenant-2'), isEmpty);
    });

    test(
      'fails and changes nothing when the server cannot be reached',
      () async {
        await local.add(_favorite('bole-01'));
        remote.offline = true;

        await expectLater(repository.sync('tenant-1'), throwsException);

        expect(await local.listByUser('tenant-1'), hasLength(1));
      },
    );
  });
}

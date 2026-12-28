import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/features/favorites/data/firestore_favorites_remote_data_source.dart';
import 'package:kiray_bet/features/favorites/domain/favorite.dart';

Favorite _favorite({
  String userId = 'tenant-1',
  String listingId = 'bole-01',
}) => Favorite(
  userId: userId,
  listingId: listingId,
  createdAt: DateTime.utc(2026, 12, 1, 8),
);

void main() {
  late FakeFirebaseFirestore firestore;
  late FirestoreFavoritesRemoteDataSource remote;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    remote = FirestoreFavoritesRemoteDataSource(firestore);
  });

  test('has no favourites at first', () async {
    expect(await remote.fetch('tenant-1'), isEmpty);
  });

  test('stores a favourite under the user and reads it back', () async {
    await remote.put(_favorite());

    final stored = await firestore
        .collection('users')
        .doc('tenant-1')
        .collection('favorites')
        .doc('bole-01')
        .get();
    final result = await remote.fetch('tenant-1');

    expect(stored.exists, isTrue);
    expect(result, hasLength(1));
    expect(result.single.listingId, 'bole-01');
    expect(result.single.userId, 'tenant-1');
    expect(
      result.single.createdAt.isAtSameMomentAs(DateTime.utc(2026, 12, 1, 8)),
      isTrue,
    );
  });

  test('putting the same favourite twice keeps one', () async {
    await remote.put(_favorite());
    await remote.put(_favorite());

    expect(await remote.fetch('tenant-1'), hasLength(1));
  });

  test('deletes a favourite', () async {
    await remote.put(_favorite());

    await remote.delete(userId: 'tenant-1', listingId: 'bole-01');

    expect(await remote.fetch('tenant-1'), isEmpty);
  });

  test('keeps the favourites of different users apart', () async {
    await remote.put(_favorite());
    await remote.put(_favorite(userId: 'tenant-2', listingId: 'yeka-01'));

    expect((await remote.fetch('tenant-1')).single.listingId, 'bole-01');
    expect((await remote.fetch('tenant-2')).single.listingId, 'yeka-01');
  });

  test('skips a document without a date', () async {
    await firestore
        .collection('users')
        .doc('tenant-1')
        .collection('favorites')
        .doc('broken')
        .set({'listingId': 'broken'});

    expect(await remote.fetch('tenant-1'), isEmpty);
  });
}

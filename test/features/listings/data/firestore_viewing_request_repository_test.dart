import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/features/listings/data/firestore_viewing_request_repository.dart';
import 'package:kiray_bet/features/listings/data/viewing_request_firestore_mapper.dart';
import 'package:kiray_bet/features/listings/domain/viewing_request.dart';

final _now = DateTime.utc(2026, 12, 10, 9);

ViewingRequest _request({
  String id = 'viewing-1',
  String tenantId = 'tenant-1',
  String ownerId = 'owner-1',
  DateTime? proposed,
  DateTime? createdAt,
}) => ViewingRequest(
  id: id,
  listingId: 'bole-01',
  tenantId: tenantId,
  ownerId: ownerId,
  proposedDateTime: proposed ?? DateTime.utc(2026, 12, 20, 7),
  createdAt: createdAt ?? _now,
);

void main() {
  late FakeFirebaseFirestore firestore;
  late FirestoreViewingRequestRepository repository;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    repository = FirestoreViewingRequestRepository(
      firestore,
      clock: () => _now,
    );
  });

  test('creates a request and lists it for the tenant and the owner', () async {
    final created = await repository.create(_request());

    expect(created.id, 'viewing-1');
    expect(await repository.listByTenant('tenant-1'), hasLength(1));
    expect(await repository.listByOwner('owner-1'), hasLength(1));
  });

  test('a new request is pending', () async {
    await repository.create(_request());

    final stored = (await repository.listByTenant('tenant-1')).single;

    expect(stored.status, ViewingRequestStatus.pending);
  });

  test('refuses a time that is not in the future', () async {
    await expectLater(
      repository.create(_request(proposed: DateTime.utc(2026, 12, 10, 8))),
      throwsArgumentError,
    );
    await expectLater(
      repository.create(_request(proposed: _now)),
      throwsArgumentError,
    );
  });

  test('refuses a request ID that already exists', () async {
    await repository.create(_request());

    await expectLater(
      repository.create(_request()),
      throwsA(isA<StateError>()),
    );
  });

  test('keeps the requests of different people apart', () async {
    await repository.create(_request());
    await repository.create(
      _request(id: 'viewing-2', tenantId: 'tenant-2', ownerId: 'owner-2'),
    );

    expect((await repository.listByTenant('tenant-1')).map((r) => r.id), [
      'viewing-1',
    ]);
    expect((await repository.listByOwner('owner-2')).map((r) => r.id), [
      'viewing-2',
    ]);
    expect(await repository.listByTenant('nobody'), isEmpty);
  });

  test('lists the oldest request first', () async {
    await repository.create(
      _request(id: 'later', createdAt: DateTime.utc(2026, 12, 10, 12)),
    );
    await repository.create(
      _request(id: 'earlier', createdAt: DateTime.utc(2026, 12, 10, 8)),
    );

    final ids = (await repository.listByTenant('tenant-1')).map((r) => r.id);

    expect(ids, ['earlier', 'later']);
  });

  for (final status in [
    ViewingRequestStatus.accepted,
    ViewingRequestStatus.declined,
    ViewingRequestStatus.cancelled,
  ]) {
    test('changes the status to ${status.name}', () async {
      await repository.create(_request());

      final updated = await repository.updateStatus('viewing-1', status);

      expect(updated.status, status);
      expect(
        (await repository.listByOwner('owner-1')).single.status,
        status,
      );
    });
  }

  test('refuses to change an unknown request', () async {
    await expectLater(
      repository.updateStatus('missing', ViewingRequestStatus.accepted),
      throwsA(isA<StateError>()),
    );
  });

  test('skips a damaged document instead of failing', () async {
    await repository.create(_request());
    await firestore.collection(viewingRequestsCollection).doc('broken').set({
      'tenantId': 'tenant-1',
    });

    final requests = await repository.listByTenant('tenant-1');

    expect(requests.map((r) => r.id), ['viewing-1']);
  });
}

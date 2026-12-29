import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/features/report/data/firestore_reports_repository.dart';
import 'package:kiray_bet/features/report/data/report_firestore_mapper.dart';
import 'package:kiray_bet/features/report/domain/report.dart';

Report _report({
  String id = 'report-1',
  String listingId = 'listing-1',
  String reporterId = 'user-1',
  DateTime? createdAt,
}) => Report(
  id: id,
  listingId: listingId,
  reporterId: reporterId,
  reason: 'Fake listing',
  createdAt: createdAt ?? DateTime.utc(2026, 12, 1),
  resolved: false,
);

void main() {
  late FakeFirebaseFirestore firestore;
  late FirestoreReportsRepository repository;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    repository = FirestoreReportsRepository(firestore);
  });

  test('has no reports at first', () async {
    expect(await repository.list(), isEmpty);
  });

  test('submits and lists a report', () async {
    await repository.submit(_report());

    final reports = await repository.list();

    expect(reports, hasLength(1));
    expect(reports.single.id, 'report-1');
    expect(reports.single.resolved, isFalse);
  });

  test(
    'refuses a second open report from the same user for a listing',
    () async {
      await repository.submit(_report());

      await expectLater(
        repository.submit(_report(id: 'report-2')),
        throwsA(isA<StateError>()),
      );
    },
  );

  test('allows other users to report the same listing', () async {
    await repository.submit(_report());

    await repository.submit(_report(id: 'report-2', reporterId: 'user-2'));

    expect(await repository.list(), hasLength(2));
  });

  test('allows the same user to report another listing', () async {
    await repository.submit(_report());

    await repository.submit(_report(id: 'report-2', listingId: 'listing-2'));

    expect(await repository.list(), hasLength(2));
  });

  test('allows a new report after the first one was resolved', () async {
    await repository.submit(_report());
    await repository.resolve('report-1');

    await repository.submit(_report(id: 'report-2'));

    final reports = await repository.list();

    expect(reports, hasLength(2));
    expect(reports.where((r) => !r.resolved), hasLength(1));
  });

  test('refuses a report ID that already exists', () async {
    await repository.submit(_report());

    await expectLater(
      repository.submit(_report(listingId: 'listing-2')),
      throwsA(isA<StateError>()),
    );
  });

  test('resolves a report', () async {
    await repository.submit(_report());

    await repository.resolve('report-1');

    expect((await repository.list()).single.resolved, isTrue);
  });

  test('refuses to resolve an unknown report', () async {
    await expectLater(
      repository.resolve('missing'),
      throwsA(isA<StateError>()),
    );
  });

  test('lists the newest report first', () async {
    await repository.submit(
      _report(id: 'old', listingId: 'a', createdAt: DateTime.utc(2026, 11, 1)),
    );
    await repository.submit(
      _report(id: 'new', listingId: 'b', createdAt: DateTime.utc(2026, 12, 1)),
    );

    expect((await repository.list()).map((r) => r.id), ['new', 'old']);
  });

  test('skips a damaged document instead of failing', () async {
    await repository.submit(_report());
    await firestore.collection(reportsCollection).doc('broken').set({
      'reason': 'No other fields',
    });

    expect((await repository.list()).map((r) => r.id), ['report-1']);
  });
}

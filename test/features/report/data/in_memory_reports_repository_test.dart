import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/features/report/data/in_memory_reports_repository.dart';
import 'package:kiray_bet/features/report/domain/report.dart';

void main() {
  late InMemoryReportsRepository repository;

  Report createReport({
    String id = 'report-1',
    String listingId = 'listing-1',
    String reporterId = 'user-1',
    bool resolved = false,
  }) {
    return Report(
      id: id,
      listingId: listingId,
      reporterId: reporterId,
      reason: 'Fake listing',
      createdAt: DateTime(2026, 11, 26),
      resolved: resolved,
    );
  }

  setUp(() {
    repository = InMemoryReportsRepository();
  });

  test('submits and lists a report', () async {
    final report = createReport();

    await repository.submit(report);

    expect(await repository.list(), [report]);
  });

  test('rejects duplicate unresolved reports from the same user', () async {
    await repository.submit(createReport());

    await expectLater(
      repository.submit(
        createReport(id: 'report-2'),
      ),
      throwsA(isA<StateError>()),
    );
  });

  test('allows different users to report the same listing', () async {
    await repository.submit(createReport());

    await repository.submit(
      createReport(
        id: 'report-2',
        reporterId: 'user-2',
      ),
    );

    expect(await repository.list(), hasLength(2));
  });

  test('allows the same user to report again after resolution', () async {
    await repository.submit(createReport());

    await repository.resolve('report-1');

    await repository.submit(
      createReport(id: 'report-2'),
    );

    final reports = await repository.list();

    expect(reports, hasLength(2));
    expect(reports.last.resolved, false);
  });

  test('resolves a report', () async {
    await repository.submit(createReport());

    await repository.resolve('report-1');

    final reports = await repository.list();

    expect(reports.single.resolved, true);
  });

  test('throws when resolving an unknown report', () async {
    await expectLater(
      repository.resolve('missing-report'),
      throwsA(isA<StateError>()),
    );
  });

  test('rejects duplicate report IDs', () async {
    await repository.submit(createReport());

    await expectLater(
      repository.submit(
        createReport(
          listingId: 'listing-2',
        ),
      ),
      throwsA(isA<StateError>()),
    );
  });
}

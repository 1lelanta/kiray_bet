import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/features/report/data/report_firestore_mapper.dart';
import 'package:kiray_bet/features/report/domain/report.dart';

final _report = Report(
  id: 'report-1',
  listingId: 'bole-01',
  reporterId: 'tenant-1',
  reason: 'Fake listing',
  createdAt: DateTime.utc(2026, 12, 1, 8),
  resolved: false,
);

void main() {
  test('a report survives the round trip through a document', () {
    final read = reportFromFirestore('report-1', reportToFirestore(_report));

    expect(read.createdAt.isAtSameMomentAs(_report.createdAt), isTrue);
    expect(read.copyWith(createdAt: _report.createdAt), _report);
  });

  test('the creation date is a Firestore timestamp', () {
    expect(reportToFirestore(_report)['createdAt'], isA<Timestamp>());
  });

  test('rejects a missing field', () {
    final document = {...reportToFirestore(_report)}..remove('reason');

    expect(
      () => reportFromFirestore('report-1', document),
      throwsFormatException,
    );
  });

  test('rejects fields of the wrong type', () {
    expect(
      () => reportFromFirestore('report-1', {
        ...reportToFirestore(_report),
        'resolved': 'no',
      }),
      throwsFormatException,
    );
    expect(
      () => reportFromFirestore('report-1', {
        ...reportToFirestore(_report),
        'createdAt': 'today',
      }),
      throwsFormatException,
    );
  });
}

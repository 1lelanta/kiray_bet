import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/report.dart';

/// Name of the Firestore collection that holds the reports.
const reportsCollection = 'reports';

/// The Firestore document for [report]. The document ID is `report.id`.
Map<String, Object?> reportToFirestore(Report report) => {
  'listingId': report.listingId,
  'reporterId': report.reporterId,
  'reason': report.reason,
  'createdAt': Timestamp.fromDate(report.createdAt),
  'resolved': report.resolved,
};

/// Reads a report from a Firestore document. Throws a [FormatException] when
/// a field is missing or has the wrong type.
Report reportFromFirestore(String id, Map<String, dynamic> data) {
  String text(String key) {
    final value = data[key];
    if (value is String) return value;
    throw FormatException('Report $id: field "$key" must be text.');
  }

  final createdAt = data['createdAt'];
  final resolved = data['resolved'];

  if (createdAt is! Timestamp) {
    throw FormatException('Report $id: field "createdAt" must be a timestamp.');
  }

  if (resolved is! bool) {
    throw FormatException(
      'Report $id: field "resolved" must be true or false.',
    );
  }

  return Report(
    id: id,
    listingId: text('listingId'),
    reporterId: text('reporterId'),
    reason: text('reason'),
    createdAt: createdAt.toDate(),
    resolved: resolved,
  );
}

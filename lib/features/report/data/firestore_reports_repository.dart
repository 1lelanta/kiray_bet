import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../domain/report.dart';
import '../domain/reports_repository.dart';
import 'report_firestore_mapper.dart';

/// [ReportsRepository] on the Cloud Firestore `reports` collection.
///
/// Rule violations are reported like the in-memory repository does (a
/// [StateError] for a duplicate or unknown report). Errors from Firestore
/// itself are not caught.
class FirestoreReportsRepository implements ReportsRepository {
  FirestoreReportsRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection(reportsCollection);

  @override
  Future<void> submit(Report report) async {
    final document = _collection.doc(report.id);

    if ((await document.get()).exists) {
      throw StateError('A report with ID ${report.id} already exists.');
    }

    // A user cannot submit another unresolved report for the same listing.
    // Query only by reporterId so no composite Firestore index is required.
    final existing = await _collection
        .where('reporterId', isEqualTo: report.reporterId)
        .get();

    final alreadyOpen = existing.docs.any((doc) {
      final data = doc.data();
      return data['listingId'] == report.listingId && data['resolved'] == false;
    });

    if (alreadyOpen) {
      throw StateError('You have already reported this listing.');
    }

    await document.set(reportToFirestore(report));
  }

  @override
  Future<List<Report>> list() async {
    final snapshot = await _collection.get();
    final reports = <Report>[];

    for (final doc in snapshot.docs) {
      try {
        reports.add(reportFromFirestore(doc.id, doc.data()));
      } on FormatException catch (error) {
        debugPrint('Skipping an unreadable report: ${error.message}');
      }
    }

    reports.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return List.unmodifiable(reports);
  }

  @override
  Future<void> resolve(String reportId) async {
    final document = _collection.doc(reportId);

    if (!(await document.get()).exists) {
      throw StateError('Report $reportId was not found.');
    }

    await document.update({'resolved': true});
  }
}

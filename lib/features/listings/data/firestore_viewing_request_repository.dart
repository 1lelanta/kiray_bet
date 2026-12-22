import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../domain/viewing_request.dart';
import '../domain/viewing_request_repository.dart';
import 'viewing_request_firestore_mapper.dart';

/// [ViewingRequestRepository] on the Cloud Firestore `viewingRequests`
/// collection.
///
/// Rule violations are reported like the in-memory repository does: an
/// [ArgumentError] for a time that is not in the future, a [StateError] for a
/// duplicate or unknown request. Errors from Firestore itself are not caught.
class FirestoreViewingRequestRepository implements ViewingRequestRepository {
  FirestoreViewingRequestRepository(
    FirebaseFirestore firestore, {
    DateTime Function()? clock,
  }) : _firestore = firestore,
       _clock = clock ?? DateTime.now;

  final FirebaseFirestore _firestore;
  final DateTime Function() _clock;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection(viewingRequestsCollection);

  @override
  Future<ViewingRequest> create(ViewingRequest request) async {
    if (!request.proposedDateTime.isAfter(_clock())) {
      throw ArgumentError('The proposed viewing time must be in the future.');
    }

    final document = _collection.doc(request.id);

    if ((await document.get()).exists) {
      throw StateError('A request with ID ${request.id} already exists.');
    }

    await document.set(viewingRequestToFirestore(request));

    return request;
  }

  @override
  Future<List<ViewingRequest>> listByTenant(String tenantId) async {
    final snapshot = await _collection
        .where('tenantId', isEqualTo: tenantId)
        .get();

    return List.unmodifiable(_read(snapshot.docs));
  }

  @override
  Future<List<ViewingRequest>> listByOwner(String ownerId) async {
    final snapshot = await _collection
        .where('ownerId', isEqualTo: ownerId)
        .get();

    return List.unmodifiable(_read(snapshot.docs));
  }

  @override
  Future<ViewingRequest> updateStatus(
    String requestId,
    ViewingRequestStatus status,
  ) async {
    final document = _collection.doc(requestId);
    final snapshot = await document.get();
    final data = snapshot.data();

    if (!snapshot.exists || data == null) {
      throw StateError('Request $requestId was not found.');
    }

    await document.update({'status': status.name});

    return viewingRequestFromFirestore(
      snapshot.id,
      data,
    ).copyWith(status: status);
  }

  /// Oldest request first. A document that cannot be read is skipped.
  List<ViewingRequest> _read(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    final requests = <ViewingRequest>[];

    for (final doc in docs) {
      try {
        requests.add(viewingRequestFromFirestore(doc.id, doc.data()));
      } on FormatException catch (error) {
        debugPrint('Skipping an unreadable viewing request: ${error.message}');
      }
    }

    requests.sort((a, b) => a.createdAt.compareTo(b.createdAt));

    return requests;
  }
}

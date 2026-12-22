import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/viewing_request.dart';

/// Name of the Firestore collection that holds the viewing requests.
const viewingRequestsCollection = 'viewingRequests';

/// The Firestore document for [request]. The document ID is `request.id`.
Map<String, Object?> viewingRequestToFirestore(ViewingRequest request) => {
  'listingId': request.listingId,
  'tenantId': request.tenantId,
  'ownerId': request.ownerId,
  'proposedDateTime': Timestamp.fromDate(request.proposedDateTime),
  'message': request.message,
  'status': request.status.name,
  'createdAt': Timestamp.fromDate(request.createdAt),
};

/// Reads a viewing request from a Firestore document. Throws a
/// [FormatException] when a field is missing or has the wrong type.
ViewingRequest viewingRequestFromFirestore(
  String id,
  Map<String, dynamic> data,
) {
  String text(String key) {
    final value = data[key];
    if (value is String) return value;
    throw FormatException('Viewing request $id: field "$key" must be text.');
  }

  DateTime moment(String key) {
    final value = data[key];
    if (value is Timestamp) return value.toDate();
    throw FormatException(
      'Viewing request $id: field "$key" must be a timestamp.',
    );
  }

  final message = data['message'];

  if (message != null && message is! String) {
    throw FormatException('Viewing request $id: "message" must be text.');
  }

  final statusName = text('status');
  final status = ViewingRequestStatus.values.where(
    (item) => item.name == statusName,
  );

  if (status.isEmpty) {
    throw FormatException(
      'Viewing request $id: unknown status "$statusName".',
    );
  }

  return ViewingRequest(
    id: id,
    listingId: text('listingId'),
    tenantId: text('tenantId'),
    ownerId: text('ownerId'),
    proposedDateTime: moment('proposedDateTime'),
    message: message as String?,
    status: status.first,
    createdAt: moment('createdAt'),
  );
}

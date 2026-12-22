import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/features/listings/data/viewing_request_firestore_mapper.dart';
import 'package:kiray_bet/features/listings/domain/viewing_request.dart';

ViewingRequest _request({String? message = 'Saturday morning?'}) =>
    ViewingRequest(
      id: 'viewing-1',
      listingId: 'bole-01',
      tenantId: 'tenant-1',
      ownerId: 'owner-1',
      proposedDateTime: DateTime.utc(2026, 12, 20, 7),
      message: message,
      status: ViewingRequestStatus.accepted,
      createdAt: DateTime.utc(2026, 12, 10, 9),
    );

void _expectSame(ViewingRequest actual, ViewingRequest expected) {
  expect(
    actual.proposedDateTime.isAtSameMomentAs(expected.proposedDateTime),
    isTrue,
  );
  expect(actual.createdAt.isAtSameMomentAs(expected.createdAt), isTrue);
  expect(
    actual.copyWith(
      proposedDateTime: expected.proposedDateTime,
      createdAt: expected.createdAt,
    ),
    expected,
  );
}

void main() {
  test('a request survives the round trip through a document', () {
    final request = _request();

    _expectSame(
      viewingRequestFromFirestore(
        request.id,
        viewingRequestToFirestore(request),
      ),
      request,
    );
  });

  test('a request without a message round-trips', () {
    final request = _request(message: null);

    final read = viewingRequestFromFirestore(
      request.id,
      viewingRequestToFirestore(request),
    );

    expect(read.message, isNull);
  });

  test('dates are stored as Firestore timestamps', () {
    final document = viewingRequestToFirestore(_request());

    expect(document['proposedDateTime'], isA<Timestamp>());
    expect(document['createdAt'], isA<Timestamp>());
    expect(document['status'], 'accepted');
  });

  test('rejects a missing field', () {
    final document = {...viewingRequestToFirestore(_request())}
      ..remove('tenantId');

    expect(
      () => viewingRequestFromFirestore('viewing-1', document),
      throwsFormatException,
    );
  });

  test('rejects a message that is not text', () {
    expect(
      () => viewingRequestFromFirestore('viewing-1', {
        ...viewingRequestToFirestore(_request()),
        'message': 42,
      }),
      throwsFormatException,
    );
  });

  test('rejects an unknown status', () {
    expect(
      () => viewingRequestFromFirestore('viewing-1', {
        ...viewingRequestToFirestore(_request()),
        'status': 'maybe',
      }),
      throwsFormatException,
    );
  });
}

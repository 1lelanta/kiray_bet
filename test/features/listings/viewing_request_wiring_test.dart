import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/core/constants/demo_ids.dart';
import 'package:kiray_bet/core/firebase/firebase_providers.dart';
import 'package:kiray_bet/core/localization/state_strings.dart';
import 'package:kiray_bet/features/listings/data/firestore_viewing_request_repository.dart';
import 'package:kiray_bet/features/listings/data/in_memory_viewing_request_repository.dart';
import 'package:kiray_bet/features/listings/domain/viewing_request.dart';
import 'package:kiray_bet/features/listings/presentation/listing_strings.dart';
import 'package:kiray_bet/features/listings/presentation/providers/listing_data_providers.dart';
import 'package:kiray_bet/features/listings/presentation/screens/viewing_requests_screen.dart';

/// Rejects every status change, like a server that cannot be reached.
class _FailingRepository extends InMemoryViewingRequestRepository {
  @override
  Future<ViewingRequest> updateStatus(
    String requestId,
    ViewingRequestStatus status,
  ) async => throw Exception('network unreachable');
}

void main() {
  test('without Firebase viewing requests are kept in memory', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(
      container.read(viewingRequestRepositoryProvider),
      isA<InMemoryViewingRequestRepository>(),
    );
  });

  test('with Firestore viewing requests use the Firestore repository', () {
    final container = ProviderContainer(
      overrides: [
        firestoreProvider.overrideWithValue(FakeFirebaseFirestore()),
      ],
    );
    addTearDown(container.dispose);

    expect(
      container.read(viewingRequestRepositoryProvider),
      isA<FirestoreViewingRequestRepository>(),
    );
  });

  testWidgets('a failed status change shows a message and keeps the request', (
    tester,
  ) async {
    final repository = _FailingRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentTenantIdProvider.overrideWith((ref) => null),
          currentOwnerIdProvider.overrideWith((ref) => DemoIds.owner),
          viewingRequestRepositoryProvider.overrideWith((ref) => repository),
        ],
        child: const MaterialApp(home: ViewingRequestsScreen()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text(ListingStrings.accept).first);
    await tester.pumpAndSettle();

    expect(find.text(StateStrings.saveError), findsOneWidget);
    expect(
      (await repository.listByOwner(DemoIds.owner)).first.status,
      ViewingRequestStatus.pending,
    );
  });
}

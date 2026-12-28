import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/core/constants/demo_ids.dart';
import 'package:kiray_bet/core/firebase/firebase_providers.dart';
import 'package:kiray_bet/features/authentication/presentation/providers/authentication_providers.dart';
import 'package:kiray_bet/features/listings/domain/viewing_request.dart';
import 'package:kiray_bet/features/listings/presentation/listing_strings.dart';
import 'package:kiray_bet/features/listings/presentation/providers/listing_data_providers.dart';
import 'package:kiray_bet/features/listings/presentation/providers/viewing_request_providers.dart';
import 'package:kiray_bet/features/listings/presentation/screens/viewing_requests_screen.dart';

void main() {
  testWidgets(
    'a viewing request travels from the tenant to the owner and back',
    (tester) async {
      final firestore = FakeFirebaseFirestore();
      final container = ProviderContainer(
        overrides: [firestoreProvider.overrideWithValue(firestore)],
      );
      addTearDown(container.dispose);

      await container.read(currentUserProvider.future);
      final session = container.read(currentUserProvider.notifier);

      // 1. The tenant asks for a viewing.
      await session.signIn(email: 'tenant@kiray.demo', password: 'Demo1234');
      await container
          .read(viewingRequestRepositoryProvider)
          .create(
            ViewingRequest(
              id: 'viewing-flow',
              listingId: 'bole-01',
              tenantId: DemoIds.tenant,
              ownerId: DemoIds.owner,
              proposedDateTime: DateTime.now().add(const Duration(days: 3)),
              message: 'Can I come on Saturday?',
              createdAt: DateTime.now(),
            ),
          );

      final tenantView = await container.read(
        tenantViewingRequestsProvider.future,
      );

      expect(tenantView.single.status, ViewingRequestStatus.pending);

      // 2. The owner opens Viewing requests and accepts.
      await session.signIn(email: 'owner@kiray.demo', password: 'Demo1234');
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: ViewingRequestsScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(ListingStrings.requestsForMyListings), findsOneWidget);

      await tester.tap(find.text(ListingStrings.accept));
      await tester.pumpAndSettle();

      // 3. The tenant sees the request as accepted.
      await session.signIn(email: 'tenant@kiray.demo', password: 'Demo1234');
      await tester.pumpAndSettle();

      expect(
        find.text(
          ListingStrings.viewingRequestStatusLabel(
            ViewingRequestStatus.accepted,
          ),
        ),
        findsWidgets,
      );

      final stored = await firestore
          .collection('viewingRequests')
          .doc('viewing-flow')
          .get();

      expect(stored.data()?['status'], 'accepted');
    },
  );
}

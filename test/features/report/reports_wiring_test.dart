import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/core/firebase/firebase_providers.dart';
import 'package:kiray_bet/features/authentication/presentation/providers/authentication_providers.dart';
import 'package:kiray_bet/features/report/data/firestore_reports_repository.dart';
import 'package:kiray_bet/features/report/data/in_memory_reports_repository.dart';
import 'package:kiray_bet/features/report/presentation/providers/reports_providers.dart';

void main() {
  test('without Firebase reports are kept in memory', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(
      container.read(reportsRepositoryProvider),
      isA<InMemoryReportsRepository>(),
    );
  });

  test('with Firestore reports use the Firestore repository', () {
    final container = ProviderContainer(
      overrides: [firestoreProvider.overrideWithValue(FakeFirebaseFirestore())],
    );
    addTearDown(container.dispose);

    expect(
      container.read(reportsRepositoryProvider),
      isA<FirestoreReportsRepository>(),
    );
  });

  test(
    'a report submitted through the notifier is stored in Firestore',
    () async {
      final firestore = FakeFirebaseFirestore();
      final container = ProviderContainer(
        overrides: [firestoreProvider.overrideWithValue(firestore)],
      );
      addTearDown(container.dispose);

      await container.read(currentUserProvider.future);
      await container
          .read(currentUserProvider.notifier)
          .signIn(email: 'tenant@kiray.demo', password: 'Demo1234');

      await container.read(reportsProvider.future);
      await container
          .read(reportsProvider.notifier)
          .submit(listingId: 'bole-01', reason: 'Fake listing');

      final stored = await firestore.collection('reports').get();

      expect(stored.docs, hasLength(1));
      expect(stored.docs.single.data()['listingId'], 'bole-01');
    },
  );
}

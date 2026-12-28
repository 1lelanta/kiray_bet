import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/firebase/firebase_providers.dart';
import '../../../../features/authentication/presentation/providers/authentication_providers.dart';
import '../../data/firestore_reports_repository.dart';
import '../../data/in_memory_reports_repository.dart';
import '../../domain/report.dart';
import '../../domain/reports_repository.dart';

/// Reports are stored in Cloud Firestore when Firebase is available, and in
/// memory otherwise.
final reportsRepositoryProvider = Provider<ReportsRepository>((ref) {
  final firestore = ref.watch(firestoreProvider);

  if (firestore == null) return InMemoryReportsRepository();

  return FirestoreReportsRepository(firestore);
});

final reportsProvider =
    AsyncNotifierProvider<ReportsNotifier, List<Report>>(
  ReportsNotifier.new,
);

class ReportsNotifier extends AsyncNotifier<List<Report>> {
  @override
  Future<List<Report>> build() {
    // Reload when another user signs in: the rules depend on who asks.
    ref.watch(currentUserProvider.select((user) => user.value?.id));
    return ref.read(reportsRepositoryProvider).list();
  }

  Future<void> submit({
    required String listingId,
    required String reason,
  }) async {
    final user = ref.read(currentUserProvider).value;

    if (user == null) {
      throw StateError('You must sign in before submitting a report.');
    }

    final report = Report(
      id: 'report-${DateTime.now().microsecondsSinceEpoch}',
      listingId: listingId,
      reporterId: user.id,
      reason: reason,
      createdAt: DateTime.now(),
      resolved: false,
    );

    final repository = ref.read(reportsRepositoryProvider);

    try {
      await repository.submit(report);
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      rethrow;
    }

    // Only an admin may list every report, so a refused reload is expected.
    try {
      final updated = await repository.list();
      if (ref.mounted) state = AsyncData(updated);
    } catch (_) {}
  }

  Future<void> resolve(String reportId) async {
    final repository = ref.read(reportsRepositoryProvider);

    try {
      await repository.resolve(reportId);
      state = AsyncData(await repository.list());
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      rethrow;
    }
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(reportsRepositoryProvider).list(),
    );
  }
}

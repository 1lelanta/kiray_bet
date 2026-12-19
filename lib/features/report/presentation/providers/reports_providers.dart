import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../features/authentication/presentation/providers/authentication_providers.dart';
import '../../data/in_memory_reports_repository.dart';
import '../../domain/report.dart';
import '../../domain/reports_repository.dart';

final reportsRepositoryProvider = Provider<ReportsRepository>(
  (ref) => InMemoryReportsRepository(),
);

final reportsProvider =
    AsyncNotifierProvider<ReportsNotifier, List<Report>>(
  ReportsNotifier.new,
);

class ReportsNotifier extends AsyncNotifier<List<Report>> {
  @override
  Future<List<Report>> build() {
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
      state = AsyncData(await repository.list());
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      rethrow;
    }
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

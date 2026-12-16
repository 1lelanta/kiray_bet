import 'report.dart';

abstract interface class ReportsRepository {
  Future<void> submit(Report report);

  Future<List<Report>> list();

  Future<void> resolve(String reportId);
}

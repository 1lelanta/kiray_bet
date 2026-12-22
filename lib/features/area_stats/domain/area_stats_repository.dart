import 'area_stat.dart';

/// Average rents per area.
///
/// Methods throw an `AreaStatsException` when the statistics cannot be loaded.
abstract interface class AreaStatsRepository {
  /// The average for [neighbourhood] and [bedrooms], or `null` when the
  /// service has no data for them.
  Future<AreaStat?> getAreaStat({
    required String neighbourhood,
    required int bedrooms,
  });

  /// Every statistic that matches the given filters (all of them without
  /// filters). An empty list means nothing matches.
  Future<List<AreaStat>> getAreaStats({
    String? subCity,
    String? neighbourhood,
    int? bedrooms,
  });
}

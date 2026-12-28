import '../domain/area_stat.dart';
import '../domain/area_stats_repository.dart';

/// Sample statistics for a few of the seeded neighbourhoods. They are
/// illustrative, like the data of the real service.
final sampleAreaStats = <AreaStat>[
  AreaStat(
    subCity: 'Bole',
    neighbourhood: 'Bole Atlas',
    bedrooms: 2,
    averageRentBirr: 32500,
    sampleCount: 14,
    updatedAt: DateTime.utc(2026, 12, 1),
  ),
  AreaStat(
    subCity: 'Bole',
    neighbourhood: 'Old Airport',
    bedrooms: 3,
    averageRentBirr: 48500,
    sampleCount: 9,
    updatedAt: DateTime.utc(2026, 12, 1),
  ),
  AreaStat(
    subCity: 'Yeka',
    neighbourhood: 'Megenagna',
    bedrooms: 2,
    averageRentBirr: 26500,
    sampleCount: 11,
    updatedAt: DateTime.utc(2026, 12, 1),
  ),
  AreaStat(
    subCity: 'Kirkos',
    neighbourhood: 'Kazanchis',
    bedrooms: 3,
    averageRentBirr: 44000,
    sampleCount: 7,
    updatedAt: DateTime.utc(2026, 12, 1),
  ),
];

/// An [AreaStatsRepository] that answers from a fixed list (tests, and the app
/// when the REST service is not wired in).
class InMemoryAreaStatsRepository implements AreaStatsRepository {
  InMemoryAreaStatsRepository({List<AreaStat>? stats})
    : _stats = [...(stats ?? sampleAreaStats)];

  final List<AreaStat> _stats;

  @override
  Future<AreaStat?> getAreaStat({
    required String neighbourhood,
    required int bedrooms,
  }) async {
    for (final stat in _stats) {
      if (_same(stat.neighbourhood, neighbourhood) &&
          stat.bedrooms == bedrooms) {
        return stat;
      }
    }

    return null;
  }

  @override
  Future<List<AreaStat>> getAreaStats({
    String? subCity,
    String? neighbourhood,
    int? bedrooms,
  }) async {
    return List.unmodifiable(
      _stats.where(
        (stat) =>
            (subCity == null || _same(stat.subCity, subCity)) &&
            (neighbourhood == null ||
                _same(stat.neighbourhood, neighbourhood)) &&
            (bedrooms == null || stat.bedrooms == bedrooms),
      ),
    );
  }

  static bool _same(String a, String b) =>
      a.trim().toLowerCase() == b.trim().toLowerCase();
}

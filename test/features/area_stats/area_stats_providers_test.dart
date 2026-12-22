import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/features/area_stats/data/in_memory_area_stats_repository.dart';
import 'package:kiray_bet/features/area_stats/domain/area_stat.dart';
import 'package:kiray_bet/features/area_stats/domain/area_stats_repository.dart';
import 'package:kiray_bet/features/area_stats/presentation/providers/area_stats_providers.dart';

class _CountingRepository extends InMemoryAreaStatsRepository
    implements AreaStatsRepository {
  int lookups = 0;

  @override
  Future<AreaStat?> getAreaStat({
    required String neighbourhood,
    required int bedrooms,
  }) {
    lookups++;
    return super.getAreaStat(neighbourhood: neighbourhood, bedrooms: bedrooms);
  }
}

void main() {
  test('AreaStatQuery compares by value', () {
    const a = AreaStatQuery(neighbourhood: 'Bole Atlas', bedrooms: 2);
    const b = AreaStatQuery(neighbourhood: 'Bole Atlas', bedrooms: 2);
    const c = AreaStatQuery(neighbourhood: 'Bole Atlas', bedrooms: 3);

    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(a, isNot(c));
  });

  test('looks the statistic up once for the same query', () async {
    final repository = _CountingRepository();
    final container = ProviderContainer(
      overrides: [areaStatsRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);

    const query = AreaStatQuery(neighbourhood: 'Bole Atlas', bedrooms: 2);

    final first = await container.read(areaStatProvider(query).future);
    final second = await container.read(areaStatProvider(query).future);

    expect(first?.averageRentBirr, 32500);
    expect(second, first);
    expect(repository.lookups, 1);
  });

  test('gives null when the service has no data for the area', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final stat = await container.read(
      areaStatProvider(
        const AreaStatQuery(neighbourhood: 'Nowhere', bedrooms: 2),
      ).future,
    );

    expect(stat, isNull);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/features/area_stats/data/in_memory_area_stats_repository.dart';
import 'package:kiray_bet/features/area_stats/domain/area_stat.dart';

void main() {
  group('compareToAverage', () {
    test('a rent close to the average is in line', () {
      expect(compareToAverage(32500, 32500).level, RentLevel.inLine);
      expect(compareToAverage(34000, 32500).level, RentLevel.inLine);
      expect(compareToAverage(31000, 32500).level, RentLevel.inLine);
    });

    test('a higher rent is above, with the percentage', () {
      final result = compareToAverage(39000, 32500);

      expect(result.level, RentLevel.above);
      expect(result.percent, 20);
    });

    test('a lower rent is below, with the percentage', () {
      final result = compareToAverage(26000, 32500);

      expect(result.level, RentLevel.below);
      expect(result.percent, 20);
    });

    test('an average of zero is treated as in line', () {
      expect(compareToAverage(10000, 0).level, RentLevel.inLine);
    });
  });

  group('InMemoryAreaStatsRepository', () {
    final repository = InMemoryAreaStatsRepository();

    test('finds a statistic regardless of case', () async {
      final stat = await repository.getAreaStat(
        neighbourhood: 'bole atlas',
        bedrooms: 2,
      );

      expect(stat?.averageRentBirr, 32500);
    });

    test('returns null for an unknown area or bedroom count', () async {
      expect(
        await repository.getAreaStat(neighbourhood: 'Nowhere', bedrooms: 2),
        isNull,
      );
      expect(
        await repository.getAreaStat(neighbourhood: 'Bole Atlas', bedrooms: 9),
        isNull,
      );
    });

    test('filters the list', () async {
      expect(await repository.getAreaStats(subCity: 'Bole'), hasLength(2));
      expect(await repository.getAreaStats(bedrooms: 3), hasLength(2));
      expect(await repository.getAreaStats(), hasLength(4));
    });
  });
}

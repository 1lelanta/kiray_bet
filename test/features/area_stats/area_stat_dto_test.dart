import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/features/area_stats/data/area_stat_dto.dart';
import 'package:kiray_bet/features/area_stats/domain/area_stat.dart';

Map<String, dynamic> _json({Map<String, dynamic> overrides = const {}}) => {
  'subCity': 'Bole',
  'neighbourhood': 'Bole Atlas',
  'bedrooms': 2,
  'averageRentBirr': 32500,
  'sampleCount': 14,
  'updatedAt': '2026-12-01T00:00:00Z',
  ...overrides,
};

void main() {
  test('reads a statistic and maps it to the domain model', () {
    final stat = AreaStatDto.fromJson(_json()).toDomain();

    expect(
      stat,
      AreaStat(
        subCity: 'Bole',
        neighbourhood: 'Bole Atlas',
        bedrooms: 2,
        averageRentBirr: 32500,
        sampleCount: 14,
        updatedAt: DateTime.utc(2026, 12, 1),
      ),
    );
  });

  test('rejects a missing field', () {
    final json = _json()..remove('averageRentBirr');

    expect(() => AreaStatDto.fromJson(json), throwsFormatException);
  });

  test('rejects a field of the wrong type', () {
    expect(
      () => AreaStatDto.fromJson(_json(overrides: {'bedrooms': 'two'})),
      throwsFormatException,
    );
    expect(
      () =>
          AreaStatDto.fromJson(_json(overrides: {'averageRentBirr': 32500.5})),
      throwsFormatException,
    );
    expect(
      () => AreaStatDto.fromJson(_json(overrides: {'neighbourhood': ''})),
      throwsFormatException,
    );
  });

  test('rejects a date that cannot be parsed', () {
    final dto = AreaStatDto.fromJson(_json(overrides: {'updatedAt': 'soon'}));

    expect(dto.toDomain, throwsFormatException);
  });
}

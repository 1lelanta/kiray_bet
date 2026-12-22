import '../domain/area_stat.dart';

/// The JSON shape of a statistic, as sent by the service.
class AreaStatDto {
  const AreaStatDto({
    required this.subCity,
    required this.neighbourhood,
    required this.bedrooms,
    required this.averageRentBirr,
    required this.sampleCount,
    required this.updatedAt,
  });

  /// Reads one statistic. Throws a [FormatException] when a field is missing
  /// or has the wrong type.
  factory AreaStatDto.fromJson(Map<String, dynamic> json) {
    String text(String key) {
      final value = json[key];
      if (value is String && value.isNotEmpty) return value;
      throw FormatException('Field "$key" must be a non-empty string.');
    }

    int number(String key) {
      final value = json[key];
      if (value is int) return value;
      throw FormatException('Field "$key" must be a whole number.');
    }

    return AreaStatDto(
      subCity: text('subCity'),
      neighbourhood: text('neighbourhood'),
      bedrooms: number('bedrooms'),
      averageRentBirr: number('averageRentBirr'),
      sampleCount: number('sampleCount'),
      updatedAt: text('updatedAt'),
    );
  }

  final String subCity;
  final String neighbourhood;
  final int bedrooms;
  final int averageRentBirr;
  final int sampleCount;
  final String updatedAt;

  /// Maps the DTO to the domain model. Throws a [FormatException] when
  /// [updatedAt] is not a valid date.
  AreaStat toDomain() => AreaStat(
    subCity: subCity,
    neighbourhood: neighbourhood,
    bedrooms: bedrooms,
    averageRentBirr: averageRentBirr,
    sampleCount: sampleCount,
    updatedAt: DateTime.parse(updatedAt),
  );
}

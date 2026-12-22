/// The average monthly rent for homes with [bedrooms] bedrooms in one
/// neighbourhood, as reported by the statistics service.
class AreaStat {
  const AreaStat({
    required this.subCity,
    required this.neighbourhood,
    required this.bedrooms,
    required this.averageRentBirr,
    required this.sampleCount,
    required this.updatedAt,
  });

  final String subCity;
  final String neighbourhood;
  final int bedrooms;
  final int averageRentBirr;

  /// How many listings the average is based on.
  final int sampleCount;
  final DateTime updatedAt;

  @override
  bool operator ==(Object other) =>
      other is AreaStat &&
      other.subCity == subCity &&
      other.neighbourhood == neighbourhood &&
      other.bedrooms == bedrooms &&
      other.averageRentBirr == averageRentBirr &&
      other.sampleCount == sampleCount &&
      other.updatedAt == updatedAt;

  @override
  int get hashCode => Object.hash(
    subCity,
    neighbourhood,
    bedrooms,
    averageRentBirr,
    sampleCount,
    updatedAt,
  );

  @override
  String toString() =>
      'AreaStat($neighbourhood, $bedrooms bedrooms, $averageRentBirr Birr)';
}

enum RentLevel { above, below, inLine }

/// How a listing's rent compares with the average of its area.
class RentComparison {
  const RentComparison(this.level, this.percent);

  final RentLevel level;

  /// The absolute difference in whole percent (0 when [level] is `inLine`).
  final int percent;
}

/// Rents within this many percent of the average count as "in line".
const rentComparisonTolerancePercent = 5;

/// Compares [rentBirr] with [averageBirr].
RentComparison compareToAverage(int rentBirr, int averageBirr) {
  if (averageBirr <= 0) return const RentComparison(RentLevel.inLine, 0);

  final difference = (rentBirr - averageBirr) / averageBirr * 100;

  if (difference.abs() <= rentComparisonTolerancePercent) {
    return const RentComparison(RentLevel.inLine, 0);
  }

  return RentComparison(
    difference > 0 ? RentLevel.above : RentLevel.below,
    difference.abs().round(),
  );
}

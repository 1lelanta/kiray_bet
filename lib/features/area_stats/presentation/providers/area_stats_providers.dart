import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/in_memory_area_stats_repository.dart';
import '../../domain/area_stat.dart';
import '../../domain/area_stats_repository.dart';

/// Defaults to sample data so tests and offline development need no service.
/// `bootstrap.dart` overrides it with the HTTP repository.
final areaStatsRepositoryProvider = Provider<AreaStatsRepository>(
  (ref) => InMemoryAreaStatsRepository(),
);

/// What to look up: the neighbourhood and the number of bedrooms.
class AreaStatQuery {
  const AreaStatQuery({required this.neighbourhood, required this.bedrooms});

  final String neighbourhood;
  final int bedrooms;

  @override
  bool operator ==(Object other) =>
      other is AreaStatQuery &&
      other.neighbourhood == neighbourhood &&
      other.bedrooms == bedrooms;

  @override
  int get hashCode => Object.hash(neighbourhood, bedrooms);
}

/// The average for one query. `null` data means the service has no figure.
final areaStatProvider = FutureProvider.family<AreaStat?, AreaStatQuery>(
  (ref, query) => ref
      .watch(areaStatsRepositoryProvider)
      .getAreaStat(
        neighbourhood: query.neighbourhood,
        bedrooms: query.bedrooms,
      ),
  // The card has its own retry button, so automatic retries are turned off.
  retry: (_, _) => null,
);

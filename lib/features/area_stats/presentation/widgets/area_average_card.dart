import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/formatters/birr_formatter.dart';
import '../../../../core/localization/common_strings.dart';
import '../../../listings/domain/listing.dart';
import '../../domain/area_stat.dart';
import '../area_stats_strings.dart';
import '../providers/area_stats_providers.dart';

/// "Average rent in this area" for a listing, with loading, error and
/// no-data states.
class AreaAverageCard extends ConsumerWidget {
  const AreaAverageCard({super.key, required this.listing});

  final Listing listing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = AreaStatQuery(
      neighbourhood: listing.neighbourhood,
      bedrooms: listing.bedrooms,
    );

    return AreaAverageView(
      value: ref.watch(areaStatProvider(query)),
      listingRentBirr: listing.monthlyRentBirr,
      onRetry: () => ref.invalidate(areaStatProvider(query)),
    );
  }
}

/// The card itself, driven by an [AsyncValue] so every state can be tested
/// without a provider.
class AreaAverageView extends StatelessWidget {
  const AreaAverageView({
    super.key,
    required this.value,
    required this.listingRentBirr,
    this.onRetry,
  });

  final AsyncValue<AreaStat?> value;
  final int listingRentBirr;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AreaStatsStrings.title,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            value.when(
              loading: () =>
                  LinearProgressIndicator(
                semanticsLabel: AreaStatsStrings.title,
              ),
              error: (error, stackTrace) => _ErrorRow(onRetry: onRetry),
              data: (stat) => stat == null
                  ? Text(AreaStatsStrings.noData)
                  : _AverageDetails(
                      stat: stat,
                      listingRentBirr: listingRentBirr,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AverageDetails extends StatelessWidget {
  const _AverageDetails({required this.stat, required this.listingRentBirr});

  final AreaStat stat;
  final int listingRentBirr;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;
    final comparison = compareToAverage(listingRentBirr, stat.averageRentBirr);

    final message = switch (comparison.level) {
      RentLevel.above => AreaStatsStrings.above(comparison.percent),
      RentLevel.below => AreaStatsStrings.below(comparison.percent),
      RentLevel.inLine => AreaStatsStrings.inLine,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          formatBirr(stat.averageRentBirr, languageCode),
          style: theme.textTheme.titleLarge?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          AreaStatsStrings.basedOn(stat.sampleCount),
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 8),
        Text(message),
      ],
    );
  }
}

class _ErrorRow extends StatelessWidget {
  const _ErrorRow({this.onRetry});

  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          Icons.error_outline,
          color: Theme.of(context).colorScheme.error,
        ),
        const SizedBox(width: 8),
        Expanded(child: Text(AreaStatsStrings.loadError)),
        if (onRetry != null)
          TextButton(
            onPressed: onRetry,
            child: Text(CommonStrings.tryAgain),
          ),
      ],
    );
  }
}

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/constants/route_names.dart';
import '../../../../../core/constants/route_paths.dart';
import '../../../../../core/formatters/birr_formatter.dart';
import '../../../../../core/localization/l10n.dart';
import '../../../../../core/widgets/app_scaffold.dart';
import '../../../../../core/widgets/async_value_view.dart';
import '../../../../../core/widgets/empty_state.dart';
import '../../../listings/domain/listing.dart';
import '../compare_strings.dart';
import '../providers/compare_providers.dart';

/// Displays 2 or 3 selected listings side by side for easy comparison.
class CompareResultScreen extends ConsumerWidget {
  const CompareResultScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listingsAsync = ref.watch(comparedListingsProvider);

    return AppScaffold(
      title: CompareStrings.resultTitle,
      padding: EdgeInsets.zero,
      body: AsyncValueView<List<Listing>>(
        value: listingsAsync,
        onRetry: () => ref.invalidate(comparedListingsProvider),
        isEmpty: (items) => items.length < minCompareSelections,
        emptyBuilder: () => EmptyState(
          icon: Icons.compare_arrows,
          title: CompareStrings.needAtLeastTwo,
          actionLabel: CompareStrings.selectListings,
          onAction: () => context.goNamed(RouteNames.compare),
        ),
        errorMessage: CompareStrings.loadError,
        dataBuilder: (listings) => _ComparisonTable(listings: listings),
      ),
    );
  }
}

class _ComparisonTable extends StatelessWidget {
  const _ComparisonTable({required this.listings});

  final List<Listing> listings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;
    final lowestRent = listings.map((l) => l.monthlyRentBirr).reduce(math.min);

    String rentPerSqm(Listing listing) {
      if (listing.areaSqm <= 0) return '—';
      final perSqm = (listing.monthlyRentBirr / listing.areaSqm).round();
      return formatBirr(perSqm, languageCode);
    }

    final rows = <(String, List<Widget>)>[
      (
        CompareStrings.monthlyRent,
        [
          for (final listing in listings)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  formatBirr(listing.monthlyRentBirr, languageCode),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: listing.monthlyRentBirr == lowestRent
                        ? theme.colorScheme.primary
                        : null,
                  ),
                ),
                if (listing.monthlyRentBirr == lowestRent)
                  Text(
                    CompareStrings.lowestRent,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
        ],
      ),
      (
        CompareStrings.pricePerSqm,
        [for (final listing in listings) Text(rentPerSqm(listing))],
      ),
      (
        CompareStrings.deposit,
        [
          for (final listing in listings)
            Text(CompareStrings.monthsCount(listing.depositMonths)),
        ],
      ),
      (
        CompareStrings.bedrooms,
        [for (final listing in listings) Text('${listing.bedrooms}')],
      ),
      (
        CompareStrings.bathrooms,
        [for (final listing in listings) Text('${listing.bathrooms}')],
      ),
      (
        CompareStrings.area,
        [
          for (final listing in listings)
            Text('${listing.areaSqm.toStringAsFixed(0)} m²'),
        ],
      ),
      (
        CompareStrings.location,
        [
          for (final listing in listings)
            Text(
              '${L10n.localizedSubCity(listing.subCity)}\n'
              '${L10n.localizedNeighbourhood(listing.neighbourhood)}',
            ),
        ],
      ),
      (
        CompareStrings.amenities,
        [
          for (final listing in listings)
            Text(
              listing.amenities.isEmpty
                  ? CompareStrings.none
                  : listing.amenities.join(', '),
            ),
        ],
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 620) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (var index = 0; index < listings.length; index++) ...[
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () => context.push(
                            RoutePaths.listingDetailPath(listings[index].id),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 16,
                                  child: Text('${index + 1}'),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    L10n.localizedListingTitle(listings[index]),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(
                                          color: theme.colorScheme.primary,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                ),
                                const Icon(Icons.open_in_new, size: 18),
                              ],
                            ),
                          ),
                        ),
                        const Divider(height: 24),
                        for (final (label, cells) in rows) ...[
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  width: 112,
                                  child: Text(
                                    label,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(child: cells[index]),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ],
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: DataTable(
            headingRowHeight: 72,
            dataRowMinHeight: 52,
            dataRowMaxHeight: 92,
            columnSpacing: 20,
            columns: [
              DataColumn(
                label: Text(
                  CompareStrings.property,
                  style: theme.textTheme.titleSmall,
                ),
              ),
              for (final listing in listings)
                DataColumn(
                  label: SizedBox(
                    width: 150,
                    child: InkWell(
                      onTap: () => context.push(
                        RoutePaths.listingDetailPath(listing.id),
                      ),
                      child: Text(
                        L10n.localizedListingTitle(listing),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: theme.colorScheme.primary,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
            rows: [
              for (final (label, cells) in rows)
                DataRow(
                  cells: [
                    DataCell(
                      Text(
                        label,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    for (final cell in cells)
                      DataCell(SizedBox(width: 150, child: cell)),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }
}

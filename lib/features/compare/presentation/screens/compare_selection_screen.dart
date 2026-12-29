import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/constants/route_names.dart';
import '../../../../../core/formatters/birr_formatter.dart';
import '../../../../../core/localization/l10n.dart';
import '../../../../../core/widgets/async_value_view.dart';
import '../../../../../core/widgets/empty_state.dart';
import '../../../listings/domain/listing.dart';
import '../../../listings/presentation/listing_strings.dart';
import '../../../listings/presentation/providers/listing_providers.dart';
import '../compare_strings.dart';
import '../providers/compare_providers.dart';

/// Allows tenants to select 2 or 3 available listings to compare side by side.
class CompareSelectionScreen extends ConsumerWidget {
  const CompareSelectionScreen({super.key});

  void _toggleListing(
    BuildContext context,
    WidgetRef ref,
    String listingId,
  ) {
    final result = ref
        .read(compareSelectionProvider.notifier)
        .toggle(listingId);
    if (result == CompareToggleResult.limitReached) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(CompareStrings.limitReached)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listingsAsync = ref.watch(allListingsProvider);
    final selectedIds = ref.watch(compareSelectionProvider);
    final languageCode = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(CompareStrings.title)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Text(
              CompareStrings.selectHint,
              style: theme.textTheme.bodyMedium,
            ),
          ),
          Expanded(
            child: AsyncValueView<List<Listing>>(
              value: listingsAsync,
              onRetry: () => ref.invalidate(allListingsProvider),
              isEmpty: (items) =>
                  items.every((l) => l.status != ListingStatus.available),
              emptyBuilder: () => EmptyState(
                icon: Icons.compare_arrows,
                title: CompareStrings.emptyListings,
              ),
              errorMessage: CompareStrings.loadError,
              dataBuilder: (items) {
                final available = items
                    .where((l) => l.status == ListingStatus.available)
                    .toList();
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  itemCount: available.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final listing = available[index];
                    final isSelected = selectedIds.contains(listing.id);
                    return Card(
                      color: isSelected
                          ? theme.colorScheme.primaryContainer.withValues(
                              alpha: 0.35,
                            )
                          : null,
                      child: CheckboxListTile(
                        key: Key('compare-item-${listing.id}'),
                        value: isSelected,
                        onChanged: (_) =>
                            _toggleListing(context, ref, listing.id),
                        title: Text(L10n.localizedListingTitle(listing)),
                        subtitle: Text(
                          '${formatBirr(listing.monthlyRentBirr, languageCode)} · '
                          '${L10n.localizedSubCity(listing.subCity)}, '
                          '${L10n.localizedNeighbourhood(listing.neighbourhood)}\n'
                          '${listing.bedrooms} ${ListingStrings.bedroomCount} · '
                          '${listing.bathrooms} ${ListingStrings.bathroomCount} · '
                          '${listing.areaSqm.toStringAsFixed(0)} m²',
                        ),
                        isThreeLine: true,
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            border: Border(
              top: BorderSide(color: theme.colorScheme.outlineVariant),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  CompareStrings.selectedCount(
                    selectedIds.length,
                    maxCompareSelections,
                  ),
                  style: theme.textTheme.titleSmall,
                ),
              ),
              if (selectedIds.isNotEmpty)
                TextButton(
                  key: const Key('compare-clear-button'),
                  onPressed: () =>
                      ref.read(compareSelectionProvider.notifier).clear(),
                  child: Text(CompareStrings.clear),
                ),
              const SizedBox(width: 8),
              FilledButton(
                key: const Key('compare-submit-button'),
                onPressed: selectedIds.length >= minCompareSelections
                    ? () => context.pushNamed(RouteNames.compareResult)
                    : null,
                child: Text(CompareStrings.compareNow),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

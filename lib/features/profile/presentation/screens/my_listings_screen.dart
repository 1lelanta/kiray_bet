import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/formatters/birr_formatter.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../listings/domain/listing.dart';
import '../../../listings/presentation/listing_strings.dart';
import '../../../listings/presentation/providers/listing_data_providers.dart';
import '../../../listings/presentation/providers/listing_providers.dart';
import '../../../../core/widgets/async_value_view.dart';

class MyListingsScreen extends ConsumerWidget {
  const MyListingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listings = ref.watch(currentOwnerListingsProvider);

    return AppScaffold(
      title: ListingStrings.myListings,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(RoutePaths.post),
        icon: Icon(Icons.add),
        label: Text(ListingStrings.add),
      ),
      body: AsyncValueView<List<Listing>>(
        value: listings,
        onRetry: () {
          ref.invalidate(currentOwnerListingsProvider);
        },
        isEmpty: (items) => items.isEmpty,
        emptyBuilder: () => EmptyState(
          icon: Icons.list_alt_outlined,
          title: ListingStrings.noOwnerListings,
        ),
        errorMessage: ListingStrings.error,
        dataBuilder: (items) => ListView.separated(
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) =>
              _OwnerListingTile(listing: items[index]),
        ),
      ),
    );
  }
}

class _OwnerListingTile extends ConsumerWidget {
  const _OwnerListingTile({required this.listing});
  final Listing listing;
  @override
  Widget build(BuildContext context, WidgetRef ref) => Card(
    child: ListTile(
      title: Text(L10n.localizedListingTitle(listing)),
      subtitle: Text(
        '${ListingStrings.listingStatusLabel(listing.status)} · ${formatBirr(listing.monthlyRentBirr, Localizations.localeOf(context).languageCode)}',
      ),
      onTap: () => context.push(RoutePaths.listingEditPath(listing.id)),
      trailing: PopupMenuButton<ListingStatus>(
        onSelected: (status) async {
          await ref
              .read(listingRepositoryProvider)
              .updateListingStatus(listing.id, status);
          ref.invalidate(currentOwnerListingsProvider);
          ref.invalidate(allListingsProvider);
          ref.invalidate(listingByIdProvider(listing.id));
        },
        itemBuilder: (context) => [
          PopupMenuItem(
            value: ListingStatus.available,
            child: Text(ListingStrings.markAvailable),
          ),
          PopupMenuItem(
            value: ListingStatus.rented,
            child: Text(ListingStrings.markRented),
          ),
        ],
      ),
    ),
  );
}

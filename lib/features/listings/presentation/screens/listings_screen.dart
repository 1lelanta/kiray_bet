import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_names.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/offline_banner.dart';
import '../../../../core/state/served_from_cache_provider.dart';
import '../listing_strings.dart';
import '../providers/listing_providers.dart';
import '../widgets/listing_card.dart';

import 'package:kiray_bet/features/favorites/presentation/widgets/favorite_button.dart';

class ListingsScreen extends ConsumerWidget {
  const ListingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listings = ref.watch(filteredListingsProvider);
    final count = ref.watch(listingFilterProvider).activeCount;
    final offline = ref.watch(servedFromCacheProvider);

    return AppScaffold(
      title: ListingStrings.browse,
      actions: [
        IconButton(
          tooltip: ListingStrings.map,
          onPressed: () => context.pushNamed(RouteNames.listingMap),
          icon: const Icon(Icons.map_outlined),
        ),
        IconButton(
          tooltip: ListingStrings.myListings,
          onPressed: () => context.pushNamed(RouteNames.myListings),
          icon: const Icon(Icons.list_alt_outlined),
        ),
        IconButton(
          tooltip: ListingStrings.viewingRequests,
          onPressed: () => context.pushNamed(RouteNames.viewingRequests),
          icon: const Icon(Icons.event_note_outlined),
        ),
        IconButton(
          tooltip: ListingStrings.filter,
          onPressed: () => context.pushNamed(RouteNames.listingFilter),
          icon: Badge(
            label: Text('$count'),
            isLabelVisible: count > 0,
            child: const Icon(Icons.tune),
          ),
        ),
      ],
      body: Column(
        children: [
          if (offline) const OfflineBanner(),
          Expanded(
            child: AsyncValueView(
              value: listings,

              // Retry the original listings request.
              onRetry: () {
                ref.invalidate(allListingsProvider);
              },

              // Determine whether the result is empty.
              isEmpty: (items) => items.isEmpty,

              // Display a customized empty state.
              emptyBuilder: () => EmptyState(
                icon: Icons.search_off,
                title: ListingStrings.empty,
              ),

              // Display successfully loaded listings.
              dataBuilder: (items) {
                return ListView.separated(
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    return ListingCard(
                      listing: items[index],
                      trailing: FavoriteButton(listingId: items[index].id),
                    );
                  },
                );
              },

              errorMessage: ListingStrings.error,
            ),
          ),
        ],
      ),
    );
  }
}

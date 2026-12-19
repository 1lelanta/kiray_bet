import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:kiray_bet/core/widgets/app_scaffold.dart';
import 'package:kiray_bet/core/widgets/empty_state.dart';
import 'package:kiray_bet/core/widgets/async_value_view.dart';
import 'package:kiray_bet/features/authentication/presentation/providers/authentication_providers.dart';
import 'package:kiray_bet/features/favorites/presentation/providers/favorites_providers.dart';
import 'package:kiray_bet/features/favorites/presentation/favorites_strings.dart';
import 'package:kiray_bet/features/favorites/presentation/widgets/favorite_button.dart';
import 'package:kiray_bet/features/listings/domain/listing.dart';
import 'package:kiray_bet/features/listings/presentation/listing_strings.dart';
import 'package:kiray_bet/features/listings/presentation/widgets/listing_card.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).value;

    if (user == null) {
      return AppScaffold(
        title: FavoritesStrings.title,
        body: EmptyState(
          icon: Icons.favorite_border,
          title: FavoritesStrings.signInPrompt,
        ),
      );
    }

    final listings = ref.watch(favoriteListingsProvider);

    return AppScaffold(
      title: FavoritesStrings.title,
      body: AsyncValueView<List<Listing>>(
        value: listings,

        onRetry: () {
          ref.invalidate(favoriteListingsProvider);
        },

        isEmpty: (items) => items.isEmpty,

        emptyBuilder: () => EmptyState(
          icon: Icons.favorite_border,
          title: FavoritesStrings.emptyTitle,
          message: FavoritesStrings.emptyMessage,
        ),

        errorMessage: FavoritesStrings.loadError,

        dataBuilder: (items) {
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final listing = items[index];

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ListingCard(
                    listing: listing,
                    trailing: FavoriteButton(listingId: listing.id),
                  ),
                  if (listing.status != ListingStatus.available)
                    Padding(
                      padding: const EdgeInsets.only(left: 12, top: 4),
                      child: Chip(
                        label: Text(
                          ListingStrings.listingStatusLabel(listing.status),
                        ),
                      ),
                    ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

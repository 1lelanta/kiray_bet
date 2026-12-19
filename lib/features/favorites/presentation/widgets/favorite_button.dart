import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kiray_bet/features/authentication/presentation/providers/authentication_providers.dart';
import 'package:kiray_bet/features/favorites/presentation/favorites_strings.dart';

import '../providers/favorites_providers.dart';

class FavoriteButton extends ConsumerWidget {
  const FavoriteButton({super.key, required this.listingId});

  final String listingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).value;
    final favoritesAsync = ref.watch(favoritesProvider);

    if (user == null) {
      return const SizedBox.shrink();
    }

    final isFavorite = favoritesAsync.when(
      data: (favorites) =>
          favorites.any((favorite) => favorite.listingId == listingId),
      loading: () => false,
      error: (_, _) => false,
    );

    return IconButton(
      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
      tooltip: isFavorite
          ? FavoritesStrings.removeTooltip
          : FavoritesStrings.addTooltip,
      onPressed: favoritesAsync.isLoading
          ? null
          : () async {
              await ref.read(favoritesProvider.notifier).toggle(listingId);
            },
      icon: Icon(
        isFavorite ? Icons.favorite : Icons.favorite_border,
        color: isFavorite ? Theme.of(context).colorScheme.error : null,
      ),
    );
  }
}

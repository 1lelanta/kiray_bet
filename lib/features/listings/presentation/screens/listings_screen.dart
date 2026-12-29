import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_names.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/state/served_from_cache_provider.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/offline_banner.dart';
import '../../../authentication/domain/user_profile.dart';
import '../../../authentication/presentation/providers/authentication_providers.dart';
import '../../../compare/presentation/compare_strings.dart';
import '../../../favorites/presentation/widgets/favorite_button.dart';
import '../../domain/listing_filter.dart';
import '../listing_strings.dart';
import '../providers/listing_providers.dart';
import '../widgets/listing_card.dart';

class ListingsScreen extends ConsumerWidget {
  const ListingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final listings = ref.watch(filteredListingsProvider);
    final filter = ref.watch(listingFilterProvider);
    final count = filter.activeCount;
    final offline = ref.watch(servedFromCacheProvider);
    final role = ref.watch(currentUserProvider).value?.role;
    final showCompare = role == null || role == UserRole.tenant;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        toolbarHeight: 64,
        titleSpacing: 12,
        centerTitle: false,
        title: const _SearchField(),
        actions: [
          if (showCompare)
            IconButton(
              tooltip: CompareStrings.title,
              onPressed: () => context.pushNamed(RouteNames.compare),
              icon: const Icon(Icons.compare_arrows),
            )
          else
            IconButton(
              tooltip: ListingStrings.map,
              onPressed: () => context.goNamed(RouteNames.listingMap),
              icon: const Icon(Icons.map_outlined),
            ),
          IconButton(
            tooltip: ListingStrings.refresh,
            onPressed: () => ref.invalidate(allListingsProvider),
            icon: const Icon(Icons.refresh),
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
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            if (offline) ...[
              const OfflineBanner(),
              const SizedBox(height: 8),
            ],
            if (count > 0) ...[
              _ActiveFilterStrip(filter: filter),
              const SizedBox(height: 12),
            ],
            Expanded(
              child: AsyncValueView(
                value: listings,
                onRetry: () {
                  ref.invalidate(allListingsProvider);
                },
                isEmpty: (items) => items.isEmpty,
                emptyBuilder: () => EmptyState(
                  icon: Icons.search_off,
                  title: ListingStrings.empty,
                ),
                dataBuilder: (items) {
                  return RefreshIndicator(
                    onRefresh: () => ref.refresh(allListingsProvider.future),
                    child: ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      itemCount: items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        return ListingCard(
                          listing: items[index],
                          trailing: FavoriteButton(listingId: items[index].id),
                        );
                      },
                    ),
                  );
                },
                errorMessage: ListingStrings.error,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchField extends ConsumerStatefulWidget {
  const _SearchField();

  @override
  ConsumerState<_SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends ConsumerState<_SearchField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: ref.read(listingSearchQueryProvider),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    ref.read(listingSearchQueryProvider.notifier).clear();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final query = ref.watch(listingSearchQueryProvider);
    if (query.isEmpty && _controller.text.isNotEmpty) {
      _controller.clear();
    }

    return TextField(
      key: const Key('browse-search-field'),
      controller: _controller,
      onChanged: (value) {
        ref.read(listingSearchQueryProvider.notifier).update(value);
        setState(() {});
      },
      textInputAction: TextInputAction.search,
      maxLines: 1,
      decoration: InputDecoration(
        hintText: ListingStrings.searchHint,
        isDense: true,
        constraints: const BoxConstraints(minHeight: 40, maxHeight: 48),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
        prefixIcon: const Icon(Icons.search, size: 20),
        prefixIconConstraints: const BoxConstraints(minWidth: 38),
        suffixIcon: _controller.text.isEmpty
            ? null
            : IconButton(
                tooltip: ListingStrings.clearSearch,
                onPressed: _clear,
                icon: const Icon(Icons.close, size: 18),
              ),
      ),
    );
  }
}

class _ActiveFilterStrip extends ConsumerWidget {
  const _ActiveFilterStrip({required this.filter});

  final ListingFilter filter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(listingFilterProvider.notifier);

    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          if (filter.subCity case final subCity?) ...[
            InputChip(
              label: Text(L10n.localizedSubCity(subCity)),
              onDeleted: () => notifier.update(filter.copyWith(subCity: null)),
            ),
            const SizedBox(width: 8),
          ],
          if (filter.neighbourhood case final neighbourhood?) ...[
            InputChip(
              label: Text(neighbourhood),
              onDeleted: () =>
                  notifier.update(filter.copyWith(neighbourhood: null)),
            ),
            const SizedBox(width: 8),
          ],
          if (filter.minRent case final minRent?) ...[
            InputChip(
              label: Text('${ListingStrings.minRent}: $minRent'),
              onDeleted: () => notifier.update(filter.copyWith(minRent: null)),
            ),
            const SizedBox(width: 8),
          ],
          if (filter.maxRent case final maxRent?) ...[
            InputChip(
              label: Text('${ListingStrings.maxRent}: $maxRent'),
              onDeleted: () => notifier.update(filter.copyWith(maxRent: null)),
            ),
            const SizedBox(width: 8),
          ],
          if (filter.bedrooms case final bedrooms?) ...[
            InputChip(
              label: Text('$bedrooms+ ${ListingStrings.bedroomCount}'),
              onDeleted: () => notifier.update(filter.copyWith(bedrooms: null)),
            ),
            const SizedBox(width: 8),
          ],
          for (final amenity in filter.amenities) ...[
            InputChip(
              label: Text(amenity),
              onDeleted: () => notifier.update(
                filter.copyWith(
                  amenities: [
                    for (final item in filter.amenities)
                      if (item != amenity) item,
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
          ActionChip(
            avatar: const Icon(Icons.clear, size: 18),
            label: Text(ListingStrings.clear),
            onPressed: notifier.reset,
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_names.dart';
import '../../../../core/formatters/birr_formatter.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../area_stats/presentation/widgets/area_average_card.dart';
import '../../domain/listing.dart';
import '../listing_strings.dart';
import '../providers/listing_data_providers.dart';
import '../providers/listing_providers.dart';
import '../widgets/listing_photo.dart';
import '../widgets/request_viewing_dialog.dart';

import 'package:kiray_bet/features/favorites/presentation/widgets/favorite_button.dart';

class ListingDetailScreen extends ConsumerWidget {
  const ListingDetailScreen({super.key, required this.listingId});

  final String listingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final result = ref.watch(listingByIdProvider(listingId));

    return AppScaffold(
      title: ListingStrings.details,
      body: AsyncValueView<Listing?>(
        value: result,

        onRetry: () {
          ref.invalidate(listingByIdProvider(listingId));
        },

        isEmpty: (listing) => listing == null,

        emptyBuilder: () => EmptyState(
          icon: Icons.home_work_outlined,
          title: ListingStrings.notFound,
        ),

        errorMessage: ListingStrings.error,

        dataBuilder: (listing) {
          if (listing == null) {
            return const SizedBox.shrink();
          }

          return _Details(listing: listing);
        },
      ),
    );
  }
}

class _Details extends ConsumerWidget {
  const _Details({required this.listing});
  final Listing listing;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = Localizations.localeOf(context).languageCode;
    final userId =
        ref.watch(currentTenantIdProvider) ?? ref.watch(currentOwnerIdProvider);
    final tenantId = ref.watch(currentTenantIdProvider);
    final ownerId = ref.watch(currentOwnerIdProvider);
    final isOwner = ownerId == listing.ownerId;
    final isOwnListing = isOwner || tenantId == listing.ownerId;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: FavoriteButton(listingId: listing.id),
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            height: 220,
            width: double.infinity,
            child: ListingPhoto(
              photoUrl: listing.photoUrls.isNotEmpty
                  ? listing.photoUrls.first
                  : null,
              width: double.infinity,
              height: 220,
              semanticLabel: L10n.localizedListingTitle(listing),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          L10n.localizedListingTitle(listing),
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 6),
        Text(
          formatBirr(listing.monthlyRentBirr, locale),
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 6),
        Text(
          '${L10n.localizedSubCity(listing.subCity)} · ${L10n.localizedNeighbourhood(listing.neighbourhood)}',
        ),
        const SizedBox(height: 4),
        Text(
          '${listing.bedrooms} ${ListingStrings.bedroomCount} · ${listing.bathrooms} ${ListingStrings.bathroomCount} · ${listing.areaSqm} m²',
        ),
        const SizedBox(height: 16),
        Text(
          ListingStrings.description,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 4),
        Text(L10n.localizedListingDescription(listing)),
        const SizedBox(height: 16),
        Text(
          ListingStrings.location,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 4),
        Text(listing.address),
        const SizedBox(height: 6),
        Text('${ListingStrings.deposit}: ${listing.depositMonths}'),
        if (listing.amenities.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(listing.amenities.join(' · ')),
        ],
        const SizedBox(height: 16),
        Text(
          ListingStrings.ownerContact,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 4),
        Text(ListingStrings.demoOwnerName),
        const SizedBox(height: 2),
        Text(ListingStrings.demoOwnerPhone),
        if (listing.status != ListingStatus.available) ...[
          const SizedBox(height: 12),
          Text(ListingStrings.listingStatusLabel(listing.status)),
        ],
        if (tenantId != null &&
            listing.status == ListingStatus.available &&
            !isOwnListing) ...[
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: () => showRequestViewingDialog(context, ref, listing),
            child: Text(ListingStrings.requestViewing),
          ),
        ],
        if (userId != null && !isOwner) ...[
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => context.pushNamed(
              RouteNames.report,
              pathParameters: {'listingId': listing.id},
            ),
            child: Text(ListingStrings.report),
          ),
        ],
        const SizedBox(height: 16),
        AreaAverageCard(listing: listing),
      ],
    );
  }
}

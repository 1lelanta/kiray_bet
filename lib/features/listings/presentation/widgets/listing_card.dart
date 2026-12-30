import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/constants/route_paths.dart';
import '../../../../../core/formatters/birr_formatter.dart';
import '../../../../../core/localization/l10n.dart';
import '../../domain/listing.dart';
import '../listing_strings.dart';
import '../widgets/listing_photo.dart';

class ListingCard extends StatelessWidget {
  const ListingCard({
    super.key,
    required this.listing,
    this.trailing,
    this.distanceKm,
  });

  final Listing listing;
  final Widget? trailing;
  final double? distanceKm;

  @override
  Widget build(BuildContext context) {
    final languageCode = Localizations.localeOf(context).languageCode;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.push(RoutePaths.listingDetailPath(listing.id)),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: ListingPhoto(
                  photoUrl: listing.photoUrls.isNotEmpty
                      ? listing.photoUrls.first
                      : null,
                  width: 88,
                  height: 88,
                  semanticLabel: L10n.localizedListingTitle(listing),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      L10n.localizedListingTitle(listing),
                      style: Theme.of(context).textTheme.titleMedium,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatBirr(listing.monthlyRentBirr, languageCode),
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    Text(
                      '${L10n.localizedSubCity(listing.subCity)} · ${L10n.localizedNeighbourhood(listing.neighbourhood)}',
                    ),
                    if (distanceKm != null)
                      Text(
                        ListingStrings.distanceAway(distanceKm!),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    Text(
                      '${listing.bedrooms} ${ListingStrings.bedroomCount} · ${listing.bathrooms} ${ListingStrings.bathroomCount}',
                    ),
                  ],
                ),
              ),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}

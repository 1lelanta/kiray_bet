import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../domain/listing.dart';
import '../listing_strings.dart';
import '../providers/listing_providers.dart';
import '../widgets/listing_card.dart';
import '../../../../core/widgets/async_value_view.dart';

class ListingMapScreen extends ConsumerStatefulWidget {
  const ListingMapScreen({super.key});
  @override
  ConsumerState<ListingMapScreen> createState() => _ListingMapScreenState();
}

class _ListingMapScreenState extends ConsumerState<ListingMapScreen> {
  String? _area;

  @override
  Widget build(BuildContext context) {
    final results = ref.watch(filteredListingsProvider);

    return AppScaffold(
      title: ListingStrings.map,
      body: AsyncValueView<List<Listing>>(
        value: results,
        onRetry: () {
          ref.invalidate(allListingsProvider);
        },
        errorMessage: ListingStrings.error,
        dataBuilder: (all) {
          final listings = _area == null
              ? all
              : all.where((item) => item.subCity == _area).toList();

          return Column(
            spacing: 12,
            children: [
              DropdownButtonFormField<String>(
                initialValue: _area,
                decoration: InputDecoration(
                  labelText: ListingStrings.selectedArea,
                ),
                items: [
                  DropdownMenuItem(
                    value: null,
                    child: Text(ListingStrings.any),
                  ),
                  ...L10n.englishSubCities.map(
                    (v) => DropdownMenuItem(
                      value: v,
                      child: Text(L10n.localizedSubCity(v)),
                    ),
                  ),
                ],
                onChanged: (v) => setState(() => _area = v),
              ),
              SizedBox(
                height: 210,
                child: Semantics(
                  label: ListingStrings.mapPreviewLabel,
                  hint: ListingStrings.mapPreviewHint,
                  child: LayoutBuilder(
                    builder: (context, constraints) => GestureDetector(
                      onTapUp: (event) {
                        final hit = _nearest(
                          listings,
                          event.localPosition,
                          constraints.biggest,
                        );
                        if (hit != null) {
                          context.push(RoutePaths.listingDetailPath(hit.id));
                        }
                      },
                      child: CustomPaint(
                        size: constraints.biggest,
                        painter: _AddisMapPainter(
                          listings,
                          colorScheme: Theme.of(context).colorScheme,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              OutlinedButton.icon(
                onPressed: null,
                icon: Icon(Icons.my_location),
                label: Text(ListingStrings.nearMeLater),
              ),
              Expanded(
                child: listings.isEmpty
                    ? EmptyState(
                        icon: Icons.map_outlined,
                        title: ListingStrings.empty,
                      )
                    : ListView.separated(
                        itemCount: listings.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) =>
                            ListingCard(listing: listings[index]),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Listing? _nearest(List<Listing> listings, Offset tap, Size size) {
    if (listings.isEmpty) return null;
    Listing? best;
    var bestDistance = 20.0;
    for (final item in listings) {
      final point = _point(item, size);
      final distance = (tap - point).distance;
      if (distance < bestDistance) {
        bestDistance = distance;
        best = item;
      }
    }
    return best;
  }

  Offset _point(Listing item, Size size) => Offset(
    ((item.longitude - 38.67) / (38.88 - 38.67)) * size.width,
    size.height - ((item.latitude - 8.90) / (9.10 - 8.90)) * size.height,
  );
}

class _AddisMapPainter extends CustomPainter {
  _AddisMapPainter(this.listings, {required this.colorScheme});
  final List<Listing> listings;
  final ColorScheme colorScheme;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = colorScheme.surfaceContainerHighest,
    );
    final road = Paint()
      ..color = colorScheme.surface
      ..strokeWidth = 5;
    for (var i = 1; i < 5; i++) {
      final y = size.height * i / 5;
      canvas.drawLine(Offset(0, y), Offset(size.width, y - 16), road);
    }
    for (final listing in listings) {
      final point = Offset(
        ((listing.longitude - 38.67) / .21) * size.width,
        size.height - ((listing.latitude - 8.90) / .20) * size.height,
      );
      canvas.drawCircle(point, 8, Paint()..color = colorScheme.primary);
      canvas.drawCircle(point, 3, Paint()..color = colorScheme.onPrimary);
    }
  }

  @override
  bool shouldRepaint(covariant _AddisMapPainter oldDelegate) =>
      oldDelegate.listings != listings ||
      oldDelegate.colorScheme != colorScheme;
}

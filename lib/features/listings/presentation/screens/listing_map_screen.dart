import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/localization/l10n.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../domain/listing.dart';
import '../../domain/location_coordinates.dart';
import '../../domain/location_result.dart';
import '../listing_strings.dart';
import '../providers/listing_providers.dart';
import '../providers/location_providers.dart';
import '../widgets/listing_card.dart';

class ListingMapScreen extends ConsumerStatefulWidget {
  const ListingMapScreen({super.key});

  @override
  ConsumerState<ListingMapScreen> createState() => _ListingMapScreenState();
}

class _ListingMapScreenState extends ConsumerState<ListingMapScreen> {
  static const LatLng _addisAbabaCenter = LatLng(8.995, 38.789);

  final MapController _mapController = MapController();

  String? _area;
  LatLng? _currentLocation;
  bool _isGettingLocation = false;
  bool _mapReady = false;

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
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                child: DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: _area,
                  decoration: InputDecoration(
                    labelText: ListingStrings.selectedArea,
                  ),
                  items: [
                    DropdownMenuItem<String>(
                      value: null,
                      child: Text(ListingStrings.any),
                    ),
                    ...L10n.englishSubCities.map(
                      (subCity) => DropdownMenuItem<String>(
                        value: subCity,
                        child: Text(L10n.localizedSubCity(subCity)),
                      ),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() => _area = value);
                  },
                ),
              ),
              SizedBox(
                height: 180,
                child: Semantics(
                  container: true,
                  excludeSemantics: true,
                  label: ListingStrings.mapPreviewLabel,
                  hint: ListingStrings.mapPreviewHint,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: FlutterMap(
                      mapController: _mapController,
                      options: MapOptions(
                        initialCenter: _addisAbabaCenter,
                        initialZoom: 11.5,
                        onMapReady: () {
                          _mapReady = true;

                          if (_currentLocation != null) {
                            _mapController.move(_currentLocation!, 15);
                          }
                        },
                      ),
                      children: [
                        TileLayer(
                          urlTemplate:
                              'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          // Replace this with the Android applicationId if
                          // your project uses a different package identifier.
                          userAgentPackageName: 'com.kiraybet.kiray_bet',
                        ),
                        MarkerLayer(
                          markers: [
                            for (final listing in listings)
                              if (_hasValidCoordinates(listing))
                                Marker(
                                  point: LatLng(
                                    listing.latitude,
                                    listing.longitude,
                                  ),
                                  width: 44,
                                  height: 52,
                                  child: GestureDetector(
                                    onTap: () {
                                      context.push(
                                        RoutePaths.listingDetailPath(
                                          listing.id,
                                        ),
                                      );
                                    },
                                    child: Tooltip(
                                      message: listing.title,
                                      child: Icon(
                                        Icons.location_on,
                                        size: 42,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .primary,
                                      ),
                                    ),
                                  ),
                                ),
                            if (_currentLocation != null)
                              Marker(
                                point: _currentLocation!,
                                width: 44,
                                height: 44,
                                child: Icon(
                                  Icons.my_location,
                                  size: 32,
                                  color: Theme.of(context).colorScheme.tertiary,
                                ),
                              ),
                          ],
                        ),
                        SimpleAttributionLayer.singleLink(
                          text: '© OpenStreetMap contributors',
                          showFlutterMapPrefix: true,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    key: const ValueKey('map-near-me-button'),
                    onPressed: _isGettingLocation ? null : _useCurrentLocation,
                    icon: _isGettingLocation
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.my_location),
                    label: Text(ListingStrings.nearMe),
                  ),
                ),
              ),
              Expanded(
                child: listings.isEmpty
                    ? SingleChildScrollView(
                        child: EmptyState(
                          icon: Icons.map_outlined,
                          title: ListingStrings.empty,
                        ),
                      )
                    : ListView.separated(
                        itemCount: listings.length,
                        itemBuilder: (context, index) {
                          return ListingCard(listing: listings[index]);
                        },
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 12),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  bool _hasValidCoordinates(Listing listing) {
    return listing.latitude >= -90 &&
        listing.latitude <= 90 &&
        listing.longitude >= -180 &&
        listing.longitude <= 180;
  }

  Future<void> _useCurrentLocation() async {
    setState(() => _isGettingLocation = true);

    final locationService = ref.read(locationServiceProvider);
    final result = await locationService.getCurrentLocation();

    if (!mounted) return;

    setState(() => _isGettingLocation = false);

    switch (result.status) {
      case LocationStatus.success:
        final coordinates = result.coordinates;
        if (coordinates == null) {
          _showLocationMessage(ListingStrings.locationError);
          return;
        }

        _focusOnLocation(coordinates);
        break;

      case LocationStatus.permissionDenied:
        _showLocationMessage(ListingStrings.locationPermissionDenied);
        break;

      case LocationStatus.permanentlyDenied:
        _showLocationMessage(
          ListingStrings.locationPermissionPermanentlyDenied,
          action: SnackBarAction(
            label: 'Open settings',
            onPressed: () async {
              await locationService.openAppSettings();
            },
          ),
        );
        break;

      case LocationStatus.serviceDisabled:
        _showLocationMessage(
          ListingStrings.locationServicesDisabled,
          action: SnackBarAction(
            label: ListingStrings.enableLocationServices,
            onPressed: () async {
              await locationService.openLocationSettings();
            },
          ),
        );
        break;

      case LocationStatus.timeout:
        _showLocationMessage(ListingStrings.locationTimeout);
        break;

      case LocationStatus.error:
        _showLocationMessage(ListingStrings.locationError);
        break;
    }
  }

  void _focusOnLocation(LocationCoordinates coordinates) {
    final location = LatLng(coordinates.latitude, coordinates.longitude);

    setState(() => _currentLocation = location);

    if (_mapReady) {
      _mapController.move(location, 15);
    }
  }

  void _showLocationMessage(String message, {SnackBarAction? action}) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message), action: action));
  }
}

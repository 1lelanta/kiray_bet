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
  const ListingMapScreen({super.key, this.mapController});

  final MapController? mapController;

  @override
  ConsumerState<ListingMapScreen> createState() => _ListingMapScreenState();
}

class _ListingMapScreenState extends ConsumerState<ListingMapScreen> {
  static const LatLng _addisAbabaCenter = LatLng(8.995, 38.789);

  late final MapController _mapController =
      widget.mapController ?? MapController();

  String? _area;
  LatLng? _searchCenter;
  _MapCenterSource? _searchCenterSource;
  bool _isGettingLocation = false;
  bool _isChoosingLocation = false;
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
          final areaListings = _area == null
              ? all
              : all.where((item) => item.subCity == _area).toList();
          final listings = _orderedByDistance(areaListings);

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
                    _selectArea(value, all);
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
                        onTap: (_, point) {
                          if (!_isChoosingLocation) return;
                          _selectManualLocation(point);
                        },
                        onMapReady: () {
                          _mapReady = true;

                          if (_searchCenter != null) {
                            _mapController.move(
                              _searchCenter!,
                              _zoomForCenterSource(_searchCenterSource),
                            );
                          }
                        },
                      ),
                      children: [
                        if (ref.watch(mapTilesEnabledProvider))
                          TileLayer(
                            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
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
                                      if (_isChoosingLocation) {
                                        _selectManualLocation(
                                          LatLng(
                                            listing.latitude,
                                            listing.longitude,
                                          ),
                                        );
                                        return;
                                      }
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
                            if (_searchCenter != null)
                              Marker(
                                point: _searchCenter!,
                                width: 44,
                                height: 44,
                                child: Icon(
                                  switch (_searchCenterSource) {
                                    _MapCenterSource.device =>
                                      Icons.my_location,
                                    _MapCenterSource.manual => Icons.place,
                                    _MapCenterSource.area =>
                                      Icons.location_city,
                                    null => Icons.place,
                                  },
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
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    OutlinedButton.icon(
                      key: const ValueKey('map-near-me-button'),
                      onPressed: _isGettingLocation
                          ? null
                          : _useCurrentLocation,
                      icon: _isGettingLocation
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.my_location),
                      label: Text(ListingStrings.nearMe),
                    ),
                    OutlinedButton.icon(
                      key: const ValueKey('map-choose-location-button'),
                      onPressed: () => setState(
                        () => _isChoosingLocation = !_isChoosingLocation,
                      ),
                      icon: Icon(
                        _isChoosingLocation
                            ? Icons.close
                            : Icons.place_outlined,
                      ),
                      label: Text(
                        _isChoosingLocation
                            ? ListingStrings.cancelLocationSelection
                            : ListingStrings.chooseLocationOnMap,
                      ),
                    ),
                  ],
                ),
              ),
              if (_isChoosingLocation)
                Text(ListingStrings.tapMapToChooseLocation),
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
                          final listing = listings[index];
                          final distanceKm = _distanceFromSearchCenter(listing);
                          return ListingCard(
                            listing: listing,
                            distanceKm: distanceKm,
                          );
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
    return listing.latitude.isFinite &&
        listing.longitude.isFinite &&
        (listing.latitude != 0 || listing.longitude != 0) &&
        listing.latitude >= -90 &&
        listing.latitude <= 90 &&
        listing.longitude >= -180 &&
        listing.longitude <= 180;
  }

  List<Listing> _orderedByDistance(List<Listing> listings) {
    final center = _searchCenter;
    if (center == null) return listings;

    final ordered = [...listings];
    ordered.sort((left, right) {
      final leftDistance = _distanceFromSearchCenter(left) ?? double.infinity;
      final rightDistance = _distanceFromSearchCenter(right) ?? double.infinity;
      return leftDistance.compareTo(rightDistance);
    });
    return ordered;
  }

  double? _distanceFromSearchCenter(Listing listing) {
    final center = _searchCenter;
    if (center == null || !_hasValidCoordinates(listing)) return null;
    return const Distance().as(
      LengthUnit.Kilometer,
      center,
      LatLng(listing.latitude, listing.longitude),
    );
  }

  LatLng? _areaCenter(String area, List<Listing> listings) {
    final coordinates = listings
        .where(
          (listing) => listing.subCity == area && _hasValidCoordinates(listing),
        )
        .toList();
    if (coordinates.isEmpty) return null;

    final latitude = coordinates.fold<double>(
      0,
      (total, listing) => total + listing.latitude,
    );
    final longitude = coordinates.fold<double>(
      0,
      (total, listing) => total + listing.longitude,
    );
    return LatLng(
      latitude / coordinates.length,
      longitude / coordinates.length,
    );
  }

  void _selectArea(String? area, List<Listing> listings) {
    final center = area == null ? null : _areaCenter(area, listings);
    setState(() {
      _area = area;
      _searchCenter = center;
      _searchCenterSource = center == null ? null : _MapCenterSource.area;
      _isChoosingLocation = false;
    });

    _moveMap(center ?? _addisAbabaCenter, area == null ? 11.5 : 13.5);
  }

  void _selectManualLocation(LatLng point) {
    setState(() {
      _area = null;
      _searchCenter = point;
      _searchCenterSource = _MapCenterSource.manual;
      _isChoosingLocation = false;
    });
    _moveMap(point, 15);
  }

  void _moveMap(LatLng point, double zoom) {
    if (_mapReady) _mapController.move(point, zoom);
  }

  double _zoomForCenterSource(_MapCenterSource? source) => switch (source) {
    _MapCenterSource.device || _MapCenterSource.manual => 15,
    _MapCenterSource.area => 13.5,
    null => 11.5,
  };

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

    setState(() {
      _area = null;
      _searchCenter = location;
      _searchCenterSource = _MapCenterSource.device;
      _isChoosingLocation = false;
    });
    _moveMap(location, 15);
  }

  void _showLocationMessage(String message, {SnackBarAction? action}) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message), action: action));
  }
}

enum _MapCenterSource { device, manual, area }

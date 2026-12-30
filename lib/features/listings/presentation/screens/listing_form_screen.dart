import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../ai/presentation/widgets/description_suggestion_button.dart';
import '../../../../core/localization/state_strings.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../domain/listing.dart';
import '../../domain/listing_draft.dart';
import '../../domain/listing_draft_repository.dart';
import '../../domain/listing_draft_values.dart';
import '../../domain/location_result.dart';
import '../../domain/picked_photo.dart';
import '../listing_draft_strings.dart';
import '../listing_strings.dart';
import '../providers/listing_data_providers.dart';
import '../providers/listing_draft_providers.dart';
import '../providers/listing_providers.dart';
import '../providers/location_providers.dart';
import '../providers/photo_picker_providers.dart';
import '../widgets/listing_photo.dart';

class ListingFormScreen extends ConsumerStatefulWidget {
  const ListingFormScreen({super.key, this.listingId});

  final String? listingId;

  @override
  ConsumerState<ListingFormScreen> createState() => _ListingFormScreenState();
}

class _ListingFormScreenState extends ConsumerState<ListingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _rent = TextEditingController();
  final _deposit = TextEditingController(text: '2');
  final _bedrooms = TextEditingController(text: '1');
  final _bathrooms = TextEditingController(text: '1');
  final _area = TextEditingController();
  final _neighbourhood = TextEditingController();
  final _address = TextEditingController();
  final _latitude = TextEditingController(text: '8.995');
  final _longitude = TextEditingController(text: '38.789');

  String _subCity = 'Bole';
  ListingStatus _status = ListingStatus.available;

  final List<String> _photos = [];
  bool _isPickingPhoto = false;
  bool _isGettingLocation = false;
  final Set<String> _amenities = {};

  Listing? _existing;
  bool _loaded = false;

  // Draft autosave and restore (Add listing mode only).
  static const _autosaveDelay = Duration(milliseconds: 500);
  late final ListingDraftRepository _drafts;
  String? _draftOwnerId;
  Timer? _autosaveTimer;
  bool _published = false;
  int _draftRestoreCount = 0;

  @override
  void initState() {
    super.initState();
    _drafts = ref.read(listingDraftRepositoryProvider);
  }

  @override
  void dispose() {
    // Save pending edits before the controllers below are disposed.
    if (_autosaveTimer?.isActive ?? false) {
      _autosaveTimer!.cancel();
      unawaited(_saveDraft());
    }

    for (final controller in [
      _title,
      _description,
      _rent,
      _deposit,
      _bedrooms,
      _bathrooms,
      _area,
      _neighbourhood,
      _address,
      _latitude,
      _longitude,
    ]) {
      controller.dispose();
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.listingId != null) {
      final found = ref.watch(listingByIdProvider(widget.listingId!));

      return Scaffold(
        appBar: AppBar(title: Text(ListingStrings.editListing)),
        body: AsyncValueView<Listing?>(
          value: found,
          onRetry: () {
            ref.invalidate(listingByIdProvider(widget.listingId!));
          },
          isEmpty: (listing) => listing == null,
          emptyBuilder: () => Center(child: Text(ListingStrings.notFound)),
          errorMessage: ListingStrings.error,
          dataBuilder: (listing) {
            if (listing == null) {
              return Center(child: Text(ListingStrings.notFound));
            }

            if (ref.watch(currentOwnerIdProvider) != listing.ownerId) {
              return Center(child: Text(ListingStrings.signInRequired));
            }

            if (!_loaded) {
              _prefill(listing);
            }

            return _formBody();
          },
        ),
      );
    }

    final ownerId = ref.watch(currentOwnerIdProvider);
    if (ownerId == null) {
      return Scaffold(body: Center(child: Text(ListingStrings.signInRequired)));
    }

    if (_draftOwnerId != ownerId) {
      _draftOwnerId = ownerId;
      WidgetsBinding.instance.addPostFrameCallback((_) => _offerDraft(ownerId));
    }

    return Scaffold(
      appBar: AppBar(title: Text(ListingStrings.addListing)),
      body: _formBody(),
    );
  }

  Widget _formBody() => SingleChildScrollView(
    padding: const EdgeInsets.all(16),
    child: Form(
      key: _formKey,
      onChanged: _scheduleAutosave,
      child: Column(
        spacing: 14,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _text(_title, ListingStrings.title, required: true),
          ListingDescriptionField(
            controller: _description,
            values: ListingDraftValues(
              subCity: _subCity,
              neighbourhood: _neighbourhood.text,
              rentBirr: int.tryParse(_rent.text),
              bedrooms: int.tryParse(_bedrooms.text),
              bathrooms: int.tryParse(_bathrooms.text),
              amenities: _amenities.toList(),
            ),
            builder: (context, values, controller) =>
                DescriptionSuggestionButton(
                  values: values,
                  controller: controller,
                  onApplied: () {
                    setState(() {});
                    _scheduleAutosave();
                  },
                ),
            onChanged: () => setState(() {}),
          ),
          _text(
            _rent,
            ListingStrings.monthlyRent,
            integer: true,
            required: true,
          ),
          _text(
            _deposit,
            ListingStrings.depositMonths,
            integer: true,
            required: true,
          ),
          _text(
            _bedrooms,
            ListingStrings.bedrooms,
            integer: true,
            required: true,
          ),
          _text(
            _bathrooms,
            ListingStrings.bathrooms,
            integer: true,
            required: true,
          ),
          _text(_area, ListingStrings.area, number: true, required: true),
          DropdownButtonFormField<String>(
            key: ValueKey('subCity-$_draftRestoreCount'),
            isExpanded: true,
            initialValue: _subCity,
            decoration: InputDecoration(labelText: ListingStrings.subCity),
            items: ListingStrings.subCities
                .map(
                  (value) => DropdownMenuItem(value: value, child: Text(value)),
                )
                .toList(),
            onChanged: (value) => setState(() {
              _subCity = value ?? _subCity;
              final point = _subCityCoordinates[_subCity]!;
              _latitude.text = '${point.$1}';
              _longitude.text = '${point.$2}';
            }),
          ),
          _text(_neighbourhood, ListingStrings.neighbourhood, required: true),
          _text(_address, ListingStrings.address, required: true),

          // Get the device's current GPS coordinates.
          OutlinedButton.icon(
            key: const ValueKey('form-use-current-location-button'),
            onPressed: _isGettingLocation ? null : _useCurrentLocation,
            icon: _isGettingLocation
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.my_location),
            label: Text(ListingStrings.useCurrentLocation),
          ),

          // Users can still enter or edit coordinates manually.
          _text(
            _latitude,
            ListingStrings.latitude,
            number: true,
            required: true,
            validator: (value) => _coordinate(value, min: 8.90, max: 9.10),
          ),
          _text(
            _longitude,
            ListingStrings.longitude,
            number: true,
            required: true,
            validator: (value) => _coordinate(value, min: 38.67, max: 38.88),
          ),
          Text(ListingStrings.amenities),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: ListingStrings.availableAmenities
                .map(
                  (amenity) => FilterChip(
                    label: Text(amenity),
                    selected: _amenities.contains(amenity),
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _amenities.add(amenity);
                        } else {
                          _amenities.remove(amenity);
                        }
                      });
                      _scheduleAutosave();
                    },
                  ),
                )
                .toList(),
          ),
          if (widget.listingId != null)
            DropdownButtonFormField<ListingStatus>(
              key: Key(ListingStrings.status),
              isExpanded: true,
              initialValue: _status,
              decoration: InputDecoration(labelText: ListingStrings.status),
              items: ListingStatus.values
                  .map(
                    (status) => DropdownMenuItem(
                      value: status,
                      child: Text(ListingStrings.listingStatusLabel(status)),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                setState(() => _status = value ?? _status);
              },
            ),
          Text('${ListingStrings.photos}: ${_photos.length}'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (var index = 0; index < _photos.length; index++)
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: ListingPhoto(
                        photoUrl: _photos[index],
                        width: 100,
                        height: 100,
                      ),
                    ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: IconButton(
                        tooltip: ListingStrings.cancel,
                        onPressed: () {
                          setState(() => _photos.removeAt(index));
                          _scheduleAutosave();
                        },
                        icon: const Icon(Icons.close),
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),

          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                key: Key(ListingStrings.takePhoto),
                onPressed: _isPickingPhoto
                    ? null
                    : () => _pickPhoto(fromCamera: true),
                icon: const Icon(Icons.camera_alt_outlined),
                label: Text(ListingStrings.takePhoto),
              ),
              OutlinedButton.icon(
                key: Key(ListingStrings.chooseFromGallery),
                onPressed: _isPickingPhoto
                    ? null
                    : () => _pickPhoto(fromCamera: false),
                icon: const Icon(Icons.photo_library_outlined),
                label: Text(ListingStrings.chooseFromGallery),
              ),
              if (_isPickingPhoto)
                const Padding(
                  padding: EdgeInsets.all(12),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
            ],
          ),
          SizedBox(height: 16),
          FilledButton(
            key: Key(ListingStrings.saveListing),
            onPressed: _save,
            child: Text(ListingStrings.saveListing),
          ),
        ],
      ),
    ),
  );

  // Requests the device's current location and updates the form.
  Future<void> _useCurrentLocation() async {
    if (_isGettingLocation) return;

    setState(() => _isGettingLocation = true);

    final locationService = ref.read(locationServiceProvider);

    try {
      final result = await locationService.getCurrentLocation();

      if (!mounted) return;

      switch (result.status) {
        case LocationStatus.success:
          final coordinates = result.coordinates;

          if (coordinates == null) {
            _showLocationMessage(ListingStrings.locationError);
            return;
          }

          // Keep the existing Addis Ababa coordinate restrictions.
          if (coordinates.latitude < 8.90 ||
              coordinates.latitude > 9.10 ||
              coordinates.longitude < 38.67 ||
              coordinates.longitude > 38.88) {
            _showLocationMessage(ListingStrings.locationError);
            return;
          }

          setState(() {
            _latitude.text = coordinates.latitude.toString();
            _longitude.text = coordinates.longitude.toString();
          });

          // Programmatic controller changes do not trigger Form.onChanged.
          _scheduleAutosave();

          _showLocationMessage('Location added successfully.');
          break;

        case LocationStatus.permissionDenied:
          _showLocationMessage(ListingStrings.locationPermissionDenied);
          break;

        case LocationStatus.permanentlyDenied:
          _showLocationMessage(
            ListingStrings.locationPermissionPermanentlyDenied,
            action: SnackBarAction(
              label: ListingStrings.openSettings,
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
    } catch (_) {
      if (mounted) {
        _showLocationMessage(ListingStrings.locationError);
      }
    } finally {
      if (mounted) {
        setState(() => _isGettingLocation = false);
      }
    }
  }

  void _showLocationMessage(String message, {SnackBarAction? action}) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message), action: action));
  }

  Future<void> _pickPhoto({required bool fromCamera}) async {
    if (_isPickingPhoto) return;

    setState(() => _isPickingPhoto = true);

    final photoPicker = ref.read(photoPickerServiceProvider);

    try {
      final result = fromCamera
          ? await photoPicker.pickFromCamera()
          : await photoPicker.pickFromGallery();

      if (!mounted) return;

      switch (result.status) {
        case PhotoPickerStatus.selected:
          final photo = result.photo;

          if (photo == null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(ListingStrings.photoPickerError)),
            );
            break;
          }

          setState(() => _photos.add(photo.path));
          _scheduleAutosave();
          break;

        case PhotoPickerStatus.cancelled:
          // Cancellation must not change the existing photo selection.
          break;

        case PhotoPickerStatus.permissionDenied:
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(ListingStrings.cameraPermissionDenied)),
          );
          break;

        case PhotoPickerStatus.permanentlyDenied:
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(ListingStrings.cameraPermissionPermanentlyDenied),
              action: SnackBarAction(
                label: ListingStrings.openSettings,
                onPressed: () async {
                  await photoPicker.openAppSettings();
                },
              ),
            ),
          );
          break;

        case PhotoPickerStatus.error:
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(ListingStrings.photoPickerError)),
          );
          break;
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(ListingStrings.photoPickerError)),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isPickingPhoto = false);
      }
    }
  }

  Widget _text(
    TextEditingController controller,
    String label, {
    bool number = false,
    bool integer = false,
    bool required = false,
    String? Function(String?)? validator,
  }) => TextFormField(
    key: Key(label),
    controller: controller,
    onChanged: (_) => setState(() {}),
    keyboardType: number || integer ? TextInputType.number : TextInputType.text,
    decoration: InputDecoration(labelText: label),
    validator:
        validator ??
        (value) {
          if (required && (value == null || value.trim().isEmpty)) {
            return ListingStrings.required;
          }

          if ((number || integer) &&
              value != null &&
              value.trim().isNotEmpty &&
              num.tryParse(value) == null) {
            return ListingStrings.invalidNumber;
          }

          if ((number || integer) &&
              value != null &&
              num.tryParse(value) != null &&
              num.parse(value) < 0) {
            return ListingStrings.invalidNumber;
          }

          if (integer && value != null && int.tryParse(value) == null) {
            return ListingStrings.invalidNumber;
          }

          return null;
        },
  );

  String? _coordinate(
    String? value, {
    required double min,
    required double max,
  }) {
    final coordinate = double.tryParse(value ?? '');

    if (coordinate == null || coordinate < min || coordinate > max) {
      return ListingStrings.coordinateError;
    }

    return null;
  }

  void _prefill(Listing listing) {
    _existing = listing;
    _title.text = listing.title;
    _description.text = listing.description;
    _rent.text = '${listing.monthlyRentBirr}';
    _deposit.text = '${listing.depositMonths}';
    _bedrooms.text = '${listing.bedrooms}';
    _bathrooms.text = '${listing.bathrooms}';
    _area.text = '${listing.areaSqm}';
    _subCity = listing.subCity;
    _neighbourhood.text = listing.neighbourhood;
    _address.text = listing.address;
    _latitude.text = '${listing.latitude}';
    _longitude.text = '${listing.longitude}';
    _amenities.addAll(listing.amenities);
    _status = listing.status;
    _photos.addAll(listing.photoUrls);
    _loaded = true;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    if (_photos.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(ListingStrings.photoRequired)));
      return;
    }

    final ownerId = ref.read(currentOwnerIdProvider);
    if (ownerId == null) return;

    final previous = _existing;
    final now = DateTime.now();

    final photoRepository = ref.read(listingPhotoRepositoryProvider);
    final uploadedPhotos = <String>[];
    try {
      for (final photoPath in _photos) {
        final uri = Uri.tryParse(photoPath);
        if (uri != null && (uri.scheme == 'http' || uri.scheme == 'https')) {
          uploadedPhotos.add(photoPath);
        } else {
          uploadedPhotos.add(
            await photoRepository.upload(
              ownerId: ownerId,
              listingId:
                  previous?.id ?? 'listing-${now.microsecondsSinceEpoch}',
              filePath: photoPath,
            ),
          );
        }
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(ListingStrings.photoUploadError)),
        );
      }
      return;
    }

    final listing = Listing(
      id: previous?.id ?? 'listing-${now.microsecondsSinceEpoch}',
      ownerId: ownerId,
      title: _title.text.trim(),
      description: _description.text.trim(),
      monthlyRentBirr: int.parse(_rent.text),
      depositMonths: int.parse(_deposit.text),
      bedrooms: int.parse(_bedrooms.text),
      bathrooms: int.parse(_bathrooms.text),
      areaSqm: double.parse(_area.text),
      subCity: _subCity,
      neighbourhood: _neighbourhood.text.trim(),
      address: _address.text.trim(),
      latitude: double.parse(_latitude.text),
      longitude: double.parse(_longitude.text),
      amenities: _amenities.toList(),
      photoUrls: uploadedPhotos,
      status: _status,
      createdAt: previous?.createdAt ?? now,
      updatedAt: now,
    );

    final repo = ref.read(listingRepositoryProvider);

    try {
      if (previous == null) {
        // Keep the latest edits in the draft in case publishing fails.
        _autosaveTimer?.cancel();
        await _saveDraft();
        await repo.addListing(listing);
        _published = true;
        await _deleteDraft(ownerId);
      } else {
        await repo.updateListing(listing);
      }
    } catch (_) {
      // Keep the form and the draft, and tell the user.
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(StateStrings.saveError)));
      }
      return;
    }

    ref.invalidate(allListingsProvider);
    ref.invalidate(currentOwnerListingsProvider);

    if (previous != null) {
      ref.invalidate(listingByIdProvider(listing.id));
    }

    if (mounted) {
      context.pop();
    }
  }

  void _scheduleAutosave() {
    if (widget.listingId != null || _published || _draftOwnerId == null) {
      return;
    }
    _autosaveTimer?.cancel();
    _autosaveTimer = Timer(_autosaveDelay, () => unawaited(_saveDraft()));
  }

  /// Reads the form synchronously, then saves it as the owner's draft.
  Future<void> _saveDraft() async {
    final ownerId = _draftOwnerId;
    if (ownerId == null || _published) return;

    final draft = ListingDraft(
      ownerId: ownerId,
      title: _title.text,
      description: _description.text,
      monthlyRent: _rent.text,
      depositMonths: _deposit.text,
      bedrooms: _bedrooms.text,
      bathrooms: _bathrooms.text,
      areaSqm: _area.text,
      subCity: _subCity,
      neighbourhood: _neighbourhood.text,
      address: _address.text,
      latitude: _latitude.text,
      longitude: _longitude.text,
      amenities: _amenities.toList(),
      photoUrls: List.of(_photos),
      updatedAt: DateTime.now(),
    );

    try {
      await _drafts.save(draft);
    } catch (error) {
      debugPrint('Could not save listing draft: $error');
    }
  }

  Future<void> _offerDraft(String ownerId) async {
    final ListingDraft? draft;
    try {
      draft = await _drafts.load(ownerId);
    } catch (error) {
      debugPrint('Could not load listing draft: $error');
      return;
    }
    if (draft == null || !mounted) return;

    final resume = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(ListingDraftStrings.resumeTitle),
        content: Text(ListingDraftStrings.resumeMessage),
        actions: [
          TextButton(
            key: const Key('discardDraft'),
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(ListingDraftStrings.discard),
          ),
          FilledButton(
            key: const Key('resumeDraft'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(ListingDraftStrings.resume),
          ),
        ],
      ),
    );

    if (resume == true) {
      if (mounted) setState(() => _restoreDraft(draft!));
    } else if (resume == false) {
      await _deleteDraft(ownerId);
    }
  }

  Future<void> _deleteDraft(String ownerId) async {
    try {
      await _drafts.delete(ownerId);
    } catch (error) {
      debugPrint('Could not delete listing draft: $error');
    }
  }

  void _restoreDraft(ListingDraft draft) {
    _title.text = draft.title;
    _description.text = draft.description;
    _rent.text = draft.monthlyRent;
    _deposit.text = draft.depositMonths;
    _bedrooms.text = draft.bedrooms;
    _bathrooms.text = draft.bathrooms;
    _area.text = draft.areaSqm;
    if (ListingStrings.subCities.contains(draft.subCity)) {
      _subCity = draft.subCity;
    }
    _neighbourhood.text = draft.neighbourhood;
    _address.text = draft.address;
    _latitude.text = draft.latitude;
    _longitude.text = draft.longitude;
    _amenities
      ..clear()
      ..addAll(draft.amenities);
    _photos
      ..clear()
      ..addAll(draft.photoUrls);
    // Rebuild the sub-city dropdown so it shows the restored value.
    _draftRestoreCount++;
  }
}

class ListingDescriptionField extends StatelessWidget {
  const ListingDescriptionField({
    super.key,
    required this.controller,
    required this.values,
    this.builder,
    this.onChanged,
  });

  final TextEditingController controller;
  final ListingDraftValues values;
  final VoidCallback? onChanged;

  final Widget Function(
    BuildContext,
    ListingDraftValues,
    TextEditingController,
  )?
  builder;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      TextFormField(
        key: Key(ListingStrings.description),
        controller: controller,
        onChanged: (_) => onChanged?.call(),
        minLines: 3,
        maxLines: 6,
        decoration: InputDecoration(labelText: ListingStrings.description),
      ),
      if (builder != null) builder!(context, values, controller),
    ],
  );
}

const _subCityCoordinates = <String, (double, double)>{
  'Bole': (8.995, 38.789),
  'Yeka': (9.024, 38.805),
  'Kirkos': (9.012, 38.766),
  'Lideta': (9.010, 38.731),
  'Arada': (9.035, 38.752),
  'Nifas Silk-Lafto': (8.965, 38.708),
  'Kolfe Keranio': (9.018, 38.690),
  'Gullele': (9.071, 38.758),
};

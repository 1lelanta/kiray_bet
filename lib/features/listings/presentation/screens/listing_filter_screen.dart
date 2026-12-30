import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/localization/l10n.dart';
import '../../../../../core/widgets/app_scaffold.dart';
import '../../domain/listing_filter.dart';
import '../listing_strings.dart';
import '../providers/listing_providers.dart';

class ListingFilterScreen extends ConsumerStatefulWidget {
  const ListingFilterScreen({super.key});

  @override
  ConsumerState<ListingFilterScreen> createState() =>
      _ListingFilterScreenState();
}

class _ListingFilterScreenState extends ConsumerState<ListingFilterScreen> {
  final _minController = TextEditingController();
  final _maxController = TextEditingController();
  final _neighbourhoodController = TextEditingController();
  String? _subCity;
  int? _bedrooms;
  ListingSortOrder _sort = ListingSortOrder.newest;
  final Set<String> _amenities = {};

  @override
  void initState() {
    super.initState();

    final filter = ref.read(listingFilterProvider);

    _subCity = filter.subCity;
    _neighbourhoodController.text = filter.neighbourhood ?? '';
    _minController.text = filter.minRent?.toString() ?? '';
    _maxController.text = filter.maxRent?.toString() ?? '';
    _bedrooms = filter.bedrooms;
    _sort = filter.sortOrder;
    _amenities.addAll(filter.amenities);
  }

  @override
  void dispose() {
    _minController.dispose();
    _maxController.dispose();
    _neighbourhoodController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final subCities = L10n.englishSubCities;
    return AppScaffold(
      title: ListingStrings.filter,
      body: ListView(
        // Floating labels paint above the input's outline. Keep the first
        // field below the viewport edge so its label is not clipped.
        padding: const EdgeInsets.only(top: 12, bottom: 12),
        children: [
          DropdownButtonFormField<String>(
            isExpanded: true,
            initialValue: _subCity,
            decoration: InputDecoration(
              labelText: ListingStrings.subCity,
              floatingLabelBehavior: FloatingLabelBehavior.always,
            ),
            items: [
              DropdownMenuItem(value: null, child: Text(ListingStrings.any)),
              ...subCities.map(
                (value) => DropdownMenuItem(
                  value: value,
                  child: Text(L10n.localizedSubCity(value)),
                ),
              ),
            ],
            onChanged: (value) => setState(() => _subCity = value),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _neighbourhoodController,
            decoration: InputDecoration(
              labelText: ListingStrings.neighbourhood,
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _minController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(labelText: ListingStrings.minRent),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _maxController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(labelText: ListingStrings.maxRent),
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<int>(
            isExpanded: true,
            initialValue: _bedrooms,
            decoration: InputDecoration(labelText: ListingStrings.bedrooms),
            items: [
              DropdownMenuItem(value: null, child: Text(ListingStrings.any)),
              for (var i = 1; i <= 4; i++)
                DropdownMenuItem(value: i, child: Text('$i+')),
            ],
            onChanged: (value) => setState(() => _bedrooms = value),
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<ListingSortOrder>(
            isExpanded: true,
            initialValue: _sort,
            items: [
              DropdownMenuItem(
                value: ListingSortOrder.newest,
                child: Text(ListingStrings.newest),
              ),
              DropdownMenuItem(
                value: ListingSortOrder.rentLowToHigh,
                child: Text(ListingStrings.rentLowHigh),
              ),
              DropdownMenuItem(
                value: ListingSortOrder.rentHighToLow,
                child: Text(ListingStrings.rentHighLow),
              ),
              DropdownMenuItem(
                value: ListingSortOrder.bedroomsHighToLow,
                child: Text(ListingStrings.bedroomsHighLow),
              ),
            ],
            onChanged: (value) =>
                setState(() => _sort = value ?? ListingSortOrder.newest),
          ),
          const SizedBox(height: 16),
          Text(
            ListingStrings.amenities,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: ListingStrings.availableAmenities
                .map(
                  (amenity) => FilterChip(
                    label: Text(amenity),
                    selected: _amenities.contains(amenity),
                    onSelected: (selected) => setState(() {
                      if (selected) {
                        _amenities.add(amenity);
                      } else {
                        _amenities.remove(amenity);
                      }
                    }),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: _apply, child: Text(ListingStrings.apply)),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () {
              ref.read(listingFilterProvider.notifier).reset();
              context.pop();
            },
            child: Text(ListingStrings.clear),
          ),
        ],
      ),
    );
  }

  void _apply() {
    final min = int.tryParse(_minController.text);
    final max = int.tryParse(_maxController.text);
    if (min != null && max != null && min > max) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(ListingStrings.rentRangeError)));
      return;
    }
    ref
        .read(listingFilterProvider.notifier)
        .update(
          ListingFilter(
            subCity: _subCity,
            neighbourhood: _neighbourhoodController.text.trim().isEmpty
                ? null
                : _neighbourhoodController.text.trim(),
            minRent: min,
            maxRent: max,
            bedrooms: _bedrooms,
            amenities: _amenities.toList(),
            sortOrder: _sort,
          ),
        );
    context.pop();
  }
}

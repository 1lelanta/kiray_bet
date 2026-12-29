import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../listings/domain/listing.dart';
import '../../../listings/presentation/providers/listing_providers.dart';

const int minCompareSelections = 2;
const int maxCompareSelections = 3;

/// Result of attempting to toggle a listing in [CompareSelectionNotifier].
enum CompareToggleResult { added, removed, limitReached }

/// Holds the IDs of the 2–3 listings currently selected for comparison.
class CompareSelectionNotifier extends Notifier<List<String>> {
  @override
  List<String> build() => const [];

  CompareToggleResult toggle(String listingId) {
    if (state.contains(listingId)) {
      state = [
        for (final id in state)
          if (id != listingId) id,
      ];
      return CompareToggleResult.removed;
    }

    if (state.length >= maxCompareSelections) {
      return CompareToggleResult.limitReached;
    }

    state = [...state, listingId];
    return CompareToggleResult.added;
  }

  void clear() => state = const [];
}

final compareSelectionProvider =
    NotifierProvider<CompareSelectionNotifier, List<String>>(
      CompareSelectionNotifier.new,
    );

/// Resolves the selected listing IDs into [Listing] objects in selection order.
final comparedListingsProvider = FutureProvider<List<Listing>>((ref) async {
  final selectedIds = ref.watch(compareSelectionProvider);
  if (selectedIds.isEmpty) return const [];

  final allListings = await ref.watch(allListingsProvider.future);
  final byId = {for (final listing in allListings) listing.id: listing};

  return [
    for (final id in selectedIds) ?byId[id],
  ];
});

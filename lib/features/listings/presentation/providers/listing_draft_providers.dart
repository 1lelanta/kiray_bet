import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/in_memory_listing_draft_repository.dart';
import '../../domain/listing_draft_repository.dart';

/// Listing drafts. In-memory by default; `databaseOverrides` switches the
/// app to the Drift implementation.
final listingDraftRepositoryProvider = Provider<ListingDraftRepository>(
  (ref) => InMemoryListingDraftRepository(),
);

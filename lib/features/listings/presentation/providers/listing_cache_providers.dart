import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/database_providers.dart';
import '../../data/drift_listing_local_data_source.dart';
import '../../data/listing_local_data_source.dart';

/// The offline listing cache, for use by the cached listing repository.
final listingLocalDataSourceProvider = Provider<ListingLocalDataSource>(
  (ref) => DriftListingLocalDataSource(
    ref.watch(appDatabaseProvider).cachedListingsDao,
  ),
);

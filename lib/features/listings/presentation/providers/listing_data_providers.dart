import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/firebase/firebase_providers.dart';
import '../../../../core/state/served_from_cache_provider.dart';
import '../../../authentication/domain/user_profile.dart';
import '../../../authentication/presentation/providers/authentication_providers.dart';
import '../../data/cached_listing_repository.dart';
import '../../data/firestore_listing_repository.dart';
import '../../data/firestore_viewing_request_repository.dart';
import '../../data/in_memory_listing_repository.dart';
import '../../data/in_memory_viewing_request_repository.dart';
import '../../domain/listing_repository.dart';
import '../../domain/viewing_request_repository.dart';
import 'listing_cache_providers.dart';

/// Cloud Firestore with an offline copy when Firebase is available,
/// in memory otherwise (tests, an unconfigured app).
final listingRepositoryProvider = Provider<ListingRepository>((ref) {
  final firestore = ref.watch(firestoreProvider);
  if (firestore == null) return InMemoryListingRepository();

  return CachedListingRepository(
    remote: FirestoreListingRepository(firestore),
    cache: ref.watch(listingLocalDataSourceProvider),
    onRead: (servedFromCache) {
      if (!ref.mounted) return;
      ref.read(servedFromCacheProvider.notifier).set(servedFromCache);
    },
  );
});

final viewingRequestRepositoryProvider = Provider<ViewingRequestRepository>((
  ref,
) {
  final firestore = ref.watch(firestoreProvider);
  if (firestore == null) return InMemoryViewingRequestRepository();
  return FirestoreViewingRequestRepository(firestore);
});

/// Listing workflows use the ID from the shared signed-in user state.
final currentOwnerIdProvider = Provider<String?>((ref) {
  final user = ref.watch(currentUserProvider).value;
  return user?.role == UserRole.owner ? user?.id : null;
});

final currentTenantIdProvider = Provider<String?>((ref) {
  final user = ref.watch(currentUserProvider).value;
  return user?.role == UserRole.tenant ? user?.id : null;
});

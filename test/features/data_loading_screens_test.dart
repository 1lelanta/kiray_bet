import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/core/constants/demo_ids.dart';
import 'package:kiray_bet/features/authentication/domain/user_profile.dart';
import 'package:kiray_bet/features/authentication/presentation/providers/authentication_providers.dart';
import 'package:kiray_bet/features/compare/presentation/compare_strings.dart';
import 'package:kiray_bet/features/compare/presentation/providers/compare_providers.dart';
import 'package:kiray_bet/features/compare/presentation/screens/compare_result_screen.dart';
import 'package:kiray_bet/features/compare/presentation/screens/compare_selection_screen.dart';
import 'package:kiray_bet/features/favorites/presentation/favorites_strings.dart';
import 'package:kiray_bet/features/favorites/presentation/providers/favorites_providers.dart';
import 'package:kiray_bet/features/favorites/presentation/screens/favorites_screen.dart';
import 'package:kiray_bet/features/listings/data/in_memory_listing_repository.dart';
import 'package:kiray_bet/features/listings/domain/listing.dart';
import 'package:kiray_bet/features/listings/domain/viewing_request.dart';
import 'package:kiray_bet/features/listings/presentation/listing_strings.dart';
import 'package:kiray_bet/features/listings/presentation/providers/listing_data_providers.dart';
import 'package:kiray_bet/features/listings/presentation/providers/listing_providers.dart';
import 'package:kiray_bet/features/listings/presentation/providers/viewing_request_providers.dart';
import 'package:kiray_bet/features/listings/presentation/screens/listing_detail_screen.dart';
import 'package:kiray_bet/features/listings/presentation/screens/listing_form_screen.dart';
import 'package:kiray_bet/features/listings/presentation/screens/listing_map_screen.dart';
import 'package:kiray_bet/features/listings/presentation/screens/listings_screen.dart';
import 'package:kiray_bet/features/listings/presentation/screens/viewing_requests_screen.dart';
import 'package:kiray_bet/features/profile/presentation/screens/my_listings_screen.dart';
import 'package:kiray_bet/features/report/domain/report.dart';
import 'package:kiray_bet/features/report/domain/reports_repository.dart';
import 'package:kiray_bet/features/report/presentation/moderation_strings.dart';
import 'package:kiray_bet/features/report/presentation/providers/reports_providers.dart';
import 'package:kiray_bet/features/report/presentation/report_strings.dart';
import 'package:kiray_bet/features/report/presentation/screens/moderation_screen.dart';
import 'package:kiray_bet/features/report/presentation/screens/report_scam_screen.dart';

void _registerMatrix<T>({
  required String name,
  required Widget Function() screen,
  required List<Override> Function(Future<T> value) overridesFor,
  List<Override> extraOverrides = const [],
  required T data,
  required T empty,
  required String dataText,
  required String emptyText,
  required String errorText,
}) {
  Future<void> pump(WidgetTester tester, Future<T> value) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [...extraOverrides, ...overridesFor(value)],
        child: MaterialApp(home: screen()),
      ),
    );
    await tester.pump();
  }

  testWidgets('$name shows loading, then data', (tester) async {
    final pending = Completer<T>();
    await pump(tester, pending.future);
    expect(find.byType(CircularProgressIndicator), findsAtLeastNWidgets(1));

    pending.complete(data);
    await tester.pumpAndSettle();
    expect(find.text(dataText), findsWidgets);
  });

  testWidgets('$name shows an empty result', (tester) async {
    await pump(tester, Future<T>.value(empty));
    await tester.pumpAndSettle();
    expect(find.text(emptyText), findsWidgets);
  });

  testWidgets('$name shows a load error', (tester) async {
    final failed = Completer<T>();
    await pump(tester, failed.future);
    failed.completeError(StateError('test load failure'));
    await tester.pumpAndSettle();
    expect(find.text(errorText), findsWidgets);
  });
}

final _listing = demoListings.first;
final _viewingRequest = ViewingRequest(
  id: 'test-request',
  listingId: _listing.id,
  tenantId: DemoIds.tenant,
  ownerId: DemoIds.owner,
  proposedDateTime: DateTime(2030, 1, 1),
  createdAt: DateTime(2029, 12, 1),
);
final _report = Report(
  id: 'test-report',
  listingId: _listing.id,
  reporterId: DemoIds.tenant,
  reason: 'Test report reason',
  createdAt: DateTime(2029, 12, 1),
  resolved: false,
);

UserProfile _user(UserRole role) => UserProfile(
  id: switch (role) {
    UserRole.tenant => DemoIds.tenant,
    UserRole.owner => DemoIds.owner,
    UserRole.admin => DemoIds.admin,
  },
  name: 'Test user',
  email: 'test@kiray.demo',
  phone: '+251900000000',
  role: role,
  createdAt: DateTime(2029, 12, 1),
);

class _FixedUserNotifier extends CurrentUserNotifier {
  _FixedUserNotifier(this.user);
  final UserProfile user;

  @override
  Future<UserProfile?> build() async => user;
}

class _FutureReportsRepository implements ReportsRepository {
  _FutureReportsRepository(this.result);
  final Future<List<Report>> result;

  @override
  Future<List<Report>> list() => result;

  @override
  Future<void> submit(Report report) async {}

  @override
  Future<void> resolve(String reportId) async {}
}

void main() {
  _registerMatrix<List<Listing>>(
    name: 'Browse rentals',
    screen: () => const ListingsScreen(),
    overridesFor: (value) => [
      filteredListingsProvider.overrideWith((ref) => value),
    ],
    data: [_listing],
    empty: const [],
    dataText: _listing.title,
    emptyText: ListingStrings.empty,
    errorText: ListingStrings.error,
  );

  _registerMatrix<List<Listing>>(
    name: 'Listing map',
    screen: () => const ListingMapScreen(),
    overridesFor: (value) => [
      filteredListingsProvider.overrideWith((ref) => value),
    ],
    data: [_listing],
    empty: const [],
    dataText: _listing.title,
    emptyText: ListingStrings.empty,
    errorText: ListingStrings.error,
  );

  _registerMatrix<Listing?>(
    name: 'Listing details',
    screen: () => ListingDetailScreen(listingId: _listing.id),
    overridesFor: (value) => [
      listingByIdProvider.overrideWith((ref, id) => value),
    ],
    data: _listing,
    empty: null,
    dataText: _listing.title,
    emptyText: ListingStrings.notFound,
    errorText: ListingStrings.error,
  );

  _registerMatrix<Listing?>(
    name: 'Edit listing',
    screen: () => ListingFormScreen(listingId: _listing.id),
    extraOverrides: [
      currentOwnerIdProvider.overrideWith((ref) => _listing.ownerId),
    ],
    overridesFor: (value) => [
      listingByIdProvider.overrideWith((ref, id) => value),
    ],
    data: _listing,
    empty: null,
    dataText: ListingStrings.editListing,
    emptyText: ListingStrings.notFound,
    errorText: ListingStrings.error,
  );

  _registerMatrix<List<Listing>>(
    name: 'My listings',
    screen: () => const MyListingsScreen(),
    extraOverrides: [
      currentOwnerIdProvider.overrideWith((ref) => DemoIds.owner),
    ],
    overridesFor: (value) => [
      currentOwnerListingsProvider.overrideWith((ref) => value),
    ],
    data: [_listing],
    empty: const [],
    dataText: _listing.title,
    emptyText: ListingStrings.noOwnerListings,
    errorText: ListingStrings.error,
  );

  _registerMatrix<List<ViewingRequest>>(
    name: 'Viewing requests',
    screen: () => const ViewingRequestsScreen(),
    overridesFor: (value) => [
      tenantViewingRequestsProvider.overrideWith((ref) => value),
      ownerViewingRequestsProvider.overrideWith(
        (ref) => Future.value(const <ViewingRequest>[]),
      ),
    ],
    data: [_viewingRequest],
    empty: const [],
    dataText: ListingStrings.myRequests,
    emptyText: ListingStrings.viewingRequests,
    errorText: ListingStrings.error,
  );

  _registerMatrix<List<Listing>>(
    name: 'Favorites',
    screen: () => const FavoritesScreen(),
    extraOverrides: [
      currentUserProvider.overrideWith(
        () => _FixedUserNotifier(_user(UserRole.tenant)),
      ),
    ],
    overridesFor: (value) => [
      favoriteListingsProvider.overrideWith((ref) => value),
    ],
    data: [_listing],
    empty: const [],
    dataText: _listing.title,
    emptyText: FavoritesStrings.emptyTitle,
    errorText: FavoritesStrings.loadError,
  );

  _registerMatrix<List<Listing>>(
    name: 'Compare selection',
    screen: () => const CompareSelectionScreen(),
    overridesFor: (value) => [allListingsProvider.overrideWith((ref) => value)],
    data: [_listing],
    empty: [_listing.copyWith(status: ListingStatus.rented)],
    dataText: _listing.title,
    emptyText: CompareStrings.emptyListings,
    errorText: CompareStrings.loadError,
  );

  _registerMatrix<List<Listing>>(
    name: 'Compare result',
    screen: () => const CompareResultScreen(),
    overridesFor: (value) => [
      comparedListingsProvider.overrideWith((ref) => value),
    ],
    data: [_listing, demoListings[1]],
    empty: const [],
    dataText: _listing.title,
    emptyText: CompareStrings.needAtLeastTwo,
    errorText: CompareStrings.loadError,
  );

  _registerMatrix<List<Report>>(
    name: 'Moderation',
    screen: () => const ModerationScreen(),
    extraOverrides: [
      currentUserProvider.overrideWith(
        () => _FixedUserNotifier(_user(UserRole.admin)),
      ),
    ],
    overridesFor: (value) => [
      reportsRepositoryProvider.overrideWithValue(
        _FutureReportsRepository(value),
      ),
    ],
    data: [_report],
    empty: const [],
    dataText: ModerationStrings.hideListing,
    emptyText: ModerationStrings.noOpenReports,
    errorText: ModerationStrings.actionError,
  );

  _registerMatrix<Listing?>(
    name: 'Report listing',
    screen: () => ReportScamScreen(listingId: _listing.id),
    extraOverrides: [
      currentUserProvider.overrideWith(
        () => _FixedUserNotifier(_user(UserRole.tenant)),
      ),
    ],
    overridesFor: (value) => [
      listingByIdProvider.overrideWith((ref, id) => value),
    ],
    data: _listing,
    empty: null,
    dataText: ReportStrings.chooseReason,
    emptyText: ReportStrings.listingNotFound,
    errorText: ReportStrings.listingNotFound,
  );
}

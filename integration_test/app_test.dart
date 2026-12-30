import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:kiray_bet/app.dart';
import 'package:kiray_bet/core/constants/demo_ids.dart';
import 'package:kiray_bet/core/constants/route_paths.dart';
import 'package:kiray_bet/core/database/app_database.dart';
import 'package:kiray_bet/core/database/database_providers.dart';
import 'package:kiray_bet/core/router/app_router.dart';
import 'package:kiray_bet/features/authentication/data/in_memory_authentication_repository.dart';
import 'package:kiray_bet/features/authentication/presentation/authentication_strings.dart';
import 'package:kiray_bet/features/authentication/presentation/providers/authentication_providers.dart';
import 'package:kiray_bet/features/compare/presentation/compare_strings.dart';
import 'package:kiray_bet/features/favorites/presentation/favorites_strings.dart';
import 'package:kiray_bet/features/listings/data/fake_photo_picker_service.dart';
import 'package:kiray_bet/features/listings/data/cached_listing_repository.dart';
import 'package:kiray_bet/features/listings/data/drift_listing_local_data_source.dart';
import 'package:kiray_bet/features/listings/data/in_memory_listing_repository.dart';
import 'package:kiray_bet/features/listings/domain/listing.dart';
import 'package:kiray_bet/features/listings/domain/listing_photo_repository.dart';
import 'package:kiray_bet/features/listings/domain/picked_photo.dart';
import 'package:kiray_bet/features/listings/domain/listing_repository.dart';
import 'package:kiray_bet/features/listings/data/in_memory_viewing_request_repository.dart';
import 'package:kiray_bet/features/listings/presentation/listing_strings.dart';
import 'package:kiray_bet/features/listings/presentation/providers/listing_data_providers.dart';
import 'package:kiray_bet/features/listings/presentation/providers/location_providers.dart';
import 'package:kiray_bet/features/listings/presentation/providers/photo_picker_providers.dart';
import 'package:kiray_bet/features/listings/presentation/screens/listings_screen.dart';
import 'package:kiray_bet/features/listings/presentation/screens/listing_map_screen.dart';
import 'package:kiray_bet/features/listings/presentation/screens/listing_detail_screen.dart';
import 'package:kiray_bet/features/listings/presentation/screens/listing_filter_screen.dart';
import 'package:kiray_bet/features/onboarding/data/in_memory_onboarding_repository.dart';
import 'package:kiray_bet/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:kiray_bet/features/profile/presentation/screens/my_listings_screen.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'browse, detail, compare, create/edit a listing, and retain a favorite after restart',
    (tester) async {
      tester.testTextInput.register();
      addTearDown(tester.testTextInput.unregister);
      final directory = await getApplicationDocumentsDirectory();
      final databaseFile = File(
        p.join(
          directory.path,
          'kiray_bet_integration_${DateTime.now().microsecondsSinceEpoch}.sqlite',
        ),
      );
      AppDatabase? databaseForCleanup;
      addTearDown(() async {
        await databaseForCleanup?.close();
        if (await databaseFile.exists()) await databaseFile.delete();
      });
      final auth = InMemoryAuthenticationRepository();
      await auth.signIn(
        email: 'tenant@kiray.demo',
        password: InMemoryAuthenticationRepository.demoPassword,
      );
      final remoteListings = InMemoryListingRepository();
      AppDatabase? initialDatabase;
      ListingRepository listingsFor(
        AppDatabase database, {
        bool offline = false,
      }) => CachedListingRepository(
        remote: offline ? _UnavailableListingRepository() : remoteListings,
        cache: DriftListingLocalDataSource(database.cachedListingsDao),
      );
      final picker = FakePhotoPickerService(
        galleryResults: const [
          PhotoPickerResult.selected(
            PickedPhoto(
              path: '/tmp/kiray-bet-integration.jpg',
              name: 'home.jpg',
            ),
          ),
        ],
      );

      AppDatabase openDatabase() {
        final database = AppDatabase(NativeDatabase(databaseFile));
        databaseForCleanup = database;
        return database;
      }

      Future<void> pumpApp(AppDatabase database) async {
        await tester.pumpWidget(
          ProviderScope(
            key: UniqueKey(),
            overrides: [
              ...databaseOverrides(database),
              authenticationRepositoryProvider.overrideWithValue(auth),
              onboardingRepositoryProvider.overrideWithValue(
                InMemoryOnboardingRepository(hasSeenOnboarding: true),
              ),
              listingRepositoryProvider.overrideWithValue(
                listingsFor(database, offline: database != initialDatabase),
              ),
              photoPickerServiceProvider.overrideWithValue(picker),
              listingPhotoRepositoryProvider.overrideWithValue(
                _IntegrationPhotoRepository(),
              ),
              mapTilesEnabledProvider.overrideWithValue(false),
            ],
            child: const KirayBetApp(),
          ),
        );
        await tester.pumpAndSettle();
      }

      var database = openDatabase();
      initialDatabase = database;
      await pumpApp(database);

      // Browse and open the listing detail page.
      expect(find.byType(ListingsScreen), findsOneWidget);
      final firstListing = demoListings.first;
      await tester.tap(find.text(firstListing.title).first);
      await tester.pumpAndSettle();
      expect(find.text(ListingStrings.details), findsOneWidget);
      final listingAddress = find.text(firstListing.address);
      await tester.scrollUntilVisible(
        listingAddress,
        200,
        scrollable: find
            .descendant(
              of: find.byType(ListingDetailScreen),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(listingAddress, findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();

      // Save a favorite using the on-device Drift repository.
      await tester.tap(find.byTooltip(FavoritesStrings.addTooltip).first);
      await tester.pumpAndSettle();

      // Compare two listings.
      await tester.tap(find.byIcon(Icons.compare_arrows));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('compare-item-bole-01')));
      await tester.tap(find.byKey(const Key('compare-item-bole-02')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('compare-submit-button')));
      await tester.pumpAndSettle();
      // On phone widths the result is a vertical list of listing cards. Check
      // the real comparison content and ensure it does not require sideways
      // scrolling; a DataTable is only used on wider layouts.
      expect(find.byType(DataTable), findsNothing);
      expect(find.text(firstListing.title), findsOneWidget);
      expect(find.text(demoListings[1].title), findsOneWidget);
      expect(find.text(CompareStrings.monthlyRent), findsNWidgets(2));
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is SingleChildScrollView &&
              widget.scrollDirection == Axis.horizontal,
        ),
        findsNothing,
      );

      // Switch the in-memory test account to the owner and publish a listing.
      var container = ProviderScope.containerOf(
        tester.element(find.byType(KirayBetApp)),
      );
      await container.read(currentUserProvider.notifier).signOut();
      await container
          .read(currentUserProvider.notifier)
          .signIn(
            email: 'owner@kiray.demo',
            password: InMemoryAuthenticationRepository.demoPassword,
          );
      container.read(appRouterProvider).go(RoutePaths.myListings);
      await tester.pumpAndSettle();
      await tester.tap(find.text(ListingStrings.add));
      await tester.pumpAndSettle();

      await _enterField(tester, ListingStrings.title, 'Integration listing');
      await _enterField(tester, ListingStrings.description, 'A test home');
      await _enterField(tester, ListingStrings.monthlyRent, '24000');
      await _enterField(tester, ListingStrings.depositMonths, '2');
      await _enterField(tester, ListingStrings.bedrooms, '2');
      await _enterField(tester, ListingStrings.bathrooms, '1');
      await _enterField(tester, ListingStrings.area, '72');
      await _enterField(tester, ListingStrings.neighbourhood, 'Bole Atlas');
      await _enterField(
        tester,
        ListingStrings.address,
        'Bole Atlas, Addis Ababa',
      );
      await _enterField(tester, ListingStrings.latitude, '8.995');
      await _enterField(tester, ListingStrings.longitude, '38.789');
      final galleryButton = find.byKey(Key(ListingStrings.chooseFromGallery));
      tester.testTextInput.hide();
      await tester.pumpAndSettle();
      await tester.ensureVisible(galleryButton);
      await tester.pumpAndSettle();
      await tester.tap(galleryButton);
      await tester.pumpAndSettle();
      expect(find.text('${ListingStrings.photos}: 1'), findsOneWidget);
      final saveButton = find.byKey(Key(ListingStrings.saveListing));
      tester.testTextInput.hide();
      await tester.pumpAndSettle();
      await tester.ensureVisible(saveButton);
      await tester.pumpAndSettle();
      await tester.tap(saveButton);
      await tester.pumpAndSettle();
      final uploadedListing = (await remoteListings.getAllListings())
          .singleWhere((listing) => listing.title == 'Integration listing');
      expect(uploadedListing.photoUrls, hasLength(1));
      expect(
        uploadedListing.photoUrls.single,
        startsWith('https://photos.test/${DemoIds.owner}/'),
      );
      expect(uploadedListing.photoUrls.single, endsWith('/photo.jpg'));
      final createdTitle = find.text('Integration listing');
      await tester.scrollUntilVisible(
        createdTitle,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(createdTitle, findsOneWidget);

      // Edit that listing through the owner screen.
      await tester.tap(createdTitle.first);
      await tester.pumpAndSettle();
      await _enterField(
        tester,
        ListingStrings.title,
        'Integration listing edited',
      );
      await tester.ensureVisible(saveButton);
      await tester.tap(saveButton);
      await tester.pumpAndSettle();
      final editedTitle = find.text('Integration listing edited');
      await tester.scrollUntilVisible(
        editedTitle,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(editedTitle, findsOneWidget);

      // Simulate an app restart: dispose the old scope and database, reopen the
      // same real SQLite file, and pump a fresh scope with a unique key.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await database.close();
      databaseForCleanup = null;
      database = openDatabase();
      await auth.signIn(
        email: 'tenant@kiray.demo',
        password: InMemoryAuthenticationRepository.demoPassword,
      );
      await pumpApp(database);
      final persistedTitle = find.text('Integration listing edited');
      await tester.scrollUntilVisible(
        persistedTitle,
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(persistedTitle, findsOneWidget);
      container = ProviderScope.containerOf(
        tester.element(find.byType(KirayBetApp)),
      );
      container.read(appRouterProvider).go(RoutePaths.favorites);
      await tester.pumpAndSettle();
      expect(find.text(firstListing.title), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await database.close();
      databaseForCleanup = null;
      if (await databaseFile.exists()) await databaseFile.delete();
      expect(tester.takeException(), isNull);
      expect((await auth.restoreSession())?.id, DemoIds.tenant);
    },
  );

  testWidgets('filter and viewing request stories work on device', (
    tester,
  ) async {
    final auth = InMemoryAuthenticationRepository();
    await auth.signIn(
      email: 'tenant@kiray.demo',
      password: InMemoryAuthenticationRepository.demoPassword,
    );
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final requests = InMemoryViewingRequestRepository(requests: const []);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...databaseOverrides(database),
          authenticationRepositoryProvider.overrideWithValue(auth),
          onboardingRepositoryProvider.overrideWithValue(
            InMemoryOnboardingRepository(hasSeenOnboarding: true),
          ),
          listingRepositoryProvider.overrideWithValue(
            InMemoryListingRepository(),
          ),
          viewingRequestRepositoryProvider.overrideWithValue(requests),
          mapTilesEnabledProvider.overrideWithValue(false),
        ],
        child: const KirayBetApp(),
      ),
    );
    await tester.pumpAndSettle();

    // US-02: filter results by sub-city and apply them to Browse.
    await tester.tap(find.byTooltip(ListingStrings.filter));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yeka').last);
    await tester.pumpAndSettle();
    final applyButton = find.text(ListingStrings.apply);
    await tester.scrollUntilVisible(
      applyButton,
      200,
      scrollable: find
          .descendant(
            of: find.byType(ListingFilterScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.tap(applyButton);
    await tester.pumpAndSettle();
    final yekaListing = demoListings.firstWhere(
      (item) => item.subCity == 'Yeka',
    );
    expect(find.text(yekaListing.title), findsOneWidget);
    expect(find.text(demoListings.first.title), findsNothing);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(KirayBetApp)),
    );
    // US-06: open the location screen and use its selected-area control.
    container.read(appRouterProvider).go(RoutePaths.listingMap);
    await tester.pumpAndSettle();
    expect(find.byType(ListingMapScreen), findsOneWidget);
    expect(find.text(yekaListing.title), findsOneWidget);

    // Return to the app shell route before testing a viewing request.
    // US-07: request a future viewing from listing details.
    container
        .read(appRouterProvider)
        .go(RoutePaths.listingDetailPath(yekaListing.id));
    await tester.pumpAndSettle();
    final requestButton = find.text(ListingStrings.requestViewing);
    await tester.scrollUntilVisible(requestButton, 250);
    await tester.tap(requestButton);
    await tester.pumpAndSettle();
    await tester.tap(find.text(ListingStrings.submit));
    await tester.pumpAndSettle();
    expect(find.text(ListingStrings.requestSubmitted), findsOneWidget);
    final savedRequests = await requests.listByTenant(DemoIds.tenant);
    expect(savedRequests, hasLength(1));
    expect(savedRequests.single.listingId, yekaListing.id);
    expect(
      savedRequests.single.proposedDateTime.isAfter(DateTime.now()),
      isTrue,
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('a new owner can register and reach My Listings', (tester) async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...databaseOverrides(database),
          authenticationRepositoryProvider.overrideWithValue(
            InMemoryAuthenticationRepository(),
          ),
          onboardingRepositoryProvider.overrideWithValue(
            InMemoryOnboardingRepository(hasSeenOnboarding: true),
          ),
        ],
        child: const KirayBetApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('entry-continue')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AuthenticationStrings.noAccount));
    await tester.pumpAndSettle();

    await _enterField(tester, AuthenticationStrings.name, 'Integration Owner');
    await _enterField(
      tester,
      AuthenticationStrings.email,
      'integration-owner@example.com',
    );
    await _enterField(tester, AuthenticationStrings.phone, '+251912345678');
    await _enterField(tester, AuthenticationStrings.password, 'secret123');
    final roleField = find.byKey(Key(AuthenticationStrings.role));
    await tester.ensureVisible(roleField);
    await tester.tap(roleField);
    await tester.pumpAndSettle();
    await tester.tap(find.text(AuthenticationStrings.owner).last);
    await tester.pumpAndSettle();
    final registerButton = find.byKey(const Key('registration-submit'));
    await tester.ensureVisible(registerButton);
    await tester.tap(registerButton);
    await tester.pumpAndSettle();

    expect(find.byType(MyListingsScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

class _IntegrationPhotoRepository implements ListingPhotoRepository {
  @override
  Future<String> upload({
    required String ownerId,
    required String listingId,
    required String filePath,
  }) async => 'https://photos.test/$ownerId/$listingId/photo.jpg';
}

class _UnavailableListingRepository implements ListingRepository {
  StateError get _unavailable => StateError('Remote listings are offline.');

  @override
  Future<List<Listing>> getAllListings() async => throw _unavailable;

  @override
  Future<Listing?> getListingById(String id) async => throw _unavailable;

  @override
  Future<List<Listing>> getListingsByOwner(String ownerId) async =>
      throw _unavailable;

  @override
  Future<void> addListing(Listing listing) async => throw _unavailable;

  @override
  Future<void> updateListing(Listing listing) async => throw _unavailable;

  @override
  Future<Listing> updateListingStatus(
    String listingId,
    ListingStatus status,
  ) async => throw _unavailable;
}

Future<void> _enterField(
  WidgetTester tester,
  String label,
  String value,
) async {
  final field = find.byKey(Key(label));
  await tester.ensureVisible(field);
  await tester.enterText(field, value);
}

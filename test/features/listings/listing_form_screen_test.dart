import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kiray_bet/core/constants/demo_ids.dart';
import 'package:kiray_bet/features/ai/domain/description_generator.dart';
import 'package:kiray_bet/features/ai/presentation/providers/ai_description_providers.dart';
import 'package:kiray_bet/features/listings/data/fake_photo_picker_service.dart';
import 'package:kiray_bet/features/listings/data/in_memory_listing_repository.dart';
import 'package:kiray_bet/features/listings/domain/listing_photo_repository.dart';
import 'package:kiray_bet/features/listings/domain/picked_photo.dart';
import 'package:kiray_bet/features/listings/presentation/listing_strings.dart';
import 'package:kiray_bet/features/listings/presentation/providers/listing_data_providers.dart';
import 'package:kiray_bet/features/listings/presentation/providers/photo_picker_providers.dart';
import 'package:kiray_bet/features/listings/presentation/screens/listing_detail_screen.dart';
import 'package:kiray_bet/features/listings/presentation/screens/listing_form_screen.dart';
import 'package:kiray_bet/features/listings/data/fake_location_service.dart';
import 'package:kiray_bet/features/listings/domain/location_coordinates.dart';
import 'package:kiray_bet/features/listings/domain/location_result.dart';
import 'package:kiray_bet/features/listings/presentation/providers/location_providers.dart';

FakePhotoPickerService _fakePhotoPicker() {
  return FakePhotoPickerService(
    galleryResults: [
      PhotoPickerResult.selected(
        const PickedPhoto(
          path: '/test/listing_photo.jpg',
          name: 'listing_photo.jpg',
        ),
      ),
    ],
  );
}

class _CapturingDescriptionGenerator implements DescriptionGenerator {
  DescriptionInput? lastInput;
  int callCount = 0;

  @override
  bool get sendsDataOffDevice => false;

  @override
  Future<GeneratedDescription> generate(DescriptionInput input) async {
    lastInput = input;
    callCount++;
    return GeneratedDescription(
      text: 'Generated listing description.',
      source: DescriptionSource.offlineTemplate,
      model: 'test-local',
      generatedAt: DateTime.utc(2026, 12, 30),
    );
  }
}

class _TestListingPhotoRepository implements ListingPhotoRepository {
  _TestListingPhotoRepository({this.fail = false});
  final bool fail;
  int uploads = 0;

  @override
  Future<String> upload({
    required String ownerId,
    required String listingId,
    required String filePath,
  }) async {
    uploads++;
    if (fail) throw StateError('storage unavailable');
    return 'https://photos.test/$ownerId/$listingId/photo.jpg';
  }
}

void main() {
  testWidgets('GPS fills the latitude and longitude fields', (tester) async {
    final locationService = FakeLocationService(
      results: [
        LocationResult.success(
          LocationCoordinates(latitude: 9.01, longitude: 38.76),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentOwnerIdProvider.overrideWith((ref) => DemoIds.owner),
          photoPickerServiceProvider.overrideWithValue(_fakePhotoPicker()),
          locationServiceProvider.overrideWith((ref) => locationService),
        ],
        child: MaterialApp(home: ListingFormScreen()),
      ),
    );

    await tester.pumpAndSettle();

    final gpsButton = find.byKey(
      const ValueKey('form-use-current-location-button'),
    );

    await _scrollTo(tester, gpsButton);
    await tester.tap(gpsButton);
    await tester.pumpAndSettle();

    final latitudeField = tester.widget<TextFormField>(
      find.byKey(Key(ListingStrings.latitude)),
    );
    final longitudeField = tester.widget<TextFormField>(
      find.byKey(Key(ListingStrings.longitude)),
    );

    expect(latitudeField.controller?.text, '9.01');
    expect(longitudeField.controller?.text, '38.76');
    expect(locationService.getCurrentLocationCalls, 1);
  });

  testWidgets('GPS coordinates are saved on a new listing', (tester) async {
    _setTallTestViewport(tester);
    final repository = InMemoryListingRepository(initialListings: const []);
    final locationService = FakeLocationService(
      results: [
        LocationResult.success(
          LocationCoordinates(latitude: 9.01, longitude: 38.76),
        ),
      ],
    );
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => Scaffold(
            body: TextButton(
              onPressed: () => context.push('/add'),
              child: const Text('Open add form'),
            ),
          ),
        ),
        GoRoute(path: '/add', builder: (context, state) => ListingFormScreen()),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentOwnerIdProvider.overrideWith((ref) => DemoIds.owner),
          listingRepositoryProvider.overrideWith((ref) => repository),
          photoPickerServiceProvider.overrideWithValue(_fakePhotoPicker()),
          locationServiceProvider.overrideWith((ref) => locationService),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.tap(find.text('Open add form'));
    await tester.pumpAndSettle();

    await _fillRequiredFields(tester);
    final gpsButton = find.byKey(
      const ValueKey('form-use-current-location-button'),
    );
    await _scrollTo(tester, gpsButton);
    await tester.tap(gpsButton);
    await tester.pumpAndSettle();

    final addPhotoButton = find.byKey(Key(ListingStrings.chooseFromGallery));
    await _scrollTo(tester, addPhotoButton);
    await tester.tap(addPhotoButton);
    await tester.pumpAndSettle();
    expect(find.text('${ListingStrings.photos}: 1'), findsOneWidget);

    final saveButton = find.byKey(Key(ListingStrings.saveListing));
    await _scrollToBottom(tester);
    await _tapVisibleTop(tester, saveButton);
    await tester.pumpAndSettle();

    final saved = (await repository.getAllListings()).single;
    expect(saved.latitude, 9.01);
    expect(saved.longitude, 38.76);
  });

  testWidgets('GPS permission denial keeps manual coordinate entry available', (
    tester,
  ) async {
    final locationService = FakeLocationService(
      results: [LocationResult.permissionDenied()],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentOwnerIdProvider.overrideWith((ref) => DemoIds.owner),
          photoPickerServiceProvider.overrideWithValue(_fakePhotoPicker()),
          locationServiceProvider.overrideWith((ref) => locationService),
        ],
        child: MaterialApp(home: ListingFormScreen()),
      ),
    );

    await tester.pumpAndSettle();

    final gpsButton = find.byKey(
      const ValueKey('form-use-current-location-button'),
    );

    await _scrollTo(tester, gpsButton);
    await tester.tap(gpsButton);
    await tester.pumpAndSettle();

    expect(find.text(ListingStrings.locationPermissionDenied), findsOneWidget);

    await _enterField(tester, ListingStrings.latitude, '9.02');
    await _enterField(tester, ListingStrings.longitude, '38.77');

    final latitudeField = tester.widget<TextFormField>(
      find.byKey(Key(ListingStrings.latitude)),
    );
    final longitudeField = tester.widget<TextFormField>(
      find.byKey(Key(ListingStrings.longitude)),
    );

    expect(latitudeField.controller?.text, '9.02');
    expect(longitudeField.controller?.text, '38.77');
  });

  testWidgets('permanently denied GPS permission offers app settings', (
    tester,
  ) async {
    final locationService = FakeLocationService(
      results: [LocationResult.permanentlyDenied()],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentOwnerIdProvider.overrideWith((ref) => DemoIds.owner),
          photoPickerServiceProvider.overrideWithValue(_fakePhotoPicker()),
          locationServiceProvider.overrideWith((ref) => locationService),
        ],
        child: MaterialApp(home: ListingFormScreen()),
      ),
    );

    await tester.pumpAndSettle();

    final gpsButton = find.byKey(
      const ValueKey('form-use-current-location-button'),
    );

    await _scrollTo(tester, gpsButton);
    await tester.tap(gpsButton);
    await tester.pumpAndSettle();

    expect(
      find.text(ListingStrings.locationPermissionPermanentlyDenied),
      findsOneWidget,
    );
    expect(find.text('Open settings'), findsOneWidget);

    await tester.tap(find.text('Open settings'));
    await tester.pumpAndSettle();

    expect(locationService.openAppSettingsCalls, 1);
  });
  testWidgets('add form shows required-field validation', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentOwnerIdProvider.overrideWith((ref) => DemoIds.owner),
          photoPickerServiceProvider.overrideWithValue(_fakePhotoPicker()),
        ],
        child: MaterialApp(home: ListingFormScreen()),
      ),
    );

    await _scrollToBottom(tester);
    await tester.tap(find.byKey(Key(ListingStrings.saveListing)));
    await tester.pumpAndSettle();

    expect(find.text(ListingStrings.required), findsWidgets);
  });

  testWidgets('add form validates Addis coordinates and requires a photo', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentOwnerIdProvider.overrideWith((ref) => DemoIds.owner),
          photoPickerServiceProvider.overrideWithValue(_fakePhotoPicker()),
        ],
        child: MaterialApp(home: ListingFormScreen()),
      ),
    );

    await _fillRequiredFields(tester);

    // Enter an invalid latitude.
    await _enterField(tester, ListingStrings.latitude, '10');

    // Submit the form.
    await _scrollToBottom(tester);
    await tester.tap(find.byKey(Key(ListingStrings.saveListing)));
    await tester.pumpAndSettle();

    // The invalid coordinate should display an error.
    await _scrollTo(tester, find.byKey(Key(ListingStrings.latitude)));
    await tester.pumpAndSettle();

    expect(find.text(ListingStrings.coordinateError), findsOneWidget);

    // Correct the latitude.
    await _enterField(tester, ListingStrings.latitude, '8.995');

    // Submit again. The missing photo should now be reported.
    await _scrollToBottom(tester);
    await tester.tap(find.byKey(Key(ListingStrings.saveListing)));
    await tester.pumpAndSettle();

    expect(find.text(ListingStrings.photoRequired), findsOneWidget);
  });

  testWidgets('add form adds a selected gallery photo', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentOwnerIdProvider.overrideWith((ref) => DemoIds.owner),
          photoPickerServiceProvider.overrideWithValue(_fakePhotoPicker()),
        ],
        child: MaterialApp(home: ListingFormScreen()),
      ),
    );

    await _fillRequiredFields(tester);

    final addPhotoButton = find.byKey(Key(ListingStrings.chooseFromGallery));

    await _scrollTo(tester, addPhotoButton);
    await tester.tap(addPhotoButton);
    await tester.pumpAndSettle();

    expect(find.text('${ListingStrings.photos}: 1'), findsOneWidget);
  });

  testWidgets('selected photo upload failure keeps the listing unsaved', (
    tester,
  ) async {
    final photoRepository = _TestListingPhotoRepository(fail: true);
    final listings = InMemoryListingRepository(initialListings: const []);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentOwnerIdProvider.overrideWith((ref) => DemoIds.owner),
          listingRepositoryProvider.overrideWithValue(listings),
          photoPickerServiceProvider.overrideWithValue(_fakePhotoPicker()),
          listingPhotoRepositoryProvider.overrideWithValue(photoRepository),
        ],
        child: MaterialApp(home: ListingFormScreen()),
      ),
    );
    await _fillRequiredFields(tester);
    final addPhotoButton = find.byKey(Key(ListingStrings.chooseFromGallery));
    await _scrollTo(tester, addPhotoButton);
    await tester.tap(addPhotoButton);
    await tester.pumpAndSettle();
    final saveButton = find.byKey(Key(ListingStrings.saveListing));
    await _scrollTo(tester, saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(photoRepository.uploads, 1);
    expect(await listings.getAllListings(), isEmpty);
    expect(find.text(ListingStrings.photoUploadError), findsOneWidget);
  });

  testWidgets('add form removes a photo when the remove button is tapped', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentOwnerIdProvider.overrideWith((ref) => DemoIds.owner),
          photoPickerServiceProvider.overrideWithValue(_fakePhotoPicker()),
        ],
        child: MaterialApp(home: ListingFormScreen()),
      ),
    );

    final addPhotoButton = find.byKey(Key(ListingStrings.chooseFromGallery));

    await _scrollTo(tester, addPhotoButton);
    await tester.tap(addPhotoButton);
    await tester.pumpAndSettle();

    expect(find.text('${ListingStrings.photos}: 1'), findsOneWidget);

    final removeButton = find.byTooltip(ListingStrings.cancel);
    expect(removeButton, findsOneWidget);

    await tester.tap(removeButton);
    await tester.pumpAndSettle();

    expect(find.text('${ListingStrings.photos}: 0'), findsOneWidget);
  });

  testWidgets('edit form shows not-found for an unknown listing ID', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentOwnerIdProvider.overrideWith((ref) => DemoIds.owner),
          photoPickerServiceProvider.overrideWithValue(_fakePhotoPicker()),
        ],
        child: MaterialApp(
          home: ListingFormScreen(listingId: 'unknown-listing'),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text(ListingStrings.notFound), findsOneWidget);
  });

  testWidgets('owner edit form loads an existing listing', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentOwnerIdProvider.overrideWith((ref) => DemoIds.owner),
          photoPickerServiceProvider.overrideWithValue(_fakePhotoPicker()),
        ],
        child: MaterialApp(home: ListingFormScreen(listingId: 'bole-02')),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text(ListingStrings.editListing), findsOneWidget);

    await _scrollTo(tester, find.byKey(Key(ListingStrings.title)));

    final titleField = tester.widget<TextFormField>(
      find.byKey(Key(ListingStrings.title)),
    );

    expect(titleField.controller?.text, '3 bedroom home in Old Airport');

    await _scrollTo(tester, find.byKey(Key(ListingStrings.status)));

    expect(find.text(ListingStrings.status), findsOneWidget);
  });

  testWidgets('Add and Edit forms draft from listing values and apply on tap', (
    tester,
  ) async {
    final amenity = ListingStrings.availableAmenities.first;

    for (final listingId in <String?>[null, 'bole-02']) {
      final generator = _CapturingDescriptionGenerator();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            currentOwnerIdProvider.overrideWith((ref) => DemoIds.owner),
            listingRepositoryProvider.overrideWith(
              (ref) => InMemoryListingRepository(),
            ),
            descriptionGeneratorProvider.overrideWithValue(generator),
            photoPickerServiceProvider.overrideWithValue(_fakePhotoPicker()),
          ],
          child: MaterialApp(home: ListingFormScreen(listingId: listingId)),
        ),
      );
      await tester.pumpAndSettle();

      final draftButton = find.byKey(const Key('ai-draft-description-button'));
      await _scrollTo(tester, draftButton);
      expect(draftButton, findsOneWidget);

      await _enterField(tester, ListingStrings.monthlyRent, '27000');
      await _enterField(tester, ListingStrings.bedrooms, '3');
      await _enterField(tester, ListingStrings.bathrooms, '2');
      await _enterField(tester, ListingStrings.neighbourhood, 'Bole Atlas');

      final amenityChip = find.widgetWithText(FilterChip, amenity);
      await tester.scrollUntilVisible(
        amenityChip,
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(amenityChip);

      await _scrollTo(tester, draftButton);
      await tester.tap(draftButton);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('ai-generate-button')));
      await tester.pumpAndSettle();

      expect(generator.callCount, 1);
      expect(generator.lastInput?.subCity, 'Bole');
      expect(generator.lastInput?.neighbourhood, 'Bole Atlas');
      expect(generator.lastInput?.rentBirr, 27000);
      expect(generator.lastInput?.bedrooms, 3);
      expect(generator.lastInput?.bathrooms, 2);
      if (listingId == null) {
        expect(generator.lastInput?.amenities, contains(amenity));
      } else {
        expect(
          generator.lastInput?.amenities,
          containsAll(['Water', 'Electricity']),
        );
      }

      expect(
        tester
            .widgetList<TextFormField>(find.byType(TextFormField))
            .elementAt(1)
            .controller
            ?.text,
        isNot('Generated listing description.'),
      );
      await tester.tap(find.byKey(const Key('ai-apply-button')));
      await tester.pumpAndSettle();
      expect(
        tester
            .widgetList<TextFormField>(find.byType(TextFormField))
            .elementAt(1)
            .controller
            ?.text,
        'Generated listing description.',
      );
    }
  });

  testWidgets('saving an edit refreshes the listing detail data', (
    tester,
  ) async {
    _setTallTestViewport(tester);
    final repository = InMemoryListingRepository();
    final locationService = FakeLocationService(
      results: [
        LocationResult.success(
          LocationCoordinates(latitude: 9.01, longitude: 38.76),
        ),
      ],
    );

    final router = GoRouter(
      initialLocation: '/listings/bole-02/edit',
      routes: [
        GoRoute(
          path: '/listings/:id',
          builder: (context, state) =>
              ListingDetailScreen(listingId: state.pathParameters['id']!),
          routes: [
            GoRoute(
              path: 'edit',
              builder: (context, state) =>
                  ListingFormScreen(listingId: state.pathParameters['id']!),
            ),
          ],
        ),
      ],
    );

    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentOwnerIdProvider.overrideWith((ref) => DemoIds.owner),
          listingRepositoryProvider.overrideWith((ref) => repository),
          photoPickerServiceProvider.overrideWithValue(_fakePhotoPicker()),
          locationServiceProvider.overrideWith((ref) => locationService),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );

    await tester.pumpAndSettle();

    await _scrollTo(tester, find.byKey(Key(ListingStrings.title)));

    await tester.enterText(
      find.byKey(Key(ListingStrings.title)),
      'Updated listing title',
    );

    final gpsButton = find.byKey(
      const ValueKey('form-use-current-location-button'),
    );
    await _scrollTo(tester, gpsButton);
    await tester.tap(gpsButton);
    await tester.pumpAndSettle();

    final saveButton = find.byKey(Key(ListingStrings.saveListing));
    await _scrollToBottom(tester);
    await _tapVisibleTop(tester, saveButton);
    await tester.pumpAndSettle();

    expect(find.text('Updated listing title'), findsOneWidget);

    expect(
      (await repository.getListingById('bole-02'))?.title,
      'Updated listing title',
    );
    final saved = await repository.getListingById('bole-02');
    expect(saved?.latitude, 9.01);
    expect(saved?.longitude, 38.76);
  });

  testWidgets('owner cannot edit another owner listing', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentOwnerIdProvider.overrideWith((ref) => 'different-owner'),
          listingRepositoryProvider.overrideWith(
            (ref) => InMemoryListingRepository(),
          ),
          photoPickerServiceProvider.overrideWithValue(_fakePhotoPicker()),
        ],
        child: MaterialApp(home: ListingFormScreen(listingId: 'bole-02')),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text(ListingStrings.signInRequired), findsOneWidget);
    expect(find.text(ListingStrings.saveListing), findsNothing);
  });
}

void _setTallTestViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _tapVisibleTop(WidgetTester tester, Finder finder) async {
  final rect = tester.getRect(finder);
  await tester.tapAt(rect.topCenter + const Offset(0, 8));
}

Future<void> _fillRequiredFields(WidgetTester tester) async {
  final values = <String, String>{
    ListingStrings.title: 'Sunny apartment',
    ListingStrings.monthlyRent: '24000',
    ListingStrings.depositMonths: '2',
    ListingStrings.bedrooms: '2',
    ListingStrings.bathrooms: '1',
    ListingStrings.area: '72',
    ListingStrings.neighbourhood: 'Bole Atlas',
    ListingStrings.address: 'Bole Atlas, Addis Ababa',
  };

  for (final entry in values.entries) {
    await _enterField(tester, entry.key, entry.value);
  }
}

Future<void> _enterField(
  WidgetTester tester,
  String label,
  String value,
) async {
  final field = find.byKey(Key(label));

  await tester.scrollUntilVisible(
    field,
    250,
    scrollable: find.byType(Scrollable).first,
  );

  await tester.enterText(field, value);
}

Future<void> _scrollTo(WidgetTester tester, Finder finder) async {
  tester.testTextInput.hide();
  await tester.pump();

  await Scrollable.ensureVisible(tester.element(finder), alignment: 0.5);

  await tester.pumpAndSettle();
}

Future<void> _scrollToBottom(WidgetTester tester) async {
  tester.testTextInput.hide();
  await tester.pump();

  final scrollable = find
      .descendant(
        of: find.byType(SingleChildScrollView),
        matching: find.byType(Scrollable),
      )
      .first;

  final state = tester.state<ScrollableState>(scrollable);

  state.position.jumpTo(state.position.maxScrollExtent);

  await tester.pumpAndSettle();
}

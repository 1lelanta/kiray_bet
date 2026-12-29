import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kiray_bet/core/constants/demo_ids.dart';
import 'package:kiray_bet/core/localization/state_strings.dart';
import 'package:kiray_bet/features/listings/data/in_memory_listing_draft_repository.dart';
import 'package:kiray_bet/features/listings/data/in_memory_listing_repository.dart';
import 'package:kiray_bet/features/listings/domain/listing.dart';
import 'package:kiray_bet/features/listings/domain/listing_draft.dart';
import 'package:kiray_bet/features/listings/domain/listing_repository.dart';
import 'package:kiray_bet/features/listings/presentation/listing_draft_strings.dart';
import 'package:kiray_bet/features/listings/presentation/listing_strings.dart';
import 'package:kiray_bet/features/listings/presentation/providers/listing_data_providers.dart';
import 'package:kiray_bet/features/listings/presentation/providers/listing_draft_providers.dart';
import 'package:kiray_bet/features/listings/presentation/screens/listing_form_screen.dart';
import 'package:kiray_bet/features/listings/data/fake_photo_picker_service.dart';
import 'package:kiray_bet/features/listings/domain/picked_photo.dart';
import 'package:kiray_bet/features/listings/presentation/providers/photo_picker_providers.dart';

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

class _FailingListingRepository extends InMemoryListingRepository {
  @override
  Future<void> addListing(Listing listing) async {
    throw StateError('offline');
  }
}

ListingDraft _savedDraft() {
  return ListingDraft(
    ownerId: DemoIds.owner,
    title: 'Draft flat',
    monthlyRent: '18000',
    depositMonths: '3',
    bedrooms: '2',
    bathrooms: '1',
    areaSqm: '60',
    subCity: 'Yeka',
    neighbourhood: 'Megenagna',
    address: 'Street 4',
    latitude: '9.024',
    longitude: '38.805',
    photoUrls: const ['placeholder://photo-1', 'placeholder://photo-2'],
    updatedAt: DateTime(2026, 12, 20),
  );
}

Future<void> _pumpForm(
  WidgetTester tester, {
  required InMemoryListingDraftRepository drafts,
  ListingRepository? listings,
  String? listingId,
}) async {
  final router = GoRouter(
    initialLocation: listingId == null ? '/post' : '/edit',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const Text('home'),
        routes: [
          GoRoute(
            path: 'post',
            builder: (context, state) => ListingFormScreen(),
          ),
          GoRoute(
            path: 'edit',
            builder: (context, state) =>
                ListingFormScreen(listingId: listingId),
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
        listingDraftRepositoryProvider.overrideWithValue(drafts),
        listingRepositoryProvider.overrideWithValue(
          listings ?? InMemoryListingRepository(),
        ),
        photoPickerServiceProvider.overrideWithValue(_fakePhotoPicker()),
      ],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pumpAndSettle();
}

/// Simulates closing the app: the whole widget tree is removed.
Future<void> _closeApp(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump();
}

String _fieldText(WidgetTester tester, String label) {
  return tester.widget<TextFormField>(find.byKey(Key(label))).controller!.text;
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

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  // Close the keyboard first so a focused text field does not scroll the
  // form back to itself.
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pump();
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _fillValidListing(WidgetTester tester) async {
  final values = <String, String>{
    ListingStrings.title: 'Sunny apartment',
    ListingStrings.monthlyRent: '24000',
    ListingStrings.area: '72',
    ListingStrings.neighbourhood: 'Bole Atlas',
    ListingStrings.address: 'Bole Atlas, Addis Ababa',
  };
  for (final entry in values.entries) {
    await _enterField(tester, entry.key, entry.value);
  }
  await _tapVisible(tester, find.byKey(Key(ListingStrings.chooseFromGallery)));
}

void main() {
  testWidgets('autosaves the add form as a draft', (tester) async {
    final drafts = InMemoryListingDraftRepository();
    await _pumpForm(tester, drafts: drafts);

    await _enterField(tester, ListingStrings.title, 'Sunny apartment');
    await _enterField(tester, ListingStrings.monthlyRent, '24000');
    final amenity = ListingStrings.availableAmenities.first;
    await _tapVisible(tester, find.widgetWithText(FilterChip, amenity));
    await tester.pump(const Duration(milliseconds: 600));

    final draft = await drafts.load(DemoIds.owner);
    expect(draft, isNotNull);
    expect(draft!.title, 'Sunny apartment');
    expect(draft.monthlyRent, '24000');
    expect(draft.amenities, [amenity]);
  });

  testWidgets('does not show the prompt when there is no draft', (
    tester,
  ) async {
    await _pumpForm(tester, drafts: InMemoryListingDraftRepository());

    expect(find.text(ListingDraftStrings.resumeTitle), findsNothing);
  });

  testWidgets('restores the draft after a restart when the owner resumes', (
    tester,
  ) async {
    final drafts = InMemoryListingDraftRepository();
    await _pumpForm(tester, drafts: drafts);
    await _enterField(tester, ListingStrings.title, 'Typed before closing');
    await _enterField(tester, ListingStrings.address, 'Kazanchis');

    // Close before the autosave delay: pending edits must still be kept.
    await _closeApp(tester);
    await _pumpForm(tester, drafts: drafts);

    expect(find.text(ListingDraftStrings.resumeTitle), findsOneWidget);
    await tester.tap(find.byKey(const Key('resumeDraft')));
    await tester.pumpAndSettle();

    expect(find.text(ListingDraftStrings.resumeTitle), findsNothing);
    expect(_fieldText(tester, ListingStrings.title), 'Typed before closing');
    expect(_fieldText(tester, ListingStrings.address), 'Kazanchis');
  });

  testWidgets('resuming restores every saved field', (tester) async {
    final drafts = InMemoryListingDraftRepository();
    await drafts.save(_savedDraft());
    await _pumpForm(tester, drafts: drafts);

    await tester.tap(find.byKey(const Key('resumeDraft')));
    await tester.pumpAndSettle();

    expect(_fieldText(tester, ListingStrings.title), 'Draft flat');
    expect(_fieldText(tester, ListingStrings.monthlyRent), '18000');
    expect(_fieldText(tester, ListingStrings.depositMonths), '3');
    expect(_fieldText(tester, ListingStrings.neighbourhood), 'Megenagna');
    expect(_fieldText(tester, ListingStrings.latitude), '9.024');
    expect(find.text('Yeka'), findsOneWidget);
    await tester.ensureVisible(find.text('${ListingStrings.photos}: 2'));
    expect(find.text('${ListingStrings.photos}: 2'), findsOneWidget);
    expect(await drafts.load(DemoIds.owner), isNotNull);
  });

  testWidgets('discarding deletes the draft and keeps the form empty', (
    tester,
  ) async {
    final drafts = InMemoryListingDraftRepository();
    await drafts.save(_savedDraft());
    await _pumpForm(tester, drafts: drafts);

    await tester.tap(find.byKey(const Key('discardDraft')));
    await tester.pumpAndSettle();

    expect(await drafts.load(DemoIds.owner), isNull);
    expect(_fieldText(tester, ListingStrings.title), isEmpty);

    // The prompt does not come back after another restart.
    await _closeApp(tester);
    await _pumpForm(tester, drafts: drafts);
    expect(find.text(ListingDraftStrings.resumeTitle), findsNothing);
  });

  testWidgets('a successful publish deletes the draft', (tester) async {
    final drafts = InMemoryListingDraftRepository();
    final listings = InMemoryListingRepository();
    await _pumpForm(tester, drafts: drafts, listings: listings);

    await _fillValidListing(tester);
    await tester.pump(const Duration(milliseconds: 600));
    expect(await drafts.load(DemoIds.owner), isNotNull);

    await _tapVisible(tester, find.byKey(Key(ListingStrings.saveListing)));

    expect(find.text('home'), findsOneWidget);
    expect(await drafts.load(DemoIds.owner), isNull);
    final owned = await listings.getListingsByOwner(DemoIds.owner);
    expect(owned.map((listing) => listing.title), contains('Sunny apartment'));
  });

  testWidgets('a failed publish keeps the latest draft', (tester) async {
    final drafts = InMemoryListingDraftRepository();
    await _pumpForm(
      tester,
      drafts: drafts,
      listings: _FailingListingRepository(),
    );

    await _fillValidListing(tester);

    await _tapVisible(tester, find.byKey(Key(ListingStrings.saveListing)));

    expect(find.text(StateStrings.saveError), findsOneWidget);
    expect(find.text('home'), findsNothing);
    final draft = await drafts.load(DemoIds.owner);
    expect(draft, isNotNull);
    expect(draft!.title, 'Sunny apartment');
    expect(draft.photoUrls, hasLength(1));
  });

  testWidgets('the edit form neither prompts nor saves drafts', (tester) async {
    final drafts = InMemoryListingDraftRepository();
    await drafts.save(_savedDraft());
    await _pumpForm(tester, drafts: drafts, listingId: 'bole-02');

    expect(find.text(ListingDraftStrings.resumeTitle), findsNothing);

    await _enterField(tester, ListingStrings.title, 'Edited title');
    await tester.pump(const Duration(milliseconds: 600));

    expect(await drafts.load(DemoIds.owner), _savedDraft());
  });
}

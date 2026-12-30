import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:kiray_bet/app.dart';
import 'package:kiray_bet/core/constants/route_paths.dart';
import 'package:kiray_bet/core/localization/l10n.dart';
import 'package:kiray_bet/core/router/app_router.dart';
import 'package:kiray_bet/features/authentication/data/in_memory_authentication_repository.dart';
import 'package:kiray_bet/features/authentication/presentation/providers/authentication_providers.dart';
import 'package:kiray_bet/features/authentication/presentation/providers/selected_language_provider.dart';
import 'package:kiray_bet/features/compare/presentation/screens/compare_selection_screen.dart';
import 'package:kiray_bet/features/listings/data/in_memory_listing_repository.dart';
import 'package:kiray_bet/features/listings/presentation/listing_strings.dart';
import 'package:kiray_bet/features/listings/presentation/providers/listing_data_providers.dart';
import 'package:kiray_bet/features/listings/presentation/screens/listing_detail_screen.dart';
import 'package:kiray_bet/features/listings/presentation/screens/listing_map_screen.dart';
import 'package:kiray_bet/features/listings/presentation/widgets/listing_card.dart';
import 'package:kiray_bet/features/onboarding/data/in_memory_onboarding_repository.dart';
import 'package:kiray_bet/features/onboarding/presentation/providers/onboarding_providers.dart';

void main() {
  tearDown(() => L10n.languageCode = 'en');

  testWidgets('tenant sees five role tabs in the required order', (
    tester,
  ) async {
    final harness = await _pumpAsRole(tester, 'tenant@kiray.demo');
    addTearDown(() => _disposeHarness(tester, harness));

    expect(_tabLabels(tester), [
      'Browse',
      'Map',
      'Favourites',
      'Viewing requests',
      'Profile and Settings',
    ]);

    final router = harness.container.read(appRouterProvider);
    final bar = find.byType(NavigationBar);
    await tester.tap(find.descendant(of: bar, matching: find.text('Map')));
    await tester.pumpAndSettle();
    expect(
      router.routeInformationProvider.value.uri.path,
      RoutePaths.listingMap,
    );

    router.go(RoutePaths.viewingRequests);
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(of: bar, matching: find.text('Viewing requests')),
    );
    await tester.pumpAndSettle();
    expect(
      router.routeInformationProvider.value.uri.path,
      RoutePaths.viewingRequests,
    );
  });

  testWidgets('tenant can open compare listings from the browse screen', (
    tester,
  ) async {
    final harness = await _pumpAsRole(tester, 'tenant@kiray.demo');
    addTearDown(() => _disposeHarness(tester, harness));

    await tester.tap(find.byIcon(Icons.compare_arrows));
    await tester.pumpAndSettle();

    expect(find.byType(CompareSelectionScreen), findsOneWidget);
  });

  testWidgets('opening a map listing shows that listing details', (
    tester,
  ) async {
    final harness = await _pumpAsRole(tester, 'tenant@kiray.demo');
    addTearDown(() => _disposeHarness(tester, harness));

    final router = harness.container.read(appRouterProvider);
    router.go(RoutePaths.listingMap);
    await tester.pumpAndSettle();

    expect(find.byType(ListingMapScreen), findsOneWidget);
    final listingCard = tester.widget<ListingCard>(
      find.byType(ListingCard).first,
    );
    final title = L10n.localizedListingTitle(listingCard.listing);
    expect(find.text(title), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(ListingCard).first,
        matching: find.text(title),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ListingDetailScreen), findsOneWidget);
    expect(find.text(title), findsOneWidget);
    expect(find.text(ListingStrings.notFound), findsNothing);
  });

  testWidgets('tapping a map pin opens details for that listing', (
    tester,
  ) async {
    final listing = demoListings.first;
    final harness = await _pumpAsRole(
      tester,
      'tenant@kiray.demo',
      listingRepository: InMemoryListingRepository(initialListings: [listing]),
    );
    addTearDown(() => _disposeHarness(tester, harness));

    final router = harness.container.read(appRouterProvider);
    router.go(RoutePaths.listingMap);
    await tester.pumpAndSettle();

    final pin = find.descendant(
      of: find.byTooltip(listing.title),
      matching: find.byIcon(Icons.location_on),
    );
    await tester.tap(pin);
    await tester.pumpAndSettle();

    final details = tester.widget<ListingDetailScreen>(
      find.byType(ListingDetailScreen),
    );
    expect(details.listingId, listing.id);
    expect(find.text(L10n.localizedListingTitle(listing)), findsOneWidget);
  });

  testWidgets('owner sees four role tabs in the required order', (
    tester,
  ) async {
    final harness = await _pumpAsRole(tester, 'owner@kiray.demo');
    addTearDown(() => _disposeHarness(tester, harness));

    expect(_tabLabels(tester), [
      'My listings',
      'Browse',
      'Viewing requests',
      'Profile and Settings',
    ]);
  });

  testWidgets('owner map action opens the map instead of listing details', (
    tester,
  ) async {
    final harness = await _pumpAsRole(tester, 'owner@kiray.demo');
    addTearDown(() => _disposeHarness(tester, harness));

    final router = harness.container.read(appRouterProvider);
    router.go(RoutePaths.listings);
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.map_outlined));
    await tester.pumpAndSettle();

    expect(
      router.routeInformationProvider.value.uri.path,
      RoutePaths.listingMap,
    );
    expect(find.byType(ListingMapScreen), findsOneWidget);
    expect(find.byType(ListingDetailScreen), findsNothing);
  });

  testWidgets('admin sees three role tabs in the required order', (
    tester,
  ) async {
    final harness = await _pumpAsRole(tester, 'admin@kiray.demo');
    addTearDown(() => _disposeHarness(tester, harness));

    expect(_tabLabels(tester), [
      'Moderation',
      'Browse',
      'Profile and Settings',
    ]);
  });

  testWidgets('navigation labels render in Amharic', (tester) async {
    final harness = await _pumpAsRole(
      tester,
      'tenant@kiray.demo',
      language: 'am',
    );
    addTearDown(() => _disposeHarness(tester, harness));

    expect(_tabLabels(tester), [
      'የቤት ኪራይ ይፈልጉ',
      'ካርታ',
      'ተወዳጆች',
      'የማየት ጥያቄዎች',
      'መገለጫ እና ቅንብሮች',
    ]);
  });

  testWidgets('navigation labels update when language changes live', (
    tester,
  ) async {
    final harness = await _pumpAsRole(tester, 'tenant@kiray.demo');
    addTearDown(() => _disposeHarness(tester, harness));

    await harness.container
        .read(selectedLanguageProvider.notifier)
        .setLanguage('am');
    await tester.pumpAndSettle();

    expect(_tabLabels(tester), [
      'የቤት ኪራይ ይፈልጉ',
      'ካርታ',
      'ተወዳጆች',
      'የማየት ጥያቄዎች',
      'መገለጫ እና ቅንብሮች',
    ]);
  });

  testWidgets('switching from tenant to owner updates the tabs', (
    tester,
  ) async {
    final harness = await _pumpAsRole(tester, 'tenant@kiray.demo');
    addTearDown(() => _disposeHarness(tester, harness));
    final authentication = harness.container.read(currentUserProvider.notifier);

    expect(_tabLabels(tester), hasLength(5));

    await authentication.signOut();
    await tester.pumpAndSettle();
    await authentication.signIn(
      email: 'owner@kiray.demo',
      password: InMemoryAuthenticationRepository.demoPassword,
    );
    await tester.pumpAndSettle();

    expect(_tabLabels(tester), [
      'My listings',
      'Browse',
      'Viewing requests',
      'Profile and Settings',
    ]);
  });
}

Future<_Harness> _pumpAsRole(
  WidgetTester tester,
  String email, {
  String language = 'en',
  InMemoryListingRepository? listingRepository,
}) async {
  final authenticationRepository = InMemoryAuthenticationRepository();
  final user = await authenticationRepository.signIn(
    email: email,
    password: InMemoryAuthenticationRepository.demoPassword,
  );
  if (language != user.preferredLanguage) {
    await authenticationRepository.updateProfile(
      name: user.name,
      phone: user.phone,
      preferredLanguage: language,
    );
  }

  final container = ProviderContainer(
    overrides: [
      authenticationRepositoryProvider.overrideWithValue(
        authenticationRepository,
      ),
      onboardingRepositoryProvider.overrideWithValue(
        InMemoryOnboardingRepository(hasSeenOnboarding: true),
      ),
      if (listingRepository != null)
        listingRepositoryProvider.overrideWithValue(listingRepository),
    ],
  );
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const KirayBetApp()),
  );
  await tester.pumpAndSettle();

  return _Harness(container);
}

List<String> _tabLabels(WidgetTester tester) => tester
    .widget<NavigationBar>(find.byType(NavigationBar))
    .destinations
    .whereType<NavigationDestination>()
    .map((destination) => destination.label)
    .toList();

Future<void> _disposeHarness(WidgetTester tester, _Harness harness) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpAndSettle();
  harness.container.dispose();
}

class _Harness {
  const _Harness(this.container);

  final ProviderContainer container;
}

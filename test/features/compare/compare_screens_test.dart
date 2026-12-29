import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/app.dart';
import 'package:kiray_bet/core/constants/route_paths.dart';
import 'package:kiray_bet/core/router/app_router.dart';
import 'package:kiray_bet/features/authentication/data/in_memory_authentication_repository.dart';
import 'package:kiray_bet/features/authentication/presentation/providers/authentication_providers.dart';
import 'package:kiray_bet/features/compare/presentation/compare_strings.dart';
import 'package:kiray_bet/features/compare/presentation/providers/compare_providers.dart';
import 'package:kiray_bet/features/compare/presentation/screens/compare_result_screen.dart';
import 'package:kiray_bet/features/compare/presentation/screens/compare_selection_screen.dart';
import 'package:kiray_bet/features/listings/data/in_memory_listing_repository.dart';
import 'package:kiray_bet/features/listings/domain/listing.dart';
import 'package:kiray_bet/features/listings/domain/listing_repository.dart';
import 'package:kiray_bet/features/listings/presentation/providers/listing_data_providers.dart';
import 'package:kiray_bet/features/onboarding/data/in_memory_onboarding_repository.dart';
import 'package:kiray_bet/features/onboarding/presentation/providers/onboarding_providers.dart';

Future<ProviderContainer> _pumpCompareApp(
  WidgetTester tester, {
  ListingRepository? listingRepository,
  Size? surfaceSize,
}) async {
  if (surfaceSize != null) {
    tester.view.physicalSize = surfaceSize;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
  }

  final auth = InMemoryAuthenticationRepository();
  await auth.signIn(
    email: 'tenant@kiray.demo',
    password: InMemoryAuthenticationRepository.demoPassword,
  );

  final container = ProviderContainer(
    overrides: [
      authenticationRepositoryProvider.overrideWithValue(auth),
      onboardingRepositoryProvider.overrideWithValue(
        InMemoryOnboardingRepository(hasSeenOnboarding: true),
      ),
      listingRepositoryProvider.overrideWithValue(
        listingRepository ?? InMemoryListingRepository(),
      ),
    ],
  );

  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const KirayBetApp()),
  );
  await tester.pumpAndSettle();

  container.read(appRouterProvider).go(RoutePaths.compare);
  await tester.pumpAndSettle();
  return container;
}

Future<void> _disposeApp(
  WidgetTester tester,
  ProviderContainer container,
) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpAndSettle();
  container.dispose();
}

void main() {
  testWidgets(
    'selects 2-3 listings, enforces max 3, and displays side-by-side result',
    (tester) async {
      final container = await _pumpCompareApp(tester);
      addTearDown(() => _disposeApp(tester, container));

      expect(find.byType(CompareSelectionScreen), findsOneWidget);

      FilledButton submitButton() => tester.widget<FilledButton>(
        find.byKey(const Key('compare-submit-button')),
      );

      // Initially disabled with 0 selected.
      expect(submitButton().onPressed, isNull);

      // Select first listing -> still disabled (need at least 2).
      await tester.tap(find.byKey(const Key('compare-item-bole-01')));
      await tester.pumpAndSettle();
      expect(submitButton().onPressed, isNull);

      // Select second listing -> Compare button enables.
      await tester.tap(find.byKey(const Key('compare-item-bole-02')));
      await tester.pumpAndSettle();
      expect(submitButton().onPressed, isNotNull);

      // Select third listing -> allowed (3 of 3).
      await tester.tap(find.byKey(const Key('compare-item-yeka-01')));
      await tester.pumpAndSettle();
      expect(container.read(compareSelectionProvider), hasLength(3));

      // Selecting a fourth listing shows limit message and does not add it.
      final fourth = find.byKey(const Key('compare-item-yeka-02'));
      await tester.scrollUntilVisible(fourth, 200);
      await tester.tap(fourth);
      await tester.pumpAndSettle();
      expect(container.read(compareSelectionProvider), hasLength(3));
      expect(find.text(CompareStrings.limitReached), findsOneWidget);

      // Navigate to CompareResultScreen.
      await tester.tap(find.byKey(const Key('compare-submit-button')));
      await tester.pumpAndSettle();

      expect(find.byType(CompareResultScreen), findsOneWidget);
      expect(find.byType(DataTable), findsOneWidget);
      expect(find.text(CompareStrings.lowestRent), findsOneWidget);
      expect(find.text('26,000 Birr / month'), findsOneWidget);
    },
  );

  testWidgets('result screen shows empty prompt when fewer than 2 selected', (
    tester,
  ) async {
    final container = await _pumpCompareApp(tester);
    addTearDown(() => _disposeApp(tester, container));

    container.read(appRouterProvider).go(RoutePaths.compareResult);
    await tester.pumpAndSettle();

    expect(find.text(CompareStrings.needAtLeastTwo), findsOneWidget);
    await tester.tap(find.text(CompareStrings.selectListings));
    await tester.pumpAndSettle();

    expect(find.byType(CompareSelectionScreen), findsOneWidget);
  });

  testWidgets('selection screen shows empty state when no listings available', (
    tester,
  ) async {
    final container = await _pumpCompareApp(
      tester,
      listingRepository: InMemoryListingRepository(
        initialListings: [
          demoListings.first.copyWith(status: ListingStatus.rented),
        ],
      ),
    );
    addTearDown(() => _disposeApp(tester, container));

    expect(find.text(CompareStrings.emptyListings), findsOneWidget);
  });

  testWidgets('compare screens render without overflow at 360px and 900px', (
    tester,
  ) async {
    for (final width in [360.0, 900.0]) {
      final container = await _pumpCompareApp(
        tester,
        surfaceSize: Size(width, 720),
      );

      await tester.tap(find.byKey(const Key('compare-item-bole-01')));
      await tester.tap(find.byKey(const Key('compare-item-yeka-01')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('compare-submit-button')));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      await _disposeApp(tester, container);
    }
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/core/constants/demo_ids.dart';
import 'package:kiray_bet/core/theme/app_theme.dart';
import 'package:kiray_bet/features/authentication/data/in_memory_authentication_repository.dart';
import 'package:kiray_bet/features/authentication/presentation/providers/authentication_providers.dart';
import 'package:kiray_bet/features/authentication/presentation/screens/login_screen.dart';
import 'package:kiray_bet/features/compare/presentation/compare_strings.dart';
import 'package:kiray_bet/features/favorites/presentation/favorites_strings.dart';
import 'package:kiray_bet/features/favorites/presentation/widgets/favorite_button.dart';
import 'package:kiray_bet/features/listings/data/in_memory_listing_repository.dart';
import 'package:kiray_bet/features/listings/data/in_memory_viewing_request_repository.dart';
import 'package:kiray_bet/features/listings/presentation/listing_strings.dart';
import 'package:kiray_bet/features/listings/presentation/providers/listing_data_providers.dart';
import 'package:kiray_bet/features/listings/presentation/screens/listing_map_screen.dart';
import 'package:kiray_bet/features/listings/presentation/screens/listings_screen.dart';
import 'package:kiray_bet/features/listings/presentation/screens/viewing_requests_screen.dart';
import 'package:kiray_bet/features/listings/presentation/widgets/listing_photo.dart';
import 'package:kiray_bet/features/onboarding/presentation/onboarding_strings.dart';
import 'package:kiray_bet/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:kiray_bet/features/profile/presentation/profile_strings.dart';
import 'package:kiray_bet/features/profile/presentation/screens/account_settings_screen.dart';
import 'package:kiray_bet/features/profile/presentation/screens/profile_details_screen.dart';

Future<void> _pumpWithTheme(
  WidgetTester tester,
  Widget child, {
  ThemeData? theme,
  double textScale = 1.0,
  InMemoryAuthenticationRepository? authRepo,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        listingRepositoryProvider.overrideWithValue(
          InMemoryListingRepository(),
        ),
        if (authRepo != null)
          authenticationRepositoryProvider.overrideWithValue(authRepo),
      ],
      child: MaterialApp(
        theme: theme ?? AppTheme.light,
        home: MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
          child: child,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('ListingPhoto exposes semantic label and theme-aware fallback', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    try {
      await _pumpWithTheme(
        tester,
        const Scaffold(
          body: ListingPhoto(
            photoUrl: null,
            width: 88,
            height: 88,
            semanticLabel: 'Sunny 2BR in Bole',
          ),
        ),
        theme: AppTheme.dark,
      );

      expect(find.bySemanticsLabel('Sunny 2BR in Bole'), findsOneWidget);
      final icon = tester.widget<Icon>(find.byIcon(Icons.home_work_outlined));
      expect(icon.color, AppTheme.dark.colorScheme.onSurfaceVariant);
      final box = tester.widget<ColoredBox>(
        find.descendant(
          of: find.byType(ListingPhoto),
          matching: find.byType(ColoredBox),
        ),
      );
      expect(box.color, AppTheme.dark.colorScheme.surfaceContainerHighest);
    } finally {
      handle.dispose();
    }
  });

  testWidgets('ListingMapScreen labels schematic map for screen readers', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    try {
      await _pumpWithTheme(tester, const ListingMapScreen());

      expect(
        find.bySemanticsLabel(ListingStrings.mapPreviewLabel),
        findsOneWidget,
      );
    } finally {
      handle.dispose();
    }
  });

  testWidgets('OnboardingScreen announces current page indicator', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    try {
      await _pumpWithTheme(tester, const OnboardingScreen());

      expect(
        find.bySemanticsLabel(OnboardingStrings.pageIndicator(1, 3)),
        findsOneWidget,
      );

      await tester.tap(find.text(OnboardingStrings.next));
      await tester.pumpAndSettle();

      expect(
        find.bySemanticsLabel(OnboardingStrings.pageIndicator(2, 3)),
        findsOneWidget,
      );
    } finally {
      handle.dispose();
    }
  });

  testWidgets('main interactive controls meet 48x48 dp tap target size', (
    tester,
  ) async {
    final authRepo = InMemoryAuthenticationRepository();
    authRepo.signIn(
      email: 'tenant@kiray.demo',
      password: InMemoryAuthenticationRepository.demoPassword,
    );

    await _pumpWithTheme(tester, const LoginScreen());
    final loginSize = tester.getSize(find.byKey(const Key('login-submit')));
    expect(loginSize.width, greaterThanOrEqualTo(48));
    expect(loginSize.height, greaterThanOrEqualTo(48));

    await tester.pumpWidget(const SizedBox.shrink());
    await _pumpWithTheme(tester, const ListingsScreen(), authRepo: authRepo);
    for (final iconButton in find.byType(IconButton).evaluate()) {
      final size = tester.getSize(find.byWidget(iconButton.widget));
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
    }
    for (final fav in find.byType(FavoriteButton).evaluate()) {
      final size = tester.getSize(find.byWidget(fav.widget));
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
    }

    await tester.pumpWidget(const SizedBox.shrink());
    final viewingRepo = InMemoryViewingRequestRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentTenantIdProvider.overrideWithValue(DemoIds.tenant),
          currentOwnerIdProvider.overrideWithValue(null),
          listingRepositoryProvider.overrideWithValue(
            InMemoryListingRepository(),
          ),
          viewingRequestRepositoryProvider.overrideWithValue(viewingRepo),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: const ViewingRequestsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    for (final button in find.byType(TextButton).evaluate()) {
      final size = tester.getSize(find.byWidget(button.widget));
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
    }

    await tester.pumpWidget(const SizedBox.shrink());
    await _pumpWithTheme(
      tester,
      const AccountSettingsScreen(),
      authRepo: authRepo,
    );
    for (final key in const [
      Key('settings-theme'),
      Key('settings-language'),
      Key('settings-notifications'),
      Key('settings-favorites'),
      Key('settings-viewing-requests'),
      Key('settings-sign-out'),
    ]) {
      final finder = find.byKey(key);
      await tester.scrollUntilVisible(finder, 200);
      final size = tester.getSize(finder);
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
    }
  });

  testWidgets(
    'FavoriteButton and app bar actions expose semantic tooltips and labels',
    (tester) async {
      final authRepo = InMemoryAuthenticationRepository();
      authRepo.signIn(
        email: 'tenant@kiray.demo',
        password: InMemoryAuthenticationRepository.demoPassword,
      );

      final handle = tester.ensureSemantics();
      try {
        await _pumpWithTheme(
          tester,
          const Scaffold(body: FavoriteButton(listingId: 'acc-listing-1')),
          authRepo: authRepo,
        );

        expect(find.byTooltip(FavoritesStrings.addTooltip), findsOneWidget);
        expect(
          tester.getSemantics(find.byType(FavoriteButton)).tooltip,
          FavoritesStrings.addTooltip,
        );

        await tester.tap(find.byType(FavoriteButton));
        await tester.pumpAndSettle();

        expect(find.byTooltip(FavoritesStrings.removeTooltip), findsOneWidget);
        expect(
          tester.getSemantics(find.byType(FavoriteButton)).tooltip,
          FavoritesStrings.removeTooltip,
        );

        await tester.pumpWidget(const SizedBox.shrink());
        await _pumpWithTheme(
          tester,
          const ListingsScreen(),
          authRepo: authRepo,
        );
        for (final tooltip in [
          CompareStrings.title,
          ListingStrings.refresh,
          ListingStrings.filter,
        ]) {
          final action = find.byTooltip(tooltip);
          expect(action, findsOneWidget);
          expect(tester.getSemantics(action).tooltip, tooltip);
        }

        await tester.pumpWidget(const SizedBox.shrink());
        await _pumpWithTheme(
          tester,
          const ProfileDetailsScreen(),
          authRepo: authRepo,
        );
        final settingsAction = find.byTooltip(ProfileStrings.openSettings);
        expect(settingsAction, findsOneWidget);
        expect(
          tester.getSemantics(settingsAction).tooltip,
          ProfileStrings.openSettings,
        );
      } finally {
        handle.dispose();
      }
    },
  );

  testWidgets('main screens tolerate 1.8x text scaling without overflow', (
    tester,
  ) async {
    final authRepo = InMemoryAuthenticationRepository();
    authRepo.signIn(
      email: 'tenant@kiray.demo',
      password: InMemoryAuthenticationRepository.demoPassword,
    );

    final screens = <Widget>[
      const LoginScreen(),
      const ListingsScreen(),
      const ProfileDetailsScreen(),
      const AccountSettingsScreen(),
    ];

    for (final screen in screens) {
      await _pumpWithTheme(tester, screen, textScale: 1.8, authRepo: authRepo);
      expect(tester.takeException(), isNull);
    }
  });
}

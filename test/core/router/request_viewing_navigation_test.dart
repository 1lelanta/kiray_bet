import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/app.dart';
import 'package:kiray_bet/features/authentication/data/in_memory_authentication_repository.dart';
import 'package:kiray_bet/features/authentication/presentation/providers/authentication_providers.dart';
import 'package:kiray_bet/features/listings/presentation/listing_strings.dart';
import 'package:kiray_bet/features/listings/presentation/screens/listing_detail_screen.dart';
import 'package:kiray_bet/features/listings/presentation/screens/viewing_requests_screen.dart';
import 'package:kiray_bet/features/listings/presentation/widgets/listing_card.dart';
import 'package:kiray_bet/features/onboarding/data/in_memory_onboarding_repository.dart';
import 'package:kiray_bet/features/onboarding/presentation/providers/onboarding_providers.dart';

void main() {
  testWidgets(
    'tenant can push Request viewing from Listing details and pop back',
    (tester) async {
      final authRepository = InMemoryAuthenticationRepository();
      await authRepository.signIn(
        email: 'tenant@kiray.demo',
        password: InMemoryAuthenticationRepository.demoPassword,
      );

      final container = ProviderContainer(
        overrides: [
          authenticationRepositoryProvider.overrideWithValue(authRepository),
          onboardingRepositoryProvider.overrideWithValue(
            InMemoryOnboardingRepository(hasSeenOnboarding: true),
          ),
        ],
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const KirayBetApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byType(ListingCard).first);
      await tester.pumpAndSettle();
      expect(find.byType(ListingDetailScreen), findsOneWidget);

      final requestButton = find.text(ListingStrings.requestViewing);
      await tester.scrollUntilVisible(
        requestButton,
        200,
        scrollable: find.descendant(
          of: find.byType(ListingDetailScreen),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(requestButton);
      await tester.pumpAndSettle();

      expect(find.byType(ViewingRequestsScreen), findsOneWidget);
      expect(find.byType(FloatingActionButton), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(ListingDetailScreen), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      container.dispose();
    },
  );
}

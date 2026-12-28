import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/app.dart';
import 'package:kiray_bet/features/authentication/data/in_memory_authentication_repository.dart';
import 'package:kiray_bet/features/authentication/presentation/providers/authentication_providers.dart';
import 'package:kiray_bet/features/listings/presentation/listing_strings.dart';
import 'package:kiray_bet/features/listings/presentation/screens/listing_detail_screen.dart';
import 'package:kiray_bet/features/listings/presentation/widgets/listing_card.dart';
import 'package:kiray_bet/features/onboarding/data/in_memory_onboarding_repository.dart';
import 'package:kiray_bet/features/onboarding/presentation/providers/onboarding_providers.dart';

void main() {
  testWidgets(
    'tenant can open Request viewing dialog from Listing details and submit',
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

      expect(find.byType(AlertDialog), findsOneWidget);
      await tester.enterText(
        find.byType(TextField),
        'Can I visit tomorrow morning?',
      );
      await tester.tap(find.text(ListingStrings.submit));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(AlertDialog), findsNothing);
      expect(find.byType(ListingDetailScreen), findsOneWidget);
      expect(find.text(ListingStrings.requestSubmitted), findsOneWidget);

      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      container.dispose();
    },
  );
}

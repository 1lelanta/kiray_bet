import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/features/onboarding/data/in_memory_onboarding_repository.dart';

void main() {
  test(
    'in-memory onboarding repository starts unseen and records completion',
    () {
      final repository = InMemoryOnboardingRepository();

      expect(repository.getState().hasSeenOnboarding, isFalse);

      repository.markSeen();

      expect(repository.getState().hasSeenOnboarding, isTrue);
    },
  );

  test(
    'in-memory onboarding repository can start with onboarding complete',
    () {
      final repository = InMemoryOnboardingRepository(hasSeenOnboarding: true);

      expect(repository.getState().hasSeenOnboarding, isTrue);
    },
  );
}

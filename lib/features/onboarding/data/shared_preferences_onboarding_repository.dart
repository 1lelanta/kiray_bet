import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/onboarding_repository.dart';
import '../domain/onboarding_state.dart';

/// [OnboardingRepository] backed by [SharedPreferences].
class SharedPreferencesOnboardingRepository implements OnboardingRepository {
  SharedPreferencesOnboardingRepository(this._prefs);

  static const hasSeenOnboardingKey = 'onboarding.has_seen';

  final SharedPreferences _prefs;

  @override
  OnboardingState getState() => OnboardingState(
    hasSeenOnboarding: _prefs.getBool(hasSeenOnboardingKey) ?? false,
  );

  @override
  void markSeen() {
    unawaited(_prefs.setBool(hasSeenOnboardingKey, true));
  }
}

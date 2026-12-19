import 'package:shared_preferences/shared_preferences.dart';

import '../domain/onboarding_repository.dart';
import '../domain/onboarding_state.dart';

/// [OnboardingRepository] backed by [SharedPreferences].
class SharedPreferencesOnboardingRepository implements OnboardingRepository {
  SharedPreferencesOnboardingRepository(this._prefs);

  static const hasSeenOnboardingKey = 'onboarding.has_seen';

  final SharedPreferences _prefs;
  Future<void> _pendingWrite = Future<void>.value();

  @override
  OnboardingState getState() => OnboardingState(
    hasSeenOnboarding: _prefs.getBool(hasSeenOnboardingKey) ?? false,
  );

  @override
  Future<void> markSeen() {
    final write = _pendingWrite.then<void>(
      (_) => _prefs.setBool(hasSeenOnboardingKey, true),
    );
    _pendingWrite = write.catchError((_) {});
    return write;
  }
}

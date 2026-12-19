import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/in_memory_settings_repository.dart';
import '../../domain/app_settings.dart';
import '../../domain/settings_repository.dart';

/// Persistence backend for device-level settings, language and last filter.
///
/// Defaults to an in-memory implementation so tests work without platform
/// channels. `bootstrap()` overrides this with
/// `SharedPreferencesSettingsRepository`.
final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => InMemorySettingsRepository(),
);

/// App settings persisted through [settingsRepositoryProvider].
final appSettingsProvider = NotifierProvider<AppSettingsNotifier, AppSettings>(
  AppSettingsNotifier.new,
);

class AppSettingsNotifier extends Notifier<AppSettings> {
  Future<void> _pendingWrite = Future<void>.value();

  @override
  AppSettings build() => ref.watch(settingsRepositoryProvider).load();

  Future<void> _enqueueSave(AppSettings next) {
    final repo = ref.read(settingsRepositoryProvider);
    final write = _pendingWrite.then((_) => repo.save(next));
    _pendingWrite = write.catchError((_) {});
    return write;
  }

  Future<void> setThemePreference(AppThemePreference preference) {
    final next = state.copyWith(themePreference: preference);
    state = next;
    return _enqueueSave(next);
  }

  Future<void> setNotificationsEnabled(bool enabled) {
    final next = state.copyWith(notificationsEnabled: enabled);
    state = next;
    return _enqueueSave(next);
  }
}

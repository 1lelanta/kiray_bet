import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../listings/domain/listing_filter.dart';
import '../domain/app_settings.dart';
import '../domain/settings_repository.dart';

/// [SettingsRepository] backed by [SharedPreferences].
class SharedPreferencesSettingsRepository implements SettingsRepository {
  SharedPreferencesSettingsRepository(this._prefs);

  static const themePreferenceKey = 'settings.theme_preference';
  static const notificationsEnabledKey = 'settings.notifications_enabled';
  static const languageCodeKey = 'settings.language_code';
  static const lastFilterKey = 'settings.last_filter';

  final SharedPreferences _prefs;
  Future<void> _writeQueue = Future<void>.value();

  Future<void> _enqueueWrite(Future<void> Function() write) {
    final next = _writeQueue.then((_) => write());
    _writeQueue = next.catchError((_) {});
    return next;
  }

  @override
  AppSettings load() {
    final rawTheme = _prefs.getString(themePreferenceKey);
    final themePreference = AppThemePreference.values.firstWhere(
      (value) => value.name == rawTheme,
      orElse: () => AppThemePreference.system,
    );
    final notificationsEnabled =
        _prefs.getBool(notificationsEnabledKey) ?? true;
    return AppSettings(
      themePreference: themePreference,
      notificationsEnabled: notificationsEnabled,
    );
  }

  @override
  Future<void> save(AppSettings settings) => _enqueueWrite(() async {
    await _prefs.setString(themePreferenceKey, settings.themePreference.name);
    await _prefs.setBool(
      notificationsEnabledKey,
      settings.notificationsEnabled,
    );
  });

  @override
  String loadLanguage() {
    final saved = _prefs.getString(languageCodeKey);
    return saved == 'am' ? 'am' : 'en';
  }

  @override
  Future<void> saveLanguage(String languageCode) => _enqueueWrite(
    () => _prefs.setString(languageCodeKey, languageCode == 'am' ? 'am' : 'en'),
  );

  @override
  ListingFilter loadLastFilter() {
    final raw = _prefs.getString(lastFilterKey);
    if (raw == null || raw.isEmpty) {
      return const ListingFilter();
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        return const ListingFilter();
      }
      final rawAmenities = decoded['amenities'];
      final amenities = rawAmenities is List
          ? rawAmenities.whereType<String>().toList()
          : const <String>[];
      final rawSort = decoded['sortOrder'];
      final sortOrder = ListingSortOrder.values.firstWhere(
        (value) => value.name == rawSort,
        orElse: () => ListingSortOrder.newest,
      );
      return ListingFilter(
        subCity: decoded['subCity'] as String?,
        neighbourhood: decoded['neighbourhood'] as String?,
        minRent: (decoded['minRent'] as num?)?.toInt(),
        maxRent: (decoded['maxRent'] as num?)?.toInt(),
        bedrooms: (decoded['bedrooms'] as num?)?.toInt(),
        amenities: amenities,
        sortOrder: sortOrder,
      );
    } catch (_) {
      return const ListingFilter();
    }
  }

  @override
  Future<void> saveLastFilter(ListingFilter filter) {
    final payload = jsonEncode(<String, Object?>{
      'subCity': filter.subCity,
      'neighbourhood': filter.neighbourhood,
      'minRent': filter.minRent,
      'maxRent': filter.maxRent,
      'bedrooms': filter.bedrooms,
      'amenities': filter.amenities,
      'sortOrder': filter.sortOrder.name,
    });
    return _enqueueWrite(() => _prefs.setString(lastFilterKey, payload));
  }
}

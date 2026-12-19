import '../../listings/domain/listing_filter.dart';
import 'app_settings.dart';

/// Persists device-level preferences that survive app restarts.
abstract interface class SettingsRepository {
  /// Reads the saved theme and notification settings.
  AppSettings load();

  /// Saves the theme and notification settings.
  Future<void> save(AppSettings settings);

  /// Reads the saved language code (`'en'` or `'am'`).
  String loadLanguage();

  /// Saves the language code (`'en'` or `'am'`).
  Future<void> saveLanguage(String languageCode);

  /// Reads the last applied listing filter and sort order.
  ListingFilter loadLastFilter();

  /// Saves the last applied listing filter and sort order.
  Future<void> saveLastFilter(ListingFilter filter);
}

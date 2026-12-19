import '../../listings/domain/listing_filter.dart';
import '../domain/app_settings.dart';
import '../domain/settings_repository.dart';

/// In-memory [SettingsRepository] used as the default for tests.
class InMemorySettingsRepository implements SettingsRepository {
  InMemorySettingsRepository({
    AppSettings initialSettings = const AppSettings(),
    String initialLanguage = 'en',
    ListingFilter initialFilter = const ListingFilter(),
  }) : _settings = initialSettings,
       _language = initialLanguage == 'am' ? 'am' : 'en',
       _lastFilter = initialFilter;

  AppSettings _settings;
  String _language;
  ListingFilter _lastFilter;

  @override
  AppSettings load() => _settings;

  @override
  Future<void> save(AppSettings settings) async {
    _settings = settings;
  }

  @override
  String loadLanguage() => _language;

  @override
  Future<void> saveLanguage(String languageCode) async {
    _language = languageCode == 'am' ? 'am' : 'en';
  }

  @override
  ListingFilter loadLastFilter() => _lastFilter;

  @override
  Future<void> saveLastFilter(ListingFilter filter) async {
    _lastFilter = filter;
  }
}

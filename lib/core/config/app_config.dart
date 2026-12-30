class AppConfig {
  AppConfig._();

  static const String flavor = String.fromEnvironment(
    'FLAVOUR',
    defaultValue: '',
  );

  static const String _configuredApiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
  );

  static const String developmentApiBaseUrl = 'http://10.0.2.2:8080';
  static const String _configuredFirebaseEmulatorHost = String.fromEnvironment(
    'FIREBASE_EMULATOR_HOST',
  );
  static String get firebaseEmulatorHost =>
      firebaseEmulatorHostFor(_configuredFirebaseEmulatorHost);
  static String firebaseEmulatorHostFor(String? configuredHost) {
    final host = configuredHost?.trim() ?? '';
    return host.isEmpty ? '10.0.2.2' : host;
  }

  static const int firebaseAuthEmulatorPort = 9099;
  static const int firebaseFirestoreEmulatorPort = 8081;

  static bool get isDevelopment => flavor == 'development';
  static bool get isProduction => flavor == 'production';
  static bool get usesFirebaseEmulators => usesFirebaseEmulatorsFor(flavor);
  static bool usesFirebaseEmulatorsFor(String flavor) =>
      flavor == 'development';

  /// Resolves the REST base URL for a flavor.
  ///
  /// Production has no default: it requires an explicit HTTPS URL at build
  /// time and rejects local hosts rather than falling back to development.
  static String get apiBaseUrl =>
      apiBaseUrlFor(flavor: flavor, configuredUrl: _configuredApiBaseUrl);

  static String apiBaseUrlFor({required String flavor, String? configuredUrl}) {
    final candidate = configuredUrl?.trim() ?? '';
    switch (flavor) {
      case 'development':
        return candidate.isEmpty ? developmentApiBaseUrl : candidate;
      case 'production':
        if (candidate.isEmpty) {
          throw StateError(
            'Production requires --dart-define=API_BASE_URL=https://... .',
          );
        }
        final uri = Uri.tryParse(candidate);
        if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
          throw StateError(
            'Production API_BASE_URL must be a valid HTTPS URL.',
          );
        }
        if (_isLocalHost(uri.host.toLowerCase())) {
          throw StateError(
            'Production API_BASE_URL cannot point to a local host.',
          );
        }
        return candidate;
      default:
        throw StateError(
          'Unknown FLAVOUR "$flavor". Use development or production.',
        );
    }
  }

  static bool _isLocalHost(String host) {
    if (host == 'localhost' ||
        host.endsWith('.localhost') ||
        host.endsWith('.local') ||
        host == '::1') {
      return true;
    }

    final octets = host.split('.').map(int.tryParse).toList();
    if (octets.length != 4 || octets.any((octet) => octet == null)) {
      return false;
    }
    final first = octets[0]!;
    final second = octets[1]!;
    return first == 0 ||
        first == 10 ||
        first == 127 ||
        (first == 169 && second == 254) ||
        (first == 172 && second >= 16 && second <= 31) ||
        (first == 192 && second == 168);
  }

  /// How long a REST call may take before it is reported as a timeout.
  static const Duration apiTimeout = Duration(seconds: 10);

  /// When `true`, a debug run copies the sample listings into an empty
  /// Firestore `listings` collection.
  static const bool seedFirestore = bool.fromEnvironment('SEED_FIRESTORE');

  /// The Firebase user ID that owns the seeded listings (the UID of the
  /// `owner@kiray.demo` account, shown in the Firebase console under
  /// Authentication). Without it the listings keep the in-memory demo owner
  /// ID, which no Firebase account has, so nobody could edit them.
  static const String seedOwnerId = String.fromEnvironment('SEED_OWNER_ID');

  /// Builds a URI below [baseUrl] (or [apiBaseUrl]) for [path].
  ///
  /// Slashes at the join are normalised, so both `https://host` and
  /// `https://host/` work with `/api/area-stats` and `api/area-stats`.
  static Uri apiUri(
    String path, {
    Map<String, String>? query,
    String? baseUrl,
  }) {
    final base = Uri.parse(baseUrl ?? apiBaseUrl);
    final basePath = base.path.endsWith('/')
        ? base.path.substring(0, base.path.length - 1)
        : base.path;
    final tail = path.startsWith('/') ? path : '/$path';

    return base.replace(
      path: '$basePath$tail',
      queryParameters: (query == null || query.isEmpty) ? null : query,
    );
  }
}

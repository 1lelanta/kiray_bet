class AppConfig {
  AppConfig._();

  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8080',
  );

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

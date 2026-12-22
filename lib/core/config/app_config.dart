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

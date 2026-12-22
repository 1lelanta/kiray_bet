enum AreaStatsFailure {
  /// The service could not be reached.
  network,

  /// The service did not answer in time.
  timeout,

  /// The service answered with an error (status 5xx or unexpected).
  server,

  /// The service answered with something the app cannot read.
  invalidResponse,

  /// The service rejected the request (status 400).
  invalidRequest,
}

/// Thrown by an `AreaStatsRepository` when the statistics cannot be loaded.
class AreaStatsException implements Exception {
  const AreaStatsException(this.failure, [this.message]);

  final AreaStatsFailure failure;
  final String? message;

  @override
  String toString() =>
      message == null ? failure.name : '${failure.name}: $message';
}

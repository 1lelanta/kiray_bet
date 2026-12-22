import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/config/app_config.dart';
import '../domain/area_stat.dart';
import '../domain/area_stats_exception.dart';
import '../domain/area_stats_repository.dart';
import 'area_stat_dto.dart';

/// [AreaStatsRepository] that calls the REST service in `backend/`.
class HttpAreaStatsRepository implements AreaStatsRepository {
  HttpAreaStatsRepository({
    required http.Client client,
    String? baseUrl,
    Duration timeout = AppConfig.apiTimeout,
  }) : this._(client, baseUrl, timeout);

  HttpAreaStatsRepository._(this._client, this._baseUrl, this._timeout);

  final http.Client _client;
  final String? _baseUrl;
  final Duration _timeout;

  @override
  Future<AreaStat?> getAreaStat({
    required String neighbourhood,
    required int bedrooms,
  }) async {
    final response = await _get(
      AppConfig.apiUri(
        '/api/area-stats/$neighbourhood/$bedrooms',
        baseUrl: _baseUrl,
      ),
    );

    // The service answers 404 when it has no data for the area.
    if (response.statusCode == 404) return null;

    _ensureSuccess(response);

    return _parse(
      () => AreaStatDto.fromJson(_decodeObject(response.body)).toDomain(),
    );
  }

  @override
  Future<List<AreaStat>> getAreaStats({
    String? subCity,
    String? neighbourhood,
    int? bedrooms,
  }) async {
    final response = await _get(
      AppConfig.apiUri(
        '/api/area-stats',
        baseUrl: _baseUrl,
        query: {
          'subCity': ?subCity,
          'neighbourhood': ?neighbourhood,
          if (bedrooms != null) 'bedrooms': '$bedrooms',
        },
      ),
    );

    _ensureSuccess(response);

    return _parse(() {
      final data = _decodeObject(response.body)['data'];

      if (data is! List) {
        throw const FormatException('Field "data" must be a list.');
      }

      return [
        for (final item in data)
          if (item is Map<String, dynamic>)
            AreaStatDto.fromJson(item).toDomain()
          else
            throw const FormatException('Every statistic must be an object.'),
      ];
    });
  }

  Future<http.Response> _get(Uri uri) async {
    try {
      return await _client
          .get(uri, headers: const {'Accept': 'application/json'})
          .timeout(_timeout);
    } on TimeoutException {
      throw const AreaStatsException(AreaStatsFailure.timeout);
    } on http.ClientException catch (error) {
      throw AreaStatsException(AreaStatsFailure.network, error.message);
    }
  }

  void _ensureSuccess(http.Response response) {
    final status = response.statusCode;

    if (status >= 200 && status < 300) return;

    if (status == 400) {
      throw const AreaStatsException(AreaStatsFailure.invalidRequest);
    }

    throw AreaStatsException(AreaStatsFailure.server, 'status $status');
  }

  Map<String, dynamic> _decodeObject(String body) {
    final decoded = jsonDecode(body);

    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Expected a JSON object.');
    }

    return decoded;
  }

  T _parse<T>(T Function() read) {
    try {
      return read();
    } on FormatException catch (error) {
      throw AreaStatsException(AreaStatsFailure.invalidResponse, error.message);
    }
  }
}

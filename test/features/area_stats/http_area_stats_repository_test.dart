import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kiray_bet/features/area_stats/data/http_area_stats_repository.dart';
import 'package:kiray_bet/features/area_stats/domain/area_stats_exception.dart';

const _stat = {
  'subCity': 'Bole',
  'neighbourhood': 'Bole Atlas',
  'bedrooms': 2,
  'averageRentBirr': 32500,
  'sampleCount': 14,
  'updatedAt': '2026-12-01T00:00:00Z',
};

http.Response _json(Object body, [int status = 200]) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

HttpAreaStatsRepository _repository(
  Future<http.Response> Function(http.Request) handler, {
  Duration timeout = const Duration(seconds: 5),
}) => HttpAreaStatsRepository(
  client: MockClient(handler),
  baseUrl: 'https://api.example.com',
  timeout: timeout,
);

Matcher _failsWith(AreaStatsFailure failure) => throwsA(
  isA<AreaStatsException>().having((e) => e.failure, 'failure', failure),
);

void main() {
  group('getAreaStat', () {
    test(
      'asks for the neighbourhood and bedrooms and maps the answer',
      () async {
        late http.Request seen;
        final repository = _repository((request) async {
          seen = request;
          return _json(_stat);
        });

        final stat = await repository.getAreaStat(
          neighbourhood: 'Bole Atlas',
          bedrooms: 2,
        );

        expect(seen.method, 'GET');
        expect(seen.url.path, '/api/area-stats/Bole%20Atlas/2');
        expect(seen.url.toString(), contains('Bole%20Atlas'));
        expect(seen.headers['Accept'], 'application/json');
        expect(stat?.averageRentBirr, 32500);
        expect(stat?.neighbourhood, 'Bole Atlas');
      },
    );

    test('returns null when the service has no data (404)', () async {
      final repository = _repository(
        (request) async => _json({
          'error': {'code': 'not_found'},
        }, 404),
      );

      expect(
        await repository.getAreaStat(neighbourhood: 'Nowhere', bedrooms: 2),
        isNull,
      );
    });

    test('reports a rejected request (400)', () async {
      final repository = _repository(
        (request) async => _json({
          'error': {'code': 'invalid_query'},
        }, 400),
      );

      await expectLater(
        repository.getAreaStat(neighbourhood: 'Bole Atlas', bedrooms: 2),
        _failsWith(AreaStatsFailure.invalidRequest),
      );
    });

    test('reports a server error (500)', () async {
      final repository = _repository((request) async => _json({}, 500));

      await expectLater(
        repository.getAreaStat(neighbourhood: 'Bole Atlas', bedrooms: 2),
        _failsWith(AreaStatsFailure.server),
      );
    });

    test('reports an answer that is not JSON', () async {
      final repository = _repository(
        (request) async => http.Response('<html>Bad gateway</html>', 200),
      );

      await expectLater(
        repository.getAreaStat(neighbourhood: 'Bole Atlas', bedrooms: 2),
        _failsWith(AreaStatsFailure.invalidResponse),
      );
    });

    test('reports JSON with the wrong shape', () async {
      final repository = _repository(
        (request) async => _json({..._stat, 'averageRentBirr': 'a lot'}),
      );

      await expectLater(
        repository.getAreaStat(neighbourhood: 'Bole Atlas', bedrooms: 2),
        _failsWith(AreaStatsFailure.invalidResponse),
      );
    });

    test('reports a connection problem', () async {
      final repository = _repository(
        (request) async => throw http.ClientException('connection refused'),
      );

      await expectLater(
        repository.getAreaStat(neighbourhood: 'Bole Atlas', bedrooms: 2),
        _failsWith(AreaStatsFailure.network),
      );
    });

    test('reports a timeout', () async {
      final repository = _repository((request) async {
        await Future<void>.delayed(const Duration(milliseconds: 300));
        return _json(_stat);
      }, timeout: const Duration(milliseconds: 20));

      await expectLater(
        repository.getAreaStat(neighbourhood: 'Bole Atlas', bedrooms: 2),
        _failsWith(AreaStatsFailure.timeout),
      );
    });
  });

  group('getAreaStats', () {
    test('sends only the filters that are given', () async {
      late http.Request seen;
      final repository = _repository((request) async {
        seen = request;
        return _json({
          'count': 1,
          'data': [_stat],
        });
      });

      final stats = await repository.getAreaStats(subCity: 'Bole', bedrooms: 2);

      expect(seen.url.path, '/api/area-stats');
      expect(seen.url.queryParameters, {'subCity': 'Bole', 'bedrooms': '2'});
      expect(stats, hasLength(1));
      expect(stats.single.neighbourhood, 'Bole Atlas');
    });

    test('sends no query string without filters', () async {
      late http.Request seen;
      final repository = _repository((request) async {
        seen = request;
        return _json({'count': 0, 'data': []});
      });

      expect(await repository.getAreaStats(), isEmpty);
      expect(seen.url.hasQuery, isFalse);
    });

    test('reports an answer without a data list', () async {
      final repository = _repository((request) async => _json({'count': 1}));

      await expectLater(
        repository.getAreaStats(),
        _failsWith(AreaStatsFailure.invalidResponse),
      );
    });

    test('reports a statistic that is not an object', () async {
      final repository = _repository(
        (request) async => _json({
          'count': 1,
          'data': ['nope'],
        }),
      );

      await expectLater(
        repository.getAreaStats(),
        _failsWith(AreaStatsFailure.invalidResponse),
      );
    });

    test('reports a server error (503)', () async {
      final repository = _repository((request) async => _json({}, 503));

      await expectLater(
        repository.getAreaStats(),
        _failsWith(AreaStatsFailure.server),
      );
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/core/config/app_config.dart';

void main() {
  group('AppConfig flavor settings', () {
    test('development defaults to the Android emulator REST server', () {
      expect(
        AppConfig.apiBaseUrlFor(flavor: 'development'),
        AppConfig.developmentApiBaseUrl,
      );
    });

    test('development can use an explicitly configured REST URL', () {
      expect(
        AppConfig.apiBaseUrlFor(
          flavor: 'development',
          configuredUrl: 'http://10.0.2.2:8080',
        ),
        'http://10.0.2.2:8080',
      );
    });

    test('production accepts the configured HTTPS URL', () {
      expect(
        AppConfig.apiBaseUrlFor(
          flavor: 'production',
          configuredUrl: 'https://kiray-bet-vtb7.onrender.com',
        ),
        'https://kiray-bet-vtb7.onrender.com',
      );
    });

    test('production fails clearly when API_BASE_URL is missing', () {
      expect(
        () => AppConfig.apiBaseUrlFor(flavor: 'production'),
        throwsA(
          isA<StateError>().having(
            (error) => error.message,
            'message',
            contains('API_BASE_URL'),
          ),
        ),
      );
    });

    test('production rejects HTTP and local URLs', () {
      for (final url in [
        'http://api.example.com',
        'https://localhost:8080',
        'https://10.0.2.2:8080',
        'https://192.168.1.20',
      ]) {
        expect(
          () =>
              AppConfig.apiBaseUrlFor(flavor: 'production', configuredUrl: url),
          throwsA(isA<StateError>()),
          reason: 'production should reject $url',
        );
      }
    });

    test('unknown flavors fail clearly', () {
      expect(
        () => AppConfig.apiBaseUrlFor(flavor: 'staging'),
        throwsA(isA<StateError>()),
      );
    });

    test('missing flavor fails clearly instead of selecting development', () {
      expect(
        () => AppConfig.apiBaseUrlFor(flavor: ''),
        throwsA(isA<StateError>()),
      );
    });

    test('only development connects to Firebase emulators', () {
      expect(AppConfig.usesFirebaseEmulatorsFor('development'), isTrue);
      expect(AppConfig.usesFirebaseEmulatorsFor('production'), isFalse);
      expect(AppConfig.firebaseEmulatorHostFor(null), '10.0.2.2');
      expect(AppConfig.firebaseEmulatorHostFor(' 127.0.0.1 '), '127.0.0.1');
    });

    test('Firebase emulator host honors the build define', () {
      const configuredHost = String.fromEnvironment('FIREBASE_EMULATOR_HOST');
      expect(
        AppConfig.firebaseEmulatorHost,
        configuredHost.trim().isEmpty ? '10.0.2.2' : configuredHost.trim(),
      );
    });

    test('production base URL gets exactly one /api/area-stats path', () {
      final url = AppConfig.apiUri(
        '/api/area-stats',
        baseUrl: 'https://kiray-bet-vtb7.onrender.com',
      );

      expect(
        url.toString(),
        'https://kiray-bet-vtb7.onrender.com/api/area-stats',
      );
    });
  });
}

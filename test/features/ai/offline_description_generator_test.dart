import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/features/ai/data/offline_description_generator.dart';
import 'package:kiray_bet/features/ai/domain/description_generator.dart';

void main() {
  DateTime fixedClock() => DateTime.utc(2026, 12, 28, 12);

  test('does not send data off-device', () {
    final generator = OfflineDescriptionGenerator(clock: fixedClock);
    expect(generator.sendsDataOffDevice, isFalse);
  });

  test('generates an English draft with disclosure metadata', () async {
    final generator = OfflineDescriptionGenerator(clock: fixedClock);

    final result = await generator.generate(
      const DescriptionInput(
        subCity: 'Bole',
        neighbourhood: 'Bole Atlas',
        rentBirr: 32000,
        bedrooms: 2,
        bathrooms: 1,
        amenities: ['Water', 'Electricity', 'Parking'],
        languageCode: 'en',
      ),
    );

    expect(result.source, DescriptionSource.offlineTemplate);
    expect(result.generatedAt, DateTime.utc(2026, 12, 28, 12));
    expect(result.text, contains('2 bedrooms and 1 bathroom'));
    expect(result.text, contains('Bole Atlas, Bole'));
    expect(result.text, contains('Water, Electricity, Parking'));
    expect(result.text, contains('32,000'));
    expect(result.disclosure, contains('offline template'));
  });

  test('generates an Amharic draft when languageCode is am', () async {
    final generator = OfflineDescriptionGenerator(clock: fixedClock);

    final result = await generator.generate(
      const DescriptionInput(
        subCity: 'ቦሌ',
        neighbourhood: 'ቦሌ አትላስ',
        rentBirr: 25000,
        bedrooms: 1,
        bathrooms: 1,
        amenities: ['ውሃ'],
        languageCode: 'am',
      ),
    );

    expect(result.text, contains('በቦሌ አትላስ፣ ቦሌ የሚገኝ'));
    expect(result.text, contains('1 መኝታ ክፍል'));
    expect(result.text, contains('ውሃ'));
    expect(result.text, contains('25,000'));
  });

  test(
    'sanitizes control characters and truncates overly long input',
    () async {
      final generator = OfflineDescriptionGenerator(clock: fixedClock);
      final longName = 'A' * 120;

      final result = await generator.generate(
        DescriptionInput(
          subCity: 'Bole\n\t',
          neighbourhood: longName,
          amenities: ['Water', 'Water', 'Parking'],
        ),
      );

      expect(result.text, isNot(contains('\n')));
      expect(result.text, isNot(contains('A' * 81)));
      expect(result.text, contains('A' * 80));
      expect(result.text, contains('Includes Water, Parking.'));
    },
  );

  test('throws emptyInput when no property details are provided', () async {
    final generator = OfflineDescriptionGenerator(clock: fixedClock);

    await expectLater(
      generator.generate(const DescriptionInput(neighbourhood: '   ')),
      throwsA(
        isA<DescriptionGenerationException>().having(
          (e) => e.failure,
          'failure',
          DescriptionGenerationFailure.emptyInput,
        ),
      ),
    );
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:kiray_bet/features/ai/data/fallback_description_generator.dart';
import 'package:kiray_bet/features/ai/domain/description_generator.dart';

class _Generator implements DescriptionGenerator {
  _Generator(this.result, {this.error, this.offDevice = false});

  final GeneratedDescription result;
  final DescriptionGenerationException? error;
  final bool offDevice;
  int calls = 0;

  @override
  bool get sendsDataOffDevice => offDevice;

  @override
  Future<GeneratedDescription> generate(DescriptionInput input) async {
    calls++;
    if (error case final error?) throw error;
    return result;
  }
}

GeneratedDescription _result(String text, DescriptionSource source) =>
    GeneratedDescription(
      text: text,
      source: source,
      model: 'test',
      generatedAt: DateTime.utc(2026, 12, 30),
    );

void main() {
  const input = DescriptionInput(bedrooms: 2);

  test('uses cloud result when available', () async {
    final remote = _Generator(
      _result('Cloud draft', DescriptionSource.cloudApi),
    );
    final local = _Generator(
      _result('Local draft', DescriptionSource.offlineTemplate),
    );
    final generator = FallbackDescriptionGenerator(
      remote: remote,
      local: local,
    );

    final result = await generator.generate(input);

    expect(result.text, 'Cloud draft');
    expect(local.calls, 0);
  });

  test('falls back to local result when remote request fails', () async {
    final remote = _Generator(
      _result('', DescriptionSource.cloudApi),
      error: const DescriptionGenerationException(
        DescriptionGenerationFailure.network,
      ),
      offDevice: true,
    );
    final local = _Generator(
      _result('Local draft', DescriptionSource.offlineTemplate),
    );
    final generator = FallbackDescriptionGenerator(
      remote: remote,
      local: local,
    );

    final result = await generator.generate(input);

    expect(generator.sendsDataOffDevice, isTrue);
    expect(result.text, 'Local draft');
    expect(local.calls, 1);
  });

  test('does not bypass a cloud refusal', () async {
    final remote = _Generator(
      _result('', DescriptionSource.cloudApi),
      error: const DescriptionGenerationException(
        DescriptionGenerationFailure.refused,
      ),
    );
    final local = _Generator(
      _result('Local draft', DescriptionSource.offlineTemplate),
    );
    final generator = FallbackDescriptionGenerator(
      remote: remote,
      local: local,
    );

    await expectLater(
      generator.generate(input),
      throwsA(
        isA<DescriptionGenerationException>().having(
          (error) => error.failure,
          'failure',
          DescriptionGenerationFailure.refused,
        ),
      ),
    );
    expect(local.calls, 0);
  });
}

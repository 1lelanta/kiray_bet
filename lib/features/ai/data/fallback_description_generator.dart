import '../domain/description_generator.dart';

/// Uses the local description when the cloud service is unavailable or returns
/// an unusable response. A refusal remains a refusal and is never bypassed.
class FallbackDescriptionGenerator implements DescriptionGenerator {
  const FallbackDescriptionGenerator({
    required this.remote,
    required this.local,
  });

  final DescriptionGenerator remote;
  final DescriptionGenerator local;

  @override
  bool get sendsDataOffDevice => remote.sendsDataOffDevice;

  @override
  Future<GeneratedDescription> generate(DescriptionInput input) async {
    try {
      return await remote.generate(input);
    } on DescriptionGenerationException catch (error) {
      if (error.failure == DescriptionGenerationFailure.refused ||
          error.failure == DescriptionGenerationFailure.emptyInput) {
        rethrow;
      }
      return local.generate(input);
    }
  }
}

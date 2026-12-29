/// Input fields used to draft a rental listing description.
///
/// Contains only property details — never personal user data such as name,
/// email, or phone number.
class DescriptionInput {
  const DescriptionInput({
    this.subCity,
    this.neighbourhood,
    this.rentBirr,
    this.bedrooms,
    this.bathrooms,
    this.amenities = const [],
    this.languageCode = 'en',
  });

  final String? subCity;
  final String? neighbourhood;
  final int? rentBirr;
  final int? bedrooms;
  final int? bathrooms;
  final List<String> amenities;
  final String languageCode;

  /// Returns `true` if at least one meaningful property detail is present.
  bool get hasAnyDetail =>
      _hasText(subCity) ||
      _hasText(neighbourhood) ||
      (rentBirr != null && rentBirr! > 0) ||
      (bedrooms != null && bedrooms! > 0) ||
      (bathrooms != null && bathrooms! > 0) ||
      amenities.any(_hasText);

  static bool _hasText(String? value) =>
      value != null && value.trim().isNotEmpty;
}

/// Where a generated description came from.
enum DescriptionSource {
  offlineTemplate('offline template'),
  cloudApi('cloud AI service');

  const DescriptionSource(this.label);

  final String label;
}

/// Output produced by a [DescriptionGenerator], always paired with a disclosure
/// note reminding the owner to review before publishing.
class GeneratedDescription {
  const GeneratedDescription({
    required this.text,
    required this.source,
    this.model = '',
    required this.generatedAt,
  });

  final String text;
  final DescriptionSource source;
  final String model;
  final DateTime generatedAt;

  /// Disclosure displayed right next to the generated text.
  String get disclosure =>
      'Generated automatically (${source.label}${model.isEmpty ? '' : ', $model'}). '
      'Review and edit before publishing.';

  @override
  bool operator ==(Object other) =>
      other is GeneratedDescription &&
      other.text == text &&
      other.source == source &&
      other.model == model &&
      other.generatedAt == generatedAt;

  @override
  int get hashCode => Object.hash(text, source, model, generatedAt);
}

/// Why a description generation request did not succeed.
enum DescriptionGenerationFailure {
  emptyInput,
  timeout,
  refused,
  invalidResponse,
  network,
}

/// Typed exception raised by [DescriptionGenerator] implementations.
class DescriptionGenerationException implements Exception {
  const DescriptionGenerationException(this.failure, [this.details]);

  final DescriptionGenerationFailure failure;
  final String? details;

  @override
  String toString() =>
      'DescriptionGenerationException(${failure.name}'
      '${details == null ? '' : ': $details'})';
}

/// Provider-agnostic contract for generating rental listing descriptions.
///
/// The UI depends only on this interface, so the offline template, a cloud
/// proxy, or a fake in tests can be swapped via Riverpod.
abstract interface class DescriptionGenerator {
  /// Generates a draft description from [input].
  ///
  /// Throws a [DescriptionGenerationException] when input is insufficient,
  /// the request times out or is refused, the network fails, or the response
  /// cannot be used.
  Future<GeneratedDescription> generate(DescriptionInput input);

  /// `true` when this implementation sends [DescriptionInput] off the device.
  ///
  /// The UI must ask for explicit user consent before calling [generate] when
  /// this is `true`.
  bool get sendsDataOffDevice;
}

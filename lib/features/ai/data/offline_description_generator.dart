import '../../../core/formatters/birr_formatter.dart';
import '../domain/description_generator.dart';

/// Default offline [DescriptionGenerator].
///
/// Builds a clear, structured rental description directly on the device in
/// English or Amharic with no network, account, or cost.
class OfflineDescriptionGenerator implements DescriptionGenerator {
  OfflineDescriptionGenerator({DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;

  static const int maxFieldLength = 80;
  static const int maxAmenities = 8;

  @override
  bool get sendsDataOffDevice => false;

  @override
  Future<GeneratedDescription> generate(DescriptionInput input) async {
    if (!input.hasAnyDetail) {
      throw const DescriptionGenerationException(
        DescriptionGenerationFailure.emptyInput,
      );
    }

    final isAmharic = input.languageCode.toLowerCase().startsWith('am');
    final text = isAmharic ? _buildAmharic(input) : _buildEnglish(input);

    return GeneratedDescription(
      text: text,
      source: DescriptionSource.offlineTemplate,
      model: 'local-v1',
      generatedAt: _clock(),
    );
  }

  String _buildEnglish(DescriptionInput input) {
    final locationParts = [
      ?_clean(input.neighbourhood),
      ?_clean(input.subCity),
    ];
    final location = locationParts.isEmpty
        ? 'Addis Ababa'
        : locationParts.join(', ');

    final rooms = <String>[
      if (input.bedrooms != null && input.bedrooms! > 0)
        '${input.bedrooms} bedroom${input.bedrooms == 1 ? '' : 's'}',
      if (input.bathrooms != null && input.bathrooms! > 0)
        '${input.bathrooms} bathroom${input.bathrooms == 1 ? '' : 's'}',
    ];

    final opening = rooms.isEmpty
        ? 'Rental home available in $location.'
        : 'Rental home with ${rooms.join(' and ')} available in $location.';

    final sentences = <String>[opening];

    final amenities = _cleanAmenities(input.amenities);
    if (amenities.isNotEmpty) {
      sentences.add('Includes ${amenities.join(', ')}.');
    }

    if (input.rentBirr != null && input.rentBirr! > 0) {
      sentences.add('Monthly rent: ${formatBirr(input.rentBirr!, 'en')}.');
    }

    sentences.add('Contact the owner to arrange a viewing.');
    return sentences.join(' ');
  }

  String _buildAmharic(DescriptionInput input) {
    final locationParts = [
      ?_clean(input.neighbourhood),
      ?_clean(input.subCity),
    ];
    final location = locationParts.isEmpty
        ? 'አዲስ አበባ'
        : locationParts.join('፣ ');

    final rooms = <String>[
      if (input.bedrooms != null && input.bedrooms! > 0)
        '${input.bedrooms} መኝታ ክፍል',
      if (input.bathrooms != null && input.bathrooms! > 0)
        '${input.bathrooms} መታጠቢያ ክፍል',
    ];

    final opening = rooms.isEmpty
        ? 'በ$location የሚገኝ የኪራይ ቤት።'
        : 'በ$location የሚገኝ ${rooms.join(' እና ')} ያለው የኪራይ ቤት።';

    final sentences = <String>[opening];

    final amenities = _cleanAmenities(input.amenities);
    if (amenities.isNotEmpty) {
      sentences.add('አገልግሎቶች፦ ${amenities.join('፣ ')}።');
    }

    if (input.rentBirr != null && input.rentBirr! > 0) {
      sentences.add('ወርሃዊ ኪራይ፦ ${formatBirr(input.rentBirr!, 'am')}።');
    }

    sentences.add('ቤቱን ለማየት ከባለቤቱ ጋር ቀጠሮ ይያዙ።');
    return sentences.join(' ');
  }

  String? _clean(String? raw) {
    if (raw == null) return null;
    final stripped = raw
        .replaceAll(RegExp(r'[\u0000-\u001F\u007F]'), ' ')
        .trim();
    if (stripped.isEmpty) return null;
    return stripped.length <= maxFieldLength
        ? stripped
        : stripped.substring(0, maxFieldLength);
  }

  List<String> _cleanAmenities(List<String> raw) {
    final cleaned = <String>[];
    for (final item in raw) {
      final value = _clean(item);
      if (value != null && !cleaned.contains(value)) {
        cleaned.add(value);
      }
      if (cleaned.length >= maxAmenities) break;
    }
    return cleaned;
  }
}

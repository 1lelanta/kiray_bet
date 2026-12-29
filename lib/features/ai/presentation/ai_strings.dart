import '../../../core/localization/l10n.dart';
import '../domain/description_generator.dart';

abstract final class AiStrings {
  static String get draftButton =>
      L10n.text('ai.draftButton', 'Draft description (AI)');
  static String get sheetTitle =>
      L10n.text('ai.sheetTitle', 'Draft house description');
  static String get sheetIntro => L10n.text(
    'ai.sheetIntro',
    'Generate a starting draft from the property details you entered. '
        'Your description will not change until you confirm.',
  );
  static String get generate => L10n.text('ai.generate', 'Generate draft');
  static String get regenerate => L10n.text('ai.regenerate', 'Generate again');
  static String get generating =>
      L10n.text('ai.generating', 'Creating draft...');
  static String get useDescription =>
      L10n.text('ai.useDescription', 'Use this description');
  static String get replaceDescription =>
      L10n.text('ai.replaceDescription', 'Replace my description');
  static String get cancel => L10n.text('ai.cancel', 'Cancel');
  static String get close => L10n.text('ai.close', 'Close');
  static String get tryAgain => L10n.text('ai.tryAgain', 'Try again');
  static String get previewLabel =>
      L10n.text('ai.previewLabel', 'Suggested draft');
  static String get consentTitle =>
      L10n.text('ai.consentTitle', 'Send listing details for AI drafting?');
  static String get consentMessage => L10n.text(
    'ai.consentMessage',
    'To create a draft with the cloud service, the app will send only the '
        'property details (sub-city, neighbourhood, rent, rooms, and amenities) '
        'to the Kiray Bet backend. Your name, email, and phone number are not '
        'sent. Do not include personal information in these fields.',
  );
  static String get consentAccept =>
      L10n.text('ai.consentAccept', 'Allow and generate');
  static String get consentDecline =>
      L10n.text('ai.consentDecline', 'Do not send');
  static String get consentDeclinedNotice => L10n.text(
    'ai.consentDeclinedNotice',
    'Nothing was sent. You can keep editing your description manually.',
  );
  static String get errorEmptyInput => L10n.text(
    'ai.errorEmptyInput',
    'Enter at least one detail (area, rooms, rent, or amenities) first.',
  );
  static String get errorTimeout => L10n.text(
    'ai.errorTimeout',
    'Draft generation took too long. Please try again or type manually.',
  );
  static String get errorRefused => L10n.text(
    'ai.errorRefused',
    'The service could not generate a draft for this request. '
        'Your text was not changed.',
  );
  static String get errorInvalidResponse => L10n.text(
    'ai.errorInvalidResponse',
    'The generated answer could not be used. Please try again or type manually.',
  );
  static String get errorNetwork => L10n.text(
    'ai.errorNetwork',
    'Could not reach the description service. Check your connection and try again.',
  );

  static String disclosure(GeneratedDescription result) {
    final source = L10n.languageCode.toLowerCase().startsWith('am')
        ? (result.source == DescriptionSource.offlineTemplate
              ? 'ከመስመር ውጭ ቅንብር'
              : 'የክላውድ AI አገልግሎት')
        : result.source.label;
    final modelPart = result.model.isEmpty ? '' : ', ${result.model}';
    return L10n.text(
      'ai.disclosure',
      'Generated automatically ($source$modelPart). Review and edit before publishing.',
    ).replaceAll('{source}', source).replaceAll('{model}', modelPart);
  }

  static String errorMessage(DescriptionGenerationFailure failure) =>
      switch (failure) {
        DescriptionGenerationFailure.emptyInput => errorEmptyInput,
        DescriptionGenerationFailure.timeout => errorTimeout,
        DescriptionGenerationFailure.refused => errorRefused,
        DescriptionGenerationFailure.invalidResponse => errorInvalidResponse,
        DescriptionGenerationFailure.network => errorNetwork,
      };
}

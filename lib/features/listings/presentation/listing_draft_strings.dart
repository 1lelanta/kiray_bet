import '../../../core/localization/l10n.dart';

/// English and Amharic text for the "Resume draft?" prompt.
abstract final class ListingDraftStrings {
  static String get resumeTitle => _text('Resume draft?', 'ረቂቁን ይቀጥሉ?');

  static String get resumeMessage => _text(
    'You have an unfinished listing. Do you want to continue where you '
        'left off?',
    'ያልጨረሱት የቤት ማስታወቂያ አለ። ካቆሙበት መቀጠል ይፈልጋሉ?',
  );

  static String get resume => _text('Resume', 'ቀጥል');

  static String get discard => _text('Discard', 'አስወግድ');

  static String _text(String english, String amharic) =>
      L10n.languageCode.toLowerCase().startsWith('am') ? amharic : english;
}

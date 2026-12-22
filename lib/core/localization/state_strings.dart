import 'l10n.dart';

/// Messages for failed saves.
///
/// The Amharic text is written inline and still needs a native review.
abstract final class StateStrings {
  static bool get _amharic => L10n.languageCode.toLowerCase().startsWith('am');

  static String get saveError => _amharic
      ? 'ማስቀመጥ አልተቻለም። ግንኙነትዎን ይፈትሹና እንደገና ይሞክሩ።'
      : 'Could not save. Check your connection and try again.';
}

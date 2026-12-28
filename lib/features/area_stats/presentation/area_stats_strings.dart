import '../../../core/localization/l10n.dart';

/// Texts of the area-average card. The Amharic texts are inline and have not
/// been reviewed by a native speaker.
abstract final class AreaStatsStrings {
  static bool get _amharic => L10n.languageCode.toLowerCase().startsWith('am');

  static String get title =>
      _amharic ? 'በዚህ አካባቢ አማካይ ኪራይ' : 'Average rent in this area';

  static String basedOn(int count) => _amharic
      ? 'በ$count ማስታወቂያዎች ላይ የተመሠረተ'
      : 'Based on $count listings';

  static String get noData => _amharic
      ? 'ለዚህ አካባቢ እስካሁን አማካይ የለም።'
      : 'There is no average for this area yet.';

  static String get loadError => _amharic
      ? 'የአካባቢውን አማካይ መጫን አልተቻለም።'
      : 'Could not load the area average.';

  static String above(int percent) => _amharic
      ? 'ይህ ቤት ከአካባቢው አማካይ በ$percent% ከፍ ያለ ነው።'
      : 'This home is $percent% above the area average.';

  static String below(int percent) => _amharic
      ? 'ይህ ቤት ከአካባቢው አማካይ በ$percent% ዝቅ ያለ ነው።'
      : 'This home is $percent% below the area average.';

  static String get inLine => _amharic
      ? 'ይህ ቤት ከአካባቢው አማካይ ጋር ተመሳሳይ ነው።'
      : 'This home is in line with the area average.';
}

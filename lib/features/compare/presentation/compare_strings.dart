import '../../../core/localization/l10n.dart';

abstract final class CompareStrings {
  static String get title => L10n.text('compare.title', 'Compare');
  static String get resultTitle =>
      L10n.text('compare.resultTitle', 'Compare Result');
  static String get selectHint => L10n.text(
    'compare.selectHint',
    'Select 2 or 3 available houses to compare side by side.',
  );
  static String get emptyListings =>
      L10n.text('compare.emptyListings', 'No available listings to compare.');
  static String get loadError =>
      L10n.text('compare.loadError', 'Listings could not be loaded.');
  static String selectedCount(int count, int max) => L10n.text(
    'compare.selectedCount',
    '{count} of {max} selected',
  ).replaceAll('{count}', '$count').replaceAll('{max}', '$max');
  static String get limitReached => L10n.text(
    'compare.limitReached',
    'You can compare up to 3 houses at a time.',
  );
  static String get clear => L10n.text('compare.clear', 'Clear');
  static String get compareNow =>
      L10n.text('compare.compareNow', 'Compare');
  static String get needAtLeastTwo => L10n.text(
    'compare.needAtLeastTwo',
    'Choose at least 2 listings to compare.',
  );
  static String get selectListings =>
      L10n.text('compare.selectListings', 'Select listings');
  static String get property => L10n.text('compare.property', 'Property');
  static String get monthlyRent =>
      L10n.text('compare.monthlyRent', 'Monthly rent');
  static String get pricePerSqm =>
      L10n.text('compare.pricePerSqm', 'Rent / m²');
  static String get deposit => L10n.text('compare.deposit', 'Deposit');
  static String get bedrooms => L10n.text('compare.bedrooms', 'Bedrooms');
  static String get bathrooms => L10n.text('compare.bathrooms', 'Bathrooms');
  static String get area => L10n.text('compare.area', 'Area');
  static String get location => L10n.text('compare.location', 'Location');
  static String get amenities => L10n.text('compare.amenities', 'Amenities');
  static String get none => L10n.text('compare.none', 'None');
  static String get lowestRent =>
      L10n.text('compare.lowestRent', 'Lowest rent');
  static String monthsCount(int months) =>
      L10n.text('compare.monthsCount', '{months} mo')
          .replaceAll('{months}', '$months');
}

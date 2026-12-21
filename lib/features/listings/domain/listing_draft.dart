import 'package:freezed_annotation/freezed_annotation.dart';

part 'listing_draft.freezed.dart';
part 'listing_draft.g.dart';

/// An unfinished "Add listing" form, saved so the owner can resume it.
///
/// Text fields are kept exactly as typed (as strings), because a draft may
/// still be incomplete or invalid.
@freezed
abstract class ListingDraft with _$ListingDraft {
  const factory ListingDraft({
    required String ownerId,
    @Default('') String title,
    @Default('') String description,
    @Default('') String monthlyRent,
    @Default('') String depositMonths,
    @Default('') String bedrooms,
    @Default('') String bathrooms,
    @Default('') String areaSqm,
    @Default('') String subCity,
    @Default('') String neighbourhood,
    @Default('') String address,
    @Default('') String latitude,
    @Default('') String longitude,
    @Default(<String>[]) List<String> amenities,
    @Default(<String>[]) List<String> photoUrls,
    required DateTime updatedAt,
  }) = _ListingDraft;

  factory ListingDraft.fromJson(Map<String, dynamic> json) =>
      _$ListingDraftFromJson(json);
}

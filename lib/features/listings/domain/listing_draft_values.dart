/// Property details currently entered in a listing form.
///
/// Kept separate from the persisted draft because these values are transient
/// inputs used by features such as description generation.
class ListingDraftValues {
  ListingDraftValues({
    this.subCity,
    this.neighbourhood,
    this.rentBirr,
    this.bedrooms,
    this.bathrooms,
    this.amenities = const [],
  });

  final String? subCity;
  final String? neighbourhood;
  final int? rentBirr;
  final int? bedrooms;
  final int? bathrooms;
  final List<String> amenities;
}

import 'listing_draft.dart';

/// Stores one unfinished listing draft per owner.
abstract interface class ListingDraftRepository {
  /// Saves [draft], replacing the owner's earlier draft.
  Future<void> save(ListingDraft draft);

  /// The owner's saved draft, or `null` if there is none.
  Future<ListingDraft?> load(String ownerId);

  /// Deletes the owner's draft, if any.
  Future<void> delete(String ownerId);
}

import '../domain/listing_draft.dart';
import '../domain/listing_draft_repository.dart';

/// In-memory [ListingDraftRepository], used by default and in tests.
class InMemoryListingDraftRepository implements ListingDraftRepository {
  final Map<String, ListingDraft> _drafts = {};

  @override
  Future<void> save(ListingDraft draft) async {
    _drafts[draft.ownerId] = draft;
  }

  @override
  Future<ListingDraft?> load(String ownerId) async => _drafts[ownerId];

  @override
  Future<void> delete(String ownerId) async {
    _drafts.remove(ownerId);
  }
}

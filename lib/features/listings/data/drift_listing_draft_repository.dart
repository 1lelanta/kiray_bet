import 'dart:convert';

import '../../../core/database/app_database.dart';
import '../../../core/database/daos/listing_drafts_dao.dart';
import '../domain/listing_draft.dart';
import '../domain/listing_draft_repository.dart';

/// Production [ListingDraftRepository] that keeps drafts in the local
/// Drift database, so they survive app restarts.
class DriftListingDraftRepository implements ListingDraftRepository {
  DriftListingDraftRepository(this._dao);

  final ListingDraftsDao _dao;

  @override
  Future<void> save(ListingDraft draft) {
    return _dao.saveDraft(
      ListingDraftsCompanion.insert(
        ownerId: draft.ownerId,
        payload: jsonEncode(draft.toJson()),
        updatedAt: draft.updatedAt,
      ),
    );
  }

  @override
  Future<ListingDraft?> load(String ownerId) async {
    final row = await _dao.draftForOwner(ownerId);
    if (row == null) return null;
    return ListingDraft.fromJson(
      jsonDecode(row.payload) as Map<String, dynamic>,
    );
  }

  @override
  Future<void> delete(String ownerId) => _dao.deleteDraft(ownerId);
}

import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables.dart';

part 'listing_drafts_dao.g.dart';

@DriftAccessor(tables: [ListingDrafts])
class ListingDraftsDao extends DatabaseAccessor<AppDatabase>
    with _$ListingDraftsDaoMixin {
  ListingDraftsDao(super.attachedDatabase);

  /// Saves the owner's draft, replacing any earlier draft.
  Future<void> saveDraft(ListingDraftsCompanion row) async {
    await into(listingDrafts).insertOnConflictUpdate(row);
  }

  Future<ListingDraftRow?> draftForOwner(String ownerId) {
    return (select(
      listingDrafts,
    )..where((table) => table.ownerId.equals(ownerId))).getSingleOrNull();
  }

  Future<void> deleteDraft(String ownerId) async {
    await (delete(
      listingDrafts,
    )..where((table) => table.ownerId.equals(ownerId))).go();
  }
}

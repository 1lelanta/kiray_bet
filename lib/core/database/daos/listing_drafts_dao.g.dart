// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'listing_drafts_dao.dart';

// ignore_for_file: type=lint
mixin _$ListingDraftsDaoMixin on DatabaseAccessor<AppDatabase> {
  $ListingDraftsTable get listingDrafts => attachedDatabase.listingDrafts;
  ListingDraftsDaoManager get managers => ListingDraftsDaoManager(this);
}

class ListingDraftsDaoManager {
  final _$ListingDraftsDaoMixin _db;
  ListingDraftsDaoManager(this._db);
  $$ListingDraftsTableTableManager get listingDrafts =>
      $$ListingDraftsTableTableManager(_db.attachedDatabase, _db.listingDrafts);
}

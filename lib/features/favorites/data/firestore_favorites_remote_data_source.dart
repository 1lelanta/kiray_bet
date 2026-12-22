import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../domain/favorite.dart';
import '../domain/favorites_remote_data_source.dart';

/// Favourites in Cloud Firestore: `users/{userId}/favorites/{listingId}`.
class FirestoreFavoritesRemoteDataSource implements FavoritesRemoteDataSource {
  FirestoreFavoritesRemoteDataSource(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _collection(String userId) =>
      _firestore.collection('users').doc(userId).collection('favorites');

  @override
  Future<List<Favorite>> fetch(String userId) async {
    final snapshot = await _collection(userId).get();
    final favorites = <Favorite>[];

    for (final doc in snapshot.docs) {
      final createdAt = doc.data()['createdAt'];

      if (createdAt is! Timestamp) {
        debugPrint('Skipping an unreadable favorite: ${doc.id}');
        continue;
      }

      favorites.add(
        Favorite(
          userId: userId,
          listingId: doc.id,
          createdAt: createdAt.toDate(),
        ),
      );
    }

    return favorites;
  }

  @override
  Future<void> put(Favorite favorite) {
    return _collection(favorite.userId).doc(favorite.listingId).set({
      'listingId': favorite.listingId,
      'createdAt': Timestamp.fromDate(favorite.createdAt),
    });
  }

  @override
  Future<void> delete({required String userId, required String listingId}) {
    return _collection(userId).doc(listingId).delete();
  }
}

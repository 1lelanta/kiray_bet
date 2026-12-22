import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/user_profile.dart';

/// Name of the Firestore collection that holds the user profiles. The document
/// ID is the Firebase user ID.
const usersCollection = 'users';

/// The Firestore document for [profile]. It never contains a password: the
/// password exists only in Firebase Authentication.
Map<String, Object?> userProfileToFirestore(UserProfile profile) => {
  'name': profile.name,
  'email': profile.email,
  'phone': profile.phone,
  'role': profile.role.name,
  'preferredLanguage': profile.preferredLanguage,
  'createdAt': Timestamp.fromDate(profile.createdAt),
};

/// Reads a profile from a Firestore document. Throws a [FormatException] when
/// a field is missing or has the wrong type.
UserProfile userProfileFromFirestore(String uid, Map<String, dynamic> data) {
  String text(String key) {
    final value = data[key];
    if (value is String) return value;
    throw FormatException('User $uid: field "$key" must be text.');
  }

  final createdAt = data['createdAt'];

  if (createdAt is! Timestamp) {
    throw FormatException('User $uid: field "createdAt" must be a timestamp.');
  }

  final roleName = text('role');
  final role = UserRole.values.where((item) => item.name == roleName);

  if (role.isEmpty) {
    throw FormatException('User $uid: unknown role "$roleName".');
  }

  final language = data['preferredLanguage'];

  return UserProfile(
    id: uid,
    name: text('name'),
    email: text('email'),
    phone: text('phone'),
    role: role.first,
    preferredLanguage: language == 'am' ? 'am' : 'en',
    createdAt: createdAt.toDate(),
  );
}

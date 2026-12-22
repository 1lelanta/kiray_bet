import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Cloud Firestore, or `null` when Firebase is not available (tests, an app
/// that has not been configured). Repositories fall back to memory then.
/// `bootstrap.dart` overrides it.
final firestoreProvider = Provider<FirebaseFirestore?>((ref) => null);

/// Firebase Authentication, or `null` when Firebase is not available.
final firebaseAuthProvider = Provider<FirebaseAuth?>((ref) => null);

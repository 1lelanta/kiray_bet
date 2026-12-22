import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../../firebase_options.dart';

/// The Firebase services the app uses.
class FirebaseServices {
  const FirebaseServices({required this.auth, required this.firestore});

  final FirebaseAuth auth;
  final FirebaseFirestore firestore;
}

/// Starts Firebase.
///
/// Returns `null` when Firebase cannot be started (for example before
/// `flutterfire configure` was run, or on a platform without configuration).
/// The app then keeps working on in-memory data instead of crashing at
/// start-up.
Future<FirebaseServices?> initializeFirebase() async {
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    return FirebaseServices(
      auth: FirebaseAuth.instance,
      firestore: FirebaseFirestore.instance,
    );
  } catch (error) {
    debugPrint('Firebase is not available: $error');
    return null;
  }
}

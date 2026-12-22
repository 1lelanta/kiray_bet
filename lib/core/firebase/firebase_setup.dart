import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class FirebaseServices {
  const FirebaseServices({required this.auth, required this.firestore});

  final FirebaseAuth auth;
  final FirebaseFirestore firestore;
}

Future<FirebaseServices?> initializeFirebase() async {
  try {
    final app = Firebase.apps.isEmpty
        ? await Firebase.initializeApp()
        : Firebase.app();
    return FirebaseServices(
      auth: FirebaseAuth.instanceFor(app: app),
      firestore: FirebaseFirestore.instanceFor(app: app),
    );
  } on FirebaseException catch (error) {
    debugPrint('Firebase initialization failed; using in-memory auth: $error');
    return null;
  } on PlatformException catch (error) {
    debugPrint('Firebase initialization failed; using in-memory auth: $error');
    return null;
  } on MissingPluginException catch (error) {
    debugPrint('Firebase is unavailable; using in-memory auth: $error');
    return null;
  }
}

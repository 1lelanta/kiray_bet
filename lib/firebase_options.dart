import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

/// PLACEHOLDER: replace this file with the one the FlutterFire CLI writes.
///
/// ```text
/// dart pub global activate flutterfire_cli
/// flutterfire configure --project=<your-firebase-project-id>
/// ```
///
/// Until then Firebase is reported as "not configured" and the app keeps
/// running on in-memory data (see `initializeFirebase`).
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform => throw UnsupportedError(
    'Firebase is not configured yet. Run `flutterfire configure`.',
  );
}

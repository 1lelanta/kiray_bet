import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';

/// A fake Firestore that works until [offline] is set, and then fails like a
/// device without a connection. Used by the flow tests to go offline.
class SwitchableFirestore extends FakeFirebaseFirestore {
  bool offline = false;

  @override
  CollectionReference<Map<String, dynamic>> collection(String path) {
    if (offline) {
      throw FirebaseException(plugin: 'cloud_firestore', code: 'unavailable');
    }
    return super.collection(path);
  }
}

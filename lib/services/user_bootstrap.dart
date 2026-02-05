import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserBootstrap {
  final _db = FirebaseFirestore.instance;

  Future<void> ensureUserDoc(User user) async {
    final ref = _db.collection('users').doc(user.uid);
    final snap = await ref.get();

    final provider = user.providerData.isNotEmpty
        ? user.providerData.first.providerId
        : 'unknown';

    if (!snap.exists) {
      await ref.set({
        'name': user.displayName ?? '',
        'email': user.email ?? '',
        'photoUrl': user.photoURL ?? '',
        'provider': provider,
        'selectedLangId': null,
        'streak': 0,
        'level': 1,
        'xp': 0,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } else {
      await ref.update({
        'name': user.displayName ?? snap.data()?['name'] ?? '',
        'email': user.email ?? snap.data()?['email'] ?? '',
        'photoUrl': user.photoURL ?? snap.data()?['photoUrl'] ?? '',
        'provider': provider,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
  }
}

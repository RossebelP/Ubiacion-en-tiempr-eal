import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_user.dart';

class UserRepository {
  UserRepository({required this.firebaseReady});

  final bool firebaseReady;

  CollectionReference<Map<String, dynamic>> get _users =>
      FirebaseFirestore.instance.collection('usuarios');

  Future<void> saveUser(AppUser user) async {
    if (!firebaseReady) {
      return;
    }

    await _users.doc(user.id).set(user.toMap(), SetOptions(merge: true));
  }

  Future<AppUser?> findById(String id) async {
    if (!firebaseReady) {
      return null;
    }

    final snapshot = await _users.doc(id).get();
    final data = snapshot.data();
    if (data == null) {
      return null;
    }

    return AppUser.fromMap(snapshot.id, data);
  }
}

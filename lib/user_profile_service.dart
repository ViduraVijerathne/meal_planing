import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'user_profile.dart';

class UserProfileService {
  UserProfileService({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) {
    return _firestore.collection('users').doc(uid);
  }

  Future<void> saveProfile(UserProfile profile) {
    return _userDoc(
      profile.uid,
    ).set(profile.toFirestore(), SetOptions(merge: true));
  }

  Stream<UserProfile?> watchCurrentUserProfile() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      return Stream<UserProfile?>.value(null);
    }

    return _userDoc(uid).snapshots().map((snapshot) {
      final data = snapshot.data();
      if (data == null) {
        return null;
      }
      return UserProfile.fromFirestore(snapshot.id, data);
    });
  }

  Future<UserProfile?> fetchCurrentUserProfile() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      return null;
    }

    final snapshot = await _userDoc(uid).get();
    final data = snapshot.data();
    if (data == null) {
      return null;
    }

    return UserProfile.fromFirestore(snapshot.id, data);
  }
}

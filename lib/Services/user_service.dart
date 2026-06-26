import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:body_glow/models/app_user.dart';

class UserService {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  /// 👤 CURRENT USER STREAM (UID BASED)
  Stream<AppUser?> streamCurrentUser() {
    final uid = _auth.currentUser?.uid;

    if (uid == null) return Stream.value(null);

    print("UID  $uid");

    return _firestore
        .collection('users')
        .doc(uid)
        .snapshots()
        .map((doc) {
      if (!doc.exists) return null;

      return AppUser.fromMap(
        doc.id,
        doc.data()!,
      );
    });
  }

  /// 👤 ONE TIME FETCH (LOGIN AFTER USE)
  Future<AppUser?> getCurrentUserOnce() async {
    final uid = _auth.currentUser?.uid;

    if (uid == null) return null;

    final doc =
        await _firestore.collection('users').doc(uid).get();

    if (!doc.exists) return null;

    return AppUser.fromMap(
      doc.id,
      doc.data()!,
    );
  }

  /// 👥 TRAINER'S MEMBERS STREAM (NEW)
 Stream<List<AppUser>> streamTrainerMembers(String trainerId) {
  return FirebaseFirestore.instance
      .collection('users')
      .where('trainerId', isEqualTo: trainerId)
      .where('role', isEqualTo: 0)
      .snapshots()
      .map((snapshot) {
        return snapshot.docs
            .map((doc) => AppUser.fromMap(doc.id, doc.data()))
            .toList();
      });
}
}
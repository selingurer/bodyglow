import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import 'package:body_glow/models/user_role.dart';

class MemberService {

  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  Future<void> createMember({
    required String firstName,
    required String lastName,
    required String phone,
    required String email,
    required String password,
  }) async {

    final trainerUid = _auth.currentUser?.uid;

    if (trainerUid == null) {
      throw Exception("Trainer bulunamadı");
    }

    final memberEmail =
        email.trim().contains("@")
            ? email.trim()
            : "${email.trim()}@bodyglow.com";


    final secondaryApp =
        await Firebase.initializeApp(
          name: "memberCreator",
          options: Firebase.app().options,
        );

    final secondaryAuth =
        FirebaseAuth.instanceFor(
          app: secondaryApp,
        );

    try {

      final credential =
          await secondaryAuth
              .createUserWithEmailAndPassword(
                email: memberEmail,
                password: password.trim(),
              );

      final uid = credential.user!.uid;

      final now = DateTime.now();

      await _firestore
          .collection("users")
          .doc(uid)
          .set({

        "authUid": uid,
        "email": memberEmail,
        "firstName": firstName.trim(),
        "lastName": lastName.trim(),
        "userPhone": phone.trim(),
        "role": UserRole.member.value,
        "trainerId": trainerUid,
        "isActive": true,
        "membershipStart": Timestamp.fromDate(now),
        "packagePurchaseDate": Timestamp.fromDate(now),
        "purchasedSessions": 0,
        "remainingSessions": 0,

      });

    } finally {

      await secondaryAuth.signOut();
      await secondaryApp.delete();

    }
  }
}
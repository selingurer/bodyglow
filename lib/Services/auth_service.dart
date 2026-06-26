import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  static Future<void> signIn(
    String email,
    String password,
  ) async {
    final credential =
        await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    final authUid = credential.user?.uid;

    if (authUid == null) return;

    final userSnapshot = await FirebaseFirestore.instance
        .collection('users')
        .where('email', isEqualTo: email)
        .limit(1)
        .get();

    if (userSnapshot.docs.isEmpty) {
      throw Exception(
        "Bu email için users kaydı bulunamadı.",
      );
    }

    final userDoc = userSnapshot.docs.first;
    final data = userDoc.data();

    // İlk eşleşmede authUid yaz
    if (data['authUid'] == null ||
        data['authUid'].toString().isEmpty) {
      await userDoc.reference.update({
        'authUid': authUid,
      });
    }

    // Güvenlik kontrolü
    else if (data['authUid'] != authUid) {
      throw Exception(
        "Bu kullanıcı başka bir hesapla eşleştirilmiş.",
      );
    }
  }
}
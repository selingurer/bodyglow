import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:body_glow/models/package_request.dart';

class PackageRequestService {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  Future<void> createRequest({
    required String userId,
    required int sessions,
  }) async {
    final trainerId = _auth.currentUser?.uid;
    if (trainerId == null) return;

    await _db.collection('packageRequests').add({
      'userId': userId,
      'trainerId': trainerId,
      'sessions': sessions,
      'status': 'pending',
      'createdAt': Timestamp.now(),
    });
  }

  Stream<List<PackageRequest>> streamRequests() {
    return _db
        .collection('packageRequests')
        .where('status', isEqualTo: 'pending')
        .snapshots()
        .map((snap) {
          return snap.docs
              .map((d) => PackageRequest.fromMap(d.id, d.data()))
              .toList();
        });
  }

  Future<void> approveRequest(PackageRequest request) async {
    final userRef = _db.collection('users').doc(request.userId);
    final userSnap = await userRef.get();

    final data = userSnap.data()!;

    final currentRemaining = (data['remainingSessions'] ?? 0) as int;
    final currentPurchased = (data['purchasedSessions'] ?? 0) as int;

    await userRef.update({
      'remainingSessions': currentRemaining + request.sessions,
      'purchasedSessions': currentPurchased + request.sessions,
    });

    await _db.collection('packageRequests')
        .doc(request.id)
        .update({'status': 'approved'});
  }

  Future<void> rejectRequest(String requestId) async {
    await _db.collection('packageRequests')
        .doc(requestId)
        .update({'status': 'rejected'});
  }

  // 👇 YENİ EKLENEN KISIM
  Future<Map<String, dynamic>?> getUserById(String userId) async {
    final doc = await _db.collection('users').doc(userId).get();

    if (!doc.exists) return null;

    return doc.data();
  }
}
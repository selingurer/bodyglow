import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/body_measurement.dart';

class BodyMeasurementService {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

 Stream<List<BodyMeasurement>> streamUserMeasurements() {
  final email = _auth.currentUser?.email;


  if (email == null) {
    return Stream.value([]);
  }

return _db
    .collection('body_measurements')
    .where('email', isEqualTo: email)
    .orderBy('createdAt', descending: true)
    .snapshots()
    .map((snapshot) {
      return snapshot.docs
          .map((doc) => BodyMeasurement.fromMap(
                doc.id,
                doc.data(),
              ))
          .toList();
    });
}


  Future<void> addMeasurement(BodyMeasurement m) async {
    await _db.collection('body_measurements').add(m.toMap());
  }
}
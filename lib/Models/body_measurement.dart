import 'package:cloud_firestore/cloud_firestore.dart';

class BodyMeasurement {
   final String id;
  final String email;
  final DateTime createdAt;

  final double weight;
  final double waist;
  final double hip;
  final double chest;
  final double leftArm;
  final double rightArm;
  final double leftLeg;
  final double rightLeg;

  BodyMeasurement({
    required this.id,
    required this.email,
    required this.createdAt,
    required this.weight,
    required this.waist,
    required this.hip,
    required this.chest,
    required this.leftArm,
    required this.rightArm,
    required this.leftLeg,
    required this.rightLeg,
  });

  factory BodyMeasurement.fromMap(String id, Map<String, dynamic> data) {
    return BodyMeasurement(
      id: id,
      email: data['email'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),

      weight: (data['weight'] ?? 0).toDouble(),
      waist: (data['waist'] ?? 0).toDouble(),
      hip: (data['hip'] ?? 0).toDouble(),
      chest: (data['chest'] ?? 0).toDouble(),
      leftArm: (data['leftArm'] ?? 0).toDouble(),
      rightArm: (data['rightArm'] ?? 0).toDouble(),
      leftLeg: (data['leftLeg'] ?? 0).toDouble(),
      rightLeg: (data['rightLeg'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {

      'email': email,
      'createdAt': createdAt,
      'weight': weight,
      'waist': waist,
      'hip': hip,
      'chest': chest,
      'leftArm': leftArm,
      'rightArm': rightArm,
      'leftLeg': leftLeg,
      'rightLeg': rightLeg,
    };
  }
}
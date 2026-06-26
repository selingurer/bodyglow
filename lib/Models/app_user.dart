import 'package:body_glow/models/user_role.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  final String email;
  final String firstName;
  final bool isActive;
  final String  lastName;
  final DateTime membershipStart;
  final DateTime packagePurchaseDate;
  final String password;
  final int purchasedSessions;
  final int remainingSessions;
  final UserRole role;
  final String trainerId;
  final String userPhone;
  final String authUid;

  AppUser({
    required this.email,
    required this.firstName,
    required this.isActive,   
    required this.lastName,
    required this.membershipStart,
    required this.packagePurchaseDate, 
    required this.password,
    required this.purchasedSessions,
    required this.remainingSessions,
    required this.role,
    required this.trainerId,
    required this.userPhone,  
    required this.authUid,
  });

  factory AppUser.fromMap(String id, Map<String, dynamic> data) {
     print(data);
    return AppUser(
      authUid: data['authUid'] ?? '',
      email: data['email'] ?? '',
      firstName: data['firstName'] ?? '',
      isActive: data['isActive'] ?? false,
      lastName: data['lastName'] ?? '',
   membershipStart:
    (data['membershipStart'] as Timestamp).toDate(),

packagePurchaseDate:
    (data['packagePurchaseDate'] as Timestamp).toDate(),
      password: data['password'] ?? '',
      purchasedSessions: data['purchasedSessions'] ?? 0,
      remainingSessions: data['remainingSessions'] ?? 0,
      role: UserRole.fromInt(data['role'] ?? 0),
      trainerId: data['trainerId'] ?? '',
      userPhone: data['userPhone'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'firstName': firstName,
      'isActive': isActive,
      'lastName': lastName,
      'membershipStart': membershipStart.toIso8601String(),
      'packagePurchaseDate': packagePurchaseDate.toIso8601String(),
      'purchasedSessions': purchasedSessions,
      'remainingSessions': remainingSessions,
      'role': role.value,
      'userPhone': userPhone,
      'authUid': authUid,
    };
  }
}
class LessonMember {
  final String userId;
  final String firstName;
  final String lastName;
  final String phone;
  final bool isAttended;

  LessonMember({
    required this.userId,
    required this.firstName,
    required this.lastName,
    required this.phone,
    this.isAttended = false,
  });

  String get fullName => "$firstName $lastName";

  factory LessonMember.fromMap(Map<String, dynamic> data) {
    return LessonMember(
      userId: data['userId'] ?? '',
      firstName: data['firstName'] ?? '',
      lastName: data['lastName'] ?? '',
      phone: data['phone'] ?? '',
      isAttended: data['isAttended'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'firstName': firstName,
      'lastName': lastName,
      'phone': phone,
      'isAttended': isAttended,
    };
  }
}
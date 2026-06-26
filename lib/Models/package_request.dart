class PackageRequest {
  final String id;
  final String userId;
  final String trainerId;
  final int sessions;
  final String status; // pending, approved, rejected
  final DateTime createdAt;

  PackageRequest({
    required this.id,
    required this.userId,
    required this.trainerId,
    required this.sessions,
    required this.status,
    required this.createdAt,
  });

  factory PackageRequest.fromMap(String id, Map<String, dynamic> data) {
    return PackageRequest(
      id: id,
      userId: data['userId'] ?? '',
      trainerId: data['trainerId'] ?? '',
      sessions: data['sessions'] ?? 0,
      status: data['status'] ?? 'pending',
      createdAt: (data['createdAt']).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'trainerId': trainerId,
      'sessions': sessions,
      'status': status,
      'createdAt': createdAt,
    };
  }
}
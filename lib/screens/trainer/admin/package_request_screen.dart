import 'package:flutter/material.dart';
import 'package:body_glow/services/package_request_service.dart';
import 'package:body_glow/models/package_request.dart';

class PackageRequestsScreen extends StatelessWidget {
  const PackageRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = PackageRequestService();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F1E8),
      appBar: AppBar(
        backgroundColor: const Color(0xFF5C4033),
        title: const Text("Paket Talepleri"),
      ),
      body: StreamBuilder<List<PackageRequest>>(
        stream: service.streamRequests(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final requests = snapshot.data!;

          if (requests.isEmpty) {
            return const Center(child: Text("Bekleyen talep yok"));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: requests.length,
            itemBuilder: (context, index) {
              final req = requests[index];

              return FutureBuilder<List<Map<String, dynamic>?>>(
                future: Future.wait([
                  service.getUserById(req.userId),
                  service.getUserById(req.trainerId),
                ]),
                builder: (context, snap) {

                  final user = snap.data?[0];
                  final trainer = snap.data?[1];

                  final userName = user?['firstName'] ?? '';
                  final userLast = user?['lastName'] ?? '';

                  final trainerName = trainer?['firstName'] ?? '';
                  final trainerLast = trainer?['lastName'] ?? '';

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 6,
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [

                            Text(
                              "$userName $userLast",
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.orange.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                "${req.sessions} Seans",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),

                          ],
                        ),

                        const SizedBox(height: 6),

                        Text(
                          "Trainer: $trainerName $trainerLast",
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),

                        const SizedBox(height: 12),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [

                            IconButton(
                              icon: const Icon(Icons.close, color: Colors.red),
                              onPressed: () async {
                                await service.rejectRequest(req.id);
                              },
                            ),

                            const SizedBox(width: 6),

                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                foregroundColor: Colors.white,
                              ),
                              icon: const Icon(Icons.check),
                              label: const Text("Onayla"),
                              onPressed: () async {
                                await service.approveRequest(req);
                              },
                            ),

                          ],
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
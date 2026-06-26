import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:body_glow/models/app_user.dart';
import 'package:body_glow/widgets/show_renew_package_dialog.dart';

class MemberDashboardScreen extends StatelessWidget {
  final String userId;

  const MemberDashboardScreen({
    super.key,
    required this.userId,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .snapshots(),
      builder: (context, snapshot) {

        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final user = AppUser.fromMap(
          snapshot.data!.id,
          snapshot.data!.data() as Map<String, dynamic>,
        );

        return Scaffold(
          backgroundColor: const Color(0xFFF5F1E8),
          appBar: AppBar(
            title: const Text("Üye Dashboard"),
            backgroundColor: const Color(0xFF5C4033),
          ),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "${user.firstName} ${user.lastName}",
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(user.userPhone),
                      const SizedBox(height: 6),
                      Text(user.email),
                      const SizedBox(height: 6),
                      Text(
                        user.isActive ? "Aktif Üye" : "Pasif Üye",
                        style: TextStyle(
                          color: user.isActive ? Colors.green : Colors.red,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Paket Bilgisi",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      Text("Satın alınan: ${user.purchasedSessions} seans"),
                      Text("Kalan: ${user.remainingSessions} seans"),
                    ],
                  ),
                ),

const SizedBox(height: 12),

SizedBox(
  width: double.infinity,
  child: ElevatedButton(
    style: ElevatedButton.styleFrom(
      backgroundColor: Colors.blue,
    ),
    onPressed: () {
      showRenewPackageDialog(context, user.authUid);
    },
    child: const Text("Paket Yenile"),
  ),
),
              ],
            ),
          ),
        );
      },
    );
  }
}
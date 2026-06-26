import 'package:flutter/material.dart';
import 'package:body_glow/widgets/app_colors.dart';
import 'package:body_glow/screens/lessons_screen.dart';
import 'package:body_glow/screens/body_measurements_screen.dart';
import 'package:body_glow/models/app_user.dart';

class MemberHomeScreen extends StatelessWidget {
  final AppUser user;

  const MemberHomeScreen({
    super.key,
    required this.user,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.beige,

      appBar: AppBar(
        backgroundColor: AppColors.brown,
        title: Text(
          "${user.firstName} ${user.lastName}",
        ),
        centerTitle: true,
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.lightBeige,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                "Hoş geldin 👋 ${user.firstName}",
              ),
            ),

            const SizedBox(height: 20),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.lightBeige,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                "Hoca: ${user.trainerId.isEmpty ? "Atanmamış" : user.trainerId}",
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const BodyMeasurementsScreen(),
                    ),
                  );
                },
                child: const Text("Vücut Ölçümleri"),
              ),
            ),

            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const LessonsScreen(),
                    ),
                  );
                },
                child: const Text("Seans İşlemleri"),
              ),
            ),

            const SizedBox(height: 20),

            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    color: Colors.white,
                    child: Column(
                      children: [
                        const Text("Kalan Seans"),
                        Text("${user.remainingSessions}"),
                      ],
                    ),
                  ),
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    color: Colors.white,
                    child: Column(
                      children: [
                        const Text("Toplam Seans"),
                        Text("${user.purchasedSessions}"),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              color: Colors.white,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Üyelik Başlangıcı"),
                  Text(
                    user.membershipStart.toString().split(' ').first,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

      
          ],
        ),
      ),
    );
  }
}
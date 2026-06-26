import 'package:flutter/material.dart';
import 'package:body_glow/widgets/app_colors.dart';

class LessonsScreen extends StatelessWidget {
  const LessonsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.beige,

      appBar: AppBar(
        backgroundColor: AppColors.brown,
        title: const Text("Ders İşlemleri"),
        centerTitle: true,
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // 📌 HEADER CARD
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.lightBeige,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Ders Takibi",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.brown,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text("Derslerinizi buradan görüntüleyebilirsiniz"),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // 📅 LESSON LIST
            Expanded(
              child: ListView(
                children: const [

                  LessonCard(
                    title: "Pilates Reformer",
                    date: "24 Haziran 2026",
                    time: "10:00",
                  ),

                  LessonCard(
                    title: "Mat Pilates",
                    date: "26 Haziran 2026",
                    time: "12:00",
                  ),

                  LessonCard(
                    title: "Yoga",
                    date: "28 Haziran 2026",
                    time: "18:00",
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class LessonCard extends StatelessWidget {
  final String title;
  final String date;
  final String time;

  const LessonCard({
    super.key,
    required this.title,
    required this.date,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // LEFT SIDE
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              Text("$date - $time"),
            ],
          ),

          // ICON
          const Icon(
            Icons.fitness_center,
            color: Colors.orange,
          ),
        ],
      ),
    );
  }
}
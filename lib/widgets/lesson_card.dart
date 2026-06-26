import 'package:flutter/material.dart';

import 'package:body_glow/models/lesson_member.dart';
import 'package:body_glow/models/lesson_status.dart';
import 'package:body_glow/widgets/app_colors.dart';

class LessonCard extends StatelessWidget {
  final String time;
  final String title;
  final String count;
  final List<LessonMember> members;
  final LessonStatus status;
  final VoidCallback? onAttendance;

  const LessonCard({
    super.key,
    required this.time,
    required this.title,
    required this.count,
    required this.members,
    required this.status,
    this.onAttendance,
  });

  Color get cardColor {
    switch (status) {
      case LessonStatus.active:
        return AppColors.lightBeige;
      case LessonStatus.completed:
        return Colors.green.shade50;
      case LessonStatus.cancelled:
        return Colors.red.shade50;
      case LessonStatus.postponed:
        return Colors.orange.shade50;
    }
  }

  Color get buttonColor {
    switch (status) {
      case LessonStatus.active:
        return AppColors.brown;
      case LessonStatus.completed:
        return Colors.green;
      case LessonStatus.cancelled:
        return Colors.red;
      case LessonStatus.postponed:
        return Colors.orange;
    }
  }

  String get buttonText {
    switch (status) {
      case LessonStatus.active:
        return "Yoklama Al";
      case LessonStatus.completed:
        return "Yoklama Tamamlandı";
      case LessonStatus.cancelled:
        return "Ders İptal Edildi";
      case LessonStatus.postponed:
        return "Ders Ertelendi";
    }
  }

  IconData get buttonIcon {
    switch (status) {
      case LessonStatus.active:
        return Icons.fact_check;
      case LessonStatus.completed:
        return Icons.check_circle;
      case LessonStatus.cancelled:
        return Icons.cancel;
      case LessonStatus.postponed:
        return Icons.schedule;
    }
  }

  bool get isClickable => status == LessonStatus.active;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    time,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Text(
                count,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (members.isNotEmpty)
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: members.map((member) {
                return Chip(
                  label: Text(
                    "${member.firstName} ${member.lastName}",
                  ),
                );
              }).toList(),
            ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: buttonColor,
              ),
              onPressed: isClickable ? onAttendance : null,
              icon: Icon(buttonIcon),
              label: Text(
                buttonText,
                style: const TextStyle(
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
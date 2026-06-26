import 'package:flutter/material.dart';
import 'package:body_glow/models/lesson_member.dart';

class LessonMemberTile extends StatelessWidget {
  final LessonMember member;

  const LessonMemberTile({
    super.key,
    required this.member,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [

          // NAME + PHONE
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  member.firstName + " " + member.lastName,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  member.phone,
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ),

          // CALL BUTTON
          IconButton(
            icon: const Icon(Icons.call, color: Colors.green),
            onPressed: () {
              // TODO: launch call
            },
          ),

          // NOT ATTENDED
          TextButton(
            onPressed: () {
              // TODO: mark "gelmedi"
            },
            child: const Text(
              "Gelmedi",
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}
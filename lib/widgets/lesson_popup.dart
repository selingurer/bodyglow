import 'package:flutter/material.dart';
import 'package:body_glow/widgets/lesson_member_tile.dart';
import 'package:body_glow/models/lesson_member.dart';

class LessonPopup extends StatelessWidget {
  final String title;
  final List<LessonMember> members;

  const LessonPopup({
    super.key,
    required this.title,
    required this.members,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(title),
      content: SizedBox(
        width: double.maxFinite,
        child: members.isEmpty
            ? const Text("Bu derse kayıtlı üye yok")
            : ListView.separated(
                shrinkWrap: true,
                itemCount: members.length,
                separatorBuilder: (_, __) => const Divider(),
                itemBuilder: (context, index) {
                  final member = members[index];
                  return LessonMemberTile(member: member);
                },
              ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Kapat"),
        ),
      ],
    );
  }
}
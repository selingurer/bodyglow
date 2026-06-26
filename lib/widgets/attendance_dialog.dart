import 'package:flutter/material.dart';
import 'package:body_glow/models/lesson.dart';
import 'package:body_glow/models/lesson_member.dart';

class AttendanceDialog extends StatefulWidget {
  final Lesson lesson;

  const AttendanceDialog({
    super.key,
    required this.lesson,
  });

  @override
  State<AttendanceDialog> createState() =>
      _AttendanceDialogState();
}


class _AttendanceDialogState extends State<AttendanceDialog> {

  late List<LessonMember> members;


  @override
  void initState() {
    super.initState();

    members = widget.lesson.members
        .map((m) => LessonMember(
              userId: m.userId,
              firstName: m.firstName,
              lastName: m.lastName,
              phone: m.phone,
              isAttended: m.isAttended,
            ))
        .toList();
  }


  void toggleAttendance(int index) {

    setState(() {

      final member = members[index];

      members[index] = LessonMember(
        userId: member.userId,
        firstName: member.firstName,
        lastName: member.lastName,
        phone: member.phone,
        isAttended: !member.isAttended,
      );

    });

  }


  @override
  Widget build(BuildContext context) {

    return AlertDialog(

      title: Text(
        widget.lesson.title,
      ),


      content: SizedBox(
        width: 350,

        child: Column(
          mainAxisSize: MainAxisSize.min,

          children: [

            Text(
              "${widget.lesson.startTime} - ${widget.lesson.duration} dk",
            ),


            const SizedBox(height: 15),


            SizedBox(
              height: 300,

              child: ListView.builder(

                itemCount: members.length,

                itemBuilder: (context,index){

                  final member = members[index];


                  return ListTile(

                    leading: Icon(
                      member.isAttended
                          ? Icons.check_circle
                          : Icons.cancel,

                      color: member.isAttended
                          ? Colors.green
                          : Colors.red,
                    ),


                    title: Text(
                      "${member.firstName} ${member.lastName}",
                    ),


                    subtitle: Text(
                      member.isAttended
                          ? "Geldi"
                          : "Gelmedi",
                    ),


                    onTap: () {
                      toggleAttendance(index);
                    },

                  );

                },
              ),
            ),

          ],
        ),
      ),


      actions: [

        TextButton(
          onPressed: (){
            Navigator.pop(context);
          },
          child: const Text(
            "İptal",
          ),
        ),


        ElevatedButton(
          onPressed: () {

            Navigator.pop(
              context,
              members,
            );

          },
          child: const Text(
            "Kaydet",
          ),
        ),

      ],

    );

  }
}
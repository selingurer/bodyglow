import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:body_glow/models/lesson_member.dart';
import 'package:body_glow/models/lesson_status.dart';

class Lesson {

  final String id;
  final String trainerId;
  final String title;
  final DateTime date;
  final String startTime;
  final int startMinutes;
  final int duration;
  final List<LessonMember> members;
  final LessonStatus status;

  final String weeklyScheduleId;


  Lesson({
    required this.id,
    required this.trainerId,
    required this.title,
    required this.date,
    required this.startTime,
    required this.startMinutes,
    required this.duration,
    required this.members,
    required this.status,
    required this.weeklyScheduleId,
  });


  factory Lesson.fromMap(
    String id,
    Map<String, dynamic> data,
  ) {

    final membersMap =
        data['members'] as Map<String, dynamic>?;


    return Lesson(

      id: id,

      trainerId:
          data['trainerId'] ?? '',

      title:
          data['title'] ?? '',

      startTime:
          data['startTime'] ?? '',

      startMinutes:
          data['startMinutes'] ?? 0,

      duration:
          data['duration'] ?? 0,


      date:
          (data['date'] as Timestamp).toDate(),


      weeklyScheduleId:
          data['weeklyScheduleId'] ?? '',


      status:
          LessonStatus.values.firstWhere(
            (s) => s.name == data['status'],
            orElse: () => LessonStatus.active,
          ),


      members:
          membersMap == null
              ? []
              : membersMap.values
                  .map(
                    (m) => LessonMember.fromMap(m),
                  )
                  .toList(),

    );
  }



  Map<String,dynamic> toMap(){

    return {

      'trainerId':
          trainerId,

      'title':
          title,

      'startTime':
          startTime,

      'duration':
          duration,

      'date':
          Timestamp.fromDate(date),


      'weeklyScheduleId':
          weeklyScheduleId,


      'status':
          status.name,


      'members': {

        for(var member in members)

          member.userId:
              member.toMap(),

      },

    };

  }

}
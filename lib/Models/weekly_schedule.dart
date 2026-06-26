import 'package:body_glow/models/lesson_member.dart';
import 'package:body_glow/models/lesson_type.dart';

class WeeklySchedule {
  final String id;
  final String trainerId;
  final LessonType type;
  final int weekday;
  final String startTime;
  final int startMinutes;
  final int duration;
  final List<LessonMember> members;

  WeeklySchedule({
    required this.id,
    required this.trainerId,
    required this.type,
    required this.weekday,
    required this.startTime,
    required this.startMinutes,
    required this.duration,
    required this.members,
  });


  factory WeeklySchedule.fromMap(
    String id,
    Map<String, dynamic> data,
  ) {

    final membersMap =
        data['members'] as Map<String, dynamic>?;


    return WeeklySchedule(
      id: id,

      trainerId:
          data['trainerId'] ?? '',

      type:
          LessonType.values.firstWhere(
            (e) => e.name == data['type'],
            orElse: () => LessonType.reformerPilates,
          ),

      weekday:
          data['weekday'] ?? 1,

      startTime:
          data['startTime'] ?? '',

      startMinutes:
          data['startMinutes'] ?? 0,

      duration:
          data['duration'] ?? 0,


      members: membersMap == null
          ? []
          : membersMap.values
              .map(
                (m) => LessonMember.fromMap(m),
              )
              .toList(),
    );
  }


  Map<String, dynamic> toMap() {

    return {

      'trainerId': trainerId,

      'type': type.name,

      'weekday': weekday,

      'startTime': startTime,

      'startMinutes': startMinutes,

      'duration': duration,


      'members': {
        for (var member in members)
          member.userId: member.toMap(),
      },

    };
  }
}
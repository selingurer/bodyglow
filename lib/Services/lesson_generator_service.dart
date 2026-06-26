import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:body_glow/models/weekly_schedule.dart';
import 'package:body_glow/models/lesson_member.dart';


class LessonGeneratorService {

final _db = FirebaseFirestore.instance;
final _auth = FirebaseAuth.instance;



Future<void> generateTodayLessons(
List<WeeklySchedule> schedules,
) async {


final uid = _auth.currentUser?.uid;

if(uid == null) return;


final now = DateTime.now();


for(final schedule in schedules){


if(schedule.weekday != now.weekday){
  continue;
}



final lessonId =
"${schedule.id}_${now.year}_${now.month}_${now.day}";



final existing =
await _db
.collection("lessons")
.doc(lessonId)
.get();



if(existing.exists){
continue;
}



await _db
.collection("lessons")
.doc(lessonId)
.set({


"trainerId": uid,


"title":
schedule.type.name,


"startTime":
schedule.startTime,


"duration":
schedule.duration,


"date":
Timestamp.fromDate(
DateTime(
now.year,
now.month,
now.day,
),
),



"members":{
for(var member in schedule.members)

member.userId:
LessonMember(
userId: member.userId,
firstName: member.firstName,
lastName: member.lastName,
phone: member.phone,
isAttended:false,
).toMap()

},


"status":"active",


"weeklyScheduleId":
schedule.id,


});

}

}

}
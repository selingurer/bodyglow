import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:body_glow/models/weekly_schedule.dart';
import 'package:body_glow/models/lesson_member.dart';
import 'package:body_glow/services/lesson_service.dart';

class WeeklyScheduleService {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  Stream<List<WeeklySchedule>> streamWeeklySchedules() {
    final uid = _auth.currentUser?.uid;

    if (uid == null) {
      return Stream.value([]);
    }

    return _db
    .collection('weeklySchedules')
    .where(
      'trainerId',
      isEqualTo: uid,
    )
    .orderBy('weekday')
    .orderBy('startMinutes')
    .snapshots()
    .map((snapshot) {
      return snapshot.docs.map((doc) {
        return WeeklySchedule.fromMap(
          doc.id,
          doc.data(),
        );
      }).toList();
    });
  }

  Future<List<WeeklySchedule>> getSchedules() async {
    final uid = _auth.currentUser?.uid;

    if (uid == null) return [];

   final snapshot = await _db
    .collection('weeklySchedules')
    .where(
      'trainerId',
      isEqualTo: uid,
    )
    .orderBy('weekday')
    .orderBy('startMinutes')
    .get();

    return snapshot.docs.map((doc) {
      return WeeklySchedule.fromMap(
        doc.id,
        doc.data(),
      );
    }).toList();
  }


  Future<void> createWeeklySchedule({
    required String title,
    required int weekday,
    required String startTime,
    required int duration,
    List<LessonMember>? members,
  }) async {

    final conflict = await hasConflict(
      weekday: weekday,
      startTime: startTime,
      duration: duration,
    );

    if (conflict) {
      throw Exception(
        "Bu saatte başka bir ders bulunuyor",
      );
    }

    final uid = _auth.currentUser?.uid;

    if (uid == null) return;

    final membersMap = {
      for (final member in (members ?? []))
        member.userId: member.toMap(),
    };

    await _db.collection('weeklySchedules').add({
      'trainerId': uid,
      'title': title,
      'weekday': weekday,
      'startTime': startTime,
      'startMinutes': _timeToMinutes(startTime),
      'duration': duration,
      'members': membersMap,
    });
  }


  Future<void> addMember(
  String scheduleId,
  LessonMember member,
) async {

  await _db
      .collection('weeklySchedules')
      .doc(scheduleId)
      .update({
    'members.${member.userId}': member.toMap(),
  });


  final now = DateTime.now();

  final today = DateTime(
    now.year,
    now.month,
    now.day,
  );


  final lessons = await _db
      .collection('lessons')
      .where(
        'weeklyScheduleId',
        isEqualTo: scheduleId,
      )
      .where(
        'date',
        isEqualTo: Timestamp.fromDate(today),
      )
      .get();


  if(lessons.docs.isEmpty){
    return;
  }


  await _db
      .collection('lessons')
      .doc(lessons.docs.first.id)
      .update({

    'members.${member.userId}':
        member.toMap(),

  });

}


  Future<void> removeMember(
    String scheduleId,
    String userId,
  ) async {

    await _db
        .collection('weeklySchedules')
        .doc(scheduleId)
        .update({
      'members.$userId': FieldValue.delete(),
    });
  }


  // Kalıcı haftalık ders silme
  Future<void> deleteSchedule(
    String scheduleId,
  ) async {

    await _db
        .collection('weeklySchedules')
        .doc(scheduleId)
        .delete();
  }


  // Sadece bugünkü oluşmuş dersi iptal eder
  Future<void> cancelTodayLesson(
    String weeklyScheduleId,
  ) async {

    final uid = _auth.currentUser?.uid;

    if (uid == null) return;

    final now = DateTime.now();

    final today = DateTime(
      now.year,
      now.month,
      now.day,
    );


    final lessons = await _db
        .collection('lessons')
        .where(
          'trainerId',
          isEqualTo: uid,
        )
        .where(
          'weeklyScheduleId',
          isEqualTo: weeklyScheduleId,
        )
        .where(
          'date',
          isEqualTo: Timestamp.fromDate(today),
        )
        .get();


    if (lessons.docs.isEmpty) return;


    await _db
        .collection('lessons')
        .doc(lessons.docs.first.id)
        .update({
      'status': 'cancelled',
    });
  }


  // Haftalık programdan günlük Lesson üretir
  Future<void> generateTodayLessons() async {

    final uid = _auth.currentUser?.uid;

    if (uid == null) return;


    final now = DateTime.now();

    final today = DateTime(
      now.year,
      now.month,
      now.day,
    );


   final schedules = await _db
    .collection('weeklySchedules')
    .where(
      'trainerId',
      isEqualTo: uid,
    )
    .where(
      'weekday',
      isEqualTo: now.weekday,
    )
    .orderBy('startMinutes')
    .get();


    final lessonService = LessonService();


    for (final doc in schedules.docs) {

      final data = doc.data();


      final exists = await _db
          .collection('lessons')
          .where(
            'weeklyScheduleId',
            isEqualTo: doc.id,
          )
          .where(
            'date',
            isEqualTo: Timestamp.fromDate(today),
          )
          .get();


      if (exists.docs.isNotEmpty) {
        continue;
      }


      final membersData =
          data['members'] as Map<String,dynamic>?;


      final members =
          membersData == null
              ? <LessonMember>[]
              : membersData.values
                  .map(
                    (m) => LessonMember.fromMap(m),
                  )
                  .toList();


      await lessonService.createLesson(
        title: data['title'] ?? '',
        startTime: data['startTime'] ?? '',
        duration: data['duration'] ?? 60,
        date: today,
        members: members,
        weeklyScheduleId: doc.id,
      );
    }
  }


  Future<bool> hasConflict({
    required int weekday,
    required String startTime,
    required int duration,
    String? excludeId,
  }) async {

    final uid = _auth.currentUser?.uid;

    if (uid == null) return false;


    final schedules = await _db
        .collection('weeklySchedules')
        .where(
          'trainerId',
          isEqualTo: uid,
        )
        .where(
          'weekday',
          isEqualTo: weekday,
        )
        .get();


    final newStart = _timeToMinutes(startTime);
    final newEnd = newStart + duration;


    for (final doc in schedules.docs) {

      if (doc.id == excludeId) {
        continue;
      }


      final data = doc.data();


      final oldStart =
          _timeToMinutes(
            data['startTime'],
          );


      final oldEnd =
          oldStart + data['duration'];


      if (newStart < oldEnd &&
          newEnd > oldStart) {

        return true;
      }
    }


    return false;
  }


  int _timeToMinutes(
    String time,
  ) {

    final parts = time.split(':');

    return int.parse(parts[0]) * 60 +
        int.parse(parts[1]);
  }

  Future<void> updateScheduleTime({
    required String scheduleId,
    required int weekday,
    required String startTime,
    required int duration,
  }) async {

    final conflict = await hasConflict(
      weekday: weekday,
      startTime: startTime,
      duration: duration,
      excludeId: scheduleId,
    );

    if (conflict) {
      throw Exception(
        "Bu saatte başka bir ders bulunuyor",
      );
    }

      await _db
        .collection('weeklySchedules')
        .doc(scheduleId)
        .update({
      'startTime': startTime,
      'startMinutes': _timeToMinutes(startTime),
      'duration': duration,
    });
  }
  Future<void> updateSchedule({
  required String scheduleId,
  String? title,
  int? weekday,
  String? startTime,
  int? duration,
}) async {

  final data = <String, dynamic>{};

  if (title != null) {
    data['title'] = title;
  }

  if (weekday != null) {
    data['weekday'] = weekday;
  }

  if (startTime != null) {
    data['startTime'] = startTime;
    data['startMinutes'] = _timeToMinutes(startTime);
  }

  if (duration != null) {
    data['duration'] = duration;
  }

  if (data.isEmpty) return;

  await _db
      .collection('weeklySchedules')
      .doc(scheduleId)
      .update(data);
}
}
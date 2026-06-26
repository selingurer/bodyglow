import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:body_glow/models/lesson_status.dart';
import 'package:body_glow/models/lesson.dart';
import 'package:body_glow/models/lesson_member.dart';


class LessonService {

  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;


  // Hocanın tüm dersleri
  Stream<List<Lesson>> streamTrainerLessons() {

    final uid = _auth.currentUser?.uid;

    if(uid == null){
      return Stream.value([]);
    }


    return _db
        .collection('lessons')
        .where(
          'trainerId',
          isEqualTo: uid,
        )
        .snapshots()
        .map((snapshot){

          return snapshot.docs.map((doc){

            return Lesson.fromMap(
              doc.id,
              doc.data(),
            );

          }).toList();

        });
  }



  // Yeni Lesson oluştur
  Future<void> createLesson({

    required String title,

    required String startTime,

    required int duration,

    required DateTime date,

    required String weeklyScheduleId,

    List<LessonMember>? members,

    LessonStatus status = LessonStatus.active,

  }) async {


    final uid = _auth.currentUser?.uid;


    if(uid == null) return;


    final membersMap = {

      for(final member in (members ?? []))

        member.userId:
            member.toMap(),

    };


    await _db.collection('lessons').add({

      'trainerId': uid,

      'title': title,

      'startTime': startTime,

      'startMinutes': _timeToMinutes(startTime),
      
      'duration': duration,

      'date':
          Timestamp.fromDate(date),


      'weeklyScheduleId':
          weeklyScheduleId,


      'members':
          membersMap,


      'status':
          status.name,

    });

  }


  // Bugünün Lessonları

  Stream<List<Lesson>> streamTodayLessons(){

    final uid = _auth.currentUser?.uid;


    if(uid == null){

      return Stream.value([]);

    }


    final now = DateTime.now();


    final start =
        DateTime(
          now.year,
          now.month,
          now.day,
        );


    final end =
        start.add(
          const Duration(days:1),
        );


 return _db
    .collection('lessons')
    .where(
      'trainerId',
      isEqualTo: uid,
    )
    .where(
      'date',
      isGreaterThanOrEqualTo:
          Timestamp.fromDate(start),
    )
    .where(
      'date',
      isLessThan:
          Timestamp.fromDate(end),
    )
    .orderBy('date')
    .orderBy('startMinutes')
    .snapshots()
        .map((snapshot){

          return snapshot.docs.map((doc){

            return Lesson.fromMap(
              doc.id,
              doc.data(),
            );

          }).toList();

        });

  }

  // Haftalık Lesson listesi

  Stream<List<Lesson>> streamWeeklyLessons(){

    final uid =
        _auth.currentUser?.uid;



    if(uid == null){

      return Stream.value([]);

    }

    return _db
        .collection('lessons')

        .where(
          'trainerId',
          isEqualTo: uid,
        )

        .snapshots()

        .map((snapshot){

          return snapshot.docs.map((doc){

            return Lesson.fromMap(
              doc.id,
              doc.data(),
            );

          }).toList();

        });

  }


  // Üye sil

  Future<void> removeMember(
    String lessonId,
    String userId,
  ) async {


    await _db
        .collection('lessons')
        .doc(lessonId)
        .update({

          'members.$userId':
              FieldValue.delete(),

        });

  }



  // Üye ekle

  Future<void> addMember(
    String lessonId,
    LessonMember member,
  ) async {


    await _db
        .collection('lessons')
        .doc(lessonId)
        .update({

          'members.${member.userId}':
              member.toMap(),

        });

  }
  
  Future<void> completeLesson(
  String lessonId,
  List<LessonMember> members,
) async {

  await _db.runTransaction((transaction) async {

    final lessonRef =
        _db.collection('lessons').doc(lessonId);

    final lessonSnap =
        await transaction.get(lessonRef);

    if (!lessonSnap.exists) return;

    final data = lessonSnap.data()!;

    final membersMap = {
      for (final m in members)
        m.userId: m.toMap(),
    };

    // 1️⃣ READ PHASE BİTTİ → ŞİMDİ WRITE HAZIRLA

    final updates = <String, int>{};

    for (final member in members) {

      if (!member.isAttended) continue;

      final userRef =
          _db.collection('users').doc(member.userId);

      final userSnap =
          await transaction.get(userRef);

      if (!userSnap.exists) continue;

      final userData = userSnap.data()!;

      final remaining =
          (userData['remainingSessions'] as num?)?.toInt() ?? 0;

      updates[member.userId] =
          remaining > 0 ? remaining - 1 : 0;
    }

    // 2️⃣ WRITE PHASE

    transaction.update(lessonRef, {
      'members': membersMap,
      'status': LessonStatus.completed.name,
    });

    for (final entry in updates.entries) {

      final userRef =
          _db.collection('users').doc(entry.key);

      transaction.update(userRef, {
        'remainingSessions': entry.value,
      });
    }

  });

}

  int _timeToMinutes(String time) {
    final parts = time.split(':');

    return int.parse(parts[0]) * 60 +
        int.parse(parts[1]);
  }
}
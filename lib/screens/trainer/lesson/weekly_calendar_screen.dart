import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:body_glow/widgets/app_colors.dart';
import 'package:body_glow/services/weekly_schedule_service.dart';
import 'package:body_glow/models/weekly_schedule.dart';
import 'package:body_glow/widgets/calendar_grid.dart';
import 'package:body_glow/widgets/lesson_detail_dialog.dart';
import 'package:body_glow/screens/trainer/lesson/add_weekly_schedule_dialog.dart';
import 'package:body_glow/services/user_service.dart';
import 'package:body_glow/models/app_user.dart';
import 'package:body_glow/widgets/member_picker_dialog.dart';
import 'package:body_glow/models/lesson_member.dart';
import 'package:body_glow/widgets/change_schedule_time_dialog.dart';

class WeeklyCalendarScreen extends StatefulWidget {
  const WeeklyCalendarScreen({super.key});

  @override
  State<WeeklyCalendarScreen> createState() =>
      _WeeklyCalendarScreenState();
}

class _WeeklyCalendarScreenState extends State<WeeklyCalendarScreen> {
  final WeeklyScheduleService weeklyScheduleService =
      WeeklyScheduleService();

  final List<String> days = [
    "Pzt",
    "Sal",
    "Çar",
    "Per",
    "Cum",
    "Cmt",
    "Paz",
  ];

  final int startHour = 9;
  final int endHour = 24;
  final double hourHeight = 60;
  final userService = UserService();

  @override
  void initState() {
    super.initState();

    if (!Platform.isWindows) {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    }
  }

  @override
  void dispose() {
    if (!Platform.isWindows) {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
      ]);
    }

    super.dispose();
  }

  void openAddLesson(int weekday) {
  showDialog(
    context: context,
    builder: (_) {
      return AddWeeklyScheduleDialog(
        weekday: weekday,
      );
    },
  );
}

Future<void> addMemberToSchedule(
  WeeklySchedule schedule,
) async {

  final currentUser =
      await userService.getCurrentUserOnce();

  if (currentUser == null) return;

  final users =
      await userService
          .streamTrainerMembers(
            currentUser.authUid,
          )
          .first;

  final selected =
      await showDialog<List<AppUser>>(
    context: context,
    builder: (_) {

      return MemberPickerDialog(
        members: users,
        alreadySelectedIds: schedule.members
            .map((e) => e.userId)
            .toList(),
      );

    },
  );

  if (selected == null) return;

  for (final user in selected) {

    final exists =
        schedule.members.any(
          (m) => m.userId == user.authUid,
        );

    if (exists) continue;

    await weeklyScheduleService.addMember(
      schedule.id,
      LessonMember(
        userId: user.authUid,
        firstName: user.firstName,
        lastName: user.lastName,
        phone: user.userPhone ?? "",
        isAttended: false,
      ),
    );
  }
}
  void openScheduleDetail(
    WeeklySchedule schedule,
  ) {
    showDialog(
      context: context,
      builder: (_) {
        return LessonDetailDialog(
          schedule: schedule,
        onCancelLesson: () async {

          await weeklyScheduleService.cancelTodayLesson(
            schedule.id,
          );

        },


       onChangeTime: () async {

  final result =
      await showDialog<Map<String,dynamic>>(
    context: context,
    builder: (_) {

      return ChangeScheduleTimeDialog(
        currentTime: schedule.startTime,
        currentDuration: schedule.duration,
      );

    },
  );


  if(result == null) return;


  try {

    await weeklyScheduleService.updateScheduleTime(
      scheduleId: schedule.id,
      weekday: schedule.weekday,
      startTime: result["time"],
      duration: result["duration"],
    );


  } catch(e){

    ScaffoldMessenger.of(context)
        .showSnackBar(
          SnackBar(
            content: Text(
              e.toString(),
            ),
          ),
        );

  }

},
     onAddMember: () async {

  final currentUser =
      await userService.getCurrentUserOnce();

  if (currentUser == null) return null;


  final users =
      await userService
          .streamTrainerMembers(currentUser.authUid)
          .first;


  final selected =
      await showDialog<List<AppUser>>(
    context: context,
    builder: (_) {
      return MemberPickerDialog(
        members: users,
        alreadySelectedIds: schedule.members
            .map((m) => m.userId)
            .toList(),
      );
    },
  );


  if (selected == null) return null;


  for (final user in selected) {

    final exists = schedule.members.any(
      (m) => m.userId == user.authUid,
    );

    if (exists) continue;


    await weeklyScheduleService.addMember(
      schedule.id,
      LessonMember(
        userId: user.authUid,
        firstName: user.firstName,
        lastName: user.lastName,
        phone: user.userPhone ?? "",
        isAttended: false,
      ),
    );
  }


  return selected.map((user) {
    return LessonMember(
      userId: user.authUid,
      firstName: user.firstName,
      lastName: user.lastName,
      phone: user.userPhone ?? "",
      isAttended: false,
    );
  }).toList();

},
          onRemoveMember: (userId) async {

            await weeklyScheduleService.removeMember(
              schedule.id,
              userId,
            );

   /*        if (mounted) {
              Navigator.pop(context);
            }*/
          },
          onDelete: () async {

          await weeklyScheduleService.deleteSchedule(
            schedule.id,
          );


          if (mounted) {
            Navigator.pop(context); // detay dialogunu kapatır
          }

        },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.beige,
      appBar: AppBar(
        backgroundColor: AppColors.brown,
        title: const Text("Haftalık Ders Programı"),
        centerTitle: true,
      ),
      body: StreamBuilder<List<WeeklySchedule>>(
        stream: weeklyScheduleService.streamWeeklySchedules(),
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final schedules = snapshot.data ?? [];

          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: 1100,
              child: Column(
                children: [
                  SizedBox(
                    height: 35,
                    child: Row(
                      children: [
                        const SizedBox(width: 65),
                        ...days.map(
                          (day) {
                            return Expanded(
                              child: Center(
                                child: Text(
                                  day,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  CalendarGrid(
                    days: days,
                    schedules: schedules,
                    startHour: startHour,
                    endHour: endHour,
                    hourHeight: hourHeight,
                    onScheduleTap: (schedule) {
                      openScheduleDetail(schedule);
                    },
                    onEmptyTap: (weekday) {
  openAddLesson(weekday);
},
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
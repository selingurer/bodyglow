import 'package:flutter/material.dart';
import 'package:body_glow/widgets/app_colors.dart';
import 'package:body_glow/models/app_user.dart';
import 'package:body_glow/models/lesson.dart';
import 'package:body_glow/models/lesson_member.dart';
import 'package:body_glow/widgets/lesson_card.dart';
import 'package:body_glow/widgets/action_button.dart';
import 'package:body_glow/widgets/empty_state.dart';
import 'package:body_glow/widgets/attendance_dialog.dart';
import 'package:body_glow/screens/trainer/Member/members_screen.dart';
import 'package:body_glow/services/lesson_service.dart';
import 'package:body_glow/services/weekly_schedule_service.dart';
import 'lesson/weekly_calendar_screen.dart';
import 'package:body_glow/screens/trainer/admin/package_request_screen.dart';

class TrainerHomeScreen extends StatefulWidget {
  final AppUser user;
  const TrainerHomeScreen({super.key, required this.user});

  @override
  State<TrainerHomeScreen> createState() => _TrainerHomeScreenState();
}

class _TrainerHomeScreenState extends State<TrainerHomeScreen> {
  final LessonService lessonService = LessonService();
  final WeeklyScheduleService weeklyScheduleService = WeeklyScheduleService();

  @override
  void initState() {
    super.initState();
    generateTodayLessons();
  }

  Future<void> generateTodayLessons() async {
    try {
      await weeklyScheduleService.generateTodayLessons();
    } catch (e) {
      debugPrint("Bugünkü ders oluşturma hatası: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = widget.user.role.name == "admin";

    return Scaffold(
      backgroundColor: AppColors.beige,
      appBar: AppBar(
        backgroundColor: AppColors.brown,
        title: Text("Hoş geldin ${widget.user.firstName}"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.lightBeige,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Bugünkü Program",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 6),
                  Text("Derslerini ve üyelerini buradan yönet"),
                ],
              ),
            ),
            const SizedBox(height: 15),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
              
                ActionButton(
                  icon: Icons.people,
                  title: "Üye Yönetimi",
                  color: Colors.blue,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const MembersScreen()),
                    );
                  },
                ),
                ActionButton(
                  icon: Icons.calendar_month,
                  title: "Ders Programı",
                  color: Colors.orange,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const WeeklyCalendarScreen()),
                    ).then((_) {
                      weeklyScheduleService.generateTodayLessons();
                    });
                  },
                ),
                ActionButton(
                  icon: Icons.accessibility_new,
                  title: "Vücut Ölçümleri",
                  color: Colors.purple,
                  onTap: () {},
                ),
                if (isAdmin)
                  ActionButton(
                    icon: Icons.request_page,
                    title: "Paket Talepleri",
                    color: Colors.red,
                    onTap: () {  Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const PackageRequestsScreen()),
                    );},
                  ),
              ],
            ),
            const SizedBox(height: 20),
            const Text(
              "Bugünkü Dersler",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: StreamBuilder<List<Lesson>>(
                stream: lessonService.streamTodayLessons(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final lessons = snapshot.data!;
                  if (lessons.isEmpty) return EmptyState();

                  return ListView.builder(
                    itemCount: lessons.length,
                    itemBuilder: (context, index) {
                      final lesson = lessons[index];
                      final isCompleted = lesson.status.name == "completed";

                      return LessonCard(
                        time: lesson.startTime,
                        title: lesson.title,
                        count: "${lesson.members.length} Üye",
                        members: lesson.members,
                        status: lesson.status,
                        onAttendance: isCompleted
                            ? null
                            : () async {
                                final updatedMembers =
                                    await showDialog<List<LessonMember>>(
                                  context: context,
                                  builder: (_) => AttendanceDialog(lesson: lesson),
                                );

                                if (updatedMembers == null) return;

                                await lessonService.completeLesson(
                                  lesson.id,
                                  updatedMembers,
                                );
                              },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
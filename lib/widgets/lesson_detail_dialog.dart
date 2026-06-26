import 'package:flutter/material.dart';
import 'package:body_glow/models/lesson_member.dart';
import 'package:body_glow/models/weekly_schedule.dart';

class LessonDetailDialog extends StatefulWidget {
  final WeeklySchedule schedule;
  final Future<List<LessonMember>?> Function() onAddMember;
  final Future<void> Function(String userId) onRemoveMember;
  final VoidCallback onDelete;
  final VoidCallback onCancelLesson;
  final VoidCallback onChangeTime;

  const LessonDetailDialog({
    super.key,
    required this.schedule,
    required this.onAddMember,
    required this.onRemoveMember,
    required this.onDelete,
    required this.onCancelLesson,
    required this.onChangeTime,
  });

  @override
  State<LessonDetailDialog> createState() =>
      _LessonDetailDialogState();
}

class _LessonDetailDialogState extends State<LessonDetailDialog> {
  late WeeklySchedule schedule;

  @override
  void initState() {
    super.initState();
    schedule = widget.schedule;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(schedule.type.name),
      content: SizedBox(
        width: 350,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Text(
              "${schedule.startTime} - ${schedule.duration} dk",
            ),

            const SizedBox(height: 15),

            Text(
              "Üyeler (${schedule.members.length})",
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            if (schedule.members.isEmpty)
              const Text(
                "Bu derse kayıtlı üye yok.",
              )
            else
              SizedBox(
                height: 220,
                child: ListView.builder(
                  itemCount: schedule.members.length,
                  itemBuilder: (context, index) {
                    final member = schedule.members[index];

                    return ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.person),
                      title: Text(
                        "${member.firstName} ${member.lastName}",
                      ),
                      subtitle: Text(member.phone),
                      trailing: IconButton(
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                        ),
                        onPressed: () async {
                          final confirm =
                              await showDialog<bool>(
                            context: context,
                            builder: (_) => AlertDialog(
                              title: const Text("Üyeyi Sil"),
                              content: Text(
                                "${member.firstName} ${member.lastName} dersten çıkarılsın mı?",
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(context, false),
                                  child: const Text("Vazgeç"),
                                ),
                                ElevatedButton(
                                  onPressed: () =>
                                      Navigator.pop(context, true),
                                  child: const Text("Sil"),
                                ),
                              ],
                            ),
                          );

                          if (confirm == true) {
                            await widget.onRemoveMember(
                              member.userId,
                            );

                            setState(() {
                              schedule.members.removeWhere(
                                (m) => m.userId == member.userId,
                              );
                            });
                          }
                        },
                      ),
                    );
                  },
                ),
              ),

            const SizedBox(height: 15),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () async {
                  final members =
                      await widget.onAddMember();

                  if (members == null) return;

                  setState(() {
                    schedule.members.clear();
                    schedule.members.addAll(members);
                  });
                },
                icon: const Icon(Icons.person_add),
                label: const Text("Üye Ekle"),
              ),
            ),

            const SizedBox(height: 8),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: widget.onChangeTime,
                icon: const Icon(Icons.schedule),
                label: const Text(
                  "Ders Saatini Değiştir",
                ),
              ),
            ),

            const SizedBox(height: 8),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                ),
                onPressed: () async {
                  final confirm =
                      await showDialog<bool>(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text(
                        "Bu Haftayı İptal Et",
                      ),
                      content: const Text(
                        "Sadece bu haftaki ders iptal edilecek.",
                      ),
                      actions: [
                        TextButton(
                          onPressed: () =>
                              Navigator.pop(context, false),
                          child: const Text("Vazgeç"),
                        ),
                        ElevatedButton(
                          onPressed: () =>
                              Navigator.pop(context, true),
                          child: const Text("İptal Et"),
                        ),
                      ],
                    ),
                  );

                  if (confirm == true) {
                    widget.onCancelLesson();
                    Navigator.pop(context);
                  }
                },
                icon: const Icon(Icons.block),
                label: const Text(
                  "Bu Haftayı İptal Et",
                ),
              ),
            ),

            const SizedBox(height: 8),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                ),
                onPressed: () async {
                  final confirm =
                      await showDialog<bool>(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text(
                        "Dersi Kalıcı Sil",
                      ),
                      content: const Text(
                        "Bu ders haftalık programdan tamamen silinecek.",
                      ),
                      actions: [
                        TextButton(
                          onPressed: () =>
                              Navigator.pop(context, false),
                          child: const Text("Vazgeç"),
                        ),
                        ElevatedButton(
                          onPressed: () =>
                              Navigator.pop(context, true),
                          child: const Text("Sil"),
                        ),
                      ],
                    ),
                  );

                  if (confirm == true) {
                    widget.onDelete();
                    Navigator.pop(context);
                  }
                },
                icon: const Icon(
                  Icons.delete_forever,
                ),
                label: const Text(
                  "Dersi Kalıcı Sil",
                ),
              ),
            ),

            const SizedBox(height: 8),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text("Kapat"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
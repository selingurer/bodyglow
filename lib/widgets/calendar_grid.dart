import 'package:flutter/material.dart';
import 'package:body_glow/models/weekly_schedule.dart';
import 'package:body_glow/widgets/app_colors.dart';

class CalendarGrid extends StatelessWidget {
  final List<String> days;
  final List<WeeklySchedule> schedules;
  final int startHour;
  final int endHour;
  final double hourHeight;
  final Function(WeeklySchedule schedule) onScheduleTap;
  final Function(int weekday) onEmptyTap;

  const CalendarGrid({
    super.key,
    required this.days,
    required this.schedules,
    required this.startHour,
    required this.endHour,
    required this.hourHeight,
    required this.onScheduleTap,
    required this.onEmptyTap,
  });

  double getScheduleTop(String startTime) {
    final parts = startTime.split(":");
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);

    final totalMinutes =
        ((hour - startHour) * 60) + minute;

    return totalMinutes / 60 * hourHeight;
  }

  bool isSameDay(WeeklySchedule schedule, int weekday) {
    return schedule.weekday == weekday;
  }

  @override
  Widget build(BuildContext context) {
    final totalHeight =
        (endHour - startHour) * hourHeight;

    return SizedBox(
      height: totalHeight,
      child: Row(
        children: [
          SizedBox(
            width: 65,
            child: Column(
              children: List.generate(
                endHour - startHour,
                (index) {
                  return SizedBox(
                    height: hourHeight,
                    child: Center(
                      child: Text(
                        "${startHour + index}:00",
                        style: const TextStyle(
                          fontSize: 12,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          Expanded(
            child: Row(
              children: List.generate(
                days.length,
                (index) {
                  final day = days[index];
                  final weekday = index + 1;

                  return Expanded(
                    child: GestureDetector(
                      onTap: () {
                        onEmptyTap(weekday);
                      },
                      child: Container(
                        height: totalHeight,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(
                            color: Colors.grey.shade300,
                          ),
                        ),
                        child: Stack(
                          children: [
                            ...List.generate(
                              endHour - startHour,
                              (index) {
                                return Positioned(
                                  top: index * hourHeight,
                                  left: 0,
                                  right: 0,
                                  child: Container(
                                    height: 1,
                                    color: Colors.grey.shade200,
                                  ),
                                );
                              },
                            ),

                            ...schedules
                                .where(
                                  (schedule) =>
                                      isSameDay(
                                        schedule,
                                        weekday,
                                      ),
                                )
                                .map(
                              (schedule) {
                                return Positioned(
                                  top: getScheduleTop(
                                    schedule.startTime,
                                  ),
                                  left: 4,
                                  right: 4,
                                  child: GestureDetector(
                                    onTap: () {
                                      onScheduleTap(schedule);
                                    },
                                    child: Container(
                                      height:
                                          schedule.duration /
                                              60 *
                                              hourHeight,
                                      padding:
                                          const EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                        color:
                                            AppColors.brown,
                                        borderRadius:
                                            BorderRadius.circular(10),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            schedule.type.name,
                                            maxLines: 1,
                                            overflow:
                                                TextOverflow.ellipsis,
                                            style:
                                                const TextStyle(
                                              color:
                                                  Colors.white,
                                              fontWeight:
                                                  FontWeight.bold,
                                              fontSize: 12,
                                            ),
                                          ),
                                          Text(
                                            schedule.startTime,
                                            style:
                                                const TextStyle(
                                              color:
                                                  Colors.white70,
                                              fontSize: 10,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
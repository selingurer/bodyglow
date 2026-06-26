import 'package:flutter/material.dart';
import 'package:body_glow/services/weekly_schedule_service.dart';
import 'package:body_glow/models/lesson_type.dart';

class AddWeeklyScheduleDialog extends StatefulWidget {
  final int weekday;

  const AddWeeklyScheduleDialog({
    super.key,
    required this.weekday,
  });

  @override
  State<AddWeeklyScheduleDialog> createState() =>
      _AddWeeklyScheduleDialogState();
}

class _AddWeeklyScheduleDialogState
    extends State<AddWeeklyScheduleDialog> {

  final WeeklyScheduleService service =
      WeeklyScheduleService();

  final timeController = TextEditingController();

  LessonType selectedType =
      LessonType.reformerPilates;

  int duration = 60;

  bool loading = false;


  Future<void> save() async {

    if (timeController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Saat giriniz"),
        ),
      );
      return;
    }

    setState(() {
      loading = true;
    });


    try {

      await service.createWeeklySchedule(
        title: selectedType.name,
        weekday: widget.weekday,
        startTime: timeController.text.trim(),
        duration: duration,
      );


      if (mounted) {
        Navigator.pop(context);
      }


    } catch (e) {

      if (mounted) {

        setState(() {
          loading = false;
        });


        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              e.toString().replaceAll(
                "Exception:",
                "",
              ),
            ),
          ),
        );
      }
    }
  }



  @override
  void dispose() {

    timeController.dispose();

    super.dispose();
  }



  @override
  Widget build(BuildContext context) {

    return AlertDialog(

      title: const Text(
        "Ders Ekle",
      ),


      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [

          DropdownButtonFormField<LessonType>(

            value: selectedType,

            decoration: const InputDecoration(
              labelText: "Ders Türü",
            ),


            items: LessonType.values.map((type) {

              return DropdownMenuItem(
                value: type,
                child: Text(type.name),
              );

            }).toList(),


            onChanged: (value) {

              if (value == null) return;

              setState(() {
                selectedType = value;
              });

            },
          ),


          const SizedBox(height: 10),


          TextField(

            controller: timeController,

            keyboardType:
                TextInputType.datetime,

            decoration: const InputDecoration(
              labelText: "Saat (09:00)",
              hintText: "Örn: 18:30",
            ),
          ),


          const SizedBox(height: 10),


          DropdownButtonFormField<int>(

            value: duration,

            decoration: const InputDecoration(
              labelText: "Süre",
            ),


            items: const [

              DropdownMenuItem(
                value: 30,
                child: Text("30 dk"),
              ),

              DropdownMenuItem(
                value: 45,
                child: Text("45 dk"),
              ),

              DropdownMenuItem(
                value: 60,
                child: Text("60 dk"),
              ),

              DropdownMenuItem(
                value: 90,
                child: Text("90 dk"),
              ),

            ],


            onChanged: (value) {

              if (value == null) return;

              setState(() {
                duration = value;
              });

            },
          ),

        ],
      ),


      actions: [

        TextButton(
          onPressed: loading
              ? null
              : () {
                  Navigator.pop(context);
                },
          child: const Text("İptal"),
        ),


        ElevatedButton(

          onPressed:
              loading ? null : save,

          child: loading

              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                  ),
                )

              : const Text("Kaydet"),
        ),

      ],
    );
  }
}
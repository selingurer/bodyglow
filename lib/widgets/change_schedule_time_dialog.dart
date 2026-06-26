import 'package:flutter/material.dart';

class ChangeScheduleTimeDialog extends StatefulWidget {
  final String currentTime;
  final int currentDuration;

  const ChangeScheduleTimeDialog({
    super.key,
    required this.currentTime,
    required this.currentDuration,
  });

  @override
  State<ChangeScheduleTimeDialog> createState() =>
      _ChangeScheduleTimeDialogState();
}

class _ChangeScheduleTimeDialogState
    extends State<ChangeScheduleTimeDialog> {

  late TextEditingController timeController;
  late int duration;

  @override
  void initState() {
    super.initState();

    timeController = TextEditingController(
      text: widget.currentTime,
    );

    duration = widget.currentDuration;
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
        "Ders Saatini Değiştir",
      ),

      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [

          TextField(
            controller: timeController,
            decoration: const InputDecoration(
              labelText: "Başlangıç Saati",
              hintText: "09:00",
            ),
          ),

          const SizedBox(height: 15),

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
          onPressed: () {
            Navigator.pop(context);
          },
          child: const Text(
            "Vazgeç",
          ),
        ),

        ElevatedButton(
          onPressed: () {

            if (timeController.text.isEmpty) {
              return;
            }

            Navigator.pop(
              context,
              {
                "time": timeController.text,
                "duration": duration,
              },
            );
          },

          child: const Text(
            "Kaydet",
          ),
        ),
      ],
    );
  }
}
import 'package:flutter/material.dart';
import 'package:body_glow/models/app_user.dart';

class MemberPickerDialog extends StatefulWidget {
  final List<AppUser> members;
  final List<String> alreadySelectedIds;

  const MemberPickerDialog({
    super.key,
    required this.members,
    required this.alreadySelectedIds,
  });

  @override
  State<MemberPickerDialog> createState() =>
      _MemberPickerDialogState();
}

class _MemberPickerDialogState
    extends State<MemberPickerDialog> {
  String search = "";
  late List<AppUser> selected;

  @override
  void initState() {
    super.initState();

    selected = widget.members.where((user) {
      return widget.alreadySelectedIds.contains(
        user.authUid,
      );
    }).toList();
  }

  bool isSelected(AppUser user) {
    return selected.any(
      (x) => x.authUid == user.authUid,
    );
  }

  void toggle(AppUser user) {
    setState(() {
      if (isSelected(user)) {
        selected.removeWhere(
          (x) => x.authUid == user.authUid,
        );
      } else {
        selected.add(user);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final filtered = widget.members.where((user) {
      final fullName =
          "${user.firstName} ${user.lastName}"
              .toLowerCase();

      return fullName.contains(
        search.toLowerCase(),
      );
    }).toList();

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: SizedBox(
        width: 400,
        height: 500,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const Text(
                "Üye Seç",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              TextField(
                decoration: const InputDecoration(
                  hintText: "İsim ara...",
                  prefixIcon: Icon(Icons.search),
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) {
                  setState(() {
                    search = value;
                  });
                },
              ),

              const SizedBox(height: 12),

              Expanded(
                child: ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final user = filtered[index];

                    return ListTile(
                      title: Text(
                        "${user.firstName} ${user.lastName}",
                      ),
                      subtitle: Text(
                        user.userPhone ?? "",
                      ),
                      trailing: Icon(
                        isSelected(user)
                            ? Icons.check_circle
                            : Icons.circle_outlined,
                        color: isSelected(user)
                            ? Colors.green
                            : Colors.grey,
                      ),
                      onTap: () {
                        toggle(user);
                      },
                    );
                  },
                ),
              ),

              const SizedBox(height: 10),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: const Text("İptal"),
                    ),
                  ),

                  const SizedBox(width: 10),

                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(
                          context,
                          selected,
                        );
                      },
                      child: const Text("Seç"),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
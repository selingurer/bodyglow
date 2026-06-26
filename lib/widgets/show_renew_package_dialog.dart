import 'package:flutter/material.dart';
import 'package:body_glow/services/package_request_service.dart';

Future<void> renewPackage({
  required String userId,
  required int sessions,
}) async {

  await PackageRequestService().createRequest(
  userId: userId,
  sessions: sessions,
);
}

void showRenewPackageDialog(BuildContext context, String userId) {
  int selected = 8;

  showDialog(
    context: context,
    builder: (_) {
      return StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text("Paket Yenile"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButton<int>(
                  value: selected,
                  items: const [
                    DropdownMenuItem(value: 8, child: Text("8 Seans")),
                    DropdownMenuItem(value: 12, child: Text("12 Seans")),
                  ],
                  onChanged: (v) {
                    if (v == null) return;
                    setState(() => selected = v);
                  },
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("İptal"),
              ),
              ElevatedButton(
                onPressed: () async {
                  await renewPackage(
                    userId: userId,
                    sessions: selected,
                  );
                  Navigator.pop(context);
                },
                child: const Text("Yenile"),
              ),
            ],
          );
        },
      );
    },
  );
}
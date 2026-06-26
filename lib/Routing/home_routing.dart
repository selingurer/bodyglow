import 'package:flutter/material.dart';

import 'package:body_glow/models/app_user.dart';
import 'package:body_glow/models/user_role.dart';

import 'package:body_glow/screens/member/member_home_screen.dart';
import 'package:body_glow/screens/trainer/trainer_home_screen.dart';

class HomeRouter extends StatelessWidget {
  final AppUser user;

  const HomeRouter({
    super.key,
    required this.user,
  });

  @override
  Widget build(BuildContext context) {
    switch (user.role) {
      case UserRole.member:
        return MemberHomeScreen(user: user);
case UserRole.admin:
        return TrainerHomeScreen(user: user);
      case UserRole.trainer:
        return TrainerHomeScreen(user: user);
    }
  }
}
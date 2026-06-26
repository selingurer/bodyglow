enum UserRole {
  member(0),
  trainer(1),
  admin(2);

  final int value;
  const UserRole(this.value);

  static UserRole fromInt(int value) {
  switch (value) {
    case 1:
      return UserRole.trainer;
      case 2:
      return UserRole.admin;
     default:
      return UserRole.member;
  }
}
}
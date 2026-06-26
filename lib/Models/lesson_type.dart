enum LessonType {
  reformerPilates,
  matPilates,
  yoga,
  hamilePilates,
  personalTraining,
}

extension LessonTypeExtension on LessonType {
  String get name {
    switch (this) {
      case LessonType.reformerPilates:
        return "Reformer Pilates";

      case LessonType.matPilates:
        return "Mat Pilates";

      case LessonType.yoga:
        return "Yoga";

      case LessonType.hamilePilates:
        return "Hamile Pilates";

      case LessonType.personalTraining:
        return "Personal Training";
    }
  }
}
import 'dart:async';
import 'package:body_glow/services/lesson_service.dart';
import 'package:body_glow/models/lesson.dart';

class TrainerHomeController {
  final LessonService _service = LessonService();

  final StreamController<List<Lesson>> _controller =
      StreamController.broadcast();

  Stream<List<Lesson>> get stream => _controller.stream;

  late final StreamSubscription _sub;

  void init() {
    _sub = _service.streamTrainerLessons().listen((lessons) {
      _controller.add(lessons);
    });
  }

  void dispose() {
    _sub.cancel();
    _controller.close();
  }
}
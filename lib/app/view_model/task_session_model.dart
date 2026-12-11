import 'package:timer/app/entities/task_session.dart';

class TaskSessionModel {
  TaskSessionModel({required this.id, required this.start, this.end});

  final int id;
  final DateTime start;
  final DateTime? end;

  bool get running => end == null;

  /// Segundos da sessão (0 enquanto roda).
  int get seconds => end == null ? 0 : end!.difference(start).inSeconds;

  factory TaskSessionModel.fromEntity(TaskSession s) =>
      TaskSessionModel(id: s.id, start: s.start, end: s.end);
}

import 'package:timer/app/entities/task_session.dart';

class TaskSessionModel {
  TaskSessionModel({required this.id, required this.start, this.end});

  final int id;
  final DateTime start;
  final DateTime? end;

  bool get running => end == null;

  /// Minutos da sessão; minuto iniciado conta como inteiro.
  int get minutes =>
      end == null ? 0 : (end!.difference(start).inSeconds / 60).ceil();

  factory TaskSessionModel.fromEntity(TaskSession s) =>
      TaskSessionModel(id: s.id, start: s.start, end: s.end);
}

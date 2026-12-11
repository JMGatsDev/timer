import 'package:isar_community/isar.dart';
import 'package:timer/app/entities/project_task.dart';
import 'package:timer/app/view_model/task_session_model.dart';

class ProjectTaskModel {
  Id? id;
  String name;
  // total em minutos (sessões encerradas + minutos antigos)
  int duration;
  // início da sessão em andamento (null = parado)
  DateTime? startedAt;
  List<TaskSessionModel> sessions;
  bool done;
  String? note;
  List<String> tags;
  ProjectTaskModel({
    this.id,
    required this.name,
    required this.duration,
    this.startedAt,
    this.sessions = const [],
    this.done = false,
    this.note,
    this.tags = const [],
  });

  factory ProjectTaskModel.fromEntity(ProjectTask task) {
    task.sessions.loadSync();
    final sessions = task.sessions.map(TaskSessionModel.fromEntity).toList()
      ..sort((a, b) => b.start.compareTo(a.start));
    final running = sessions.where((s) => s.running).firstOrNull;
    return ProjectTaskModel(
      id: task.id,
      name: task.name,
      // soma os segundos e só depois converte: segundos soltos não viram minuto
      duration: task.duration +
          sessions.fold(0, (total, s) => total + s.seconds) ~/ 60,
      startedAt: running?.start,
      sessions: sessions,
      done: task.done,
      note: task.note,
      tags: task.tags ?? const [],
    );
  }
}

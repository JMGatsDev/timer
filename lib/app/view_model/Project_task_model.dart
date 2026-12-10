import 'package:isar_community/isar.dart';
import 'package:timer/app/entities/project_task.dart';

class ProjectTaskModel {
  Id? id;
  String name;
  // duração em minutos
  int duration;
  DateTime? startedAt;
  ProjectTaskModel({
    this.id,
    required this.name,
    required this.duration,
    this.startedAt,
  });

  factory ProjectTaskModel.fromEntity(ProjectTask task) {
    return ProjectTaskModel(
        id: task.id,
        name: task.name,
        duration: task.duration,
        startedAt: task.startedAt);
  }
}

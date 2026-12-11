import 'package:isar_community/isar.dart';
import 'package:timer/app/entities/project.dart';
import 'package:timer/app/entities/project_status.dart';
import 'package:timer/app/view_model/project_task_model.dart';

class ProjectModel {
  ProjectModel({
    this.id = Isar.autoIncrement,
    required this.name,
    required this.estimate,
    required this.status,
    required this.tasks,
    required this.userId,
    this.hourlyRate,
  });
  final int? id;
  final String name;
  final int estimate;
  final ProjectStatus status;
  final String userId;
  final double? hourlyRate;

  final List<ProjectTaskModel> tasks;

  factory ProjectModel.fromEntity(Project project) {
    project.tasks.loadSync();
    return ProjectModel(
        name: project.name,
        estimate: project.estimate,
        status: project.status,
        tasks: project.tasks.map(ProjectTaskModel.fromEntity).toList(),
        userId: project.userId,
        hourlyRate: project.hourlyRate,
        id: project.id);
  }
}

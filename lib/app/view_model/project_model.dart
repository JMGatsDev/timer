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
    this.client,
    this.description,
    this.color,
    this.deadline,
  });
  final int? id;
  final String name;
  final int estimate;
  final ProjectStatus status;
  final String userId;
  final double? hourlyRate;
  final String? client;
  final String? description;
  final int? color;
  final DateTime? deadline;

  /// Dias até o prazo (negativo = vencido); null sem prazo.
  int? get daysToDeadline {
    final d = deadline;
    if (d == null) return null;
    final now = DateTime.now();
    return DateTime(d.year, d.month, d.day)
        .difference(DateTime(now.year, now.month, now.day))
        .inDays;
  }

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
        client: project.client,
        description: project.description,
        color: project.color,
        deadline: project.deadline,
        id: project.id);
  }
}

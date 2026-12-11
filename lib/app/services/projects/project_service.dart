import 'package:timer/app/entities/project_status.dart';
import 'package:timer/app/view_model/project_model.dart';
import 'package:timer/app/view_model/project_task_model.dart';

abstract interface class ProjectService {
  Future<void> register(ProjectModel projectModel);
  Future<List<ProjectModel>> findByStatus(ProjectStatus status);
  Future<ProjectModel> findById(int projectId);
  Future<void> update(ProjectModel projectModel);
  Future<void> delete(int projectId);

  Future<ProjectModel> addTask(int projectId, ProjectTaskModel task);
  Future<void> updateTask(
      int taskId, String name, String? note, List<String> tags);
  Future<void> setTaskDone(int taskId, bool done);
  Future<void> deleteTask(int taskId);
  Future<void> startTask(int taskId);
  Future<void> stopTask(int taskId);
  Future<void> addSession(int taskId, DateTime start, DateTime end);
  Future<void> deleteSession(int sessionId);

  Future<void> finish(int projectId);
  Future<void> reopen(int projectId);
  Future<void> pause(int projectId);

  /// Reagenda (ou cancela) os avisos de prazo de todos os projetos.
  Future<void> syncDeadlines();
}

import 'package:timer/app/entities/project.dart';
import 'package:timer/app/entities/project_status.dart';
import 'package:timer/app/entities/project_task.dart';
import 'package:timer/app/entities/task_session.dart';

abstract interface class ProjectRepository {
  Future<void> register(Project project);
  Future<List<Project>> findByStatus(ProjectStatus status, String userId);
  Future<Project> findById(int projectId);
  Future<void> update(
      int projectId, String name, int estimate, double? hourlyRate);
  Future<void> delete(int projectId);

  Future<Project> addTask(int projectId, ProjectTask task);
  Future<ProjectTask> findTaskById(int taskId);
  Future<void> saveTask(ProjectTask task);
  Future<void> deleteTask(int taskId);

  Future<void> addSession(int taskId, TaskSession session);
  Future<TaskSession?> findRunningSession(int taskId);
  Future<void> saveSession(TaskSession session);
  Future<void> deleteSession(int sessionId);

  Future<void> finish(int projectId);
  Future<void> reopen(int projectId);
}

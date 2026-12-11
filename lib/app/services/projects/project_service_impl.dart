import 'package:firebase_auth/firebase_auth.dart';
import 'package:timer/app/core/notifications/timer_notification.dart';
import 'package:timer/app/core/settings/app_settings.dart';
import 'package:timer/app/entities/project.dart';
import 'package:timer/app/entities/project_status.dart';
import 'package:timer/app/entities/project_task.dart';
import 'package:timer/app/entities/task_session.dart';
import 'package:timer/app/repositories/projects/project_repository.dart';
import 'package:timer/app/view_model/project_model.dart';

import '../../view_model/project_task_model.dart';
import './project_service.dart';

class ProjectServiceImpl implements ProjectService {
  ProjectServiceImpl({
    required ProjectRepository projectRepository,
    required TimerNotification timerNotification,
    required AppSettings settings,
  })  : _projectRepository = projectRepository,
        _timerNotification = timerNotification,
        _settings = settings;

  final AppSettings _settings;

  /// Agenda o aviso de prazo só para projeto em andamento com prazo; senão cancela.
  Future<void> _syncDeadline(ProjectModel p) async {
    final deadline = p.deadline;
    if (deadline != null &&
        p.status == ProjectStatus.emAndamento &&
        await _settings.deadlineAlerts) {
      await _timerNotification.scheduleDeadline(p.id!, p.name, deadline);
    } else {
      await _timerNotification.cancelDeadline(p.id!);
    }
  }

  Future<void> _syncDeadlineById(int projectId) async =>
      _syncDeadline(await findById(projectId));

  @override
  Future<void> syncDeadlines() async {
    for (final status in ProjectStatus.values) {
      for (final p in await findByStatus(status)) {
        await _syncDeadline(p);
      }
    }
  }

  final ProjectRepository _projectRepository;
  final TimerNotification _timerNotification;

  @override
  Future<void> register(ProjectModel projectModel) async {
    final project = _toEntity(projectModel);
    await _projectRepository.register(project);
    await _syncDeadlineById(project.id);
  }

  Project _toEntity(ProjectModel m) => Project()
    ..id = m.id!
    ..name = m.name
    ..status = m.status
    ..estimate = m.estimate
    ..hourlyRate = m.hourlyRate
    ..client = m.client
    ..description = m.description
    ..color = m.color
    ..deadline = m.deadline
    ..userId = m.userId;

  @override
  Future<List<ProjectModel>> findByStatus(ProjectStatus status) async {
    final userId = FirebaseAuth.instance.currentUser?.uid ?? '';
    final projects = await _projectRepository.findByStatus(status, userId);
    return projects.map(ProjectModel.fromEntity).toList();
  }

  @override
  Future<ProjectModel> findById(int projectId) async {
    final project = await _projectRepository.findById(projectId);
    return ProjectModel.fromEntity(project);
  }

  @override
  Future<ProjectModel> addTask(int projectId, ProjectTaskModel task) async {
    final projectTask = ProjectTask()
      ..name = task.name
      ..duration = 0
      ..note = task.note
      ..tags = task.tags;

    final project = await _projectRepository.addTask(projectId, projectTask);
    // tempo informado no cadastro vira uma sessão que termina agora
    if (task.duration > 0) {
      final end = DateTime.now();
      await addSession(
          projectTask.id, end.subtract(Duration(minutes: task.duration)), end);
    }

    return ProjectModel.fromEntity(project);
  }

  @override
  Future<void> finish(int projectId) async {
    // projeto finalizado esconde o botão de parar: encerra os cronômetros antes
    await _stopRunning(projectId);
    await _projectRepository.finish(projectId);
    await _syncDeadlineById(projectId);
  }

  @override
  Future<void> reopen(int projectId) async {
    await _projectRepository.reopen(projectId);
    await _syncDeadlineById(projectId);
  }

  @override
  Future<void> update(ProjectModel projectModel) async {
    await _projectRepository.update(_toEntity(projectModel));
    await _syncDeadlineById(projectModel.id!);
  }

  @override
  Future<void> pause(int projectId) async {
    // pausado também esconde o botão de parar
    await _stopRunning(projectId);
    await _projectRepository.pause(projectId);
    await _syncDeadlineById(projectId);
  }

  Future<void> _stopRunning(int projectId) async {
    final project = await findById(projectId);
    for (final task in project.tasks) {
      if (task.startedAt != null) await stopTask(task.id!);
    }
  }

  @override
  Future<void> delete(int projectId) async {
    final project = await findById(projectId);
    for (final task in project.tasks) {
      await _timerNotification.cancel(task.id!);
    }
    await _timerNotification.cancelDeadline(projectId);
    await _projectRepository.delete(projectId);
  }

  @override
  Future<void> updateTask(
      int taskId, String name, String? note, List<String> tags) async {
    final task = await _projectRepository.findTaskById(taskId);
    task
      ..name = name
      ..note = note
      ..tags = tags;
    await _projectRepository.saveTask(task);
  }

  @override
  Future<void> setTaskDone(int taskId, bool done) async {
    // task concluída não tem cronômetro: para antes
    if (done) await stopTask(taskId);
    final task = await _projectRepository.findTaskById(taskId);
    task.done = done;
    await _projectRepository.saveTask(task);
  }

  @override
  Future<void> deleteTask(int taskId) async {
    await _timerNotification.cancel(taskId);
    await _projectRepository.deleteTask(taskId);
  }

  @override
  Future<void> startTask(int taskId) async {
    if (await _projectRepository.findRunningSession(taskId) != null) return;
    final session = TaskSession()..start = DateTime.now();
    await _projectRepository.addSession(taskId, session);
    final task = await _projectRepository.findTaskById(taskId);
    await _timerNotification.show(taskId, task.name, session.start);
  }

  @override
  Future<void> stopTask(int taskId) async {
    await _timerNotification.cancel(taskId);
    final session = await _projectRepository.findRunningSession(taskId);
    if (session == null) return;
    session.end = DateTime.now();
    await _projectRepository.saveSession(session);
  }

  @override
  Future<void> addSession(int taskId, DateTime start, DateTime end) =>
      _projectRepository.addSession(
          taskId,
          TaskSession()
            ..start = start
            ..end = end);

  @override
  Future<void> deleteSession(int sessionId) =>
      _projectRepository.deleteSession(sessionId);
}

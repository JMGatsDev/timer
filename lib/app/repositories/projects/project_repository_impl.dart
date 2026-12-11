import 'dart:developer';

import 'package:timer/app/core/database/database.dart';
import 'package:timer/app/core/exceptions/failure.dart';
import 'package:timer/app/entities/project.dart';
import 'package:isar_community/isar.dart';
import 'package:timer/app/entities/project_status.dart';
import 'package:timer/app/entities/project_task.dart';
import 'package:timer/app/entities/task_session.dart';
import './project_repository.dart';

class ProjectRepositoryImpl implements ProjectRepository {
  ProjectRepositoryImpl({required Database dataBase}) : _dataBase = dataBase;

  final Database _dataBase;

  @override
  Future<void> register(Project project) async {
    try {
      final connection = await _dataBase.openConnection();
      await connection.writeTxn(
        () {
          return connection.projects.put(project);
        },
      );
    } on IsarError catch (e, s) {
      log('Error ao cadastrar Projeto', error: e, stackTrace: s);
      throw Failure(message: 'Error ao cadastrar Projeto');
    }
  }

  @override
  Future<List<Project>> findByStatus(
      ProjectStatus status, String userId) async {
    final connection = await _dataBase.openConnection();
    final projects = await connection.projects
        .filter()
        .statusEqualTo(status)
        .userIdEqualTo(userId)
        .findAll();

    return projects;
  }

  @override
  Future<Project> addTask(int projectId, ProjectTask task) async {
    final connection = await _dataBase.openConnection();
    final project = await findById(projectId);
    await connection.writeTxn(
      () async {
        await connection.projectTasks.put(task);
        project.tasks.add(task);
        return project.tasks.save();
      },
    );

    return project;
  }

  @override
  Future<Project> findById(int projectId) async {
    final connection = await _dataBase.openConnection();
    final project = await connection.projects.get(projectId);
    if (project == null) {
      throw Failure(message: 'Projeto não encontrado');
    }
    return project;
  }

  @override
  Future<void> finish(int projectId) =>
      _setStatus(projectId, ProjectStatus.finalizado);

  @override
  Future<void> reopen(int projectId) =>
      _setStatus(projectId, ProjectStatus.emAndamento);

  @override
  Future<void> pause(int projectId) =>
      _setStatus(projectId, ProjectStatus.pausado);

  Future<void> _setStatus(int projectId, ProjectStatus status) async {
    try {
      final connection = await _dataBase.openConnection();
      final project = await findById(projectId);
      project.status = status;
      await connection.writeTxn(() => connection.projects.put(project));
    } on IsarError catch (e, s) {
      log(e.message, error: e, stackTrace: s);
      throw Failure(message: 'Erro ao alterar status do projeto');
    }
  }

  @override
  Future<void> update(Project data) async {
    final connection = await _dataBase.openConnection();
    final project = await findById(data.id);
    project
      ..name = data.name
      ..estimate = data.estimate
      ..hourlyRate = data.hourlyRate
      ..client = data.client
      ..description = data.description
      ..color = data.color
      ..deadline = data.deadline;
    await connection.writeTxn(() => connection.projects.put(project));
  }

  @override
  Future<void> delete(int projectId) async {
    final connection = await _dataBase.openConnection();
    final project = await findById(projectId);
    await project.tasks.load();
    final taskIds = project.tasks.map((t) => t.id).toList();
    final sessionIds = <int>[];
    for (final task in project.tasks) {
      await task.sessions.load();
      sessionIds.addAll(task.sessions.map((s) => s.id));
    }
    await connection.writeTxn(() async {
      await connection.taskSessions.deleteAll(sessionIds);
      await connection.projectTasks.deleteAll(taskIds);
      await connection.projects.delete(projectId);
    });
  }

  @override
  Future<ProjectTask> findTaskById(int taskId) async {
    final connection = await _dataBase.openConnection();
    final task = await connection.projectTasks.get(taskId);
    if (task == null) {
      throw Failure(message: 'Task não encontrada');
    }
    return task;
  }

  @override
  Future<void> saveTask(ProjectTask task) async {
    final connection = await _dataBase.openConnection();
    await connection.writeTxn(() => connection.projectTasks.put(task));
  }

  @override
  Future<void> deleteTask(int taskId) async {
    final connection = await _dataBase.openConnection();
    final task = await findTaskById(taskId);
    await task.sessions.load();
    final sessionIds = task.sessions.map((s) => s.id).toList();
    await connection.writeTxn(() async {
      await connection.taskSessions.deleteAll(sessionIds);
      await connection.projectTasks.delete(taskId);
    });
  }

  @override
  Future<void> addSession(int taskId, TaskSession session) async {
    final connection = await _dataBase.openConnection();
    final task = await findTaskById(taskId);
    await connection.writeTxn(() async {
      await connection.taskSessions.put(session);
      task.sessions.add(session);
      await task.sessions.save();
    });
  }

  @override
  Future<TaskSession?> findRunningSession(int taskId) async {
    final task = await findTaskById(taskId);
    await task.sessions.load();
    return task.sessions.where((s) => s.end == null).firstOrNull;
  }

  @override
  Future<void> saveSession(TaskSession session) async {
    final connection = await _dataBase.openConnection();
    await connection.writeTxn(() => connection.taskSessions.put(session));
  }

  @override
  Future<void> deleteSession(int sessionId) async {
    final connection = await _dataBase.openConnection();
    await connection.writeTxn(() => connection.taskSessions.delete(sessionId));
  }
}

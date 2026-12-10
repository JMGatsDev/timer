import 'package:firebase_auth/firebase_auth.dart';
import 'package:timer/app/entities/project.dart';
import 'package:timer/app/entities/project_status.dart';
import 'package:timer/app/entities/project_task.dart';
import 'package:timer/app/repositories/projects/project_repository.dart';
import 'package:timer/app/view_model/project_model.dart';

import '../../view_model/project_task_model.dart';
import './project_service.dart';

class ProjectServiceImpl implements ProjectService {
  ProjectServiceImpl({
    required ProjectRepository projectRepository,
  }) : _projectRepository = projectRepository;

  final ProjectRepository _projectRepository;

  @override
  Future<void> register(ProjectModel projectModel) async {
    final project = Project()
      ..id = projectModel.id!
      ..name = projectModel.name
      ..status = projectModel.status
      ..estimate = projectModel.estimate
      ..userId = projectModel.userId;
    await _projectRepository.register(project);
  }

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
      ..duration = task.duration;

    final project = await _projectRepository.addTask(projectId, projectTask);

    return ProjectModel.fromEntity(project);
  }

  @override
  Future<void> finish(int projectId) => _projectRepository.finish(projectId);

  @override
  Future<void> reopen(int projectId) => _projectRepository.reopen(projectId);

  @override
  Future<void> update(int projectId, String name, int estimate) =>
      _projectRepository.update(projectId, name, estimate);

  @override
  Future<void> delete(int projectId) => _projectRepository.delete(projectId);

  @override
  Future<void> updateTask(int taskId, String name, int duration) async {
    final task = await _projectRepository.findTaskById(taskId);
    task
      ..name = name
      ..duration = duration;
    await _projectRepository.saveTask(task);
  }

  @override
  Future<void> deleteTask(int taskId) => _projectRepository.deleteTask(taskId);

  @override
  Future<void> startTask(int taskId) async {
    final task = await _projectRepository.findTaskById(taskId);
    task.startedAt ??= DateTime.now();
    await _projectRepository.saveTask(task);
  }

  @override
  Future<void> stopTask(int taskId) async {
    final task = await _projectRepository.findTaskById(taskId);
    final startedAt = task.startedAt;
    if (startedAt == null) return;
    final seconds = DateTime.now().difference(startedAt).inSeconds;
    // minuto iniciado conta como minuto inteiro
    task
      ..duration += (seconds / 60).ceil()
      ..startedAt = null;
    await _projectRepository.saveTask(task);
  }
}

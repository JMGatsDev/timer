import 'dart:developer';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:timer/app/core/notifications/timer_notification.dart';
import 'package:timer/app/services/projects/project_service.dart';
import 'package:timer/app/view_model/project_model.dart';
import 'package:timer/app/view_model/project_task_model.dart';

part 'project_detail_state.dart';

class ProjectDetailController extends Cubit<ProjectDetailState> {
  ProjectDetailController()
      : _projectService = Modular.get<ProjectService>(),
        super(const ProjectDetailState.intial()) {
    _timerNotification.changes.addListener(_onExternalChange);
  }

  final _timerNotification = Modular.get<TimerNotification>();

  void _onExternalChange() {
    if (state.projectModel != null) updateProject();
  }

  @override
  Future<void> close() {
    _timerNotification.changes.removeListener(_onExternalChange);
    return super.close();
  }

  final ProjectService _projectService;

  void setProject(ProjectModel project) {
    emit(state.copyWith(
        projectModel: project, status: ProjectDetailStatus.complete));
  }

  void updateProject() async {
    final project = await _projectService.findById(state.projectModel!.id!);
    emit(state.copyWith(
      projectModel: project,
      status: ProjectDetailStatus.complete,
    ));
  }

  Future<void> finishProject() async {
    try {
      emit(state.copyWith(status: ProjectDetailStatus.loading));
      final projectId = state.projectModel!.id!;
      await _projectService.finish(projectId);

      updateProject();
    } catch (e) {
      emit(state.copyWith(status: ProjectDetailStatus.failure));
    }
  }

  Future<void> pauseProject() =>
      _run(() => _projectService.pause(state.projectModel!.id!));

  Future<void> reopenProject() =>
      _run(() => _projectService.reopen(state.projectModel!.id!));

  Future<void> deleteTask(ProjectTaskModel task) =>
      _run(() => _projectService.deleteTask(task.id!));

  Future<void> toggleDone(ProjectTaskModel task) =>
      _run(() => _projectService.setTaskDone(task.id!, !task.done));

  Future<void> startTask(ProjectTaskModel task) =>
      _run(() => _projectService.startTask(task.id!));

  Future<void> stopTask(ProjectTaskModel task) =>
      _run(() => _projectService.stopTask(task.id!));

  Future<void> deleteProject() =>
      _projectService.delete(state.projectModel!.id!);

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
      updateProject();
    } catch (e, s) {
      log('Erro no detalhe do projeto', error: e, stackTrace: s);
      emit(state.copyWith(status: ProjectDetailStatus.failure));
    }
  }
}

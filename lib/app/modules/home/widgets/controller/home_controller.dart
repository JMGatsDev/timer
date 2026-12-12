import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:timer/app/core/notifications/timer_notification.dart';
import 'package:timer/app/entities/project_status.dart';
import 'package:timer/app/services/projects/project_service.dart';
import 'package:timer/app/view_model/project_model.dart';
import 'package:timer/app/view_model/project_task_model.dart';
part 'home_state.dart';

class HomeController extends Cubit<HomeState> {
  HomeController()
      : _projectService = Modular.get<ProjectService>(),
        super(HomeState.initial()) {
    // pausa pela notificação pode chegar depois da lista carregada
    _timerNotification.changes.addListener(updateList);
  }

  final _timerNotification = Modular.get<TimerNotification>();

  @override
  Future<void> close() {
    _timerNotification.changes.removeListener(updateList);
    return super.close();
  }

  final ProjectService _projectService;

  Future<void> loadProjects() async {
    try {
      emit(state.copyWith(status: HomeStatus.loading));
      final projects = await _projectService.findByStatus(state.projectFilter);
      emit(state.copyWith(status: HomeStatus.complete, projects: projects));
      await loadLast();
    } catch (e, s) {
      log('Erro ao buscar projetos', error: e, stackTrace: s);
      emit(state.copyWith(status: HomeStatus.failure));
    }
  }

  Future<void> filter(ProjectStatus status) async {
    emit(state.copyWith(status: HomeStatus.loading, projects: []));
    final projects = await _projectService.findByStatus(status);
    emit(
      state.copyWith(
          status: HomeStatus.complete,
          projects: projects,
          projectFilter: status),
    );
    await loadLast();
  }

  void updateList() => filter(state.projectFilter);

  /// Procura, nos projetos em andamento, a task rodando ou a última com sessão.
  Future<void> loadLast() async {
    final projects =
        await _projectService.findByStatus(ProjectStatus.emAndamento);
    LastTask? best;
    LastTask? running;
    DateTime? bestStart;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    var todaySeconds = 0;
    for (final project in projects) {
      for (final task in project.tasks) {
        for (final s in task.sessions) {
          if (!s.start.isBefore(today)) {
            todaySeconds +=
                s.running ? now.difference(s.start).inSeconds : s.seconds;
          }
        }
        if (task.done) continue;
        if (task.startedAt != null) running ??= (project: project, task: task);
        for (final s in task.sessions) {
          if (bestStart == null || s.start.isAfter(bestStart)) {
            bestStart = s.start;
            best = (project: project, task: task);
          }
        }
      }
    }
    final last = running ?? best;
    emit(state.copyWith(last: () => last, todayMinutes: todaySeconds ~/ 60));
  }

  Future<void> toggleLast() async {
    final last = state.last;
    if (last == null) return;
    final id = last.task.id!;
    if (last.task.startedAt == null) {
      await _projectService.startTask(id);
    } else {
      await _projectService.stopTask(id);
    }
    updateList();
  }

  void search(String query) => emit(state.copyWith(query: query));

  void sortBy(ProjectSort sort) => emit(state.copyWith(sort: sort));
}

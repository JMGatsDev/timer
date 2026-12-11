import 'dart:developer';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:timer/app/services/projects/project_service.dart';
import 'package:timer/app/view_model/project_model.dart';
import 'package:timer/app/view_model/project_task_model.dart';

part 'task_state.dart';

class TaskController extends Cubit<TaskStatus> {
  TaskController()
      : _projectService = Modular.get<ProjectService>(),
        super(TaskStatus.initial);

  final ProjectService _projectService;
  late final ProjectModel _projectModel;

  ProjectTaskModel? _task;

  void setProject(ProjectModel projectModel, ProjectTaskModel? task) {
    _projectModel = projectModel;
    _task = task;
  }

  /// [duration] em minutos (só ao criar).
  Future<void> register(String name, int duration,
      {String? note, List<String> tags = const []}) async {
    try {
      emit(TaskStatus.loading);
      final task = _task;
      if (task != null) {
        await _projectService.updateTask(task.id!, name, note, tags);
      } else {
        await _projectService.addTask(
            _projectModel.id!,
            ProjectTaskModel(
                duration: duration, name: name, note: note, tags: tags));
      }
      emit(TaskStatus.success);
    } catch (e, s) {
      log('Erro salvar task', error: e, stackTrace: s);
      emit(TaskStatus.failure);
    }
  }
}

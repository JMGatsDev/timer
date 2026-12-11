import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:isar_community/isar.dart';
import 'package:timer/app/entities/project_status.dart';
import 'package:timer/app/services/projects/project_service.dart';
import 'package:timer/app/view_model/project_model.dart';
part 'project_register_state.dart';

class ProjectRegisterController extends Cubit<ProjectRegisterStatus> {
  final ProjectService _projectService;

  ProjectRegisterController()
      : _projectService = Modular.get<ProjectService>(),
        super(ProjectRegisterStatus.inicial);

  /// Cria o projeto, ou atualiza [editing] quando informado.
  Future<void> save({
    ProjectModel? editing,
    required String name,
    required int estimate,
    double? hourlyRate,
    String? client,
    String? description,
    int? color,
    DateTime? deadline,
  }) async {
    emit(ProjectRegisterStatus.loading);
    try {
      final project = ProjectModel(
        id: editing?.id ?? Isar.autoIncrement,
        name: name,
        estimate: estimate,
        hourlyRate: hourlyRate,
        client: client,
        description: description,
        color: color,
        deadline: deadline,
        status: editing?.status ?? ProjectStatus.emAndamento,
        tasks: [],
        userId:
            editing?.userId ?? (FirebaseAuth.instance.currentUser?.uid ?? ''),
      );
      if (editing != null) {
        await _projectService.update(project);
      } else {
        await _projectService.register(project);
      }
      emit(ProjectRegisterStatus.sucesso);
    } catch (e, s) {
      log('Erro ao salvar projeto', error: e, stackTrace: s);
      emit(ProjectRegisterStatus.failure);
    }
  }
}

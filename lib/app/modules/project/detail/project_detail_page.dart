import 'package:asuka/snackbars/asuka_snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:timer/app/core/ui/format_duration.dart';
import 'package:timer/app/core/ui/job_timer_icons_icons.dart';
import 'package:timer/app/core/ui/project_colors.dart';
import 'package:timer/app/entities/project_status.dart';
import 'package:timer/app/modules/project/detail/controller/project_detail_controller.dart';
import 'package:timer/app/modules/project/detail/widgets/project_detail_appbar.dart';
import 'package:timer/app/modules/project/detail/widgets/project_pei_chart.dart';
import 'package:timer/app/modules/project/detail/widgets/project_task_tile.dart';
import 'package:timer/app/view_model/project_model.dart';

class ProjectDetailPage extends StatelessWidget {
  const ProjectDetailPage({super.key, required this.controller});

  final ProjectDetailController controller;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<ProjectDetailController, ProjectDetailState>(
        bloc: controller,
        listener: (context, state) {
          if (state.status == ProjectDetailStatus.failure) {
            return AsukaSnackbar.alert('Erro ao atualizar o projeto').show();
          }
        },
        builder: (context, state) {
          final projectModel = state.projectModel;
          switch (state.status) {
            case ProjectDetailStatus.initial:
              return const Center(
                child: Text('Carregando projeto'),
              );
            case ProjectDetailStatus.loading:
              return const Center(
                child: CircularProgressIndicator.adaptive(),
              );
            case ProjectDetailStatus.complete:
              return _buildProjectDetail(context, projectModel!);

            case ProjectDetailStatus.failure:
              if (state.projectModel != null) {
                return _buildProjectDetail(context, projectModel!);
              } else {
                return const Text("Erro ao carregar o projeto");
              }
          }
        },
      ),
    );
  }

  Widget _buildProjectDetail(BuildContext context, ProjectModel projectModel) {
    final totalTask = projectModel.tasks.fold<int>(0, (totalvalue, task) {
      return totalvalue += task.duration;
    });
    return CustomScrollView(
      slivers: [
        ProjectDetailAppbar(
          projectModel: projectModel,
        ),
        SliverList(
          delegate: SliverChildListDelegate(
            [
              Padding(
                padding: const EdgeInsets.only(top: 50, bottom: 50),
                child: ProjectPeiChart(
                  projectEstimate: projectModel.estimate,
                  totalTask: totalTask,
                ),
              ),
              _ProjectInfo(projectModel: projectModel),
              if (projectModel.hourlyRate != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Text(
                    'Faturado: ${formatMoney(totalTask / 60 * projectModel.hourlyRate!)}'
                    ' de ${formatMoney(projectModel.estimate * projectModel.hourlyRate!)} estimados',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ...projectModel.tasks.map(
                (task) => ProjectTaskTile(
                  key: ValueKey(task.id),
                  task: task,
                  projectModel: projectModel,
                ),
              ),
            ],
          ),
        ),
        SliverFillRemaining(
          hasScrollBody: false,
          child: Align(
            alignment: Alignment.bottomRight,
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: projectModel.status != ProjectStatus.finalizado
                  ? ElevatedButton.icon(
                      onPressed: () async {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Finalizar projeto?'),
                            content: const Text(
                                'Os cronômetros em andamento serão parados. '
                                'Você pode reabrir o projeto depois.'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text('Cancelar'),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(context, true),
                                child: const Text('Finalizar'),
                              ),
                            ],
                          ),
                        );
                        if (confirm == true) controller.finishProject();
                      },
                      label: const Text('Finalizar Projeto'),
                      icon: const Icon(JobTimerIcons.ok_circled2),
                    )
                  : OutlinedButton.icon(
                      onPressed: () {
                        controller.reopenProject();
                      },
                      label: const Text('Reabrir Projeto'),
                      icon: const Icon(Icons.replay),
                    ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Cliente, prazo e descrição do projeto, quando informados.
class _ProjectInfo extends StatelessWidget {
  const _ProjectInfo({required this.projectModel});
  final ProjectModel projectModel;

  @override
  Widget build(BuildContext context) {
    final client = projectModel.client;
    final description = projectModel.description;
    final deadline = projectModel.deadline;
    final days = projectModel.daysToDeadline;
    final finished = projectModel.status == ProjectStatus.finalizado;
    if (client == null && description == null && deadline == null) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (client != null)
            Text('Cliente: $client',
                style: const TextStyle(fontWeight: FontWeight.bold)),
          if (deadline != null && days != null)
            Text(
              'Prazo: ${formatDate(deadline)}'
              '${finished ? '' : ' (${deadlineLabel(days)})'}',
              style: TextStyle(
                  color: finished ? Colors.grey.shade700 : deadlineColor(days)),
            ),
          if (description != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(description),
            ),
        ],
      ),
    );
  }
}

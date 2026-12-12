import 'package:asuka/snackbars/asuka_snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:timer/app/core/ui/format_duration.dart';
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
    return BlocConsumer<ProjectDetailController, ProjectDetailState>(
      bloc: controller,
      listener: (context, state) {
        if (state.status == ProjectDetailStatus.failure) {
          AsukaSnackbar.alert('Erro ao atualizar o projeto').show();
        }
      },
      builder: (context, state) {
        final projectModel = state.projectModel;
        if (projectModel == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator.adaptive()),
          );
        }
        final canAddTask = projectModel.status == ProjectStatus.emAndamento;
        return Scaffold(
          floatingActionButton: canAddTask
              ? FloatingActionButton.extended(
                  onPressed: () async {
                    await Modular.to.pushNamed('/project/task',
                        arguments: (projectModel, null));
                    controller.updateProject();
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Nova task'),
                )
              : null,
          body: Stack(
            children: [
              _ProjectDetail(
                  projectModel: projectModel, controller: controller),
              if (state.status == ProjectDetailStatus.loading)
                const LinearProgressIndicator(),
            ],
          ),
        );
      },
    );
  }
}

class _ProjectDetail extends StatelessWidget {
  const _ProjectDetail({required this.projectModel, required this.controller});
  final ProjectModel projectModel;
  final ProjectDetailController controller;

  Future<void> _finish(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.task_alt),
        title: const Text('Finalizar projeto?'),
        content: const Text('Os cronômetros em andamento serão parados. '
            'Você pode reabrir o projeto depois.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Finalizar'),
          ),
        ],
      ),
    );
    if (confirm == true) controller.finishProject();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = projectModel;
    final total = p.tasks.fold<int>(0, (sum, t) => sum + t.duration);
    final estimate = p.estimate * 60;
    final over = total > estimate;
    final rate = p.hourlyRate;
    final tasks = p.tasks;

    return CustomScrollView(
      slivers: [
        ProjectDetailAppbar(projectModel: p),
        SliverList.list(
          children: [
            if (p.status != ProjectStatus.emAndamento)
              _StatusBanner(projectModel: p, controller: controller),
            // resumo em números
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: Row(
                children: [
                  _Stat(
                      label: 'Usado',
                      value: formatMinutes(total),
                      icon: Icons.timer_outlined),
                  _Stat(
                    label: over ? 'Acima' : 'Restante',
                    value: formatMinutes((estimate - total).abs()),
                    icon: over ? Icons.warning_amber : Icons.hourglass_bottom,
                    color: over ? Colors.red : null,
                  ),
                  if (rate != null)
                    _Stat(
                        label: 'Faturado',
                        value: formatMoney(total / 60 * rate),
                        icon: Icons.payments_outlined)
                  else
                    _Stat(
                        label: 'Estimativa',
                        value: '${p.estimate}h',
                        icon: Icons.flag_outlined),
                ],
              ),
            ),
            Card(
              margin: const EdgeInsets.fromLTRB(16, 8, 16, 6),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: ProjectPeiChart(
                      projectEstimate: p.estimate, totalTask: total),
                ),
              ),
            ),
            _ProjectInfo(projectModel: p),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
              child: Text(
                'Tasks (${tasks.length})',
                style: theme.textTheme.titleMedium,
              ),
            ),
            if (tasks.isEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  p.status == ProjectStatus.emAndamento
                      ? 'Nenhuma task ainda. Toque em "Nova task" para começar.'
                      : 'Nenhuma task neste projeto.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ),
            ...tasks.map(
              (task) => ProjectTaskTile(
                key: ValueKey(task.id),
                task: task,
                projectModel: p,
              ),
            ),
            if (p.status != ProjectStatus.finalizado)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: OutlinedButton.icon(
                  onPressed: () => _finish(context),
                  icon: const Icon(Icons.task_alt),
                  label: const Text('Finalizar projeto'),
                ),
              ),
            // espaço para o botão flutuante
            const SizedBox(height: 96),
          ],
        ),
      ],
    );
  }
}

/// Aviso de projeto pausado/finalizado com o botão para voltar a trabalhar nele.
class _StatusBanner extends StatelessWidget {
  const _StatusBanner({required this.projectModel, required this.controller});
  final ProjectModel projectModel;
  final ProjectDetailController controller;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final paused = projectModel.status == ProjectStatus.pausado;
    return Card(
      color: scheme.tertiaryContainer,
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: ListTile(
        leading: Icon(paused ? Icons.pause_circle : Icons.task_alt,
            color: scheme.onTertiaryContainer),
        title: Text(
          paused ? 'Projeto pausado' : 'Projeto finalizado',
          style: TextStyle(color: scheme.onTertiaryContainer),
        ),
        trailing: FilledButton.tonal(
          onPressed: controller.reopenProject,
          child: Text(paused ? 'Retomar' : 'Reabrir'),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(
      {required this.label,
      required this.value,
      required this.icon,
      this.color});
  final String label;
  final String value;
  final IconData icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = color ?? theme.colorScheme.primary;
    return Expanded(
      child: Card(
        margin: const EdgeInsets.all(4),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 20, color: c),
              const SizedBox(height: 6),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value,
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold, color: color),
                ),
              ),
              Text(label,
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Cliente, prazo e descrição do projeto, quando informados.
class _ProjectInfo extends StatelessWidget {
  const _ProjectInfo({required this.projectModel});
  final ProjectModel projectModel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final client = projectModel.client;
    final description = projectModel.description;
    final deadline = projectModel.deadline;
    final days = projectModel.daysToDeadline;
    final finished = projectModel.status == ProjectStatus.finalizado;
    if (client == null && description == null && deadline == null) {
      return const SizedBox.shrink();
    }
    final muted = theme.colorScheme.onSurfaceVariant;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          children: [
            if (client != null)
              ListTile(
                dense: true,
                leading: Icon(Icons.person_outline, color: muted),
                title: Text(client),
                subtitle: const Text('Cliente'),
              ),
            if (deadline != null && days != null)
              ListTile(
                dense: true,
                leading: Icon(Icons.event,
                    color: finished ? muted : deadlineColor(days)),
                title: Text(formatDate(deadline)),
                subtitle: Text(
                  finished ? 'Prazo' : 'Prazo · ${deadlineLabel(days)}',
                  style:
                      TextStyle(color: finished ? null : deadlineColor(days)),
                ),
              ),
            if (description != null)
              ListTile(
                dense: true,
                leading: Icon(Icons.notes, color: muted),
                title: Text(description),
              ),
          ],
        ),
      ),
    );
  }
}

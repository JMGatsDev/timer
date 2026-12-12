import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:timer/app/core/ui/format_duration.dart';
import 'package:timer/app/entities/project_status.dart';
import 'package:timer/app/modules/project/detail/controller/project_detail_controller.dart';
import 'package:timer/app/view_model/project_model.dart';
import 'package:timer/app/view_model/project_task_model.dart';

class ProjectTaskTile extends StatefulWidget {
  const ProjectTaskTile(
      {super.key, required this.task, required this.projectModel});

  final ProjectTaskModel task;
  final ProjectModel projectModel;

  @override
  State<ProjectTaskTile> createState() => _ProjectTaskTileState();
}

class _ProjectTaskTileState extends State<ProjectTaskTile> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _syncTicker();
  }

  @override
  void didUpdateWidget(covariant ProjectTaskTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncTicker();
  }

  // redesenha a cada segundo só enquanto o cronômetro está rodando
  void _syncTicker() {
    final running = widget.task.startedAt != null;
    if (running && _ticker == null) {
      _ticker =
          Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
    } else if (!running) {
      _ticker?.cancel();
      _ticker = null;
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  String _elapsed(DateTime startedAt) {
    final d = DateTime.now().difference(startedAt);
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.inHours)}:${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}';
  }

  Future<void> _onMenu(String option) async {
    final controller = Modular.get<ProjectDetailController>();
    final task = widget.task;
    if (option == 'editar') {
      await Modular.to
          .pushNamed('/project/task', arguments: (widget.projectModel, task));
      controller.updateProject();
    } else if (option == 'excluir') {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Excluir task?'),
          content: Text('"${task.name}" será apagada.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Excluir'),
            ),
          ],
        ),
      );
      if (confirm == true) controller.deleteTask(task);
    }
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    final startedAt = task.startedAt;
    final running = startedAt != null;
    // pausado ou finalizado: sem cronômetro nem edição
    final finished = widget.projectModel.status != ProjectStatus.emAndamento;
    final controller = Modular.get<ProjectDetailController>();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    // cor do texto sobre o fundo destacado (cronômetro rodando)
    final fg = running ? scheme.onPrimaryContainer : null;

    return Card(
      // card em destaque enquanto o cronômetro roda
      color: running ? scheme.primaryContainer : null,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () async {
          await Modular.to.pushNamed('/project/task/sessions',
              arguments: (widget.projectModel, task));
          controller.updateProject();
        },
        child: Padding(
          padding: EdgeInsets.fromLTRB(finished ? 16 : 4, 10, 4, 10),
          child: Row(
            children: [
              if (!finished)
                Checkbox(
                  value: task.done,
                  shape: const CircleBorder(),
                  side: fg == null ? null : BorderSide(color: fg, width: 2),
                  onChanged: (_) {
                    HapticFeedback.selectionClick();
                    controller.toggleDone(task);
                  },
                ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.name,
                      style: theme.textTheme.titleSmall?.copyWith(
                        decoration:
                            task.done ? TextDecoration.lineThrough : null,
                        color: task.done ? scheme.onSurfaceVariant : fg,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      running
                          ? '${_elapsed(startedAt)} · total ${formatMinutes(task.duration)}'
                          : formatMinutes(task.duration),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: fg ?? scheme.onSurfaceVariant,
                        fontWeight: running ? FontWeight.bold : null,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    if (task.tags.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Wrap(
                          spacing: 4,
                          runSpacing: 4,
                          children: [
                            for (final t in task.tags)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: scheme.secondaryContainer,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  t,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                      color: scheme.onSecondaryContainer),
                                ),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              if (!finished) ...[
                if (!task.done)
                  IconButton.filled(
                    tooltip:
                        running ? 'Parar cronômetro' : 'Iniciar cronômetro',
                    style: IconButton.styleFrom(
                      backgroundColor: running ? scheme.error : scheme.primary,
                      foregroundColor:
                          running ? scheme.onError : scheme.onPrimary,
                    ),
                    icon: Icon(running ? Icons.stop : Icons.play_arrow),
                    onPressed: () {
                      HapticFeedback.mediumImpact();
                      running
                          ? controller.stopTask(task)
                          : controller.startTask(task);
                    },
                  ),
                PopupMenuButton<String>(
                  iconColor: fg,
                  onSelected: _onMenu,
                  itemBuilder: (context) => const [
                    PopupMenuItem(
                      value: 'editar',
                      child: ListTile(
                          leading: Icon(Icons.edit), title: Text('Editar')),
                    ),
                    PopupMenuItem(
                      value: 'excluir',
                      child: ListTile(
                          leading: Icon(Icons.delete_outline),
                          title: Text('Excluir')),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

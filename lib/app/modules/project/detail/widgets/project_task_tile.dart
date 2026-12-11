import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:timer/app/core/ui/app_confing_ui.dart';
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
    // pausado ou finalizado: sem cronômetro nem edição
    final finished = widget.projectModel.status != ProjectStatus.emAndamento;
    final controller = Modular.get<ProjectDetailController>();
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: AppConfingUi.softGrey(context),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () async {
          await Modular.to.pushNamed('/project/task/sessions',
              arguments: (widget.projectModel, task));
          controller.updateProject();
        },
        child: Padding(
          padding: EdgeInsets.only(left: finished ? 15 : 0),
          child: Row(
            children: [
              if (!finished)
                Checkbox(
                  value: task.done,
                  onChanged: (_) => controller.toggleDone(task),
                ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.name,
                      style: task.done
                          ? const TextStyle(
                              decoration: TextDecoration.lineThrough,
                              color: Colors.grey)
                          : null,
                    ),
                    if (task.tags.isNotEmpty)
                      Text(
                        task.tags.map((t) => '#$t').join(' '),
                        style: const TextStyle(
                            fontSize: 12, color: Colors.blueGrey),
                      ),
                    if (startedAt != null)
                      Text(
                        _elapsed(startedAt),
                        style: TextStyle(
                            color: theme.primaryColor,
                            fontWeight: FontWeight.bold),
                      ),
                  ],
                ),
              ),
              Text(
                formatMinutes(task.duration),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              if (!finished) ...[
                if (!task.done)
                  IconButton(
                    tooltip: startedAt == null
                        ? 'Iniciar cronômetro'
                        : 'Parar cronômetro',
                    icon: Icon(
                      startedAt == null ? Icons.play_arrow : Icons.stop,
                      color: theme.primaryColor,
                    ),
                    onPressed: () => startedAt == null
                        ? controller.startTask(task)
                        : controller.stopTask(task),
                  ),
                PopupMenuButton<String>(
                  onSelected: _onMenu,
                  itemBuilder: (context) => const [
                    PopupMenuItem(value: 'editar', child: Text('Editar')),
                    PopupMenuItem(value: 'excluir', child: Text('Excluir')),
                  ],
                ),
              ] else
                const SizedBox(width: 15, height: 48),
            ],
          ),
        ),
      ),
    );
  }
}

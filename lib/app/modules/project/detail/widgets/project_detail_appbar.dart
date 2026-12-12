import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:timer/app/entities/project_status.dart';
import 'package:timer/app/modules/project/detail/controller/project_detail_controller.dart';
import 'package:timer/app/view_model/project_model.dart';

/// App bar do detalhe: nome, cliente e menu (pausar/retomar, editar, excluir).
class ProjectDetailAppbar extends StatelessWidget {
  const ProjectDetailAppbar({required this.projectModel, super.key});
  final ProjectModel projectModel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final client = projectModel.client;
    return SliverAppBar(
      pinned: true,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(projectModel.name, overflow: TextOverflow.ellipsis),
          if (client != null)
            Text(
              client,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
        ],
      ),
      actions: [_ProjectMenu(projectModel: projectModel)],
    );
  }
}

class _ProjectMenu extends StatelessWidget {
  const _ProjectMenu({required this.projectModel});
  final ProjectModel projectModel;

  @override
  Widget build(BuildContext context) {
    final controller = Modular.get<ProjectDetailController>();
    return PopupMenuButton<String>(
      onSelected: (option) async {
        if (option == 'pausar') {
          controller.pauseProject();
        } else if (option == 'retomar') {
          controller.reopenProject();
        } else if (option == 'editar') {
          await Modular.to
              .pushNamed('/project/register', arguments: projectModel);
          controller.updateProject();
        } else if (option == 'excluir') {
          final confirm = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              icon: const Icon(Icons.delete_outline),
              title: const Text('Excluir projeto?'),
              content: Text(
                  '"${projectModel.name}" e todas as suas tasks serão apagados. '
                  'Não dá para desfazer.'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Cancelar'),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.error),
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Excluir'),
                ),
              ],
            ),
          );
          if (confirm == true) {
            await controller.deleteProject();
            Modular.to.pop();
          }
        }
      },
      itemBuilder: (context) => [
        if (projectModel.status == ProjectStatus.emAndamento)
          const PopupMenuItem(
            value: 'pausar',
            child: ListTile(
                leading: Icon(Icons.pause), title: Text('Pausar projeto')),
          ),
        if (projectModel.status == ProjectStatus.pausado)
          const PopupMenuItem(
            value: 'retomar',
            child: ListTile(
                leading: Icon(Icons.play_arrow),
                title: Text('Retomar projeto')),
          ),
        const PopupMenuItem(
          value: 'editar',
          child: ListTile(leading: Icon(Icons.edit), title: Text('Editar')),
        ),
        const PopupMenuItem(
          value: 'excluir',
          child: ListTile(
              leading: Icon(Icons.delete_outline), title: Text('Excluir')),
        ),
      ],
    );
  }
}

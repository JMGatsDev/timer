import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:timer/app/core/ui/app_confing_ui.dart';
import 'package:timer/app/core/ui/format_duration.dart';
import 'package:timer/app/core/ui/job_timer_icons_icons.dart';
import 'package:timer/app/core/ui/project_colors.dart';
import 'package:timer/app/entities/project_status.dart';
import 'package:timer/app/modules/home/widgets/controller/home_controller.dart';
import 'package:timer/app/view_model/project_model.dart';

class ProjectTitle extends StatelessWidget {
  const ProjectTitle({super.key, required this.projectModel});

  final ProjectModel projectModel;

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    return InkWell(
      onTap: () async {
        await Modular.to.pushNamed('/project/detail', arguments: projectModel);
        Modular.get<HomeController>().updateList();
      },
      child: Container(
        constraints: BoxConstraints(maxHeight: screenSize.height * 0.11),
        margin: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
              color: projectModel.color == null
                  ? AppConfingUi.softGrey(context)
                  : Color(projectModel.color!),
              width: 4),
        ),
        child: Column(
          children: [
            _ProjectName(projectModel: projectModel),
            Expanded(child: _ProjectProgress(projectModel: projectModel)),
          ],
        ),
      ),
    );
  }
}

class _ProjectProgress extends StatelessWidget {
  const _ProjectProgress({required this.projectModel});
  final ProjectModel projectModel;

  @override
  Widget build(BuildContext context) {
    final totalTasks = projectModel.tasks
        .fold<int>(0, (previousValue, task) => previousValue += task.duration);
    double percent = 0.0;
    if (projectModel.estimate > 0) {
      // tasks em minutos, estimativa em horas
      percent = (totalTasks / (projectModel.estimate * 60)).clamp(0.0, 1.0);
    }
    // estourou a estimativa: barra e texto em vermelho
    final over = totalTasks > projectModel.estimate * 60;
    final color = over ? Colors.red : Theme.of(context).primaryColor;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppConfingUi.softGrey(context),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Row(
        children: [
          Expanded(
              child: LinearProgressIndicator(
            value: percent,
            backgroundColor: AppConfingUi.softGrey(context, darker: true),
            color: color,
          )),
          Padding(
            padding: const EdgeInsets.only(left: 8.0),
            child: Text(
              '${formatMinutes(totalTasks)} / ${projectModel.estimate}h',
              style: TextStyle(
                  color: over ? Colors.red : null,
                  fontWeight: over ? FontWeight.bold : null),
            ),
          )
        ],
      ),
    );
  }
}

class _ProjectName extends StatelessWidget {
  const _ProjectName({required this.projectModel});
  final ProjectModel projectModel;

  @override
  Widget build(BuildContext context) {
    final days = projectModel.daysToDeadline;
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        children: [
          Expanded(
            child: Text.rich(
              TextSpan(children: [
                TextSpan(text: projectModel.name),
                if (projectModel.client != null)
                  TextSpan(
                    text: '  ·  ${projectModel.client}',
                    style: const TextStyle(color: Colors.grey),
                  ),
              ]),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (days != null && projectModel.status != ProjectStatus.finalizado)
            Text(
              deadlineLabel(days),
              style: TextStyle(fontSize: 12, color: deadlineColor(days)),
            ),
          Icon(
            JobTimerIcons.angle_double_right,
            color: Theme.of(context).primaryColor,
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:timer/app/core/ui/format_duration.dart';
import 'package:timer/app/core/ui/project_colors.dart';
import 'package:timer/app/entities/project_status.dart';
import 'package:timer/app/modules/home/widgets/controller/home_controller.dart';
import 'package:timer/app/view_model/project_model.dart';

/// Card do projeto na home: cor, nome, cliente, prazo, progresso e cronômetro rodando.
class ProjectTitle extends StatelessWidget {
  const ProjectTitle({super.key, required this.projectModel});

  final ProjectModel projectModel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final p = projectModel;
    final accent = p.color == null ? scheme.primary : Color(p.color!);
    final minutes = p.tasks.fold<int>(0, (total, t) => total + t.duration);
    final estimate = p.estimate * 60;
    final percent = estimate > 0 ? (minutes / estimate).clamp(0.0, 1.0) : 0.0;
    final over = minutes > estimate;
    final running = p.tasks.any((t) => t.startedAt != null);
    final days = p.daysToDeadline;
    final showDeadline = days != null && p.status != ProjectStatus.finalizado;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () async {
          await Modular.to.pushNamed('/project/detail', arguments: p);
          Modular.get<HomeController>().updateList();
        },
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 6, color: accent),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              p.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                          ),
                          if (running)
                            Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: Chip(
                                avatar: Icon(Icons.timer,
                                    size: 16, color: scheme.onPrimary),
                                label: const Text('Rodando'),
                                labelStyle: TextStyle(
                                    color: scheme.onPrimary, fontSize: 12),
                                backgroundColor: scheme.primary,
                                side: BorderSide.none,
                                visualDensity: VisualDensity.compact,
                                padding: EdgeInsets.zero,
                              ),
                            ),
                        ],
                      ),
                      if (p.client != null || showDeadline)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Row(
                            children: [
                              if (p.client != null)
                                Flexible(
                                  child: Text(
                                    p.client!,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                        color: scheme.onSurfaceVariant),
                                  ),
                                ),
                              if (p.client != null && showDeadline)
                                Text('  ·  ', style: theme.textTheme.bodySmall),
                              if (showDeadline) ...[
                                Icon(Icons.event,
                                    size: 14, color: deadlineColor(days)),
                                const SizedBox(width: 3),
                                Text(
                                  deadlineLabel(days),
                                  style: theme.textTheme.bodySmall
                                      ?.copyWith(color: deadlineColor(days)),
                                ),
                              ],
                            ],
                          ),
                        ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: percent,
                          minHeight: 8,
                          backgroundColor: scheme.surfaceContainerHighest,
                          color: over ? Colors.red : accent,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Text(
                            '${formatMinutes(minutes)} de ${p.estimate}h',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: over ? Colors.red : null,
                              fontWeight: over ? FontWeight.bold : null,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            over
                                ? '+${formatMinutes(minutes - estimate)} acima'
                                : '${(percent * 100).round()}%',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color:
                                  over ? Colors.red : scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

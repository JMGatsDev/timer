import 'dart:convert';
import 'dart:io';

import 'package:asuka/asuka.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:timer/app/core/ui/format_duration.dart';
import 'package:timer/app/entities/project_status.dart';
import 'package:timer/app/services/projects/project_service.dart';
import 'package:timer/app/view_model/project_model.dart';

/// Resumo de horas por dia e por projeto, na semana ou no mês.
/// Conta as sessões encerradas pela data de início; tempo antigo sem data fica de fora.
class ReportPage extends StatefulWidget {
  const ReportPage({super.key});

  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  final _service = Modular.get<ProjectService>();
  List<ProjectModel>? _projects;
  bool _monthly = false;
  DateTime _reference = DateTime.now();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final projects = [
      for (final status in ProjectStatus.values)
        ...await _service.findByStatus(status),
    ];
    if (mounted) setState(() => _projects = projects);
  }

  // período [start, end) da semana (segunda a domingo) ou do mês
  (DateTime, DateTime) get _period {
    final d = DateTime(_reference.year, _reference.month, _reference.day);
    if (_monthly) {
      return (
        DateTime(d.year, d.month),
        DateTime(d.year, d.month + 1),
      );
    }
    final start = d.subtract(Duration(days: d.weekday - 1));
    return (start, DateTime(start.year, start.month, start.day + 7));
  }

  void _move(int step) => setState(() {
        _reference = _monthly
            ? DateTime(_reference.year, _reference.month + step, 1)
            : _reference.add(Duration(days: 7 * step));
      });

  String _two(int n) => n.toString().padLeft(2, '0');

  String _date(DateTime d) => '${_two(d.day)}/${_two(d.month)}/${d.year}';
  String _time(DateTime d) => '${_two(d.hour)}:${_two(d.minute)}';

  /// Gera o CSV (separador ";" e BOM, para abrir certo no Excel) e abre o compartilhamento.
  Future<void> _exportCsv(List<List<String>> rows, String period) async {
    try {
      String cell(String v) => '"${v.replaceAll('"', '""')}"';
      final lines = [
        [
          'Data',
          'Início',
          'Fim',
          'Projeto',
          'Cliente',
          'Task',
          'Etiquetas',
          'Minutos',
          'Valor (R\$)'
        ],
        ...rows,
      ].map((r) => r.map(cell).join(';')).join('\r\n');
      final dir = await getTemporaryDirectory();
      final name =
          'job_timer_${period.replaceAll(RegExp(r'[^0-9]+'), '-')}.csv';
      final file = File('${dir.path}/$name');
      await file.writeAsString('\uFEFF$lines', encoding: utf8);
      await SharePlus.instance.share(ShareParams(
        files: [XFile(file.path, mimeType: 'text/csv')],
        subject: 'Horas - $period',
      ));
    } catch (e) {
      AsukaSnackbar.alert('Erro ao exportar o relatório').show();
    }
  }

  String _periodLabel(DateTime start, DateTime end) {
    if (_monthly) return '${_two(start.month)}/${start.year}';
    final last = end.subtract(const Duration(days: 1));
    return '${_two(start.day)}/${_two(start.month)} a '
        '${_two(last.day)}/${_two(last.month)}';
  }

  @override
  Widget build(BuildContext context) {
    final projects = _projects;
    final (start, end) = _period;
    final days = end.difference(start).inDays;

    // segundos por dia e por projeto no período
    final perDay = List.filled(days, 0);
    final perProject = <ProjectModel, int>{};
    final perTag = <String, int>{};
    // linhas do CSV: uma por sessão do período
    final rows = <List<String>>[];
    for (final project in projects ?? <ProjectModel>[]) {
      for (final task in project.tasks) {
        for (final s in task.sessions) {
          if (s.running || s.start.isBefore(start) || !s.start.isBefore(end)) {
            continue;
          }
          final day = DateTime(s.start.year, s.start.month, s.start.day)
              .difference(start)
              .inDays;
          perDay[day] += s.seconds;
          perProject[project] = (perProject[project] ?? 0) + s.seconds;
          for (final tag in task.tags) {
            perTag[tag] = (perTag[tag] ?? 0) + s.seconds;
          }
          final rate = project.hourlyRate;
          rows.add([
            _date(s.start),
            _time(s.start),
            _time(s.end!),
            project.name,
            project.client ?? '',
            task.name,
            task.tags.join(', '),
            '${s.seconds ~/ 60}',
            rate == null
                ? ''
                : (s.seconds / 3600 * rate)
                    .toStringAsFixed(2)
                    .replaceAll('.', ','),
          ]);
        }
      }
    }
    final total = perDay.fold(0, (a, b) => a + b);
    final billed = perProject.entries.fold<double>(
        0, (sum, e) => sum + e.value / 3600 * (e.key.hourlyRate ?? 0));
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Resumo'),
        actions: [
          IconButton(
            tooltip: 'Exportar CSV',
            icon: const Icon(Icons.share),
            onPressed: rows.isEmpty
                ? null
                : () => _exportCsv(rows, _periodLabel(start, end)),
          ),
        ],
      ),
      body: projects == null
          ? const Center(child: CircularProgressIndicator.adaptive())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: false, label: Text('Semana')),
                    ButtonSegment(value: true, label: Text('Mês')),
                  ],
                  selected: {_monthly},
                  onSelectionChanged: (v) => setState(() {
                    _monthly = v.first;
                    _reference = DateTime.now();
                  }),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      tooltip: 'Período anterior',
                      icon: const Icon(Icons.chevron_left),
                      onPressed: () => _move(-1),
                    ),
                    Text(_periodLabel(start, end),
                        style: theme.textTheme.titleMedium),
                    IconButton(
                      tooltip: 'Próximo período',
                      icon: const Icon(Icons.chevron_right),
                      onPressed: () => _move(1),
                    ),
                  ],
                ),
                Text(
                  'Total: ${formatMinutes(total ~/ 60)}'
                  '${billed > 0 ? ' · ${formatMoney(billed)}' : ''}',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 200,
                  child: BarChart(
                    BarChartData(
                      maxY: perDay.isEmpty || total == 0
                          ? 1
                          : perDay.reduce((a, b) => a > b ? a : b) / 3600 * 1.2,
                      gridData: const FlGridData(show: false),
                      borderData: FlBorderData(show: false),
                      titlesData: FlTitlesData(
                        topTitles: const AxisTitles(),
                        rightTitles: const AxisTitles(),
                        leftTitles: const AxisTitles(),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              final i = value.toInt();
                              final label = _monthly
                                  ? (i % 5 == 0 ? '${i + 1}' : '')
                                  : const [
                                      'S',
                                      'T',
                                      'Q',
                                      'Q',
                                      'S',
                                      'S',
                                      'D'
                                    ][i];
                              return SideTitleWidget(
                                axisSide: meta.axisSide,
                                child: Text(label,
                                    style: const TextStyle(fontSize: 11)),
                              );
                            },
                          ),
                        ),
                      ),
                      barGroups: [
                        for (var i = 0; i < days; i++)
                          BarChartGroupData(x: i, barRods: [
                            BarChartRodData(
                              toY: perDay[i] / 3600,
                              color: theme.primaryColor,
                              width: _monthly ? 6 : 18,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ]),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                if (perProject.isEmpty)
                  const Text(
                    'Nenhuma hora registrada neste período.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  )
                else
                  for (final e
                      in perProject.entries.toList()
                        ..sort((a, b) => b.value.compareTo(a.value)))
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(e.key.name),
                      subtitle: e.key.hourlyRate == null
                          ? null
                          : Text(
                              formatMoney(e.value / 3600 * e.key.hourlyRate!)),
                      trailing: Text(formatMinutes(e.value ~/ 60),
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                    ),
                if (perTag.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text('Por etiqueta', style: theme.textTheme.titleMedium),
                  for (final e
                      in perTag.entries.toList()
                        ..sort((a, b) => b.value.compareTo(a.value)))
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      title: Text('#${e.key}'),
                      trailing: Text(formatMinutes(e.value ~/ 60)),
                    ),
                ],
              ],
            ),
    );
  }
}

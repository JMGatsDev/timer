import 'package:asuka/asuka.dart';
import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:timer/app/core/ui/format_duration.dart';
import 'package:timer/app/entities/project_status.dart';
import 'package:timer/app/services/projects/project_service.dart';
import 'package:timer/app/view_model/project_model.dart';
import 'package:timer/app/view_model/project_task_model.dart';
import 'package:timer/app/view_model/task_session_model.dart';

/// Lista as sessões de uma task e permite lançar tempo à mão ou excluir sessões.
class TaskSessionsPage extends StatefulWidget {
  const TaskSessionsPage(
      {super.key, required this.project, required this.task});

  final ProjectModel project;
  final ProjectTaskModel task;

  @override
  State<TaskSessionsPage> createState() => _TaskSessionsPageState();
}

class _TaskSessionsPageState extends State<TaskSessionsPage> {
  final _service = Modular.get<ProjectService>();
  late ProjectTaskModel _task = widget.task;

  bool get _readOnly => widget.project.status == ProjectStatus.finalizado;

  Future<void> _reload() async {
    final project = await _service.findById(widget.project.id!);
    final task = project.tasks.where((t) => t.id == _task.id).firstOrNull;
    if (task != null && mounted) setState(() => _task = task);
  }

  Future<void> _addManual() async {
    final result = await showDialog<(DateTime, DateTime)>(
      context: context,
      builder: (_) => const _ManualSessionDialog(),
    );
    if (result == null) return;
    await _service.addSession(_task.id!, result.$1, result.$2);
    await _reload();
    AsukaSnackbar.success('Tempo lançado').show();
  }

  Future<void> _delete(TaskSessionModel session) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir sessão?'),
        content: Text(
            '${_formatDay(session.start)}, ${formatSeconds(session.seconds)} serão removidos da task.'),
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
    if (confirm != true) return;
    await _service.deleteSession(session.id);
    await _reload();
  }

  @override
  Widget build(BuildContext context) {
    final sessions = _task.sessions;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: scheme.surface,
      appBar: AppBar(
        elevation: 0,
        iconTheme: IconThemeData(color: scheme.onSurface),
        backgroundColor: scheme.surface,
        title: Text(_task.name, style: TextStyle(color: scheme.onSurface)),
      ),
      floatingActionButton: _readOnly
          ? null
          : FloatingActionButton.extended(
              onPressed: _addManual,
              icon: const Icon(Icons.add),
              label: const Text('Lançar tempo'),
            ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Total: ${formatMinutes(_task.duration)}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          if (_task.note != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Text(_task.note!),
            ),
          Expanded(
            child: sessions.isEmpty
                ? const Center(
                    child: Text(
                        'Nenhuma sessão ainda.\n'
                        'Use o cronômetro ou "Lançar tempo".',
                        textAlign: TextAlign.center),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 80),
                    itemCount: sessions.length,
                    itemBuilder: (context, i) {
                      final s = sessions[i];
                      final end = s.end;
                      return ListTile(
                        title: Text(_formatDay(s.start)),
                        subtitle: Text(end == null
                            ? '${_formatTime(s.start)} – em andamento'
                            : '${_formatTime(s.start)} – ${_formatTime(end)}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(s.running ? '' : formatSeconds(s.seconds),
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),
                            if (!_readOnly && !s.running)
                              IconButton(
                                tooltip: 'Excluir sessão',
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () => _delete(s),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

String _two(int n) => n.toString().padLeft(2, '0');
String _formatDay(DateTime d) => '${_two(d.day)}/${_two(d.month)}/${d.year}';
String _formatTime(DateTime d) => '${_two(d.hour)}:${_two(d.minute)}';

/// Pede data, hora de início e duração; devolve (início, fim).
class _ManualSessionDialog extends StatefulWidget {
  const _ManualSessionDialog();

  @override
  State<_ManualSessionDialog> createState() => _ManualSessionDialogState();
}

class _ManualSessionDialogState extends State<_ManualSessionDialog> {
  final _durationEC = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  DateTime _day = DateTime.now();
  TimeOfDay _time = TimeOfDay.now();

  @override
  void dispose() {
    _durationEC.dispose();
    super.dispose();
  }

  Future<void> _pickDay() async {
    final now = DateTime.now();
    final day = await showDatePicker(
      context: context,
      initialDate: _day,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
    );
    if (day != null) setState(() => _day = day);
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(context: context, initialTime: _time);
    if (time != null) setState(() => _time = time);
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final minutes = parseHoursToMinutes(_durationEC.text)!;
    final start =
        DateTime(_day.year, _day.month, _day.day, _time.hour, _time.minute);
    Navigator.pop(context, (start, start.add(Duration(minutes: minutes))));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Lançar tempo'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calendar_today),
              title: Text(_formatDay(_day)),
              onTap: _pickDay,
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.schedule),
              title: Text('Início ${_time.format(context)}'),
              onTap: _pickTime,
            ),
            TextFormField(
              controller: _durationEC,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                label: Text('Duração em horas (ex.: 1,5)'),
              ),
              validator: (value) {
                final minutes = parseHoursToMinutes(value ?? '');
                if (minutes == null || minutes == 0) {
                  return 'Informe as horas, ex.: 2 ou 1,5';
                }
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        TextButton(onPressed: _save, child: const Text('Lançar')),
      ],
    );
  }
}

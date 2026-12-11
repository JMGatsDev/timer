import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:timer/app/core/notifications/timer_notification.dart';
import 'package:timer/app/core/settings/app_settings.dart';
import 'package:timer/app/services/projects/project_service.dart';

/// Lembretes (diário e prazos) e tema do app.
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _settings = Modular.get<AppSettings>();
  final _notifications = Modular.get<TimerNotification>();
  bool? _reminder;
  TimeOfDay _time = const TimeOfDay(hour: 18, minute: 0);
  bool _deadlines = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final reminder = await _settings.reminderEnabled;
    final time = await _settings.reminderTime;
    final deadlines = await _settings.deadlineAlerts;
    if (!mounted) return;
    setState(() {
      _reminder = reminder;
      _time = time;
      _deadlines = deadlines;
    });
  }

  Future<void> _saveReminder(bool enabled, TimeOfDay time) async {
    setState(() {
      _reminder = enabled;
      _time = time;
    });
    await _settings.setReminder(enabled, time);
    if (enabled) {
      await _notifications.requestPermission();
      await _notifications.scheduleDaily(time);
    } else {
      await _notifications.cancelDaily();
    }
  }

  Future<void> _saveDeadlines(bool enabled) async {
    setState(() => _deadlines = enabled);
    await _settings.setDeadlineAlerts(enabled);
    if (enabled) await _notifications.requestPermission();
    await Modular.get<ProjectService>().syncDeadlines();
  }

  @override
  Widget build(BuildContext context) {
    final reminder = _reminder;
    return Scaffold(
      appBar: AppBar(title: const Text('Configurações')),
      body: reminder == null
          ? const Center(child: CircularProgressIndicator.adaptive())
          : ListView(
              children: [
                const ListTile(title: Text('Lembretes')),
                SwitchListTile(
                  title: const Text('Lembrete diário'),
                  subtitle: Text('Todo dia às ${_time.format(context)}: '
                      '"Registrou suas horas hoje?"'),
                  value: reminder,
                  onChanged: (v) => _saveReminder(v, _time),
                ),
                ListTile(
                  enabled: reminder,
                  leading: const Icon(Icons.schedule),
                  title: const Text('Horário do lembrete'),
                  trailing: Text(_time.format(context)),
                  onTap: () async {
                    final time = await showTimePicker(
                        context: context, initialTime: _time);
                    if (time != null) await _saveReminder(true, time);
                  },
                ),
                SwitchListTile(
                  title: const Text('Avisar prazos'),
                  subtitle: const Text(
                      'Notificação às 9h do dia anterior ao prazo de cada projeto em andamento'),
                  value: _deadlines,
                  onChanged: _saveDeadlines,
                ),
                const Divider(),
                const ListTile(title: Text('Tema')),
                ValueListenableBuilder<ThemeMode>(
                  valueListenable: _settings.themeMode,
                  builder: (context, mode, _) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: SegmentedButton<ThemeMode>(
                      segments: const [
                        ButtonSegment(
                            value: ThemeMode.system, label: Text('Sistema')),
                        ButtonSegment(
                            value: ThemeMode.light, label: Text('Claro')),
                        ButtonSegment(
                            value: ThemeMode.dark, label: Text('Escuro')),
                      ],
                      selected: {mode},
                      onSelectionChanged: (v) =>
                          _settings.setThemeMode(v.first),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

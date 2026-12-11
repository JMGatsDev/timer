import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:home_widget/home_widget.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Notificações do app: cronômetro fixo com "Pausar", lembrete diário e aviso de prazo.
class TimerNotification {
  final _plugin = FlutterLocalNotificationsPlugin();

  /// Incrementado quando o cronômetro é pausado pela notificação,
  /// para as telas abertas recarregarem.
  final changes = ValueNotifier<int>(0);

  static const _pauseAction = 'pause';
  // ids: tasks usam o próprio id; lembrete e prazos ficam numa faixa separada
  static const _dailyId = 999999;
  static const _deadlineBase = 1000000;

  /// [onPause] recebe o id da task a pausar.
  Future<void> init(
      {required Future<void> Function(int taskId) onPause}) async {
    Future<void> handle(NotificationResponse response) async {
      final taskId = int.tryParse(response.payload ?? '');
      if (response.actionId != _pauseAction || taskId == null) return;
      await onPause(taskId);
      changes.value++;
    }

    tzdata.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
      onDidReceiveNotificationResponse: handle,
    );

    // app aberto pelo botão da notificação estando fechado
    final launch = await _plugin.getNotificationAppLaunchDetails();
    final response = launch?.notificationResponse;
    if ((launch?.didNotificationLaunchApp ?? false) && response != null) {
      await handle(response);
    }
  }

  Future<void> show(int taskId, String taskName, DateTime startedAt) async {
    await _updateWidget(taskId, taskName, startedAt);
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    await _plugin.show(
      id: taskId,
      title: taskName,
      body: 'Cronômetro rodando',
      payload: '$taskId',
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          'timer',
          'Cronômetro',
          channelDescription: 'Mostra o cronômetro das tasks em andamento',
          importance: Importance.low,
          priority: Priority.low,
          ongoing: true,
          autoCancel: false,
          onlyAlertOnce: true,
          showWhen: true,
          usesChronometer: true,
          when: startedAt.millisecondsSinceEpoch,
          actions: const [
            AndroidNotificationAction(
              _pauseAction,
              'Pausar',
              showsUserInterface: true,
              cancelNotification: true,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> cancel(int taskId) async {
    await _plugin.cancel(id: taskId);
    // limpa o widget só se ele estiver mostrando esta task
    final shown = await HomeWidget.getWidgetData<String>('taskId');
    if (shown == '$taskId') await _updateWidget(null, null, null);
  }

  /// Widget da tela inicial (TimerWidgetProvider no Android).
  Future<void> _updateWidget(
      int? taskId, String? taskName, DateTime? startedAt) async {
    try {
      await HomeWidget.saveWidgetData<String>('taskId', taskId?.toString());
      await HomeWidget.saveWidgetData<String>('task', taskName);
      await HomeWidget.saveWidgetData<String>(
          'project', taskName == null ? null : 'Cronômetro rodando');
      await HomeWidget.saveWidgetData<String>(
          'startedAt', startedAt?.millisecondsSinceEpoch.toString());
      await HomeWidget.updateWidget(androidName: 'TimerWidgetProvider');
    } catch (_) {
      // sem widget na tela inicial: nada a fazer
    }
  }

  Future<void> requestPermission() async => _plugin
      .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>()
      ?.requestNotificationsPermission();

  // horário local convertido para UTC: o fuso do aparelho não precisa ser lido
  tz.TZDateTime _utc(DateTime local) => tz.TZDateTime.from(local, tz.UTC);

  static const _reminderDetails = NotificationDetails(
    android: AndroidNotificationDetails(
      'reminders',
      'Lembretes',
      channelDescription: 'Lembrete diário e avisos de prazo',
    ),
  );

  /// Lembrete todo dia no horário [time].
  Future<void> scheduleDaily(TimeOfDay time) async {
    final now = DateTime.now();
    var next = DateTime(now.year, now.month, now.day, time.hour, time.minute);
    if (!next.isAfter(now)) next = next.add(const Duration(days: 1));
    await _plugin.zonedSchedule(
      id: _dailyId,
      title: 'Registrou suas horas hoje?',
      body: 'Abra o Job Timer e lance o tempo das suas tasks.',
      scheduledDate: _utc(next),
      notificationDetails: _reminderDetails,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> cancelDaily() => _plugin.cancel(id: _dailyId);

  /// Aviso às 9h do dia anterior ao prazo (se ainda não passou).
  Future<void> scheduleDeadline(
      int projectId, String name, DateTime deadline) async {
    final when = DateTime(deadline.year, deadline.month, deadline.day - 1, 9);
    await cancelDeadline(projectId);
    if (!when.isAfter(DateTime.now())) return;
    await _plugin.zonedSchedule(
      id: _deadlineBase + projectId,
      title: 'Prazo amanhã: $name',
      body: 'O projeto "$name" vence amanhã.',
      scheduledDate: _utc(when),
      notificationDetails: _reminderDetails,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  Future<void> cancelDeadline(int projectId) =>
      _plugin.cancel(id: _deadlineBase + projectId);
}

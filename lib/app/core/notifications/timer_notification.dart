import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Notificação fixa enquanto o cronômetro de uma task roda, com botão "Pausar".
class TimerNotification {
  final _plugin = FlutterLocalNotificationsPlugin();

  /// Incrementado quando o cronômetro é pausado pela notificação,
  /// para as telas abertas recarregarem.
  final changes = ValueNotifier<int>(0);

  static const _pauseAction = 'pause';

  /// [onPause] recebe o id da task a pausar.
  Future<void> init(
      {required Future<void> Function(int taskId) onPause}) async {
    Future<void> handle(NotificationResponse response) async {
      final taskId = int.tryParse(response.payload ?? '');
      if (response.actionId != _pauseAction || taskId == null) return;
      await onPause(taskId);
      changes.value++;
    }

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

  Future<void> cancel(int taskId) => _plugin.cancel(id: taskId);
}

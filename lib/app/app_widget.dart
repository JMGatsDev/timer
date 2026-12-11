import 'package:asuka/asuka.dart';
import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';
import 'package:timer/app/core/notifications/timer_notification.dart';
import 'package:timer/app/core/settings/app_settings.dart';
import 'package:timer/app/core/ui/app_confing_ui.dart';
import 'package:timer/app/services/projects/project_service.dart';

class AppWidget extends StatefulWidget {
  const AppWidget({super.key});

  @override
  State<AppWidget> createState() => _AppWidgetState();
}

class _AppWidgetState extends State<AppWidget> {
  final _settings = Modular.get<AppSettings>();

  @override
  void initState() {
    super.initState();
    _settings.load();
    Modular.get<TimerNotification>().init(
      onPause: (taskId) => Modular.get<ProjectService>().stopTask(taskId),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: _settings.themeMode,
      builder: (context, mode, _) => MaterialApp.router(
        builder: Asuka.builder,
        theme: AppConfingUi.theme,
        darkTheme: AppConfingUi.darkTheme,
        themeMode: mode,
        debugShowCheckedModeBanner: false,
        title: "Job Timer",
        routeInformationParser: Modular.routeInformationParser,
        routerDelegate: Modular.routerDelegate,
      ),
    );
  }
}

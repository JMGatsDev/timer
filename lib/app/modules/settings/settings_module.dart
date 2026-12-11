import 'package:flutter_modular/flutter_modular.dart';
import 'package:timer/app/modules/settings/settings_page.dart';

class SettingsModule extends Module {
  @override
  void routes(RouteManager r) {
    r.child('/', child: (context) => const SettingsPage());
    super.routes(r);
  }
}

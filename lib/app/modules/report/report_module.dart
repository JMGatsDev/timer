import 'package:flutter_modular/flutter_modular.dart';
import 'package:timer/app/modules/report/report_page.dart';

class ReportModule extends Module {
  @override
  void routes(RouteManager r) {
    r.child('/', child: (context) => const ReportPage());
    super.routes(r);
  }
}

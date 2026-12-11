import 'package:flutter_modular/flutter_modular.dart';
import 'package:timer/app/modules/project/task/controller/task_controller.dart';
import 'package:timer/app/modules/project/task/task_page.dart';
import 'package:timer/app/modules/project/task/task_sessions_page.dart';
import 'package:timer/app/view_model/project_model.dart';
import 'package:timer/app/view_model/project_task_model.dart';

class TaskModule extends Module {
  @override
  void binds(Injector i) {
    i.addLazySingleton(TaskController.new);
    super.binds(i);
  }

  @override
  void routes(RouteManager r) {
    r.child(
      '/',
      child: (context) {
        // argumento: (projeto, task a editar ou null para nova task)
        final (ProjectModel project, ProjectTaskModel? task) = r.args.data;
        return TaskPage(
          controller: Modular.get()..setProject(project, task),
          task: task,
        );
      },
    );
    r.child(
      '/sessions',
      child: (context) {
        final (ProjectModel project, ProjectTaskModel task) = r.args.data;
        return TaskSessionsPage(project: project, task: task);
      },
    );
    super.routes(r);
  }
}

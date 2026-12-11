import 'package:isar_community/isar.dart';
import 'package:timer/app/entities/task_session.dart';

part 'project_task.g.dart';

@Collection()
class ProjectTask {
  Id id = Isar.autoIncrement;
  late String name;
  // minutos registrados antes das sessões existirem (tasks antigas); novas ficam com 0
  late int duration;
  late DateTime created = DateTime.now();
  final sessions = IsarLinks<TaskSession>();
  bool done = false;
  String? note;
  List<String>? tags;
}

import 'package:isar_community/isar.dart';

part 'project_task.g.dart';

@Collection()
class ProjectTask {
  Id id = Isar.autoIncrement;
  late String name;
  // duração em minutos
  late int duration;
  late DateTime created = DateTime.now();
  // início do cronômetro em andamento (null = parado)
  DateTime? startedAt;
}

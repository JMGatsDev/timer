import 'package:isar_community/isar.dart';

part 'task_session.g.dart';

/// Um período trabalhado numa task (cronômetro ou lançamento manual).
@Collection()
class TaskSession {
  Id id = Isar.autoIncrement;
  late DateTime start;
  // null = cronômetro rodando
  DateTime? end;
}

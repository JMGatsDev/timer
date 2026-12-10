import 'package:isar_community/isar.dart';

abstract interface class Database {
  Future<Isar> openConnection();
}

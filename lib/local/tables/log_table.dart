import 'package:drift/drift.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:khesht/local/tables/person_table.dart';


class AppLog extends Table {
  TextColumn get uuid => text().withLength(min: 36, max: 36)();
  TextColumn get table => text()();
  TextColumn get kind => text()();
  TextColumn get log => text()();
  DateTimeColumn get logAt => dateTime()();

  @override
  Set<Column> get primaryKey => {uuid};
}
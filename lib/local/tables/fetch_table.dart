import 'package:drift/drift.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:khesht/local/tables/person_table.dart';


class Fetch extends Table {
  TextColumn get uuid => text().withLength(min: 36, max: 36)();
  TextColumn get table => text()();
  IntColumn get count => integer()();
  DateTimeColumn get fetchedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {uuid};
}
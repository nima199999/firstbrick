import 'package:drift/drift.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:khesht/local/tables/person_table.dart';

class Category extends Table {
  TextColumn get uuid => text().withLength(min: 36, max: 36)();
  TextColumn get factoryUuid => text().customConstraint('REFERENCES factory(uuid) ON DELETE CASCADE NOT NULL')();
  TextColumn get name => text()();
  BoolColumn get isActive => boolean()();
  DateTimeColumn get createdAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();


  TextColumn get syncStatus => text().withDefault(const Constant(SyncStatus.pending))();

  @override
  Set<Column> get primaryKey => {uuid};
}
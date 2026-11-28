import 'package:drift/drift.dart';
import 'package:khesht/utils/sync_status.dart';


class PersonRole extends Table {
  TextColumn get uuid => text().withLength(min: 36, max: 36)();
  TextColumn get personUuid => text().customConstraint('REFERENCES person(uuid) ON DELETE CASCADE NOT NULL')();
  TextColumn get role => text().nullable()();
  DateTimeColumn get createdAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();


  TextColumn get syncStatus => text().withDefault(const Constant(SyncStatus.pending))();

  @override
  Set<Column> get primaryKey => {uuid};
}
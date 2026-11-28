import 'package:drift/drift.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:khesht/local/tables/person_table.dart';

class Phone extends Table {
  TextColumn get uuid => text().withLength(min: 36, max: 36)();
  TextColumn get personUuid => text().customConstraint('REFERENCES person(uuid) ON DELETE CASCADE NOT NULL')();
  // A phone number may belong to more than one person in the server data.
  // Uniqueness is enforced by the record UUID, not by the phone value.
  TextColumn get phone => text().nullable()();
  TextColumn get tag => text().nullable()();
  DateTimeColumn get createdAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();


  TextColumn get syncStatus => text().withDefault(const Constant(SyncStatus.pending))();

  @override
  Set<Column> get primaryKey => {uuid};
}

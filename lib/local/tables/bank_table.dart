import 'package:drift/drift.dart';
import 'package:khesht/utils/sync_status.dart';

class Bank extends Table {

  TextColumn get uuid => text().withLength(min: 36, max: 36)();
  TextColumn get name => text().withLength(max: 225)();
  TextColumn get sender => text()();
  TextColumn get balanceKey => text()();
  TextColumn get accountNumber => text().withDefault(const Constant(''))();
  IntColumn get balance => integer().withDefault(const Constant(0))();
  DateTimeColumn get balanceDate => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();
  TextColumn get syncStatus =>
      text().withDefault(const Constant(SyncStatus.pending))();


  @override
  Set<Column> get primaryKey => {uuid};
}

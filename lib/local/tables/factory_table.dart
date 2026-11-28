import 'package:drift/drift.dart';
import 'package:khesht/utils/sync_status.dart';

class Factory extends Table {
  TextColumn get uuid => text().withLength(min: 36, max: 36)();
  TextColumn get name => text().unique()();
  TextColumn get address => text().nullable()();
  RealColumn get discount => real().nullable()();
  BoolColumn get isActive => boolean()();
  DateTimeColumn get createdAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();


  TextColumn get syncStatus => text().withDefault(const Constant(SyncStatus.pending))();

  @override
  Set<Column> get primaryKey => {uuid};
}
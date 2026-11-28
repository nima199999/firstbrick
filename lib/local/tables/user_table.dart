import 'package:drift/drift.dart';
import 'package:khesht/utils/sync_status.dart';

class User extends Table {
  TextColumn get uuid => text().withLength(min: 36, max: 36)(); // کلید اصلی
  TextColumn get name => text()();
  TextColumn get token => text().nullable()();
  TextColumn get phone => text().withLength(min: 11, max: 11).nullable()(); // DEFAULT NULL
  TextColumn get syncStatus => text().withDefault(const Constant(SyncStatus.pending))();

  @override
  Set<Column> get primaryKey => {uuid};
}

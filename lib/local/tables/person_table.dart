import 'package:drift/drift.dart';
import 'package:khesht/utils/sync_status.dart';

class Person extends Table {
  IntColumn get id => integer()();
  TextColumn get uuid => text().withLength(min: 36, max: 36)();
  TextColumn get name => text()();
  TextColumn get marketerUuid => text().nullable()();
  TextColumn get marketerDocumentMode => text().nullable()();
  TextColumn get marketerSmsCopyPhone => text().nullable()();
  TextColumn get introducedBy => text().nullable()();
  TextColumn get phone => text().nullable()();
  TextColumn get phone1 => text().nullable()();
  TextColumn get phone2 => text().nullable()();
  TextColumn get phone3 => text().nullable()();
  BoolColumn get isSelected => boolean().withDefault(const Constant(false))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  TextColumn get desc => text().nullable()();
  TextColumn get address => text().nullable()();
  IntColumn get organization => integer()();
  IntColumn get kind => integer()();
  TextColumn get car => text().nullable()();
  TextColumn get plate => text().nullable()();
  DateTimeColumn get createdAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();
  IntColumn get createdBy => integer().nullable()();
  IntColumn get updatedBy => integer().nullable()();
  IntColumn get monthlySalary => integer().withDefault(const Constant(0))();
  IntColumn get dailySalary => integer().withDefault(const Constant(0))();
  IntColumn get hourlySalary => integer().withDefault(const Constant(0))();
  BoolColumn get smsAllow => boolean().withDefault(const Constant(true))();

  TextColumn get syncStatus =>
      text().withDefault(const Constant(SyncStatus.pending))();

  @override
  Set<Column> get primaryKey => {uuid};
}

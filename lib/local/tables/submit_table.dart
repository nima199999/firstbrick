import 'package:drift/drift.dart';
import 'package:khesht/utils/sync_status.dart';

class Submit extends Table {
  TextColumn get uuid => text().withLength(min: 36, max: 36)();
  DateTimeColumn get date => dateTime()();
  TextColumn get driverUuid => text().nullable().customConstraint('REFERENCES person(uuid) ON DELETE CASCADE')();
  TextColumn get driverPhone => text().nullable()();
  TextColumn get invoiceUuid => text().nullable().customConstraint('REFERENCES invoice(uuid) ON DELETE CASCADE')();
  TextColumn get addressUuid => text().nullable().customConstraint('REFERENCES address(uuid) ON DELETE CASCADE')();
  RealColumn get weight => real().withDefault(Constant(0))();
  TextColumn get desc => text().nullable().withLength(max: 225)();
  BoolColumn get isByCustomer => boolean().withDefault(Constant(false))();
  BoolColumn get isTemp => boolean().withDefault(Constant(false))();
  IntColumn get fare => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();


  TextColumn get syncStatus => text().withDefault(const Constant(SyncStatus.pending))();

  @override
  Set<Column> get primaryKey => {uuid};
}

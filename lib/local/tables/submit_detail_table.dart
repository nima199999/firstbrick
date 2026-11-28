import 'package:drift/drift.dart';
import 'package:khesht/utils/sync_status.dart';

class SubmitDetail extends Table {
  TextColumn get uuid => text().withLength(min: 36, max: 36)();
  TextColumn get invoiceDetailUuid => text().nullable()();
  TextColumn get submitUuid => text().nullable().customConstraint(
    'REFERENCES submit(uuid) ON DELETE CASCADE',
  )();
  TextColumn get wareUuid => text().customConstraint(
    'REFERENCES ware(uuid) ON DELETE CASCADE NOT NULL',
  )();
  TextColumn get colorUuid => text().nullable().customConstraint(
    'REFERENCES color(uuid) ON DELETE CASCADE',
  )();
  TextColumn get supplierUuid => text().nullable().customConstraint(
    'REFERENCES person(uuid) ON DELETE CASCADE',
  )();
  TextColumn get wareHouseUuid => text().nullable().customConstraint(
    'REFERENCES wareHouse(uuid) ON DELETE CASCADE',
  )();
  IntColumn get wareHouseType => integer()();
  RealColumn get qty => real()();
  IntColumn get price => integer()();
  BoolColumn get warehouseCostFinal => boolean().nullable()();
  // Snapshot values keep old supplier purchases independent from later ware edits.
  TextColumn get wareNameSnapshot => text().nullable()();
  TextColumn get wareUnitSnapshot => text().nullable()();
  RealColumn get wareUnitWeightSnapshot => real().nullable()();
  IntColumn get wareNumberPerPackSnapshot => integer().nullable()();
  RealColumn get wareNumberPerMeterSnapshot => real().nullable()();
  RealColumn get wareLengthSnapshot => real().nullable()();
  RealColumn get wareWidthSnapshot => real().nullable()();
  RealColumn get wareThicknessSnapshot => real().nullable()();
  RealColumn get weight => real().withDefault(Constant(0))();
  IntColumn get costs => integer()();
  BoolColumn get fromLending => boolean().withDefault(Constant(false))();
  DateTimeColumn get createdAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();

  TextColumn get syncStatus =>
      text().withDefault(const Constant(SyncStatus.pending))();

  @override
  Set<Column> get primaryKey => {uuid};
}

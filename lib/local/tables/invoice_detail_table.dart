import 'package:drift/drift.dart';
import 'package:khesht/utils/sync_status.dart';

class InvoiceDetail extends Table {
  TextColumn get uuid => text().withLength(min: 36, max: 36)();
  TextColumn get invoiceUuid => text().customConstraint(
    'REFERENCES invoice(uuid) ON DELETE CASCADE NOT NULL',
  )();
  TextColumn get wareUuid => text().customConstraint(
    'REFERENCES ware(uuid) ON DELETE CASCADE NOT NULL',
  )();
  TextColumn get colorUuid => text().nullable().customConstraint(
    'REFERENCES color(uuid) ON DELETE CASCADE',
  )();
  IntColumn get row => integer()();
  RealColumn get qty => real()();
  IntColumn get price => integer()();
  IntColumn get buyPriceSnapshot => integer().nullable()();
  IntColumn get salePriceSnapshot => integer().nullable()();
  // Snapshot values keep old invoices independent from later ware edits.
  TextColumn get wareNameSnapshot => text().nullable()();
  TextColumn get wareUnitSnapshot => text().nullable()();
  RealColumn get wareUnitWeightSnapshot => real().nullable()();
  IntColumn get wareNumberPerPackSnapshot => integer().nullable()();
  RealColumn get wareNumberPerMeterSnapshot => real().nullable()();
  RealColumn get wareLengthSnapshot => real().nullable()();
  RealColumn get wareWidthSnapshot => real().nullable()();
  RealColumn get wareThicknessSnapshot => real().nullable()();
  DateTimeColumn get createdAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();
  BoolColumn get isMiscellaneous =>
      boolean().withDefault(const Constant(false))();

  TextColumn get syncStatus =>
      text().withDefault(const Constant(SyncStatus.pending))();

  @override
  Set<Column> get primaryKey => {uuid};
}

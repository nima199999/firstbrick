import 'package:drift/drift.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:khesht/local/tables/person_table.dart';

class Ware extends Table {
  TextColumn get uuid => text().withLength(min: 36, max: 36)();
  TextColumn get name => text()();
  TextColumn get categoryUuid => text().customConstraint(
    'REFERENCES category(uuid) ON DELETE CASCADE NOT NULL',
  )();
  TextColumn get unit => text()();
  RealColumn get unitWeight => real().nullable()();
  IntColumn get numberPerPack => integer().nullable()();
  RealColumn get numberPerMeter => real().nullable()();
  IntColumn get buyPrice => integer().nullable()();
  IntColumn get salePrice => integer().nullable()();
  DateTimeColumn get salePriceUpdatedAt => dateTime().nullable()();
  RealColumn get factoryDiscount => real().nullable()();
  RealColumn get length => real().nullable()();
  RealColumn get width => real().nullable()();
  RealColumn get thickness => real().nullable()();
  BoolColumn get isService => boolean()();
  BoolColumn get isActive => boolean()();
  DateTimeColumn get createdAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();

  TextColumn get syncStatus =>
      text().withDefault(const Constant(SyncStatus.pending))();

  @override
  Set<Column> get primaryKey => {uuid};
}

import 'package:drift/drift.dart';
import 'package:khesht/utils/sync_status.dart';

class Invoice extends Table {
  IntColumn get id => integer()();
  TextColumn get uuid => text().withLength(min: 36, max: 36)();
  DateTimeColumn get date => dateTime()();
  TextColumn get customerUuid => text().customConstraint(
    'REFERENCES person(uuid) ON DELETE CASCADE NOT NULL',
  )();
  TextColumn get marketerUuid => text().nullable()();
  TextColumn get addressUuid => text().nullable().customConstraint(
    'REFERENCES address(uuid) ON DELETE CASCADE',
  )();
  TextColumn get orderBy => text().nullable().withLength(max: 225)();
  TextColumn get desc => text().nullable().withLength(max: 225)();
  RealColumn get total => real().withDefault(const Constant(0))();
  RealColumn get discount => real().withDefault(const Constant(0))();
  RealColumn get remain => real().withDefault(const Constant(0))();
  RealColumn get totalWeight => real().withDefault(const Constant(0))();
  RealColumn get remainWeight => real().withDefault(const Constant(0))();
  BoolColumn get isArchive => boolean().withDefault(const Constant(false))();
  BoolColumn get isMark => boolean().withDefault(const Constant(false))();
  BoolColumn get isTemp => boolean().withDefault(const Constant(false))();
  BoolColumn get smsAllow => boolean().withDefault(const Constant(false))();
  BoolColumn get smsSent => boolean().withDefault(const Constant(false))();
  IntColumn get createdBy => integer().nullable()();
  IntColumn get updatedBy => integer().nullable()();
  DateTimeColumn get createdAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();

  TextColumn get syncStatus =>
      text().withDefault(const Constant(SyncStatus.pending))();

  @override
  Set<Column> get primaryKey => {uuid};
}

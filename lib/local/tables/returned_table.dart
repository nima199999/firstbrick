import 'package:drift/drift.dart';
import 'package:khesht/utils/sync_status.dart';

class Returned extends Table {
  TextColumn get uuid => text().withLength(min: 36, max: 36)();
  TextColumn get customerUuid => text().customConstraint('REFERENCES person(uuid) ON DELETE CASCADE')();
  TextColumn get supplierUuid => text().nullable().customConstraint('REFERENCES person(uuid) ON DELETE CASCADE')();
  TextColumn get invoiceUuid => text().nullable().customConstraint('REFERENCES invoice(uuid) ON DELETE CASCADE')();
  TextColumn get submitDetailsUuid => text().nullable().customConstraint('REFERENCES submitDetail(uuid) ON DELETE CASCADE')();
  TextColumn get wareUuid => text().customConstraint('REFERENCES ware(uuid) ON DELETE CASCADE NOT NULL')();
  TextColumn get colorUuid => text().nullable().customConstraint('REFERENCES color(uuid) ON DELETE CASCADE')();
  RealColumn get qty => real()();
  IntColumn get price => integer()();
  RealColumn get weight => real().withDefault(Constant(0))();
  IntColumn get type => integer()(); // اگر نوع به صورت عددی ذخیره می‌شود
  TextColumn get desc => text().nullable()();
  DateTimeColumn get date => dateTime()();
  RealColumn get remain => real().withDefault(Constant(0))(); // مقدار باقی‌مانده
  BoolColumn get isTemp => boolean().withDefault(Constant(false))(); // وضعیت موقت

  DateTimeColumn get createdAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();


  TextColumn get syncStatus => text().withDefault(const Constant(SyncStatus.pending))();

  @override
  Set<Column> get primaryKey => {uuid};
}


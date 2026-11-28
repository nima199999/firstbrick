import 'package:drift/drift.dart';
import 'package:khesht/utils/sync_status.dart';

class Pay extends Table {
  TextColumn get uuid => text().withLength(min: 36, max: 36)(); // شناسه یکتا
  DateTimeColumn get date => dateTime()(); // تاریخ تراکنش
  TextColumn get personUuid =>text().nullable().customConstraint('REFERENCES person(uuid) ON DELETE CASCADE')(); // شناسه فرد (FK به جدول افراد)
  TextColumn get payMethod => text()(); // روش پرداخت: cheque, cash, pos,...
  IntColumn get amount => integer()(); // مبلغ
  TextColumn get desc => text().nullable()();
  TextColumn get type => text()(); // نوع: receive | pay
  TextColumn? get chequeUuid => text().nullable()(); // اگر پرداخت با چک بود، FK به جدول cheques
  DateTimeColumn get createdAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();


  TextColumn get syncStatus => text().withDefault(const Constant(SyncStatus.pending))();

  @override
  Set<Column> get primaryKey => {uuid};
}

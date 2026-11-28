import 'package:drift/drift.dart';
import 'package:khesht/utils/sync_status.dart';

class Cheque extends Table {
  TextColumn get uuid => text().withLength(min: 36, max: 36)();
  DateTimeColumn get date => dateTime()(); // تاریخ سررسید چک
  TextColumn get code => text().nullable()(); // شماره چک
  TextColumn get bank => text().nullable()(); // نام بانک
  IntColumn get bankCode => integer().nullable()(); // کد شعبه
  TextColumn get owner => text()(); // نام صاحب حساب چک
  TextColumn get receiver => text().nullable()(); // نام دریافت کننده
  TextColumn get receiverCode => text().nullable().withLength(min: 10, max: 10)(); // کد ملی دریافت کننده
  IntColumn get amount => integer()(); // مبلغ
  TextColumn get status => text()(); // وضعیت چک
  TextColumn get serie => text().nullable()(); // سری چک
  TextColumn get sayad => text().nullable()(); // کد صیاد
  BoolColumn get sentBank => boolean().withDefault(const Constant(false))();  // به بانک ارسال شده؟
  BoolColumn get isRegistered => boolean().withDefault(const Constant(false))();  // در صیاد ثبت شده ؟
  DateTimeColumn get createdAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();


  TextColumn get syncStatus => text().withDefault(const Constant(SyncStatus.pending))();

  @override
  Set<Column> get primaryKey => {uuid};
}

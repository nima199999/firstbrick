import 'package:drift/drift.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/local/tables/phone_table.dart';
import 'package:khesht/utils/sync_status.dart';

part 'phone_dao.g.dart';

@DriftAccessor(tables: [Phone])
class PhoneDao extends DatabaseAccessor<AppDatabase> with _$PhoneDaoMixin {
  final AppDatabase db;

  PhoneDao(this.db) : super(db);

  //دریافت همه
  Future<List<PhoneData>> getAllPhone() => select(phone).get();

  Future<int> countPhones() async {
    final query = selectOnly(phone)..addColumns([countAll()]);
    final result = await query.getSingle();
    return result.read<int>(countAll()) ?? 0;
  }


  // دریافت رکوردهایی که نیاز به همگام‌سازی دارند
  Future<List<PhoneData>> getPendingRecords() async {
    return await (select(phone)..where((tbl) => tbl.syncStatus.equals(SyncStatus.pending))).get();
  }

  // دریافت رکوردهایی که حذف شده اند
  Future<List<PhoneData>> getDeletedRecords() async {
    return await (select(phone)..where((tbl) => tbl.syncStatus.equals(SyncStatus.deleted))).get();
  }

  // افزودن رکورد جدید
  Future<int> insertPhone(PhoneCompanion item) async {
    return await into(phone).insert(item);
  }

  // افزودن لیستی از رکوردهای جدید
  Future<void> insertPhones(List<PhoneCompanion> phoneList) async {
    await batch((batch) {
      batch.insertAllOnConflictUpdate(phone, phoneList);
    });
  }

  // آپدیت لیستی از رکوردهای جدید
  Future<void> updatePhones(List<PhoneCompanion> phoneList) async {
    await batch((batch) {
      for(final p in phoneList){
        batch.update(phone, p,);
      }
    });
  }

  // به‌روزرسانی رکورد
  Future<bool> updatePhone(PhoneCompanion item) async {
    return await update(phone).replace(item.copyWith(syncStatus: const Value(SyncStatus.pending)));
  }

  // حذف رکورد
  Future<int> deletePhone(String uuid) async {
    return await (delete(phone)..where((tbl) => tbl.uuid.equals(uuid))).go();
  }

  // به‌روزرسانی وضعیت همگام‌سازی
  Future<void> updateSyncStatus(String uuid, String status, DateTime updatedAt) async {
    await (update(phone)..where((tbl) => tbl.uuid.equals(uuid))).write(PhoneCompanion(syncStatus: Value(status),updatedAt: Value(updatedAt)));
  }


  //  دریافت بزرگترین مقدار updated_at
  Future<DateTime?> getLatestUpdatedAt() async {
    // استفاده از کوئری سفارشی برای دریافت بزرگترین مقدار updated_at
    final query = selectOnly(phone)
      ..addColumns([phone.updatedAt])
      ..orderBy([OrderingTerm(expression: phone.updatedAt, mode: OrderingMode.desc)])
      ..limit(1);

    final result = await query.getSingleOrNull();

    return result?.read(phone.updatedAt);
  }


  // تعداد ردیف های در انتظار ارسال به سرور
  Future<int> getPendingCount() async {
    final query = selectOnly(phone)
      ..addColumns([countAll()])
      ..where(phone.syncStatus.equals(SyncStatus.pending));

    final result = await query.getSingle();
    return result.read<int>(countAll()) ?? 0;
  }

  //گوش دادن به تغییرات بصورت دائمی
  Stream<int> watchPendingCount() {
    final query = selectOnly(phone)
      ..addColumns([countAll()])
      ..where(phone.syncStatus.isIn([SyncStatus.pending,SyncStatus.deleted]));

    return query.watchSingle().map((row) => row.read<int>(countAll()) ?? 0);
  }


  Future<List<PhoneData>> getPhonesForCustomer(String personUuid) {
    return (select(phone)..where((tbl) => tbl.personUuid.equals(personUuid))).get();
  }

  //بررسی وجود شماره تماس
  Future<List<PhoneData>> checkPhoneExists(
      String phoneNumber, {
        bool similar = false,
      }) async {
    final query = select(phone)
      ..where((tbl) {
        if (similar) {
          return tbl.phone.contains(phoneNumber);
        } else {
          return tbl.phone.equals(phoneNumber);
        }
      });

    return await query.get();
  }

}

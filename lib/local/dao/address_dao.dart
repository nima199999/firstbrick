import 'package:drift/drift.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/local/tables/address_table.dart';
import 'package:khesht/utils/sync_status.dart';

part 'address_dao.g.dart';

@DriftAccessor(tables: [Address])
class AddressDao extends DatabaseAccessor<AppDatabase> with _$AddressDaoMixin {
  final AppDatabase db;

  AddressDao(this.db) : super(db);

  //دریافت همه
  Future<List<AddressData>> getAllAddress() => select(address).get();


  // دریافت رکوردهایی که نیاز به همگام‌سازی دارند
  Future<List<AddressData>> getPendingRecords() async {
    return await (select(address)..where((tbl) => tbl.syncStatus.equals(SyncStatus.pending))).get();
  }

  // دریافت رکوردهایی که حذف شده اند
  Future<List<AddressData>> getDeletedRecords() async {
    return await (select(address)..where((tbl) => tbl.syncStatus.equals(SyncStatus.deleted))).get();
  }

  // افزودن رکورد جدید
  Future<int> insertAddress(AddressCompanion item) async {
    return await into(address).insert(item);
  }

  // افزودن لیستی از رکوردهای جدید
  Future<void> insertAddresss(List<AddressCompanion> addressList) async {
    await batch((batch) {
      batch.insertAllOnConflictUpdate(address, addressList);
    });
  }

  // آپدیت لیستی از رکوردهای جدید
  Future<void> updateAddresss(List<AddressCompanion> addressList) async {
    await batch((batch) {
      for(final p in addressList){
        batch.update(address, p,);
      }
    });
  }

  // به‌روزرسانی رکورد
  Future<bool> updateAddress(AddressCompanion item) async {
    return await update(address).replace(item.copyWith(syncStatus: const Value(SyncStatus.pending)));
  }

  // حذف رکورد
  Future<int> deleteAddress(String uuid) async {
    return await (delete(address)..where((tbl) => tbl.uuid.equals(uuid))).go();
  }

  // به‌روزرسانی وضعیت همگام‌سازی
  Future<void> updateSyncStatus(String uuid, String status, DateTime updatedAt) async {
    await (update(address)..where((tbl) => tbl.uuid.equals(uuid))).write(AddressCompanion(syncStatus: Value(status),updatedAt: Value(updatedAt)));
  }


  //  دریافت بزرگترین مقدار updated_at
  Future<DateTime?> getLatestUpdatedAt() async {
    // استفاده از کوئری سفارشی برای دریافت بزرگترین مقدار updated_at
    final query = selectOnly(address)
      ..addColumns([address.updatedAt])
      ..orderBy([OrderingTerm(expression: address.updatedAt, mode: OrderingMode.desc)])
      ..limit(1);

    final result = await query.getSingleOrNull();

    return result?.read(address.updatedAt);
  }


  // تعداد ردیف های در انتظار ارسال به سرور
  Future<int> getPendingCount() async {
    final query = selectOnly(address)
      ..addColumns([countAll()])
      ..where(address.syncStatus.equals(SyncStatus.pending));

    final result = await query.getSingle();
    return result.read<int>(countAll()) ?? 0;
  }

  //گوش دادن به تغییرات بصورت دائمی
  Stream<int> watchPendingCount() {
    final query = selectOnly(address)
      ..addColumns([countAll()])
      ..where(address.syncStatus.isIn([SyncStatus.pending,SyncStatus.deleted]));

    return query.watchSingle().map((row) => row.read<int>(countAll()) ?? 0);
  }


  //دریافت لیست آدرس های یک مشتری
  Future<List<AddressData>> getAddressesForCustomer(String personUuid) {
    return (select(address)..where((tbl) => tbl.personUuid.equals(personUuid))).get();
  }

}
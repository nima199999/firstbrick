import 'package:drift/drift.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/local/tables/factory_table.dart';
import 'package:khesht/utils/sync_status.dart';

part 'factory_dao.g.dart';

@DriftAccessor(tables: [Factory])
class FactoryDao extends DatabaseAccessor<AppDatabase> with _$FactoryDaoMixin {
  final AppDatabase db;

  FactoryDao(this.db) : super(db);

  //دریافت همه
  Future<List<FactoryData>> getAllFactory() => select(factory).get();


  // دریافت یک کارخانه
  Future<FactoryData?> getFactory(String uuid) async {
    return await (select(factory)..where((tbl) => tbl.uuid.equals(uuid))).getSingleOrNull();
  }


  // دریافت رکوردهایی که نیاز به همگام‌سازی دارند
  Future<List<FactoryData>> getPendingRecords() async {
    return await (select(factory)..where((tbl) => tbl.syncStatus.equals(SyncStatus.pending))).get();
  }

  // دریافت رکوردهایی که حذف شده اند
  Future<List<FactoryData>> getDeletedRecords() async {
    return await (select(factory)..where((tbl) => tbl.syncStatus.equals(SyncStatus.deleted))).get();
  }

  // افزودن رکورد جدید
  Future<int> insertFactory(FactoryCompanion item) async {
    return await into(factory).insert(item);
  }

  // افزودن لیستی از رکوردهای جدید
  Future<void> insertFactories(List<FactoryCompanion> factoryList) async {
      await batch((batch) {
            batch.insertAllOnConflictUpdate(factory, factoryList);
          });
  }

  // آپدیت لیستی از رکوردهای جدید
  Future<void> updateFactorys(List<FactoryCompanion> factoryList) async {
    await batch((batch) {
      for(final p in factoryList){
        batch.update(factory, p,);
      }
    });
  }

  // به‌روزرسانی رکورد
  Future<bool> updateFactory(FactoryCompanion item) async {
    return await update(factory).replace(item.copyWith(syncStatus: const Value(SyncStatus.pending)));
  }

  // حذف رکورد
  Future<int> deleteFactory(String uuid) async {
    return await (delete(factory)..where((tbl) => tbl.uuid.equals(uuid))).go();
  }

  // به‌روزرسانی وضعیت همگام‌سازی
  Future<void> updateSyncStatus(String uuid, String status, DateTime updatedAt) async {
    await (update(factory)..where((tbl) => tbl.uuid.equals(uuid))).write(FactoryCompanion(syncStatus: Value(status),updatedAt: Value(updatedAt)));
  }


  //  دریافت بزرگترین مقدار updated_at
  Future<DateTime?> getLatestUpdatedAt() async {
    // استفاده از کوئری سفارشی برای دریافت بزرگترین مقدار updated_at
    final query = selectOnly(factory)
      ..addColumns([factory.updatedAt])
      ..orderBy([OrderingTerm(expression: factory.updatedAt, mode: OrderingMode.desc)])
      ..limit(1);

    final result = await query.getSingleOrNull();

    return result?.read(factory.updatedAt);
  }


  // تعداد ردیف های در انتظار ارسال به سرور
  Future<int> getPendingCount() async {
    final query = selectOnly(factory)
      ..addColumns([countAll()])
      ..where(factory.syncStatus.equals(SyncStatus.pending));

    final result = await query.getSingle();
    return result.read<int>(countAll()) ?? 0;
  }

  //گوش دادن به تغییرات بصورت دائمی
  Stream<int> watchPendingCount() {
    final query = selectOnly(factory)
      ..addColumns([countAll()])
      ..where(factory.syncStatus.isIn([SyncStatus.pending,SyncStatus.deleted]));

    return query.watchSingle().map((row) => row.read<int>(countAll()) ?? 0);
  }


}
import 'package:drift/drift.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/local/tables/color_table.dart';
import 'package:khesht/utils/sync_status.dart';

part 'color_dao.g.dart';

@DriftAccessor(tables: [Color])
class ColorDao extends DatabaseAccessor<AppDatabase> with _$ColorDaoMixin {
  final AppDatabase db;

  ColorDao(this.db) : super(db);

  // دریافت یک دسته بندی
  Future<ColorData?> getColor(String uuid) async {
    return await (select(color)..where((tbl) => tbl.uuid.equals(uuid))).getSingleOrNull();
  }

  //دریافت همه
  Future<List<ColorData>> getAllColor() => select(color).get();


  // دریافت رکوردهایی که نیاز به همگام‌سازی دارند
  Future<List<ColorData>> getPendingRecords() async {
    return await (select(color)..where((tbl) => tbl.syncStatus.equals(SyncStatus.pending))).get();
  }

  // دریافت رکوردهایی که حذف شده اند
  Future<List<ColorData>> getDeletedRecords() async {
    return await (select(color)..where((tbl) => tbl.syncStatus.equals(SyncStatus.deleted))).get();
  }

  // افزودن رکورد جدید
  Future<int> insertColor(ColorCompanion item) async {
    return await into(color).insert(item);
  }

  // افزودن لیستی از رکوردهای جدید
  Future<void> insertColors(List<ColorCompanion> colorList) async {
    await batch((batch) {
      batch.insertAllOnConflictUpdate(color, colorList);
    });
  }

  // آپدیت لیستی از رکوردهای جدید
  Future<void> updateColors(List<ColorCompanion> colorList) async {
    await batch((batch) {
      for(final p in colorList){
        batch.update(color, p,);
      }
    });
  }

  // به‌روزرسانی رکورد
  Future<bool> updateColor(ColorCompanion item) async {
    return await update(color).replace(item.copyWith(syncStatus: const Value(SyncStatus.pending)));
  }

  // حذف رکورد
  Future<int> deleteColor(String uuid) async {
    return await (delete(color)..where((tbl) => tbl.uuid.equals(uuid))).go();
  }

  // به‌روزرسانی وضعیت همگام‌سازی
  Future<void> updateSyncStatus(String uuid, String status, DateTime updatedAt) async {
    await (update(color)..where((tbl) => tbl.uuid.equals(uuid))).write(ColorCompanion(syncStatus: Value(status),updatedAt: Value(updatedAt)));
  }


  //  دریافت بزرگترین مقدار updated_at
  Future<DateTime?> getLatestUpdatedAt() async {
    // استفاده از کوئری سفارشی برای دریافت بزرگترین مقدار updated_at
    final query = selectOnly(color)
      ..addColumns([color.updatedAt])
      ..orderBy([OrderingTerm(expression: color.updatedAt, mode: OrderingMode.desc)])
      ..limit(1);

    final result = await query.getSingleOrNull();

    return result?.read(color.updatedAt);
  }


  // تعداد ردیف های در انتظار ارسال به سرور
  Future<int> getPendingCount() async {
    final query = selectOnly(color)
      ..addColumns([countAll()])
      ..where(color.syncStatus.equals(SyncStatus.pending));

    final result = await query.getSingle();
    return result.read<int>(countAll()) ?? 0;
  }

  //گوش دادن به تغییرات بصورت دائمی
  Stream<int> watchPendingCount() {
    final query = selectOnly(color)
      ..addColumns([countAll()])
      ..where(color.syncStatus.isIn([SyncStatus.pending,SyncStatus.deleted]));

    return query.watchSingle().map((row) => row.read<int>(countAll()) ?? 0);
  }


}
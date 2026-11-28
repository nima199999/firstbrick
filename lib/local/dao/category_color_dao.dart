import 'package:drift/drift.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/local/tables/category_color_table.dart';
import 'package:khesht/utils/sync_status.dart';

part 'category_color_dao.g.dart';

@DriftAccessor(tables: [CategoryColor])
class CategoryColorDao extends DatabaseAccessor<AppDatabase> with _$CategoryColorDaoMixin {
  final AppDatabase db;

  CategoryColorDao(this.db) : super(db);

  //دریافت همه
  Future<List<CategoryColorData>> getAllCategoryColor() => select(categoryColor).get();



  // دریافت رنگ های یک دسته بندی
  Future<List<CategoryColorData>> getCategoryColors(String categoryUuid) async {
    return await (select(categoryColor)..where((tbl) => tbl.categoryUuid.equals(categoryUuid))).get();
  }


  // دریافت رکوردهایی که نیاز به همگام‌سازی دارند
  Future<List<CategoryColorData>> getPendingRecords() async {
    return await (select(categoryColor)..where((tbl) => tbl.syncStatus.equals(SyncStatus.pending))).get();
  }

  // دریافت رکوردهایی که حذف شده اند
  Future<List<CategoryColorData>> getDeletedRecords() async {
    return await (select(categoryColor)..where((tbl) => tbl.syncStatus.equals(SyncStatus.deleted))).get();
  }

  // افزودن رکورد جدید
  Future<int> insertCategoryColor(CategoryColorCompanion item) async {
    return await into(categoryColor).insert(item);
  }

  // افزودن لیستی از رکوردهای جدید
  Future<void> insertCategoryColors(List<CategoryColorCompanion> categoryColorList) async {
    await batch((batch) {
      batch.insertAllOnConflictUpdate(categoryColor, categoryColorList);
    });
  }

  // آپدیت لیستی از رکوردهای جدید
  Future<void> updateCategoryColors(List<CategoryColorCompanion> categoryColorList) async {
    await batch((batch) {
      for(final p in categoryColorList){
        batch.update(categoryColor, p,);
      }
    });
  }

  // به‌روزرسانی رکورد
  Future<bool> updateCategoryColor(CategoryColorCompanion item) async {
    return await update(categoryColor).replace(item.copyWith(syncStatus: const Value(SyncStatus.pending)));
  }

  // حذف رکورد
  Future<int> deleteCategoryColor(String uuid) async {
    return await (delete(categoryColor)..where((tbl) => tbl.uuid.equals(uuid))).go();
  }

  // به‌روزرسانی وضعیت همگام‌سازی
  Future<void> updateSyncStatus(String uuid, String status, DateTime updatedAt) async {
    await (update(categoryColor)..where((tbl) => tbl.uuid.equals(uuid))).write(CategoryColorCompanion(syncStatus: Value(status),updatedAt: Value(updatedAt)));
  }


  //  دریافت بزرگترین مقدار updated_at
  Future<DateTime?> getLatestUpdatedAt() async {
    // استفاده از کوئری سفارشی برای دریافت بزرگترین مقدار updated_at
    final query = selectOnly(categoryColor)
      ..addColumns([categoryColor.updatedAt])
      ..orderBy([OrderingTerm(expression: categoryColor.updatedAt, mode: OrderingMode.desc)])
      ..limit(1);

    final result = await query.getSingleOrNull();

    return result?.read(categoryColor.updatedAt);
  }


  // تعداد ردیف های در انتظار ارسال به سرور
  Future<int> getPendingCount() async {
    final query = selectOnly(categoryColor)
      ..addColumns([countAll()])
      ..where(categoryColor.syncStatus.equals(SyncStatus.pending));

    final result = await query.getSingle();
    return result.read<int>(countAll()) ?? 0;
  }

  //گوش دادن به تغییرات بصورت دائمی
  Stream<int> watchPendingCount() {
    final query = selectOnly(categoryColor)
      ..addColumns([countAll()])
      ..where(categoryColor.syncStatus.isIn([SyncStatus.pending,SyncStatus.deleted]));

    return query.watchSingle().map((row) => row.read<int>(countAll()) ?? 0);
  }


}
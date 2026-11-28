import 'package:drift/drift.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/local/tables/category_color_table.dart';
import 'package:khesht/local/tables/category_table.dart';
import 'package:khesht/local/tables/color_table.dart';
import 'package:khesht/local/tables/ware_table.dart';
import 'package:khesht/utils/sync_status.dart';

part 'category_dao.g.dart';

@DriftAccessor(tables: [Category, CategoryColor, Color, Ware])
class CategoryDao extends DatabaseAccessor<AppDatabase>
    with _$CategoryDaoMixin {
  final AppDatabase db;

  CategoryDao(this.db) : super(db);

  //دریافت همه
  Future<List<CategoryData>> getAllCategory() => select(category).get();

  // دریافت یک دسته بندی
  Future<CategoryData?> getCategory(String uuid) async {
    return await (select(
      category,
    )..where((tbl) => tbl.uuid.equals(uuid))).getSingleOrNull();
  }

  // دریافت رکوردهایی که نیاز به همگام‌سازی دارند
  Future<List<CategoryData>> getPendingRecords() async {
    return await (select(
      category,
    )..where((tbl) => tbl.syncStatus.equals(SyncStatus.pending))).get();
  }

  // دریافت رکوردهایی که حذف شده اند
  Future<List<CategoryData>> getDeletedRecords() async {
    return await (select(
      category,
    )..where((tbl) => tbl.syncStatus.equals(SyncStatus.deleted))).get();
  }

  // دریافت دسته بندی های یک کارخانه
  Future<List<CategoryData>> getFactoryCategories(String factoryUuid) async {
    return await (select(
      category,
    )..where((tbl) => tbl.factoryUuid.equals(factoryUuid))).get();
  }

  // افزودن رکورد جدید
  Future<int> insertCategory(CategoryCompanion item) async {
    return await into(category).insert(item);
  }

  // افزودن لیستی از رکوردهای جدید
  Future<void> insertCategories(List<CategoryCompanion> categoryList) async {
    try {
      await batch((batch) {
        batch.insertAllOnConflictUpdate(category, categoryList);
      });
    } catch (e) {
      print(e);
    }
  }

  // آپدیت لیستی از رکوردهای جدید
  Future<void> updateCategorys(List<CategoryCompanion> categoryList) async {
    await batch((batch) {
      for (final p in categoryList) {
        batch.update(category, p);
      }
    });
  }

  // به‌روزرسانی رکورد
  Future<bool> updateCategory(CategoryCompanion item) async {
    return await update(category)
        .replace(item.copyWith(syncStatus: const Value(SyncStatus.pending)));
  }

  Future<void> updateFactoryUuid(String uuid, String factoryUuid) async {
    await (update(category)..where((tbl) => tbl.uuid.equals(uuid))).write(
      CategoryCompanion(factoryUuid: Value(factoryUuid)),
    );
  }

  // حذف رکورد
  Future<int> deleteCategory(String uuid) async {
    return await (delete(category)..where((tbl) => tbl.uuid.equals(uuid))).go();
  }

  // به‌روزرسانی وضعیت همگام‌سازی
  Future<void> updateSyncStatus(
    String uuid,
    String status,
    DateTime updatedAt,
  ) async {
    await (update(category)..where((tbl) => tbl.uuid.equals(uuid))).write(
      CategoryCompanion(syncStatus: Value(status), updatedAt: Value(updatedAt)),
    );
  }

  //  دریافت بزرگترین مقدار updated_at
  Future<DateTime?> getLatestUpdatedAt() async {
    // استفاده از کوئری سفارشی برای دریافت بزرگترین مقدار updated_at
    final query = selectOnly(category)
      ..addColumns([category.updatedAt])
      ..orderBy([
        OrderingTerm(expression: category.updatedAt, mode: OrderingMode.desc),
      ])
      ..limit(1);

    final result = await query.getSingleOrNull();

    return result?.read(category.updatedAt);
  }

  // تعداد ردیف های در انتظار ارسال به سرور
  Future<int> getPendingCount() async {
    final query = selectOnly(category)
      ..addColumns([countAll()])
      ..where(category.syncStatus.equals(SyncStatus.pending));

    final result = await query.getSingle();
    return result.read<int>(countAll()) ?? 0;
  }

  //گوش دادن به تغییرات بصورت دائمی
  Stream<int> watchPendingCount() {
    final query = selectOnly(category)
      ..addColumns([countAll()])
      ..where(
        category.syncStatus.isIn([SyncStatus.pending, SyncStatus.deleted]),
      );

    return query.watchSingle().map((row) => row.read<int>(countAll()) ?? 0);
  }

  // تعداد ردیف های در انتظار ارسال به سرور
  Future<CategoryComplete?> getCategoryComplete(String uuid) async {
    final query = (select(category)..where((c) => c.uuid.equals(uuid))).join([
      innerJoin(
        categoryColor,
        category.uuid.equalsExp(categoryColor.categoryUuid),
      ),
      innerJoin(color, categoryColor.colorUuid.equalsExp(color.uuid)),
    ]);

    final result = await query.get();

    if (result.isEmpty) return null;

    final categoryData = result.first.readTable(category);
    final List<CategoryColorWithColor> categoryColorList = result
        .map((row) {
          final categoryColorData = row.readTable(categoryColor);
          final colorData = row.readTable(color);
          return CategoryColorWithColor(
            categoryColorData: categoryColorData,
            color: colorData,
          );
        })
        .toSet()
        .toList();

    // دریافت لیست کالاهای دسته‌بندی
    final wareQuery = select(ware)
      ..where(
        (w) =>
            w.categoryUuid.equals(uuid) &
            w.syncStatus.isNotIn([
              SyncStatus.deleted,
              SyncStatus.deletedSynced,
            ]),
      );
    final waresList = (await wareQuery.get())
        .toSet()
        .toList(); // حذف موارد تکراری

    return CategoryComplete(
      category: categoryData,
      categoryColors: categoryColorList,
      wares: waresList,
    );
  }
}

class CategoryComplete {
  final CategoryData category;
  final List<CategoryColorWithColor> categoryColors;
  final List<WareData> wares;

  CategoryComplete({
    required this.category,
    required this.wares,
    required this.categoryColors,
  });
}

class CategoryColorWithColor {
  final CategoryColorData categoryColorData;
  final ColorData color;

  CategoryColorWithColor({
    required this.categoryColorData,
    required this.color,
  });
}

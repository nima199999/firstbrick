import 'package:drift/drift.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/local/models/category.dart';
import 'package:khesht/local/models/submit_detail.dart';
import 'package:khesht/local/models/ware.dart';
import 'package:khesht/local/models/ware_house.dart';
import 'package:khesht/local/models/ware_house_stock.dart';
import 'package:khesht/local/tables/category_table.dart';
import 'package:khesht/local/tables/color_table.dart';
import 'package:khesht/local/tables/factory_table.dart';
import 'package:khesht/local/tables/submit_detail_table.dart';
import 'package:khesht/local/tables/ware_house_table.dart';
import 'package:khesht/local/tables/ware_table.dart';
import 'package:khesht/utils/sync_status.dart';

part 'ware_house_dao.g.dart';

@DriftAccessor(
  tables: [WareHouse, Ware, Factory, Category, Color, SubmitDetail],
)
class WareHouseDao extends DatabaseAccessor<AppDatabase>
    with _$WareHouseDaoMixin {
  final AppDatabase db;

  WareHouseDao(this.db) : super(db);

  // دریافت یک دسته بندی
  Future<WareHouseModel?> getWareHouse(String uuid) async {
    final wareHouseData = await (select(
      wareHouse,
    )..where((tbl) => tbl.uuid.equals(uuid))).getSingleOrNull();
    if (wareHouseData != null) {
      final stockQuery = select(db.wareHouseStock).join([
        leftOuterJoin(color, color.uuid.equalsExp(db.wareHouseStock.colorUuid)),
        innerJoin(ware, ware.uuid.equalsExp(db.wareHouseStock.wareUuid)),
        innerJoin(category, category.uuid.equalsExp(ware.categoryUuid)),
        innerJoin(factory, factory.uuid.equalsExp(category.factoryUuid)),
      ])..where(
        db.wareHouseStock.wareHouseUuid.equals(uuid),
      );

      final rows = await stockQuery.get();

      var result = WareHouseModel(wareHouse: wareHouseData, stocks: []);

      for (var row in rows) {
        final wareHouseStockData = row.readTable(db.wareHouseStock);
        final colorData = row.readTableOrNull(color);
        final wareData = row.readTable(ware);
        final categoryData = row.readTable(category);
        final factoryData = row.readTable(factory);

        result.stocks.add(
          WareHouseStockModel(
            wareHouseStock: wareHouseStockData,
            ware: WareModel(
              ware: wareData,
              category: CategoryModel(
                category: categoryData,
                factory: factoryData,
              ),
            ),
            color: colorData,
          ),
        );
      }

      return result;
    }

    return null;
  }

  //دریافت همه
  Future<List<WareHouseData>> getAllWareHouse() => select(wareHouse).get();

  // دریافت رکوردهایی که نیاز به همگام‌سازی دارند
  Future<List<WareHouseData>> getPendingRecords() async {
    return await (select(
      wareHouse,
    )..where((tbl) => tbl.syncStatus.equals(SyncStatus.pending))).get();
  }

  // دریافت رکوردهایی که حذف شده اند
  Future<List<WareHouseData>> getDeletedRecords() async {
    return await (select(
      wareHouse,
    )..where((tbl) => tbl.syncStatus.equals(SyncStatus.deleted))).get();
  }

  // افزودن رکورد جدید
  Future<int> insertWareHouse(WareHouseCompanion item) async {
    return await into(wareHouse).insert(item);
  }

  // افزودن لیستی از رکوردهای جدید
  Future<void> insertWareHouses(List<WareHouseCompanion> wareHouseList) async {
    await batch((batch) {
      batch.insertAllOnConflictUpdate(wareHouse, wareHouseList);
    });
  }

  // آپدیت لیستی از رکوردهای جدید
  Future<void> updateWareHouses(List<WareHouseCompanion> wareHouseList) async {
    await batch((batch) {
      for (final p in wareHouseList) {
        batch.update(wareHouse, p);
      }
    });
  }

  // به‌روزرسانی رکورد
  Future<bool> updateWareHouse(WareHouseCompanion item) async {
    return await update(wareHouse)
        .replace(item.copyWith(syncStatus: const Value(SyncStatus.pending)));
  }

  // حذف رکورد
  Future<int> deleteWareHouse(String uuid) async {
    return await (delete(
      wareHouse,
    )..where((tbl) => tbl.uuid.equals(uuid))).go();
  }

  // به‌روزرسانی وضعیت همگام‌سازی
  Future<void> updateSyncStatus(
    String uuid,
    String status,
    DateTime updatedAt,
  ) async {
    await (update(wareHouse)..where((tbl) => tbl.uuid.equals(uuid))).write(
      WareHouseCompanion(
        syncStatus: Value(status),
        updatedAt: Value(updatedAt),
      ),
    );
  }

  //  دریافت بزرگترین مقدار updated_at
  Future<DateTime?> getLatestUpdatedAt() async {
    // استفاده از کوئری سفارشی برای دریافت بزرگترین مقدار updated_at
    final query = selectOnly(wareHouse)
      ..addColumns([wareHouse.updatedAt])
      ..orderBy([
        OrderingTerm(expression: wareHouse.updatedAt, mode: OrderingMode.desc),
      ])
      ..limit(1);

    final result = await query.getSingleOrNull();

    return result?.read(wareHouse.updatedAt);
  }

  // تعداد ردیف های در انتظار ارسال به سرور
  Future<int> getPendingCount() async {
    final query = selectOnly(wareHouse)
      ..addColumns([countAll()])
      ..where(wareHouse.syncStatus.equals(SyncStatus.pending));

    final result = await query.getSingle();
    return result.read<int>(countAll()) ?? 0;
  }

  //گوش دادن به تغییرات بصورت دائمی
  Stream<int> watchPendingCount() {
    final query = selectOnly(wareHouse)
      ..addColumns([countAll()])
      ..where(
        wareHouse.syncStatus.isIn([SyncStatus.pending, SyncStatus.deleted]),
      );

    return query.watchSingle().map((row) => row.read<int>(countAll()) ?? 0);
  }
}

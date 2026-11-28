import 'package:drift/drift.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/local/tables/ware_table.dart';
import 'package:khesht/local/tables/submit_detail_table.dart';
import 'package:khesht/utils/sync_status.dart';

part 'ware_dao.g.dart';

@DriftAccessor(tables: [Ware, SubmitDetail])
class WareDao extends DatabaseAccessor<AppDatabase> with _$WareDaoMixin {
  final AppDatabase db;

  WareDao(this.db) : super(db);

  //دریافت همه
  Future<List<WareData>> getAllWare() =>
      (select(ware)..where(
            (tbl) => tbl.syncStatus.isNotIn([
              SyncStatus.deleted,
              SyncStatus.deletedSynced,
            ]),
          ))
          .get();

  Future<List<WareData>> getWaresForUuids(List<String> uuids) =>
      (select(ware)..where((table) => table.uuid.isIn(uuids))).get();

  // دریافت رکوردهایی که نیاز به همگام‌سازی دارند
  Future<List<WareData>> getPendingRecords() async {
    return await (select(
      ware,
    )..where((tbl) => tbl.syncStatus.equals(SyncStatus.pending))).get();
  }

  // دریافت رکوردهایی که حذف شده اند
  Future<List<WareData>> getDeletedRecords() async {
    // برای کالا وضعیت حذف قابل استفاده نیست؛ رکوردهای قدیمی پنهان می‌شوند.
    await normalizeDeletedWares();
    return [];
  }

  /// کالاها هیچ‌وقت حذف نمی‌شوند؛ وضعیت حذف قدیمی را به کالای پنهان تبدیل
  /// می‌کنیم تا سوابق فاکتورها و خریدها همیشه به همان رکورد متصل بمانند.
  Future<int> normalizeDeletedWares() async {
    return await (update(ware)..where(
          (tbl) => tbl.syncStatus.isIn([
            SyncStatus.deleted,
            SyncStatus.deletedSynced,
          ]),
        ))
        .write(
          WareCompanion(
            isActive: const Value(false),
            syncStatus: const Value(SyncStatus.pending),
            updatedAt: Value(DateTime.now()),
          ),
        );
  }

  // دریافت کالاهای یک دسته بندی
  Future<List<WareData>> getCategoryWares(String categoryUuid) async {
    return await (select(ware)..where(
          (tbl) =>
              tbl.categoryUuid.equals(categoryUuid) &
              tbl.syncStatus.isNotIn([
                SyncStatus.deleted,
                SyncStatus.deletedSynced,
              ]),
        ))
        .get();
  }

  Future<bool> markWareDeleted(String uuid, DateTime updatedAt) async {
    final updated = await (update(ware)..where((tbl) => tbl.uuid.equals(uuid)))
        .write(
          WareCompanion(
            // کالا حذف نمی‌شود؛ فقط از فهرست کالاهای فعال پنهان می‌شود.
            isActive: const Value(false),
            syncStatus: const Value(SyncStatus.pending),
            updatedAt: Value(updatedAt),
          ),
        );
    return updated > 0;
  }

  /// حذف کامل کالا از موجودی انبار، بدون حذف فیزیکی سوابق محلی.
  Future<int> removeWareFromWarehouses(
    String wareUuid,
    DateTime updatedAt,
  ) async {
    return await (update(submitDetail)..where(
          (tbl) =>
              tbl.wareUuid.equals(wareUuid) &
              tbl.wareHouseUuid.isNotNull() &
              tbl.syncStatus.isNotIn([
                SyncStatus.deleted,
                SyncStatus.deletedSynced,
              ]),
        ))
        .write(
          SubmitDetailCompanion(
            syncStatus: const Value(SyncStatus.deleted),
            updatedAt: Value(updatedAt),
          ),
        );
  }

  // جستجوی کالا با نام
  Future<List<WareData>> searchWares(String name) async {
    return await (select(ware)..where(
          (tbl) =>
              tbl.name.contains(name) &
              tbl.syncStatus.isNotIn([
                SyncStatus.deleted,
                SyncStatus.deletedSynced,
              ]),
        ))
        .get();
  }

  // افزودن رکورد جدید
  Future<int> insertWare(WareCompanion item) async {
    return await into(ware).insert(item);
  }

  // افزودن لیستی از رکوردهای جدید
  Future<void> insertWares(List<WareCompanion> wareList) async {
    await batch((batch) {
      batch.insertAllOnConflictUpdate(ware, wareList);
    });
  }

  // آپدیت لیستی از رکوردهای جدید
  Future<void> updateWares(List<WareCompanion> wareList) async {
    await batch((batch) {
      for (final p in wareList) {
        batch.update(ware, p);
      }
    });
  }

  // به‌روزرسانی رکورد
  Future<bool> updateWare(WareCompanion item) async {
    return await update(ware)
        .replace(item.copyWith(syncStatus: const Value(SyncStatus.pending)));
  }

  Future<bool> updatePurchasePrice(
    String uuid,
    int price,
    DateTime updatedAt,
  ) async {
    final updated = await (update(ware)..where((tbl) => tbl.uuid.equals(uuid)))
        .write(
          WareCompanion(
            buyPrice: Value(price),
            syncStatus: Value(SyncStatus.pending),
            updatedAt: Value(updatedAt),
          ),
        );
    return updated > 0;
  }

  // به‌روزرسانی وضعیت همگام‌سازی
  Future<void> updateSyncStatus(
    String uuid,
    String status,
    DateTime updatedAt,
  ) async {
    await (update(ware)..where((tbl) => tbl.uuid.equals(uuid))).write(
      WareCompanion(syncStatus: Value(status), updatedAt: Value(updatedAt)),
    );
  }

  //  دریافت بزرگترین مقدار updated_at
  Future<DateTime?> getLatestUpdatedAt() async {
    // استفاده از کوئری سفارشی برای دریافت بزرگترین مقدار updated_at
    final query = selectOnly(ware)
      ..addColumns([ware.updatedAt])
      ..orderBy([
        OrderingTerm(expression: ware.updatedAt, mode: OrderingMode.desc),
      ])
      ..limit(1);

    final result = await query.getSingleOrNull();

    return result?.read(ware.updatedAt);
  }

  // تعداد ردیف های در انتظار ارسال به سرور
  Future<int> getPendingCount() async {
    final query = selectOnly(ware)
      ..addColumns([countAll()])
      ..where(ware.syncStatus.equals(SyncStatus.pending));

    final result = await query.getSingle();
    return result.read<int>(countAll()) ?? 0;
  }

  //گوش دادن به تغییرات بصورت دائمی
  Stream<int> watchPendingCount() {
    final query = selectOnly(ware)
      ..addColumns([countAll()])
      ..where(ware.syncStatus.equals(SyncStatus.pending));

    return query.watchSingle().map((row) => row.read<int>(countAll()) ?? 0);
  }

  Future<void> markWareDeleteSynced(String uuid, DateTime updatedAt) async {
    await (update(ware)..where((tbl) => tbl.uuid.equals(uuid))).write(
      WareCompanion(
        // این مسیر قدیمی هم نباید بتواند کالا را حذف کند.
        isActive: const Value(false),
        syncStatus: const Value(SyncStatus.synced),
        updatedAt: Value(updatedAt),
      ),
    );
  }
}

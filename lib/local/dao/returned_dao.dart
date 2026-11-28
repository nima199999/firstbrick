import 'package:drift/drift.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/local/tables/category_table.dart';
import 'package:khesht/local/tables/color_table.dart';
import 'package:khesht/local/tables/factory_table.dart';
import 'package:khesht/local/tables/invoice_table.dart';
import 'package:khesht/local/tables/person_table.dart';
import 'package:khesht/local/tables/returned_table.dart';
import 'package:khesht/local/tables/submit_table.dart';
import 'package:khesht/local/tables/ware_table.dart';
import 'package:khesht/utils/sync_status.dart';

part 'returned_dao.g.dart';

@DriftAccessor(
  tables: [Returned, Submit, Ware, Color, Category, Factory, Invoice, Person],
)
class ReturnedDao extends DatabaseAccessor<AppDatabase>
    with _$ReturnedDaoMixin {
  final AppDatabase db;

  ReturnedDao(this.db) : super(db);

  // دریافت یک دسته بندی
  Future<ReturnedData?> getReturned(String uuid) async {
    return await (select(
      returned,
    )..where((tbl) => tbl.uuid.equals(uuid))).getSingleOrNull();
  }

  //دریافت همه
  Future<List<ReturnedData>> getAllReturned() => select(returned).get();

  //دریافت همه
  Future<List<ReturnedData>> allSubmitDetailReturneds(
    String submitDetailUuid,
  ) => (select(
    returned,
  )..where((tbl) => tbl.submitDetailsUuid.equals(submitDetailUuid))).get();

  Future<List<ReturnedData>> allSubmitDetailReturnedsForDetails(
    List<String> submitDetailUuids,
  ) {
    if (submitDetailUuids.isEmpty) return Future.value(const []);
    return (select(
      returned,
    )..where((tbl) => tbl.submitDetailsUuid.isIn(submitDetailUuids))).get();
  }

  // دریافت رکوردهایی که نیاز به همگام‌سازی دارند
  Future<List<ReturnedData>> getPendingRecords() async {
    return await (select(
      returned,
    )..where((tbl) => tbl.syncStatus.equals(SyncStatus.pending))).get();
  }

  // دریافت رکوردهایی که حذف شده اند
  Future<List<ReturnedData>> getDeletedRecords() async {
    return await (select(
      returned,
    )..where((tbl) => tbl.syncStatus.equals(SyncStatus.deleted))).get();
  }

  // افزودن رکورد جدید
  Future<int> insertReturned(ReturnedCompanion item) async {
    return await into(returned).insert(item);
  }

  // افزودن لیستی از رکوردهای جدید
  Future<void> insertReturneds(List<ReturnedCompanion> returnedList) async {
    await batch((batch) {
      batch.insertAllOnConflictUpdate(returned, returnedList);
    });
  }

  // آپدیت لیستی از رکوردهای جدید
  Future<void> updateReturneds(List<ReturnedCompanion> returnedList) async {
    await batch((batch) {
      for (final p in returnedList) {
        batch.update(returned, p);
      }
    });
  }

  // به‌روزرسانی رکورد
  Future<bool> updateReturned(ReturnedCompanion item) async {
    return await update(returned)
        .replace(item.copyWith(syncStatus: const Value(SyncStatus.pending)));
  }

  Future<bool> replaceReturned(ReturnedCompanion item) async {
    return await update(returned).replace(item);
  }

  // حذف رکورد
  Future<int> deleteReturned(String uuid) async {
    return await (delete(returned)..where((tbl) => tbl.uuid.equals(uuid))).go();
  }

  // به‌روزرسانی وضعیت همگام‌سازی
  Future<void> updateSyncStatus(
    String uuid,
    String status,
    DateTime updatedAt,
  ) async {
    await (update(returned)..where((tbl) => tbl.uuid.equals(uuid))).write(
      ReturnedCompanion(syncStatus: Value(status), updatedAt: Value(updatedAt)),
    );
  }

  //  دریافت بزرگترین مقدار updated_at
  Future<DateTime?> getLatestUpdatedAt() async {
    // استفاده از کوئری سفارشی برای دریافت بزرگترین مقدار updated_at
    final query = selectOnly(returned)
      ..addColumns([returned.updatedAt])
      ..orderBy([
        OrderingTerm(expression: returned.updatedAt, mode: OrderingMode.desc),
      ])
      ..limit(1);

    final result = await query.getSingleOrNull();

    return result?.read(returned.updatedAt);
  }

  // تعداد ردیف های در انتظار ارسال به سرور
  Future<int> getPendingCount() async {
    final query = selectOnly(returned)
      ..addColumns([countAll()])
      ..where(returned.syncStatus.equals(SyncStatus.pending));

    final result = await query.getSingle();
    return result.read<int>(countAll()) ?? 0;
  }

  //گوش دادن به تغییرات بصورت دائمی
  Stream<List<String?>> watchPendingCount() {
    final query = selectOnly(returned)
      ..addColumns([returned.supplierUuid])
      ..where(
        returned.syncStatus.isIn([SyncStatus.pending, SyncStatus.deleted]) |
            returned.syncStatus.equals(SyncStatus.deleted),
      );

    return query.watch().map(
      (rows) => rows.map((r) {
        return r.read(returned.supplierUuid);
      }).toList(),
    );
  }
}

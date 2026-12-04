import 'package:drift/drift.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/local/tables/invoice_detail_table.dart';
import 'package:khesht/utils/sync_status.dart';

part 'invoice_detail_dao.g.dart';

@DriftAccessor(tables: [InvoiceDetail])
class InvoiceDetailDao extends DatabaseAccessor<AppDatabase> with _$InvoiceDetailDaoMixin {
  final AppDatabase db;

  InvoiceDetailDao(this.db) : super(db);

  // دریافت یک دسته بندی
  Future<InvoiceDetailData?> getInvoiceDetail(String uuid) async {
    return await (select(invoiceDetail)..where((tbl) => tbl.uuid.equals(uuid))).getSingleOrNull();
  }

  //دریافت همه
  Future<List<InvoiceDetailData>> getAllInvoiceDetail() => select(invoiceDetail).get();


  Future<List<InvoiceDetailData>> getInvoiceDetails(String invoiceUuid) =>
      (select(invoiceDetail)..where(
            (tbl) =>
                tbl.invoiceUuid.equals(invoiceUuid) &
                tbl.syncStatus.isNotIn([
                  SyncStatus.deleted,
                  SyncStatus.deletedSynced,
                ]),
          ))
          .get();


  // دریافت رکوردهایی که نیاز به همگام‌سازی دارند
  Future<List<InvoiceDetailData>> getPendingRecords() async {
    return await (select(invoiceDetail)..where((tbl) => tbl.syncStatus.equals(SyncStatus.pending))).get();
  }

  // دریافت رکوردهایی که حذف شده اند
  Future<List<InvoiceDetailData>> getDeletedRecords() async {
    return await (select(invoiceDetail)..where((tbl) => tbl.syncStatus.equals(SyncStatus.deleted))).get();
  }

  // افزودن رکورد جدید
  Future<int> insertInvoiceDetail(InvoiceDetailCompanion item) async {
    return await into(invoiceDetail).insert(item);
  }

  // افزودن لیستی از رکوردهای جدید
  Future<void> insertInvoiceDetails(List<InvoiceDetailCompanion> invoiceDetailList) async {
    await batch((batch) {
      batch.insertAllOnConflictUpdate(invoiceDetail, invoiceDetailList);
    });
  }

  // آپدیت لیستی از رکوردهای جدید
  Future<void> updateInvoiceDetails(List<InvoiceDetailCompanion> invoiceDetailList) async {
    await batch((batch) {
      for(final p in invoiceDetailList){
        batch.update(invoiceDetail, p, where: (row) => row.uuid.equals(p.uuid.value));
      }
    });
  }

  // به‌روزرسانی رکورد
  Future<bool> updateInvoiceDetail(InvoiceDetailCompanion item) async {
    return await update(invoiceDetail).replace(item.copyWith(syncStatus: const Value(SyncStatus.pending)));
  }

  // حذف رکورد
  Future<int> deleteInvoiceDetail(String uuid) async {
    return await (delete(invoiceDetail)..where((tbl) => tbl.uuid.equals(uuid))).go();
  }

  // به‌روزرسانی وضعیت همگام‌سازی
  Future<void> updateSyncStatus(String uuid, String status, DateTime updatedAt) async {
    await (update(invoiceDetail)..where((tbl) => tbl.uuid.equals(uuid))).write(InvoiceDetailCompanion(syncStatus: Value(status),updatedAt: Value(updatedAt)));
  }


  //  دریافت بزرگترین مقدار updated_at
  Future<DateTime?> getLatestUpdatedAt() async {
    // استفاده از کوئری سفارشی برای دریافت بزرگترین مقدار updated_at
    final query = selectOnly(invoiceDetail)
      ..addColumns([invoiceDetail.updatedAt])
      ..orderBy([OrderingTerm(expression: invoiceDetail.updatedAt, mode: OrderingMode.desc)])
      ..limit(1);

    final result = await query.getSingleOrNull();

    return result?.read(invoiceDetail.updatedAt);
  }


  // تعداد ردیف های در انتظار ارسال به سرور
  Future<int> getPendingCount() async {
    final query = selectOnly(invoiceDetail)
      ..addColumns([countAll()])
      ..where(invoiceDetail.syncStatus.equals(SyncStatus.pending));

    final result = await query.getSingle();
    return result.read<int>(countAll()) ?? 0;
  }

  //گوش دادن به تغییرات بصورت دائمی
  Stream<int> watchPendingCount() {
    final query = selectOnly(invoiceDetail)
      ..addColumns([countAll()])
      ..where(invoiceDetail.syncStatus.isIn([SyncStatus.pending,SyncStatus.deleted]));

    return query.watchSingle().map((row) => row.read<int>(countAll()) ?? 0);
  }


}

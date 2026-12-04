import 'package:drift/drift.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/local/models/category.dart';
import 'package:khesht/local/models/invoice.dart';
import 'package:khesht/local/models/invoice_detail.dart';
import 'package:khesht/local/models/ware.dart';
import 'package:khesht/local/tables/category_table.dart';
import 'package:khesht/local/tables/color_table.dart';
import 'package:khesht/local/tables/factory_table.dart';
import 'package:khesht/local/tables/invoice_detail_table.dart';
import 'package:khesht/local/tables/invoice_table.dart';
import 'package:khesht/local/tables/person_table.dart';
import 'package:khesht/local/tables/submit_detail_table.dart';
import 'package:khesht/local/tables/submit_table.dart';
import 'package:khesht/local/tables/ware_table.dart';
import 'package:khesht/utils/sync_status.dart';

part 'invoice_dao.g.dart';

@DriftAccessor(
  tables: [
    Invoice,
    InvoiceDetail,
    Submit,
    SubmitDetail,
    InvoiceDetail,
    Ware,
    Color,
    Category,
    Factory,
    Person,
  ],
)
class InvoiceDao extends DatabaseAccessor<AppDatabase> with _$InvoiceDaoMixin {
  final AppDatabase db;

  InvoiceDao(this.db) : super(db);

  Future<List<({String uuid, String name, int sales})>> dailyInvoiceCustomers(
    DateTime start,
    DateTime end,
  ) async {
    return customersBySales(start, end);
  }

  Future<List<({String uuid, String name, int sales})>> customersBySales(
    DateTime start,
    DateTime end, {
    int? limit,
  }) async {
    final limitClause = limit == null ? '' : ' LIMIT ?';
    final variables = <Variable<Object>>[
      Variable<DateTime>(start),
      Variable<DateTime>(end),
    ];
    if (limit != null) variables.add(Variable<int>(limit));
    final rows = await db.customSelect('''
      SELECT i.customer_uuid, COALESCE(p.name,'مشتری') AS name,
             SUM(i.total) AS sales
      FROM invoice i LEFT JOIN person p ON p.uuid=i.customer_uuid
      WHERE i.date>=? AND i.date<? AND i.is_temp=0 AND i.sync_status!='deleted'
      GROUP BY i.customer_uuid ORDER BY sales DESC, name$limitClause
    ''', variables: variables).get();
    return [
      for (final row in rows)
        (
          uuid: row.read<String>('customer_uuid'),
          name: row.read<String>('name'),
          sales: row.read<int>('sales'),
        ),
    ];
  }

  Future<({int sales, int invoiceCount})> salesSummary(
    DateTime start,
    DateTime end,
  ) async {
    final row = await db
        .customSelect(
          '''
      SELECT COALESCE(SUM(i.total), 0) AS sales,
             COUNT(*) AS invoice_count
      FROM invoice i
      WHERE i.date>=? AND i.date<? AND i.is_temp=0 AND i.sync_status!='deleted'
    ''',
          variables: [Variable<DateTime>(start), Variable<DateTime>(end)],
        )
        .getSingle();
    return (
      sales: row.read<int>('sales'),
      invoiceCount: row.read<int>('invoice_count'),
    );
  }

  //دریافت یک فاکتور
  Future<InvoiceData?> getInvoice(String uuid) => (select(
    invoice,
  )..where((tbl) => tbl.uuid.equals(uuid))).getSingleOrNull();

  Future<AddressData?> addressByUuid(String uuid) => (db.select(
    db.address,
  )..where((tbl) => tbl.uuid.equals(uuid))).getSingleOrNull();

  // همه فاکتورها بصورت کامل
  Future<List<InvoiceModel>> allCompleteInvoices({
    String? marketerUuid,
    List<String>? uuidFilter,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    // دریافت فاکتورها
    final invoicesQuery = select(invoice);
    if (marketerUuid != null)
      invoicesQuery.where((row) => row.marketerUuid.equals(marketerUuid));
    if (uuidFilter != null) {
      invoicesQuery.where((tbl) => tbl.uuid.isIn(uuidFilter));
    }
    if (startDate != null) {
      invoicesQuery.where((tbl) => tbl.date.isBiggerOrEqualValue(startDate));
    }
    if (endDate != null) {
      invoicesQuery.where((tbl) => tbl.date.isSmallerThanValue(endDate));
    }
    final invoicesList = await invoicesQuery.get();

    if (invoicesList.isEmpty) return [];

    // دریافت جزئیات همه فاکتورها
    final invoiceUuids = invoicesList.map((e) => e.uuid).toList();
    final detailsQuery =
        (select(invoiceDetail)..where(
          (d) =>
              d.invoiceUuid.isIn(invoiceUuids) &
              d.syncStatus.isNotIn([
                SyncStatus.deleted,
                SyncStatus.deletedSynced,
              ]),
        )).join([
          innerJoin(ware, ware.uuid.equalsExp(invoiceDetail.wareUuid)),
          leftOuterJoin(color, color.uuid.equalsExp(invoiceDetail.colorUuid)),
          innerJoin(category, category.uuid.equalsExp(ware.categoryUuid)),
          leftOuterJoin(factory, factory.uuid.equalsExp(category.factoryUuid)),
        ]);
    final detailsList = await detailsQuery.get();

    // گروه‌بندی جزئیات برای هر فاکتور
    final Map<String, List<InvoiceDetailModel>> detailsMap = {};
    for (var detail in detailsList) {
      detailsMap
          .putIfAbsent(detail.readTable(invoiceDetail).invoiceUuid, () => [])
          .add(
            InvoiceDetailModel(
              invoiceDetail: detail.readTable(invoiceDetail),
              color: detail.readTableOrNull(color),
              ware: WareModel(
                ware: detail.readTable(ware),
                category: CategoryModel(
                  category: detail.readTable(category),
                  factory:
                      detail.readTableOrNull(factory) ??
                      FactoryData(
                        uuid: detail.readTable(category).factoryUuid,
                        name: '',
                        isActive: false,
                        syncStatus: SyncStatus.synced,
                      ),
                ),
              ),
            ),
          );
    }

    // ساخت لیست نهایی
    return invoicesList
        .map(
          (inv) =>
              InvoiceModel(invoice: inv, details: detailsMap[inv.uuid] ?? []),
        )
        .toList();
  }

  //دریافت همه
  Future<List<InvoiceData>> getAllInvoice() => select(invoice).get();

  // دریافت رکوردهایی که نیاز به همگام‌سازی دارند
  Future<List<InvoiceData>> getPendingRecords() async {
    return await (select(
      invoice,
    )..where((tbl) => tbl.syncStatus.equals(SyncStatus.pending))).get();
  }

  // دریافت رکوردهایی که حذف شده اند
  Future<List<InvoiceData>> getDeletedRecords() async {
    return await (select(
      invoice,
    )..where((tbl) => tbl.syncStatus.equals(SyncStatus.deleted))).get();
  }

  // افزودن رکورد جدید
  Future<int> insertInvoice(InvoiceCompanion item) async {
    return await into(invoice).insert(item);
  }

  // افزودن لیستی از رکوردهای جدید
  Future<void> insertInvoices(List<InvoiceCompanion> invoiceList) async {
    await batch((batch) {
      batch.insertAllOnConflictUpdate(invoice, invoiceList);
    });
  }

  // آپدیت لیستی از رکوردهای جدید
  Future<void> updateInvoices(List<InvoiceCompanion> invoiceList) async {
    await batch((batch) {
      for (final p in invoiceList) {
        batch.update(invoice, p);
      }
    });
  }

  // به‌روزرسانی رکورد
  Future<bool> updateInvoice(InvoiceCompanion item) async {
    return await update(invoice)
        .replace(item.copyWith(syncStatus: const Value(SyncStatus.pending)));
  }

  // حذف رکورد
  Future<int> deleteInvoice(String uuid) async {
    return await (delete(invoice)..where((tbl) => tbl.uuid.equals(uuid))).go();
  }

  // به‌روزرسانی وضعیت همگام‌سازی
  Future<void> updateSyncStatus(
    String uuid,
    String status,
    DateTime updatedAt,
  ) async {
    await (update(invoice)..where((tbl) => tbl.uuid.equals(uuid))).write(
      InvoiceCompanion(syncStatus: Value(status), updatedAt: Value(updatedAt)),
    );
  }

  //  دریافت بزرگترین مقدار updated_at
  Future<DateTime?> getLatestUpdatedAt() async {
    // استفاده از کوئری سفارشی برای دریافت بزرگترین مقدار updated_at
    final query = selectOnly(invoice)
      ..addColumns([invoice.updatedAt])
      ..orderBy([
        OrderingTerm(expression: invoice.updatedAt, mode: OrderingMode.desc),
      ])
      ..limit(1);

    final result = await query.getSingleOrNull();

    return result?.read(invoice.updatedAt);
  }

  //  دریافت بزرگترین مقدار updated_at
  Future<int?> getLatestId() async {
    // استفاده از کوئری سفارشی برای دریافت بزرگترین مقدار id
    final query = selectOnly(invoice)
      ..addColumns([invoice.id])
      ..orderBy([OrderingTerm(expression: invoice.id, mode: OrderingMode.desc)])
      ..limit(1);

    final result = await query.getSingleOrNull();

    return result?.read(invoice.id);
  }

  // تعداد ردیف های در انتظار ارسال به سرور
  Future<int> getPendingCount() async {
    final query = selectOnly(invoice)
      ..addColumns([countAll()])
      ..where(invoice.syncStatus.equals(SyncStatus.pending));

    final result = await query.getSingle();
    return result.read<int>(countAll()) ?? 0;
  }

  //گوش دادن به تغییرات بصورت دائمی
  Stream<List<String?>> watchPendingCount() {
    final query = selectOnly(invoice)
      ..addColumns([invoice.customerUuid])
      ..where(
        invoice.syncStatus.isIn([SyncStatus.pending, SyncStatus.deleted]) |
            invoice.syncStatus.equals(SyncStatus.deleted),
      );

    return query.watch().map(
      (rows) => rows.map((r) {
        return r.read(invoice.customerUuid);
      }).toList(),
    );
  }

  Future<List<InvoiceData>> getInvoicesForCustomer(String customerUuid) {
    return (select(
      invoice,
    )..where((tbl) => tbl.customerUuid.equals(customerUuid))).get();
  }

  // همه فاکتورهای یک مشتری
  Future<List<InvoiceModel>> getCompleteInvoicesForCustomer(
    String customerUuid,
  ) async {
    // دریافت فاکتورها
    final invoicesQuery = select(invoice)
      ..where((c) => c.customerUuid.equals(customerUuid));
    final invoicesList = await invoicesQuery.get();

    if (invoicesList.isEmpty) return [];

    // دریافت جزئیات همه فاکتورها
    final invoiceUuids = invoicesList.map((e) => e.uuid).toList();
    final detailsQuery =
        (select(invoiceDetail)..where(
          (d) =>
              d.invoiceUuid.isIn(invoiceUuids) &
              d.syncStatus.isNotIn([
                SyncStatus.deleted,
                SyncStatus.deletedSynced,
              ]),
        )).join([
          innerJoin(ware, ware.uuid.equalsExp(invoiceDetail.wareUuid)),
          leftOuterJoin(color, color.uuid.equalsExp(invoiceDetail.colorUuid)),
          innerJoin(category, category.uuid.equalsExp(ware.categoryUuid)),
          leftOuterJoin(factory, factory.uuid.equalsExp(category.factoryUuid)),
        ]);
    final detailsList = await detailsQuery.get();

    // گروه‌بندی جزئیات برای هر فاکتور
    final Map<String, List<InvoiceDetailModel>> detailsMap = {};
    for (var detail in detailsList) {
      detailsMap
          .putIfAbsent(detail.readTable(invoiceDetail).invoiceUuid, () => [])
          .add(
            InvoiceDetailModel(
              invoiceDetail: detail.readTable(invoiceDetail),
              color: detail.readTableOrNull(color),
              ware: WareModel(
                ware: detail.readTable(ware),
                category: CategoryModel(
                  category: detail.readTable(category),
                  factory:
                      detail.readTableOrNull(factory) ??
                      FactoryData(
                        uuid: detail.readTable(category).factoryUuid,
                        name: '',
                        isActive: false,
                        syncStatus: SyncStatus.synced,
                      ),
                ),
              ),
            ),
          );
    }

    // ساخت لیست نهایی
    return invoicesList
        .map(
          (inv) =>
              InvoiceModel(invoice: inv, details: detailsMap[inv.uuid] ?? []),
        )
        .toList();
  }
}

import 'package:khesht/local/supply_integrity.dart';
import 'package:drift/drift.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/local/models/category.dart';
import 'package:khesht/local/models/invoice.dart';
import 'package:khesht/local/models/submit.dart';
import 'package:khesht/local/models/submit_detail.dart';
import 'package:khesht/local/models/ware.dart';
import 'package:khesht/local/tables/category_table.dart';
import 'package:khesht/local/tables/color_table.dart';
import 'package:khesht/local/tables/factory_table.dart';
import 'package:khesht/local/tables/invoice_table.dart';
import 'package:khesht/local/tables/person_table.dart';
import 'package:khesht/local/tables/submit_detail_table.dart';
import 'package:khesht/local/tables/submit_table.dart';
import 'package:khesht/local/tables/ware_table.dart';
import 'package:khesht/local/tables/ware_house_table.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:khesht/models/warehouse_cost_basis.dart';

part 'submit_detail_dao.g.dart';

@DriftAccessor(
  tables: [
    SubmitDetail,
    Submit,
    Ware,
    Color,
    Category,
    Factory,
    Invoice,
    Person,
    WareHouse,
  ],
)
class SubmitDetailDao extends DatabaseAccessor<AppDatabase>
    with _$SubmitDetailDaoMixin {
  final AppDatabase db;

  SubmitDetailDao(this.db) : super(db);

  Future<WarehouseCostBasis> warehouseCostBasis({
    required String warehouseUuid,
    required String wareUuid,
    String? colorUuid,
    required DateTime at,
    String? excludingSubmitUuid,
  }) async {
    final rows = await customSelect('''
      SELECT sd.qty,sd.price,sd.ware_house_type FROM submit_detail sd
      LEFT JOIN submit s ON s.uuid = sd.submit_uuid
      WHERE sd.ware_house_uuid = ? AND sd.ware_uuid = ?
        AND ((? = '' AND (sd.color_uuid IS NULL OR TRIM(sd.color_uuid) = ''))
          OR (? <> '' AND sd.color_uuid = ?))
        AND sd.sync_status NOT IN ('deleted','deleted_synced')
        AND (sd.submit_uuid IS NULL OR (s.is_temp = 0 AND s.sync_status NOT IN ('deleted','deleted_synced')))
        AND COALESCE(s.date,sd.created_at,0) <= ?
        AND (? IS NULL OR sd.submit_uuid IS NULL OR sd.submit_uuid != ?)
      ORDER BY COALESCE(s.date,sd.created_at,0),sd.rowid
    ''', variables: [
      Variable(warehouseUuid),Variable(wareUuid),
      Variable(colorUuid ?? ''),Variable(colorUuid ?? ''),Variable(colorUuid ?? ''),
      Variable(at.millisecondsSinceEpoch ~/ 1000),
      Variable<String>(excludingSubmitUuid),Variable<String>(excludingSubmitUuid),
    ]).get();
    final basis = WarehouseCostBasis();
    for (final row in rows) {
      basis.apply(qty: row.read<double>('qty'), direction: row.read<int>('ware_house_type'), price: row.read<int>('price'));
    }
    return basis;
  }

  Future<int?> invoiceSalePrice(
    String invoiceUuid,
    String wareUuid,
    String colorUuid,
  ) async {
    final rows = await customSelect(
      'SELECT price FROM invoice_detail '
      'WHERE invoice_uuid = ? AND ware_uuid = ? AND color_uuid = ? '
      'AND sync_status != ? LIMIT 1',
      variables: [
        Variable<String>(invoiceUuid),
        Variable<String>(wareUuid),
        Variable<String>(colorUuid),
        Variable<String>(SyncStatus.deleted),
      ],
    ).get();
    if (rows.isEmpty) return null;
    return rows.first.read<int>('price');
  }

  // دریافت یک دسته بندی
  Future<SubmitDetailData?> getSubmitDetail(String uuid) async {
    return await (select(
      submitDetail,
    )..where((tbl) => tbl.uuid.equals(uuid))).getSingleOrNull();
  }

  //دریافت همه
  Future<List<SubmitDetailData>> getAllSubmitDetail() =>
      select(submitDetail).get();

  /// Returns the latest non-deleted warehouse purchase price for a
  /// supplier/ware pair. Warehouse purchases are kept as submit details so
  /// every purchase remains available as history instead of overwriting the
  /// previous price.
  Future<int?> latestWarehousePurchasePrice(
    String supplierUuid,
    String wareUuid,
  ) async {
    if (supplierUuid.trim().isEmpty || wareUuid.trim().isEmpty) return null;

    final rows = await customSelect(
      '''
      SELECT sd.price
      FROM submit_detail sd
      LEFT JOIN submit s ON s.uuid = sd.submit_uuid
      WHERE sd.supplier_uuid = ?
        AND sd.ware_uuid = ?
        AND sd.ware_house_uuid IS NOT NULL
        AND sd.ware_house_type > 0
        AND sd.price > 0
        AND sd.sync_status != ?
        AND (sd.submit_uuid IS NULL OR s.is_temp = 0)
      ORDER BY COALESCE(sd.updated_at, sd.created_at, s.date) DESC
      LIMIT 1
      ''',
      variables: [
        Variable<String>(supplierUuid),
        Variable<String>(wareUuid),
        Variable<String>(SyncStatus.deleted),
      ],
    ).get();

    if (rows.isEmpty) return null;
    return rows.first.read<int>('price');
  }

  /// Returns the latest known purchase price for an item in a warehouse.
  /// Warehouse purchase price is item-based; the stock color must not change it.
  Future<Map<String, int>> latestWarehouseStockPurchasePrices(
    String warehouseUuid,
  ) async {
    if (warehouseUuid.trim().isEmpty) return const <String, int>{};

    final rows = await customSelect(
      '''
      SELECT sd.ware_uuid, sd.price
      FROM submit_detail sd
      LEFT JOIN submit s ON s.uuid = sd.submit_uuid
      WHERE sd.ware_house_uuid = ?
        AND sd.ware_house_type > 0
        AND sd.price > 0
        AND sd.sync_status NOT IN (?, ?)
        AND (
          sd.submit_uuid IS NULL OR
          (s.is_temp = 0 AND s.sync_status NOT IN (?, ?))
        )
      ORDER BY COALESCE(s.date, sd.updated_at, sd.created_at) DESC, sd.rowid DESC
      ''',
      variables: [
        Variable<String>(warehouseUuid),
        Variable<String>(SyncStatus.deleted),
        Variable<String>(SyncStatus.deletedSynced),
        Variable<String>(SyncStatus.deleted),
        Variable<String>(SyncStatus.deletedSynced),
      ],
    ).get();

    final result = <String, int>{};
    for (final row in rows) {
      final wareUuid = row.read<String>('ware_uuid');
      result.putIfAbsent(wareUuid, () => row.read<int>('price'));
    }
    return result;
  }

  // دریافت رکوردهایی که نیاز به همگام‌سازی دارند
  Future<List<SubmitDetailData>> getPendingRecords() async {
    return await (select(
      submitDetail,
    )..where((tbl) => tbl.syncStatus.equals(SyncStatus.pending))).get();
  }

  // دریافت رکوردهایی که حذف شده اند
  Future<List<SubmitDetailData>> getDeletedRecords() async {
    return await (select(
      submitDetail,
    )..where((tbl) => tbl.syncStatus.equals(SyncStatus.deleted))).get();
  }

  // افزودن رکورد جدید
  Future<int> insertSubmitDetail(SubmitDetailCompanion item) async {
    return db.transaction(() async => into(submitDetail).insert(await SupplyIntegrity(db).prepare(item)));
  }

  // افزودن لیستی از رکوردهای جدید
  Future<void> insertSubmitDetails(
    List<SubmitDetailCompanion> submitDetailList,
  ) async {
    await db.transaction(() async {
      for (final item in submitDetailList) {
        await into(submitDetail).insertOnConflictUpdate(await SupplyIntegrity(db).prepare(item));
      }
    });
  }

  /// Restore server history without applying local supply-edit validation.
  /// Existing dispatched rows are retained, while other rows are upserted.
  Future<int> insertFetchedSubmitDetails(
    List<SubmitDetailCompanion> submitDetailList,
  ) async {
    var skippedImmutable = 0;
    await SupplyIntegrity(db).runServerImport(() async {
      await db.transaction(() async {
        for (final item in submitDetailList) {
          final uuid = item.uuid.value;
          final immutable = await customSelect(
            '''SELECT 1 FROM submit_detail d
               LEFT JOIN submit s ON s.uuid=d.submit_uuid
               WHERE d.uuid=? AND (
                 EXISTS(SELECT 1 FROM supply_dispatch_event e WHERE e.detail_uuid=d.uuid)
                 OR (s.is_temp=0 AND s.invoice_uuid IS NOT NULL
                   AND s.sync_status NOT IN ('deleted','deleted_synced'))
               ) LIMIT 1''',
            variables: [Variable<String>(uuid)],
          ).getSingleOrNull();
          if (immutable != null) {
            // Preserve the immutable local load fields, but do not preserve a
            // missing supplier link when the server has the source identity.
            // Without this small backfill, an undelivered load can remain
            // invisible in the matching supplier account forever.
            final existing = await customSelect(
              'SELECT supplier_uuid FROM submit_detail WHERE uuid=?',
              variables: [Variable<String>(uuid)],
            ).getSingleOrNull();
            final existingSupplierUuid = existing?.read<String?>('supplier_uuid');
            final incomingSupplierUuid = item.supplierUuid.value;
            if ((existingSupplierUuid == null ||
                    existingSupplierUuid.trim().isEmpty) &&
                incomingSupplierUuid != null &&
                incomingSupplierUuid.trim().isNotEmpty) {
              await (update(submitDetail)
                    ..where((row) => row.uuid.equals(uuid)))
                  .write(
                    SubmitDetailCompanion(
                      supplierUuid: Value(incomingSupplierUuid),
                      updatedAt: item.updatedAt,
                    ),
                  );
            }
            skippedImmutable++;
            continue;
          }
          await into(submitDetail).insertOnConflictUpdate(item);
        }
      });
    });
    return skippedImmutable;
  }

  // آپدیت لیستی از رکوردهای جدید
  Future<void> updateSubmitDetails(
    List<SubmitDetailCompanion> submitDetailList,
  ) async {
    await batch((batch) {
      for (final p in submitDetailList) {
        batch.update(submitDetail, p, where: (row) => row.uuid.equals(p.uuid.value));
      }
    });
  }

  /// Warehouse-source rows are inventory movements, not supplier purchases.
  /// Older invoice flows accidentally copied the warehouse uuid into
  /// supplier_uuid, which made those rows appear in supplier reconciliation.
  Future<int> clearWarehouseSupplierLinks() async {
    return customUpdate(
      '''
      UPDATE submit_detail
      SET supplier_uuid = NULL,
          sync_status = ?,
          updated_at = ?
      WHERE ware_house_uuid IS NOT NULL
        AND ware_house_type < 0
        AND supplier_uuid IS NOT NULL
        AND sync_status != ?
      ''',
      variables: [
        Variable(SyncStatus.pending),
        Variable(DateTime.now().millisecondsSinceEpoch ~/ 1000),
        Variable(SyncStatus.deleted),
      ],
      updates: {submitDetail},
    );
  }

  /// When a load contains exactly one supplier source, an older detail that
  /// lost its supplier link can safely inherit that same source. Do not infer
  /// across multiple suppliers, and never infer for a warehouse movement or
  /// an alternative-warehouse placeholder.
  Future<int> linkUnassignedSupplierDetailsFromSameLoad() async {
    return customUpdate(
      '''
      UPDATE submit_detail
      SET supplier_uuid = (
            SELECT MIN(source.supplier_uuid)
            FROM submit_detail source
            WHERE source.submit_uuid = submit_detail.submit_uuid
              AND source.supplier_uuid IS NOT NULL
              AND source.ware_house_uuid IS NULL
              AND source.ware_house_type >= 0
              AND source.sync_status != ?
            GROUP BY source.submit_uuid
            HAVING COUNT(DISTINCT source.supplier_uuid) = 1
          ),
          sync_status = ?,
          updated_at = ?
      WHERE supplier_uuid IS NULL
        AND ware_house_uuid IS NULL
        AND COALESCE(ware_house_type, 0) >= 0
        AND sync_status != ?
        AND submit_uuid IS NOT NULL
        AND EXISTS (
          SELECT 1
          FROM submit_detail source
          WHERE source.submit_uuid = submit_detail.submit_uuid
            AND source.supplier_uuid IS NOT NULL
            AND source.ware_house_uuid IS NULL
            AND source.ware_house_type >= 0
            AND source.sync_status != ?
        )
        AND (
          SELECT COUNT(DISTINCT source.supplier_uuid)
          FROM submit_detail source
          WHERE source.submit_uuid = submit_detail.submit_uuid
            AND source.supplier_uuid IS NOT NULL
            AND source.ware_house_uuid IS NULL
            AND source.ware_house_type >= 0
            AND source.sync_status != ?
        ) = 1
      ''',
      variables: [
        Variable(SyncStatus.deleted),
        Variable(SyncStatus.pending),
        Variable(DateTime.now().millisecondsSinceEpoch ~/ 1000),
        Variable(SyncStatus.deleted),
        Variable(SyncStatus.deleted),
        Variable(SyncStatus.deleted),
      ],
      updates: {submitDetail},
    );
  }

  /// Repairs the brick details of the two known Haji Hosseini invoices. Only
  /// supplier-source brick details are reassigned; Moradi and warehouse
  /// details keep their existing source identity.
  Future<int> assignInvoiceBrickDetailsToSupplier(
    List<int> invoiceNumbers,
    String supplierUuid,
  ) async {
    if (invoiceNumbers.isEmpty || supplierUuid.trim().isEmpty) return 0;
    final placeholders = List.filled(invoiceNumbers.length, '?').join(', ');
    return customUpdate(
      '''
      UPDATE submit_detail
      SET supplier_uuid = ?,
          sync_status = ?,
          updated_at = ?
      WHERE submit_uuid IN (
        SELECT s.uuid
        FROM submit s
        INNER JOIN invoice i ON i.uuid = s.invoice_uuid
        WHERE i.id IN ($placeholders)
      )
        AND ware_house_uuid IS NULL
        AND COALESCE(ware_house_type, 0) >= 0
        AND sync_status != ?
        AND EXISTS (
          SELECT 1
          FROM ware w
          LEFT JOIN category c ON c.uuid = w.category_uuid
          LEFT JOIN factory f ON f.uuid = c.factory_uuid
          WHERE w.uuid = submit_detail.ware_uuid
            AND (
              w.name LIKE '%آجر%'
              OR w.name LIKE '%اجر%'
              OR c.name LIKE '%آجر%'
              OR c.name LIKE '%اجر%'
              OR f.name LIKE '%آجر%'
              OR f.name LIKE '%اجر%'
              OR f.name LIKE '%نوین%'
              OR f.name LIKE '%نوين%'
            )
        )
        AND (supplier_uuid IS NULL OR supplier_uuid != ?)
      ''',
      variables: [
        Variable(supplierUuid),
        Variable(SyncStatus.pending),
        Variable(DateTime.now().millisecondsSinceEpoch ~/ 1000),
        ...invoiceNumbers.map(Variable<int>.new),
        Variable(SyncStatus.deleted),
        Variable(supplierUuid),
      ],
      updates: {submitDetail},
    );
  }

  // به‌روزرسانی رکورد
  Future<bool> updateSubmitDetail(SubmitDetailCompanion item) async {
    return await update(submitDetail)
        .replace(item.copyWith(syncStatus: const Value(SyncStatus.pending)));
  }

  // حذف رکورد
  Future<int> deleteSubmitDetail(String uuid) async {
    return await (delete(
      submitDetail,
    )..where((tbl) => tbl.uuid.equals(uuid))).go();
  }

  // به‌روزرسانی وضعیت همگام‌سازی
  Future<void> updateSyncStatus(
    String uuid,
    String status,
    DateTime updatedAt,
  ) async {
    await (update(submitDetail)..where((tbl) => tbl.uuid.equals(uuid))).write(
      SubmitDetailCompanion(
        syncStatus: Value(status),
        updatedAt: Value(updatedAt),
      ),
    );
  }

  //  دریافت بزرگترین مقدار updated_at
  Future<DateTime?> getLatestUpdatedAt() async {
    // استفاده از کوئری سفارشی برای دریافت بزرگترین مقدار updated_at
    final query = selectOnly(submitDetail)
      ..addColumns([submitDetail.updatedAt])
      ..orderBy([
        OrderingTerm(
          expression: submitDetail.updatedAt,
          mode: OrderingMode.desc,
        ),
      ])
      ..limit(1);

    final result = await query.getSingleOrNull();

    return result?.read(submitDetail.updatedAt);
  }

  // تعداد ردیف های در انتظار ارسال به سرور
  Future<int> getPendingCount() async {
    final query = selectOnly(submitDetail)
      ..addColumns([countAll()])
      ..where(submitDetail.syncStatus.equals(SyncStatus.pending));

    final result = await query.getSingle();
    return result.read<int>(countAll()) ?? 0;
  }

  //گوش دادن به تغییرات بصورت دائمی
  Stream<List<String?>> watchPendingCount() {
    final query = selectOnly(submitDetail)
      ..addColumns([submitDetail.supplierUuid])
      ..where(
        submitDetail.syncStatus.isIn([SyncStatus.pending, SyncStatus.deleted]) |
            submitDetail.syncStatus.equals(SyncStatus.deleted),
      );

    return query.watch().map(
      (rows) => rows.map((r) {
        return r.read(submitDetail.supplierUuid);
      }).toList(),
    );
  }

  //جزئیات ارسال یک تامین کننده
  Future<List<SubmitDetailModel>> getSubmitDetailsForSupplier(
    String personUuid,
  ) => getSubmitDetailsForSuppliers([personUuid]);

  /// Shares the same joins and filters as the individual supplier account.
  Future<List<SubmitDetailModel>> getSubmitDetailsForSuppliers(
    List<String> personUuids,
  ) async {
    if (personUuids.isEmpty) return [];
    final submitQuery =
        (select(submitDetail)
              ..where((tbl) => tbl.supplierUuid.isIn(personUuids))
              ..where(
                (tbl) => tbl.syncStatus.isNotIn([
                  SyncStatus.deleted,
                  SyncStatus.deletedSynced,
                ]),
              ))
            .join([
              leftOuterJoin(
                submit,
                submit.uuid.equalsExp(submitDetail.submitUuid),
              ),
              leftOuterJoin(
                invoice,
                invoice.uuid.equalsExp(submit.invoiceUuid),
              ),
              leftOuterJoin(
                person,
                person.uuid.equalsExp(invoice.customerUuid),
              ),
              leftOuterJoin(
                wareHouse,
                wareHouse.uuid.equalsExp(submitDetail.wareHouseUuid),
              ),
              innerJoin(ware, ware.uuid.equalsExp(submitDetail.wareUuid)),
              // A missing color must not remove a valid supplier purchase from the
              // account. Color is optional on submit details, so keep the row and
              // attach color data only when it exists.
              leftOuterJoin(
                color,
                color.uuid.equalsExp(submitDetail.colorUuid),
              ),
              innerJoin(category, category.uuid.equalsExp(ware.categoryUuid)),
              innerJoin(factory, factory.uuid.equalsExp(category.factoryUuid)),
            ]);

    final submitList = await submitQuery.get();
    final List<SubmitDetailModel> result = [];
    for (var element in submitList) {
      var invoiceData = element.readTableOrNull(invoice);
      var submitDetailData = element.readTable(submitDetail);
      var submitData = element.readTableOrNull(submit);
      var colorData = element.readTableOrNull(color);
      var wareData = element.readTable(ware);
      var categoryData = element.readTable(category);
      var factoryData = element.readTable(factory);
      var customerData = element.readTableOrNull(person);
      var wareHouseData = element.readTableOrNull(wareHouse);

      result.add(
        SubmitDetailModel(
          submitDetail: submitDetailData,
          submit: SubmitModel(
            submit: submitData,
            invoice: invoiceData != null
                ? InvoiceModel(
                    invoice: invoiceData,
                    customer: customerData,
                    details: [],
                  )
                : null,
          ),
          wareHouse: wareHouseData,
          color: colorData,
          ware: WareModel(
            ware: wareData,
            category: CategoryModel(
              category: categoryData,
              factory: factoryData,
            ),
          ),
        ),
      );
    }
    return result;
  }

  //جزئیات ارسال یک تامین کننده
  Future<List<SubmitDetailModel>> getWareHouseCardex(
    String WareHouseUuid,
    String wareUuid,
    String colorUuid, [
    bool ignoreColor = false,
  ]) async {
    final supplierAlias = alias(person, 'supplier');
    final customerAlias = alias(person, 'customer');

    final submitDetailsQuery = select(submitDetail)
      ..where((tbl) => tbl.wareHouseUuid.equals(WareHouseUuid))
      ..where((tbl) => tbl.wareUuid.equals(wareUuid));
    if (!ignoreColor) {
      submitDetailsQuery.where(
        (tbl) => colorUuid.trim().isEmpty
            ? tbl.colorUuid.isNull()
            : tbl.colorUuid.equals(colorUuid),
      );
    }

    final submitQuery = submitDetailsQuery.join([
              leftOuterJoin(
                submit,
                submit.uuid.equalsExp(submitDetail.submitUuid),
              ),
              leftOuterJoin(
                supplierAlias,
                supplierAlias.uuid.equalsExp(submitDetail.supplierUuid),
              ),
              leftOuterJoin(
                invoice,
                invoice.uuid.equalsExp(submit.invoiceUuid),
              ),
              leftOuterJoin(
                customerAlias,
                customerAlias.uuid.equalsExp(invoice.customerUuid),
              ),
            ]);

    final rows = await submitQuery.get();

    final List<SubmitDetailModel> result = [];

    for (var row in rows) {
      var submitDetailData = row.readTable(submitDetail);
      var submitData = row.readTableOrNull(submit);
      var supplierData = row.readTableOrNull(supplierAlias);

      print(submitDetailData);
      var invoiceData = row.readTableOrNull(invoice);
      var customerData = row.readTableOrNull(customerAlias);

      var sdm = SubmitDetailModel(
        submitDetail: submitDetailData,
        supplier: supplierData,
        submit: submitData == null ? null : SubmitModel(submit: submitData),
      );
      if (invoiceData != null) {
        sdm.submit?.invoice = InvoiceModel(
          invoice: invoiceData,
          details: [],
          customer: customerData,
        );
      }

      result.add(sdm);
    }

    return result;
  }
}

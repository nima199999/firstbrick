import 'package:drift/drift.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/local/models/submit.dart';
import 'package:khesht/local/models/submit_detail.dart';
import 'package:khesht/local/tables/address_table.dart';
import 'package:khesht/local/tables/category_table.dart';
import 'package:khesht/local/tables/factory_table.dart';
import 'package:khesht/local/tables/message_table.dart';
import 'package:khesht/local/tables/person_table.dart';
import 'package:khesht/local/tables/submit_detail_table.dart';
import 'package:khesht/local/tables/submit_table.dart';
import 'package:khesht/local/tables/ware_table.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:khesht/utils/resolved_pending_loads.dart';

part 'submit_dao.g.dart';

@DriftAccessor(
  tables: [
    Submit,
    SubmitDetail,
    Person,
    Ware,
    Category,
    Factory,
    Address,
    Message,
  ],
)
class SubmitDao extends DatabaseAccessor<AppDatabase> with _$SubmitDaoMixin {
  final AppDatabase db;

  SubmitDao(this.db) : super(db);

  Future<List<({PersonData? person, String role, List<PhoneData> phones})>>
  pendingLoadCallContacts(String customerUuid) async {
    if (customerUuid.isEmpty) return [];
    final rows = await db
        .customSelect(
          '''
      WITH pending AS (
        SELECT s.uuid, driver.uuid AS driver_uuid, s.is_by_customer
        FROM submit s JOIN invoice i ON i.uuid = s.invoice_uuid
        LEFT JOIN person driver ON driver.uuid = s.driver_uuid
        WHERE i.customer_uuid = ? AND i.is_temp = 0
          AND i.sync_status != 'deleted'
          AND s.is_temp = 1 AND s.sync_status != 'deleted'
          AND s.uuid NOT IN (${resolvedPendingLoadUuids.map((id) => "'$id'").join(',')})
          AND EXISTS (SELECT 1 FROM submit_detail d
                      WHERE d.submit_uuid=s.uuid AND d.qty>0
                        AND d.sync_status!='deleted')
      )
      SELECT p.*, 'راننده' AS contact_role FROM person p
      WHERE p.uuid IN (SELECT driver_uuid FROM pending)
      UNION ALL
      SELECT p.*, 'تأمین‌کننده' AS contact_role FROM person p
      WHERE p.uuid IN (
        SELECT d.supplier_uuid FROM submit_detail d
        JOIN pending s ON s.uuid=d.submit_uuid
        WHERE d.sync_status!='deleted' AND d.ware_house_type>=0
      )
      UNION ALL
      SELECT p.*, 'تماس با باربری' AS contact_role FROM person p
      WHERE p.uuid=? AND EXISTS (
        SELECT 1 FROM pending WHERE driver_uuid IS NULL AND is_by_customer=0
      )
    ''',
          variables: [
            Variable<String>(customerUuid),
            Variable<String>(customerUuid),
          ],
        )
        .get();
    final ids = rows.map((row) => row.read<String>('uuid')).toSet();
    final phones = ids.isEmpty
        ? <PhoneData>[]
        : await (db.select(db.phone)..where(
                (phone) =>
                    phone.personUuid.isIn(ids) &
                    phone.syncStatus.equals(SyncStatus.deleted).not(),
              ))
              .get();
    final byPerson = <String, List<PhoneData>>{};
    for (final phone in phones) {
      byPerson.putIfAbsent(phone.personUuid, () => []).add(phone);
    }
    return [
      for (final row in rows)
        (
          person: row.read<String>('contact_role') == 'تماس با باربری'
              ? null
              : db.person.map(row.data),
          role: row.read<String>('contact_role'),
          phones: byPerson[row.read<String>('uuid')] ?? <PhoneData>[],
        ),
    ];
  }

  /// Finds suppliers historically linked to the products on customer invoice
  /// lines that do not have a supplier link yet.
  Future<List<({PersonData? person, String role, List<PhoneData> phones})>>
  invoiceItemSupplierCallContacts(String customerUuid) async {
    if (customerUuid.isEmpty) return [];
    final rows = await db
        .customSelect(
          '''
      WITH customer_items AS (
        SELECT DISTINCT i.uuid AS invoice_uuid,
               d.uuid AS detail_uuid,
               d.ware_uuid
        FROM invoice i
        JOIN invoice_detail d ON d.invoice_uuid = i.uuid
        WHERE i.customer_uuid = ?
          AND i.is_temp = 0
          AND i.sync_status NOT IN ('deleted', 'deleted_synced')
          AND d.sync_status NOT IN ('deleted', 'deleted_synced')
          AND ABS(i.remain) > 0.000001
          AND d.qty > COALESCE((
            SELECT SUM(a.qty)
            FROM active_invoice_supply a
            WHERE a.line_uuid = d.uuid
          ), 0) + 0.000001
      ),
      unassigned_items AS (
        SELECT DISTINCT item.ware_uuid
        FROM customer_items item
        WHERE NOT EXISTS (
            SELECT 1
            FROM submit s
            JOIN submit_detail linked ON linked.submit_uuid = s.uuid
            WHERE s.invoice_uuid = item.invoice_uuid
              AND s.sync_status NOT IN ('deleted', 'deleted_synced')
              AND linked.sync_status NOT IN ('deleted', 'deleted_synced')
              AND linked.supplier_uuid IS NOT NULL
              AND (
                linked.invoice_detail_uuid = item.detail_uuid
                OR (
                  linked.invoice_detail_uuid IS NULL
                  AND linked.ware_uuid = item.ware_uuid
                )
              )
          )
      ),
      final_suppliers AS (
        SELECT DISTINCT linked.supplier_uuid
        FROM customer_items item
        JOIN submit s ON s.invoice_uuid = item.invoice_uuid
        JOIN submit_detail linked ON linked.submit_uuid = s.uuid
        WHERE s.sync_status NOT IN ('deleted', 'deleted_synced')
          AND linked.sync_status NOT IN ('deleted', 'deleted_synced')
          AND linked.supplier_uuid IS NOT NULL
          AND (
            linked.invoice_detail_uuid = item.detail_uuid
            OR (
              linked.invoice_detail_uuid IS NULL
              AND linked.ware_uuid = item.ware_uuid
            )
          )
      )
      SELECT p.*, 'تأمین‌کننده' AS contact_role
      FROM person p
      WHERE p.uuid IN (
        SELECT supplier_uuid FROM final_suppliers
        UNION
        SELECT DISTINCT relation.supplier_uuid
        FROM submit_detail relation
        JOIN unassigned_items item ON item.ware_uuid = relation.ware_uuid
        WHERE relation.supplier_uuid IS NOT NULL
          AND relation.sync_status NOT IN ('deleted', 'deleted_synced')
      )
    ''',
          variables: [
            Variable<String>(customerUuid),
          ],
        )
        .get();
    final ids = rows.map((row) => row.read<String>('uuid')).toSet();
    final phones = ids.isEmpty
        ? <PhoneData>[]
        : await (db.select(db.phone)..where(
                (phone) =>
                    phone.personUuid.isIn(ids) &
                    phone.syncStatus.equals(SyncStatus.deleted).not(),
              ))
              .get();
    final byPerson = <String, List<PhoneData>>{};
    for (final phone in phones) {
      byPerson.putIfAbsent(phone.personUuid, () => []).add(phone);
    }
    return [
      for (final row in rows)
        (
          person: db.person.map(row.data),
          role: row.read<String>('contact_role'),
          phones: byPerson[row.read<String>('uuid')] ?? <PhoneData>[],
        ),
    ];
  }

  Future<Map<String, double>> quantitiesByInvoiceLine(String invoiceUuid) async {
    final rows = await db.customSelect(
      'SELECT line_uuid, ware_uuid, COALESCE(color_uuid, \'\') AS color_key, '
      'SUM(qty) AS qty FROM active_invoice_supply '
      'WHERE invoice_uuid=? AND is_temp=0 '
      'GROUP BY line_uuid, ware_uuid, color_key',
      variables: [Variable<String>(invoiceUuid)],
    ).get();

    final detailRows = await db.customSelect(
      'SELECT uuid, ware_uuid, COALESCE(color_uuid, \'\') AS color_key, qty '
      'FROM invoice_detail WHERE invoice_uuid=? '
      "AND sync_status NOT IN ('deleted','deleted_synced') "
      'ORDER BY row, uuid',
      variables: [Variable<String>(invoiceUuid)],
    ).get();
    final details = detailRows
        .map(
          (row) => (
            uuid: row.data['uuid']!.toString(),
            wareUuid: row.data['ware_uuid']!.toString(),
            colorKey: row.data['color_key']?.toString() ?? '',
            qty: (row.data['qty'] as num).toDouble(),
          ),
        )
        .toList();
    final result = <String, double>{};
    for (final row in rows) {
      final qty = (row.data['qty'] as num).toDouble();
      final rawLineUuid = row.data['line_uuid']?.toString();
      final lineUuid = rawLineUuid == null || rawLineUuid.isEmpty || rawLineUuid == '0'
          ? null
          : rawLineUuid;
      if (lineUuid != null) {
        result[lineUuid] = (result[lineUuid] ?? 0) + qty;
        continue;
      }

      // Legacy supply rows can be missing invoice_detail_uuid. Allocate them
      // to matching invoice lines so completed invoices do not remain open.
      var remaining = qty;
      final wareUuid = row.data['ware_uuid']?.toString() ?? '';
      final colorKey = row.data['color_key']?.toString() ?? '';
      final sameWare = details
          .where((detail) => detail.wareUuid == wareUuid)
          .toList();
      final exactColor = sameWare
          .where((detail) => detail.colorKey == colorKey)
          .toList();
      final candidates = exactColor.isNotEmpty
          ? exactColor
          : colorKey.isEmpty && sameWare.length == 1
          ? sameWare
          : const <({String uuid, String wareUuid, String colorKey, double qty})>[];
      for (final detail in candidates) {
        if (remaining <= 0) break;
        final available = detail.qty - (result[detail.uuid] ?? 0);
        if (available <= 0) continue;
        final allocated = remaining < available ? remaining : available;
        result[detail.uuid] = (result[detail.uuid] ?? 0) + allocated;
        remaining -= allocated;
      }
    }
    return result;
  }

  Future<Map<(String, String), double>> invoiceDeliveryQuantities(
    String invoiceUuid,
  ) async {
    final rows = await db
        .customSelect(
          'SELECT d.ware_uuid, COALESCE(d.color_uuid, \'\') AS color_key, '
          'SUM(d.qty) AS qty '
          'FROM submit s '
          'JOIN submit_detail d ON d.submit_uuid = s.uuid '
          'WHERE s.invoice_uuid = ? '
          'AND s.sync_status != \'deleted\' '
          'AND d.sync_status != \'deleted\' '
          'GROUP BY d.ware_uuid, COALESCE(d.color_uuid, \'\')',
          variables: [Variable<String>(invoiceUuid)],
        )
        .get();
    return {
      for (final row in rows)
        (row.read<String>('ware_uuid'), row.read<String>('color_key')): row
            .read<double>('qty'),
    };
  }

  //دریافت یک فاکتور
  Future<SubmitData?> getSubmit(String uuid) =>
      (select(submit)..where((tbl) => tbl.uuid.equals(uuid))).getSingleOrNull();

  //دریافت همه
  Future<List<SubmitData>> getAllSubmit() => select(submit).get();

  /// Repairs legacy server rows whose delivery state was imported as an open
  /// load even though the business data has already been reconciled.  The only
  /// customer intentionally left open in the current data set is Farhadi.
  /// Keep these rows pending once so the corrected state is sent back to the
  /// server as part of the same initial synchronization.
  Future<void> reconcileLegacyPendingLoads() async {
    await db.customStatement('''
      UPDATE submit
      SET is_temp = 0, sync_status = '${SyncStatus.pending}'
      WHERE is_temp = 1
        AND sync_status != '${SyncStatus.deleted}'
        AND EXISTS (
          SELECT 1
          FROM invoice i
          JOIN person p ON p.uuid = i.customer_uuid
          WHERE i.uuid = submit.invoice_uuid
            AND p.name NOT LIKE '%فرهادی%'
            AND p.name NOT LIKE '%فرهادي%'
        )
    ''');
  }

  Future<int> reconcilePendingLoadsExceptCustomers(
    List<String> excludedCustomerNames,
  ) async {
    final excluded = excludedCustomerNames
        .map((name) => name.trim())
        .where((name) => name.isNotEmpty)
        .map((name) => name.replaceAll("'", "''"))
        .map((name) => "p.name NOT LIKE '%$name%'")
        .join(' AND ');
    final customerFilter = excluded.isEmpty ? '1 = 1' : excluded;

    return customUpdate(
      '''
      UPDATE submit
      SET is_temp = 0, sync_status = '${SyncStatus.pending}'
      WHERE is_temp = 1
        AND sync_status != '${SyncStatus.deleted}'
        AND EXISTS (
          SELECT 1
          FROM invoice i
          JOIN person p ON p.uuid = i.customer_uuid
          WHERE i.uuid = submit.invoice_uuid
            AND $customerFilter
        )
    ''',
      updates: {submit},
    );
  }

  Future<Map<String, double>> pendingLoadWeightsByCustomer({
    bool confirmableOnly = false,
    bool assignedDriverOnly = false,
  }) async {
    final confirmableFilter = confirmableOnly
        ? '''AND (
              (
                pending_submit.driver_uuid IS NOT NULL
                OR NULLIF(TRIM(COALESCE(pending_submit.driver_phone, '')), '') IS NOT NULL
              )
              OR pending_submit.is_by_customer = 1
              OR EXISTS (
                SELECT 1
                FROM submit_detail supplier_detail
                WHERE supplier_detail.submit_uuid = pending_submit.uuid
                  AND (
                    supplier_detail.supplier_uuid IS NOT NULL
                    OR supplier_detail.ware_house_type < 0
                  )
                  AND supplier_detail.sync_status != ?
              )
            )'''
        : '';
    final assignedDriverFilter = assignedDriverOnly
        ? '''AND (
              pending_submit.driver_uuid IS NOT NULL
              OR NULLIF(TRIM(COALESCE(pending_submit.driver_phone, '')), '') IS NOT NULL
            )'''
        : '';
    final pendingAmountExpression = confirmableOnly || assignedDriverOnly
        ? 'COUNT(*)'
        : 'SUM(pending_submit.weight)';
    final rows = await db
        .customSelect(
          '''
      SELECT invoice.customer_uuid AS customer_uuid,
             $pendingAmountExpression AS pending_weight
      FROM (
        SELECT DISTINCT submit.uuid, submit.invoice_uuid, submit.weight,
                        submit.driver_uuid, submit.driver_phone,
                        submit.is_by_customer
        FROM submit
        INNER JOIN submit_detail ON submit_detail.submit_uuid = submit.uuid
        WHERE submit.is_temp = 1
          AND submit.uuid NOT IN (${resolvedPendingLoadUuids.map((id) => "'$id'").join(',')})
          AND submit.sync_status != ?
          AND submit_detail.sync_status != ?
          AND NOT (
            submit_detail.ware_house_uuid IS NOT NULL
            AND submit_detail.supplier_uuid IS NULL
            AND submit_detail.ware_house_type < 0
          )
      ) AS pending_submit
      INNER JOIN invoice ON invoice.uuid = pending_submit.invoice_uuid
      WHERE invoice.is_temp = 0
        AND invoice.sync_status != ?
        $confirmableFilter
        $assignedDriverFilter
      GROUP BY invoice.customer_uuid
    ''',
          variables: [
            Variable<String>(SyncStatus.deleted),
            Variable<String>(SyncStatus.deleted),
            Variable<String>(SyncStatus.deleted),
            if (confirmableOnly) Variable<String>(SyncStatus.deleted),
          ],
        )
        .get();
    return {
      for (final row in rows)
        row.read<String>('customer_uuid'): row.read<double>('pending_weight'),
    };
  }

  // دریافت رکوردهایی که نیاز به همگام‌سازی دارند
  Future<List<SubmitData>> getPendingRecords() async {
    return await (select(
      submit,
    )..where((tbl) => tbl.syncStatus.equals(SyncStatus.pending))).get();
  }

  // دریافت رکوردهایی که حذف شده اند
  Future<List<SubmitData>> getDeletedRecords() async {
    return await (select(
      submit,
    )..where((tbl) => tbl.syncStatus.equals(SyncStatus.deleted))).get();
  }

  // افزودن رکورد جدید
  Future<int> insertSubmit(SubmitCompanion item) async {
    return await into(submit).insert(item);
  }

  // افزودن لیستی از رکوردهای جدید
  Future<void> insertSubmits(List<SubmitCompanion> submitList) async {
    await batch((batch) {
      batch.insertAllOnConflictUpdate(submit, submitList);
    });
  }

  // آپدیت لیستی از رکوردهای جدید
  Future<void> updateSubmits(List<SubmitCompanion> submitList) async {
    await batch((batch) {
      for (final p in submitList) {
        batch.update(submit, p);
      }
    });
  }

  // به‌روزرسانی رکورد
  Future<bool> updateSubmit(SubmitCompanion item) async {
    return await update(submit)
        .replace(item.copyWith(syncStatus: const Value(SyncStatus.pending)));
  }

  // حذف رکورد
  Future<int> deleteSubmit(String uuid) async {
    return await (delete(submit)..where((tbl) => tbl.uuid.equals(uuid))).go();
  }

  // به‌روزرسانی وضعیت همگام‌سازی
  Future<void> updateSyncStatus(
    String uuid,
    String status,
    DateTime updatedAt,
  ) async {
    await (update(submit)..where((tbl) => tbl.uuid.equals(uuid))).write(
      SubmitCompanion(syncStatus: Value(status), updatedAt: Value(updatedAt)),
    );
  }

  //  دریافت بزرگترین مقدار updated_at
  Future<DateTime?> getLatestUpdatedAt() async {
    // استفاده از کوئری سفارشی برای دریافت بزرگترین مقدار updated_at
    final query = selectOnly(submit)
      ..addColumns([submit.updatedAt])
      ..orderBy([
        OrderingTerm(expression: submit.updatedAt, mode: OrderingMode.desc),
      ])
      ..limit(1);

    final result = await query.getSingleOrNull();

    return result?.read(submit.updatedAt);
  }

  // تعداد ردیف های در انتظار ارسال به سرور
  Future<int> getPendingCount() async {
    final query = selectOnly(submit)
      ..addColumns([countAll()])
      ..where(submit.syncStatus.equals(SyncStatus.pending));

    final result = await query.getSingle();
    return result.read<int>(countAll()) ?? 0;
  }

  //گوش دادن به تغییرات بصورت دائمی
  Stream<int> watchPendingCount() {
    final query = selectOnly(submit)
      ..addColumns([countAll()])
      ..where(
        submit.syncStatus.isIn([SyncStatus.pending, SyncStatus.deleted]) |
            submit.syncStatus.equals(SyncStatus.deleted),
      );

    return query.watchSingle().map((row) => row.read<int>(countAll()) ?? 0);
  }

  Future<List<SubmitModel>> invoiceSubmits(String invoiceUuid) async {
    final List<SubmitModel> allSubmits = [];
    final supplierAlias = alias(person, 'supplier');
    final driverAlias = alias(person, 'driver');

    // دریافت ارسال های فاکتور
    final submitsQuery =
        (select(submit)..where((c) => c.invoiceUuid.equals(invoiceUuid))).join([
          leftOuterJoin(
            driverAlias,
            driverAlias.uuid.equalsExp(submit.driverUuid),
          ),
          leftOuterJoin(address, address.uuid.equalsExp(submit.addressUuid)),
        ]);
    final submitsList = await submitsQuery.get();

    for (var submitData in submitsList) {
      allSubmits.add(
        SubmitModel(
          submit: submitData.readTableOrNull(submit),
          driver: submitData.readTableOrNull(driverAlias),
          address: submitData.readTableOrNull(address),
        ),
      );
    }

    if (submitsList.isEmpty) return [];

    final submitsUuids = allSubmits.map((e) => e.submit?.uuid ?? '').toList();

    // دریافت جزئیات ارسال
    final submitDetailsQuery =
        (select(
          submitDetail,
        )..where((c) => c.submitUuid.isIn(submitsUuids))).join([
          leftOuterJoin(
            supplierAlias,
            supplierAlias.uuid.equalsExp(submitDetail.supplierUuid),
          ),
        ]);
    final submitDetailsList = await submitDetailsQuery.get();

    for (var submitDetailData in submitDetailsList) {
      var sd = submitDetailData.readTable(submitDetail);

      // Source-only warehouse movements used to fulfill an invoice with a
      // similar stock item must affect warehouse balance, but should not be
      // counted as a second item delivered on the invoice.
      final isWarehouseMovement =
          sd.wareHouseUuid != null &&
          sd.supplierUuid == null &&
          sd.wareHouseType < 0;
      final hasSeparateInvoiceFulfillment =
          isWarehouseMovement &&
          submitDetailsList.any((candidate) {
            final candidateDetail = candidate.readTable(submitDetail);
            return candidateDetail.submitUuid == sd.submitUuid &&
                candidateDetail.uuid != sd.uuid &&
                candidateDetail.wareHouseUuid == null &&
                candidateDetail.wareHouseType < 0 &&
                candidateDetail.syncStatus != SyncStatus.deleted;
          });
      if (hasSeparateInvoiceFulfillment) {
        continue;
      }

      allSubmits.forEach((element) {
        if (element.submit?.uuid == sd.submitUuid) {
          element.details ??= [];
          element.details!.add(
            SubmitDetailModel(
              submitDetail: sd,
              supplier: submitDetailData.readTableOrNull(supplierAlias),
            ),
          );
        }
      });
    }

    // پیامک های ارسال شده
    final messagesQuery = (select(message)
      ..where((c) => c.submitUuid.isIn(submitsUuids)));
    final messagesList = await messagesQuery.get();

    for (var messageData in messagesList) {
      allSubmits.forEach((element) {
        if (element.submit?.uuid == messageData.submitUuid) {
          element.messages ??= [];
          element.messages!.add(messageData);
        }
      });
    }

    return allSubmits;
  }
}

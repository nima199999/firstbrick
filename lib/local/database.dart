import 'package:drift/drift.dart';
import 'package:khesht/local/supply_integrity.dart';
import 'package:khesht/local/database_connection.dart';
import 'package:khesht/local/dao/bank_dao.dart';
import 'package:khesht/local/dao/message_dao.dart';
import 'package:khesht/local/dao/address_dao.dart';
import 'package:khesht/local/dao/category_color_dao.dart';
import 'package:khesht/local/dao/category_dao.dart';
import 'package:khesht/local/dao/cheque_dao.dart';
import 'package:khesht/local/dao/color_dao.dart';
import 'package:khesht/local/dao/factory_dao.dart';
import 'package:khesht/local/dao/fetch_dao.dart';
import 'package:khesht/local/dao/invoice_dao.dart';
import 'package:khesht/local/dao/invoice_detail_dao.dart';
import 'package:khesht/local/dao/log_dao.dart';
import 'package:khesht/local/dao/monthly_report_dao.dart';
import 'package:khesht/local/dao/pay_dao.dart';
import 'package:khesht/local/dao/person_role_dao.dart';
import 'package:khesht/local/dao/phone_dao.dart';
import 'package:khesht/local/dao/returned_dao.dart';
import 'package:khesht/local/dao/submit_dao.dart';
import 'package:khesht/local/dao/submit_detail_dao.dart';
import 'package:khesht/local/dao/summary_dao.dart';
import 'package:khesht/local/dao/user_dao.dart';
import 'package:khesht/local/dao/ware_dao.dart';
import 'package:khesht/local/dao/ware_house_dao.dart';
import 'package:khesht/local/tables/address_table.dart';
import 'package:khesht/local/tables/bank_table.dart';
import 'package:khesht/local/tables/cheque_table.dart';
import 'package:khesht/local/tables/color_table.dart';
import 'package:khesht/local/tables/fetch_table.dart';
import 'package:khesht/local/tables/invoice_detail_table.dart';
import 'package:khesht/local/tables/log_table.dart';
import 'package:khesht/local/tables/message_table.dart';
import 'package:khesht/local/tables/monthly_report_table.dart';
import 'package:khesht/local/tables/person_role_table.dart';
import 'package:khesht/local/tables/phone_table.dart';
import 'package:khesht/local/tables/returned_table.dart';
import 'package:khesht/local/tables/submit_detail_table.dart';
import 'package:khesht/local/tables/submit_table.dart';
import 'package:khesht/local/tables/pay_table.dart';
import 'package:khesht/local/tables/summary_table.dart';
import 'package:khesht/local/tables/user_table.dart';
import 'package:khesht/local/tables/ware_house_table.dart';
import 'package:khesht/local/tables/ware_table.dart';
import 'package:khesht/local/dao/person_dao.dart';
import 'package:khesht/local/tables/invoice_table.dart';
import 'package:khesht/utils/sync_status.dart';

import 'tables/category_color_table.dart';
import 'tables/category_table.dart';
import 'tables/factory_table.dart';
import 'tables/person_table.dart';

part 'database.g.dart';

@DriftDatabase(
  tables: [
    AppLog,
    Fetch,
    Person,
    Address,
    PersonRole,
    Invoice,
    InvoiceDetail,
    Submit,
    SubmitDetail,
    Returned,
    Phone,
    Message,
    Color,
    Factory,
    Category,
    CategoryColor,
    Ware,
    Pay,
    Cheque,
    WareHouse,
    Summary,
    MonthlyReport,
    Bank,
    User,
  ],
  daos: [
    FetchDao,
    AppLogDao,
    PersonDao,
    PersonRoleDao,
    InvoiceDao,
    InvoiceDetailDao,
    SubmitDao,
    SubmitDetailDao,
    ReturnedDao,
    PhoneDao,
    MessageDao,
    AddressDao,
    FactoryDao,
    CategoryDao,
    CategoryColorDao,
    ColorDao,
    WareDao,
    PayDao,
    ChequeDao,
    WareHouseDao,
    SummaryDao,
    MonthlyReportDao,
    BankDao,
    UserDao,
  ],
  include: {'ware_house_view.drift'},
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());
  AppDatabase.forTesting(QueryExecutor executor) : super(executor);

  @override
  int get schemaVersion => 31;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
      await SupplyIntegrity(this).install(); // ساخت همه جداول جدید از صفر
      await _createDeliveryQuantities();
      await _createFinancialAuditAndIndexes();
      await _createStatementBankSettings();
      await _createSupplierPaymentInfoTable();
    },
    onUpgrade: (Migrator m, int from, int to) async {
      if (from < 3) {
        await customStatement('DROP VIEW IF EXISTS ware_house_stock');
        await customStatement('''
          CREATE VIEW ware_house_stock AS
          SELECT sd.ware_house_uuid, sd.ware_uuid, sd.color_uuid,
                 SUM(sd.qty * sd.ware_house_type) AS qty
          FROM submit_detail AS sd
          LEFT JOIN submit AS s ON s.uuid = sd.submit_uuid
          WHERE sd.ware_house_uuid IS NOT NULL
            AND (sd.submit_uuid IS NULL OR s.is_temp = 0)
          GROUP BY sd.ware_house_uuid, sd.ware_uuid, sd.color_uuid
        ''');
      }
      if (from < 4) {
        await m.addColumn(submit, submit.driverPhone);
      }
      if (from < 5) {
        // Older saves inferred customer delivery whenever a driver was absent.
        // Leave those pending loads unassigned until delivery mode is explicit.
        await customStatement('''
          UPDATE submit
          SET is_by_customer = 0, sync_status = 'pending'
          WHERE is_temp = 1
            AND driver_uuid IS NULL
            AND is_by_customer = 1
            AND sync_status != 'deleted'
        ''');
      }
      if (from < 6) {
        // Some older installs already contain one or more of these columns
        // even though their stored schema version is still below 6.  Drift's
        // addColumn emits a plain ALTER TABLE and crashes on those installs.
        Future<void> addColumnIfMissing(Future<void> Function() add) async {
          try {
            await add();
          } catch (error) {
            // A few legacy databases have the column but not the matching
            // schema version.  Treat only this known idempotency case as safe.
            if (!error.toString().contains('duplicate column name')) rethrow;
          }
        }

        await addColumnIfMissing(
          () => m.addColumn(ware, ware.salePriceUpdatedAt),
        );
        await addColumnIfMissing(
          () => m.addColumn(person, person.marketerUuid),
        );
        await addColumnIfMissing(
          () => m.addColumn(person, person.marketerDocumentMode),
        );
        await addColumnIfMissing(
          () => m.addColumn(person, person.marketerSmsCopyPhone),
        );
        await addColumnIfMissing(
          () => m.addColumn(invoice, invoice.marketerUuid),
        );
      }
      if (from < 7) {
        // sms_allow was previously unused for customers. Keep the existing
        // behavior for those records and let the profile switch opt them out.
        await customStatement('''
          UPDATE person
          SET sms_allow = 1, sync_status = 'pending'
          WHERE sms_allow = 0
            AND EXISTS (
              SELECT 1
              FROM person_role
              WHERE person_role.person_uuid = person.uuid
                AND person_role.role = 'customer'
            )
        ''');
      }
      if (from < 8) {
        Future<void> addColumnIfMissing(Future<void> Function() add) async {
          try {
            await add();
          } catch (error) {
            if (!error.toString().contains('duplicate column name')) rethrow;
          }
        }

        await addColumnIfMissing(() => m.addColumn(bank, bank.balance));
        await addColumnIfMissing(() => m.addColumn(bank, bank.balanceDate));
      }
      if (from < 9) await _createDeliveryQuantities();
      if (from < 10) {
        // Recreate the phone table without the old UNIQUE(phone) constraint.
        // The server can legitimately return the same phone for multiple
        // people, while uuid remains the primary key for reconciliation.
        await m.alterTable(TableMigration(phone));
      }
      if (from < 11 && await _phoneHasUniqueValueConstraint()) {
        // Some installations were created with schema version 10 while still
        // retaining the legacy UNIQUE(phone) index. Re-run the table
        // migration for those databases so duplicate numbers from the server
        // are preserved by UUID instead of replacing one another.
        await m.alterTable(TableMigration(phone));
      }
      if (from < 12) {
        Future<void> addColumnIfMissing(Future<void> Function() add) async {
          try {
            await add();
          } catch (error) {
            if (!error.toString().contains('duplicate column name')) rethrow;
          }
        }

        await addColumnIfMissing(
          () => m.addColumn(invoiceDetail, invoiceDetail.wareNameSnapshot),
        );
        await addColumnIfMissing(
          () => m.addColumn(invoiceDetail, invoiceDetail.wareUnitSnapshot),
        );
        await addColumnIfMissing(
          () =>
              m.addColumn(invoiceDetail, invoiceDetail.wareUnitWeightSnapshot),
        );
        await addColumnIfMissing(
          () => m.addColumn(
            invoiceDetail,
            invoiceDetail.wareNumberPerPackSnapshot,
          ),
        );
        await addColumnIfMissing(
          () => m.addColumn(
            invoiceDetail,
            invoiceDetail.wareNumberPerMeterSnapshot,
          ),
        );
        await addColumnIfMissing(
          () => m.addColumn(submitDetail, submitDetail.wareNameSnapshot),
        );
        await addColumnIfMissing(
          () => m.addColumn(submitDetail, submitDetail.wareUnitSnapshot),
        );
        await addColumnIfMissing(
          () => m.addColumn(submitDetail, submitDetail.wareUnitWeightSnapshot),
        );
        await addColumnIfMissing(
          () =>
              m.addColumn(submitDetail, submitDetail.wareNumberPerPackSnapshot),
        );
        await addColumnIfMissing(
          () => m.addColumn(
            submitDetail,
            submitDetail.wareNumberPerMeterSnapshot,
          ),
        );

        // Freeze the current catalog values for old history rows before any
        // later edit to the ware can affect their displayed history.
        await customStatement('''
          UPDATE invoice_detail
          SET ware_name_snapshot = (SELECT name FROM ware WHERE ware.uuid = invoice_detail.ware_uuid),
              ware_unit_snapshot = (SELECT unit FROM ware WHERE ware.uuid = invoice_detail.ware_uuid),
              ware_unit_weight_snapshot = (SELECT unit_weight FROM ware WHERE ware.uuid = invoice_detail.ware_uuid),
              ware_number_per_pack_snapshot = (SELECT number_per_pack FROM ware WHERE ware.uuid = invoice_detail.ware_uuid),
              ware_number_per_meter_snapshot = (SELECT number_per_meter FROM ware WHERE ware.uuid = invoice_detail.ware_uuid)
          WHERE ware_name_snapshot IS NULL
        ''');
        await customStatement('''
          UPDATE submit_detail
          SET ware_name_snapshot = (SELECT name FROM ware WHERE ware.uuid = submit_detail.ware_uuid),
              ware_unit_snapshot = (SELECT unit FROM ware WHERE ware.uuid = submit_detail.ware_uuid),
              ware_unit_weight_snapshot = (SELECT unit_weight FROM ware WHERE ware.uuid = submit_detail.ware_uuid),
              ware_number_per_pack_snapshot = (SELECT number_per_pack FROM ware WHERE ware.uuid = submit_detail.ware_uuid),
              ware_number_per_meter_snapshot = (SELECT number_per_meter FROM ware WHERE ware.uuid = submit_detail.ware_uuid)
          WHERE ware_name_snapshot IS NULL
        ''');
      }
      if (from < 13) {
        // Before schema 13, inventory corrections stored the resulting stock
        // balance in qty while also marking the row as an outbound movement.
        // That made a negative balance look positive in the warehouse view.
        await _repairLegacyWarehouseAdjustmentQuantities();
      }
      if (from < 14) {
        await _recreateWarehouseStockView();
      }
      if (from < 15) {
        try {
          await m.addColumn(bank, bank.accountNumber);
        } catch (error) {
          if (!error.toString().contains('duplicate column name')) rethrow;
        }
      }
      if (from < 16) {
        Future<void> addColumnIfMissing(Future<void> Function() add) async {
          try {
            await add();
          } catch (error) {
            if (!error.toString().contains('duplicate column name')) rethrow;
          }
        }

        await addColumnIfMissing(() => m.addColumn(bank, bank.createdAt));
        await addColumnIfMissing(() => m.addColumn(bank, bank.updatedAt));
        await addColumnIfMissing(() => m.addColumn(bank, bank.syncStatus));
      }
      if (from < 17) {
        Future<void> addColumnIfMissing(Future<void> Function() add) async {
          try {
            await add();
          } catch (error) {
            if (!error.toString().contains('duplicate column name')) rethrow;
          }
        }

        await addColumnIfMissing(
          () => m.addColumn(invoiceDetail, invoiceDetail.buyPriceSnapshot),
        );
        await addColumnIfMissing(
          () => m.addColumn(invoiceDetail, invoiceDetail.salePriceSnapshot),
        );
        await customStatement('''
          UPDATE invoice_detail
          SET buy_price_snapshot = (
                SELECT buy_price FROM ware WHERE ware.uuid = invoice_detail.ware_uuid
              ),
              sale_price_snapshot = price
          WHERE buy_price_snapshot IS NULL OR sale_price_snapshot IS NULL
        ''');
      }
      if (from < 18) {
        // SubmitDetail.price is the unit purchase price captured on the
        // supplier purchase row. Freeze legacy rows that were created
        // without a price before later catalog edits can affect their
        // historical totals.
        await customStatement('''
          UPDATE submit_detail
          SET price = (
                SELECT buy_price FROM ware
                WHERE ware.uuid = submit_detail.ware_uuid
              )
          WHERE price = 0
            AND sync_status != 'deleted'
            AND EXISTS (
              SELECT 1 FROM ware
              WHERE ware.uuid = submit_detail.ware_uuid
                AND COALESCE(ware.buy_price, 0) > 0
            )
        ''');
      }
      if (from < 19) {
        Future<void> addColumnIfMissing(Future<void> Function() add) async {
          try {
            await add();
          } catch (error) {
            if (!error.toString().contains('duplicate column name')) rethrow;
          }
        }

        await addColumnIfMissing(
          () => m.addColumn(invoiceDetail, invoiceDetail.wareLengthSnapshot),
        );
        await addColumnIfMissing(
          () => m.addColumn(invoiceDetail, invoiceDetail.wareWidthSnapshot),
        );
        await addColumnIfMissing(
          () => m.addColumn(invoiceDetail, invoiceDetail.wareThicknessSnapshot),
        );
        await addColumnIfMissing(
          () => m.addColumn(submitDetail, submitDetail.wareLengthSnapshot),
        );
        await addColumnIfMissing(
          () => m.addColumn(submitDetail, submitDetail.wareWidthSnapshot),
        );
        await addColumnIfMissing(
          () => m.addColumn(submitDetail, submitDetail.wareThicknessSnapshot),
        );

        await customStatement('''
          UPDATE invoice_detail
          SET ware_length_snapshot = (
                SELECT length FROM ware WHERE ware.uuid = invoice_detail.ware_uuid
              ),
              ware_width_snapshot = (
                SELECT width FROM ware WHERE ware.uuid = invoice_detail.ware_uuid
              ),
              ware_thickness_snapshot = (
                SELECT thickness FROM ware WHERE ware.uuid = invoice_detail.ware_uuid
              )
          WHERE ware_length_snapshot IS NULL
             OR ware_width_snapshot IS NULL
             OR ware_thickness_snapshot IS NULL
        ''');
        await customStatement('''
          UPDATE submit_detail
          SET ware_length_snapshot = (
                SELECT length FROM ware WHERE ware.uuid = submit_detail.ware_uuid
              ),
              ware_width_snapshot = (
                SELECT width FROM ware WHERE ware.uuid = submit_detail.ware_uuid
              ),
              ware_thickness_snapshot = (
                SELECT thickness FROM ware WHERE ware.uuid = submit_detail.ware_uuid
              )
          WHERE ware_length_snapshot IS NULL
             OR ware_width_snapshot IS NULL
             OR ware_thickness_snapshot IS NULL
        ''');
      }
      if (from < 20) {
        // کالاها هرگز حذف نمی‌شوند. رکوردهای قدیمی که با وضعیت حذف ذخیره
        // شده‌اند به کالای پنهان تبدیل می‌شوند تا سوابق تاریخی باقی بماند.
        await customStatement('''
          UPDATE ware
          SET is_active = 0,
              sync_status = '${SyncStatus.pending}',
              updated_at = CURRENT_TIMESTAMP
          WHERE sync_status IN (
            '${SyncStatus.deleted}',
            '${SyncStatus.deletedSynced}'
          )
        ''');
      }
      if (from < 22) {
        final names = await customSelect('PRAGMA table_info(submit_detail)')
            .get();
        if (!names.any(
          (row) => row.read<String>('name') == 'invoice_detail_uuid',
        )) {
          await m.addColumn(submitDetail, submitDetail.invoiceDetailUuid);
        }
        await SupplyIntegrity(this).install();
      }
      if (from < 24) {
        await SupplyIntegrity(this).reinstall();
      }
      if (from < 25) {
        await SupplyIntegrity(this).reinstall();
      }
      if (from < 26) {
        await _createStatementBankSettings();
      }
      if (from < 27) {
        await SupplyIntegrity(this).reinstall();
      }
      if (from < 28) {
        // The dispatch history trigger is intentionally idempotent. Reinstall
        // it for databases created with the previous trigger definition,
        // which used a plain INSERT and failed when a sent load was retried.
        await SupplyIntegrity(this).reinstall();
      }
      if (from < 29) {
        try {
          await m.addColumn(invoiceDetail, invoiceDetail.isMiscellaneous);
        } catch (error) {
          if (!error.toString().contains('duplicate column name')) rethrow;
        }
        await customStatement('''
          UPDATE invoice_detail
          SET is_miscellaneous = 1
          WHERE ware_uuid IN (
            SELECT uuid FROM ware
            WHERE category_uuid = '00000000-0000-0000-0000-000000000002'
          )
        ''');
      }
      if (from < 30) {
        await _createSupplierPaymentInfoTable();
      }
      if (from < 31) {
        try {
          await customStatement(
            'ALTER TABLE supplier_payment_info ADD COLUMN server_synced INTEGER NOT NULL DEFAULT 0',
          );
        } catch (error) {
          if (!error.toString().contains('duplicate column name')) rethrow;
        }
      }
      if (from < 21) {
        final detailColumns = await customSelect(
          'PRAGMA table_info(submit_detail)',
        ).get();
        if (!detailColumns.any(
          (row) => row.read<String>('name') == 'warehouse_cost_final',
        )) {
          await m.addColumn(submitDetail, submitDetail.warehouseCostFinal);
        }
        final columns = await customSelect('PRAGMA table_info(pay)').get();
        if (!columns.any((row) => row.read<String>('name') == 'desc')) {
          await m.addColumn(pay, pay.desc);
        }
        await _createFinancialAuditAndIndexes();
      }
    },
    beforeOpen: (details) async {
      // Trigger definitions are not part of Drift's schema version tracking.
      // Repair same-version databases that still contain the pre-idempotent
      // dispatch trigger, even when their migration version is already 28.
      if (!details.wasCreated && details.versionNow >= 28) {
        await SupplyIntegrity(this).reinstall();
      }
    },
  );

  Future<void> _createFinancialAuditAndIndexes() async {
    await customStatement('''CREATE TABLE IF NOT EXISTS cheque_status_history (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      cheque_uuid TEXT NOT NULL,
      previous_status TEXT,
      status TEXT,
      event_type TEXT NOT NULL,
      observed_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s','now') AS INTEGER))
    )''');
    // This records the observed state, not an invented past event date.
    await customStatement('''INSERT INTO cheque_status_history
      (cheque_uuid,status,event_type)
      SELECT uuid,status,'baseline' FROM cheque c
      WHERE NOT EXISTS (SELECT 1 FROM cheque_status_history h WHERE h.cheque_uuid = c.uuid)
    ''');
    await customStatement('''CREATE TRIGGER IF NOT EXISTS cheque_history_insert
      AFTER INSERT ON cheque BEGIN
        INSERT INTO cheque_status_history(cheque_uuid,status,event_type)
        VALUES(NEW.uuid,NEW.status,'insert');
      END''');
    await customStatement('''CREATE TRIGGER IF NOT EXISTS cheque_history_update
      AFTER UPDATE OF status ON cheque WHEN OLD.status IS NOT NEW.status BEGIN
        INSERT INTO cheque_status_history(cheque_uuid,previous_status,status,event_type)
        VALUES(NEW.uuid,OLD.status,NEW.status,'update');
      END''');
    await customStatement('''CREATE TRIGGER IF NOT EXISTS cheque_history_delete
      AFTER DELETE ON cheque BEGIN
        INSERT INTO cheque_status_history(cheque_uuid,previous_status,event_type)
        VALUES(OLD.uuid,OLD.status,'delete');
      END''');
    await customStatement(
      '''CREATE TRIGGER IF NOT EXISTS cheque_history_immutable_update
      BEFORE UPDATE ON cheque_status_history BEGIN SELECT RAISE(ABORT,'Cheque history is immutable'); END''',
    );
    await customStatement(
      '''CREATE TRIGGER IF NOT EXISTS cheque_history_immutable_delete
      BEFORE DELETE ON cheque_status_history BEGIN SELECT RAISE(ABORT,'Cheque history is immutable'); END''',
    );
    const indexes = {
      'idx_summary_person': 'summary(person_uuid)',
      'idx_role_person': 'person_role(role,person_uuid)',
      'idx_invoice_customer_date': 'invoice(customer_uuid,date)',
      'idx_invoice_detail_invoice': 'invoice_detail(invoice_uuid)',
      'idx_submit_invoice': 'submit(invoice_uuid)',
      'idx_submit_detail_submit': 'submit_detail(submit_uuid)',
      'idx_submit_detail_supplier': 'submit_detail(supplier_uuid)',
      'idx_returned_detail': 'returned(submit_details_uuid)',
      'idx_pay_person': 'pay(person_uuid)',
      'idx_pay_cheque': 'pay(cheque_uuid)',
      'idx_cheque_history_uuid': 'cheque_status_history(cheque_uuid,id)',
    };
    for (final entry in indexes.entries) {
      await customStatement(
        'CREATE INDEX IF NOT EXISTS ${entry.key} ON ${entry.value}',
      );
    }
  }

  Future<void> _createSupplierPaymentInfoTable() async {
    await customStatement('''
      CREATE TABLE IF NOT EXISTS supplier_payment_info (
        supplier_uuid TEXT PRIMARY KEY NOT NULL,
        full_name_label TEXT NOT NULL DEFAULT '',
        card_number_label TEXT NOT NULL DEFAULT '',
        sheba_number_label TEXT NOT NULL DEFAULT '',
        national_id_label TEXT NOT NULL DEFAULT '',
        card_number TEXT NOT NULL DEFAULT '',
        sheba_number TEXT NOT NULL DEFAULT '',
        national_id TEXT NOT NULL DEFAULT '',
        full_name TEXT NOT NULL DEFAULT '',
        extra_rows TEXT NOT NULL DEFAULT '[]',
        server_synced INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }

  Future<void> _createStatementBankSettings() async {
    await customStatement('''
      CREATE TABLE IF NOT EXISTS statement_bank_settings (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        card_number TEXT NOT NULL DEFAULT '',
        sheba_number TEXT NOT NULL DEFAULT '',
        bank_name TEXT NOT NULL DEFAULT ''
      )
    ''');
  }

  Future<void> _repairLegacyWarehouseAdjustmentQuantities() async {
    final rows = await customSelect('''
      SELECT
        d.uuid AS detail_uuid,
        d.ware_house_uuid,
        d.ware_uuid,
        d.color_uuid,
        d.qty AS stored_qty,
        d.ware_house_type AS movement_type,
        s.desc AS submit_desc
      FROM submit_detail d
      LEFT JOIN submit s ON s.uuid = d.submit_uuid
      WHERE d.ware_house_uuid IS NOT NULL
        AND d.sync_status != 'deleted'
        AND (d.submit_uuid IS NULL OR s.is_temp = 0)
      ORDER BY
        d.ware_house_uuid,
        d.ware_uuid,
        COALESCE(d.color_uuid, ''),
        COALESCE(s.date, d.created_at),
        d.created_at,
        d.uuid
    ''').get();

    final balances = <String, double>{};
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;

    for (final row in rows) {
      final warehouseUuid = row.data['ware_house_uuid']?.toString() ?? '';
      final wareUuid = row.data['ware_uuid']?.toString() ?? '';
      final colorUuid = row.data['color_uuid']?.toString() ?? '';
      final storedValue = row.data['stored_qty'];
      final storedQty = storedValue is num
          ? storedValue.toDouble()
          : double.tryParse(storedValue?.toString() ?? '') ?? 0;
      final movementValue = row.data['movement_type'];
      final movementType = movementValue is num
          ? movementValue.toInt()
          : int.tryParse(movementValue?.toString() ?? '') ?? 0;
      final key = '$warehouseUuid|$wareUuid|$colorUuid';
      final balanceBefore = balances[key] ?? 0;

      if (movementType > 0) {
        balances[key] = balanceBefore + storedQty.abs();
        continue;
      }
      if (movementType >= 0) continue;

      final isLegacyAdjustment =
          row.data['submit_desc']?.toString() == 'اصلاح موجودی انبار';
      if (!isLegacyAdjustment) {
        balances[key] = balanceBefore - storedQty.abs();
        continue;
      }

      // In the old format stored_qty was the balance after the correction.
      // Convert it to the positive quantity moved out, while retaining the
      // resulting balance in the running total.
      final correctedQty = (balanceBefore - storedQty).abs();
      final detailUuid = row.data['detail_uuid']?.toString();
      if (detailUuid != null && detailUuid.isNotEmpty) {
        await customUpdate(
          'UPDATE submit_detail SET qty = ?, sync_status = ?, updated_at = ? '
          'WHERE uuid = ?',
          variables: [
            Variable<double>(correctedQty),
            Variable<String>('pending'),
            Variable<int>(now),
            Variable<String>(detailUuid),
          ],
          updates: {submitDetail},
        );
      }
      balances[key] = storedQty;
    }
  }

  Future<void> _recreateWarehouseStockView() async {
    await customStatement('DROP VIEW IF EXISTS ware_house_stock');
    await customStatement('''
      CREATE VIEW ware_house_stock AS
      SELECT sd.ware_house_uuid, sd.ware_uuid, sd.color_uuid,
             SUM(sd.qty * sd.ware_house_type) AS qty
      FROM submit_detail AS sd
      LEFT JOIN submit AS s ON s.uuid = sd.submit_uuid
      WHERE sd.ware_house_uuid IS NOT NULL
        AND sd.sync_status != 'deleted'
        AND (sd.submit_uuid IS NULL OR s.is_temp = 0)
      GROUP BY sd.ware_house_uuid, sd.ware_uuid, sd.color_uuid
    ''');
  }

  Future<bool> _phoneHasUniqueValueConstraint() async {
    final indexes = await customSelect("PRAGMA index_list('phone')").get();
    for (final index in indexes) {
      final isUnique = index.data['unique'];
      if (isUnique != 1 && isUnique != '1') continue;

      final name = index.data['name']?.toString();
      if (name == null || name.isEmpty) continue;
      final escapedName = name.replaceAll("'", "''");
      final columns = await customSelect("PRAGMA index_info('$escapedName')")
          .get();
      if (columns.length != 1) continue;
      if (columns.first.data['name']?.toString() == 'phone') return true;
    }
    return false;
  }

  Future<void> _createDeliveryQuantities() async {
    await customStatement('''
      CREATE TABLE IF NOT EXISTS invoice_delivery_quantity (
        invoice_uuid TEXT NOT NULL,
        ware_uuid TEXT NOT NULL,
        color_key TEXT NOT NULL,
        qty REAL NOT NULL,
        PRIMARY KEY (invoice_uuid, ware_uuid, color_key)
      )
    ''');
    String refresh(String invoices) =>
        '''
      DELETE FROM invoice_delivery_quantity WHERE invoice_uuid IN ($invoices);
      INSERT INTO invoice_delivery_quantity
      SELECT s.invoice_uuid, d.ware_uuid, COALESCE(d.color_uuid, ''), SUM(d.qty)
      FROM submit s JOIN submit_detail d ON d.submit_uuid = s.uuid
      WHERE s.invoice_uuid IN ($invoices)
        AND s.sync_status != 'deleted' AND d.sync_status != 'deleted'
      GROUP BY s.invoice_uuid, d.ware_uuid, COALESCE(d.color_uuid, '');
    ''';
    // Persist totals on writes, including sync, edits and deletion. Opening an
    // invoice only reads these rows; historical records are backfilled once.
    for (final table in ['submit', 'submit_detail']) {
      for (final event in ['INSERT', 'UPDATE', 'DELETE']) {
        final refs = [
          if (event != 'INSERT') 'OLD',
          if (event != 'DELETE') 'NEW',
        ];
        final invoices = table == 'submit'
            ? refs.map((ref) => 'SELECT $ref.invoice_uuid').join(' UNION ')
            : 'SELECT invoice_uuid FROM submit WHERE uuid IN '
                  '(${refs.map((ref) => '$ref.submit_uuid').join(', ')})';
        await customStatement('''
          CREATE TRIGGER IF NOT EXISTS delivery_${table}_${event.toLowerCase()}
          AFTER $event ON $table BEGIN ${refresh(invoices)} END
        ''');
      }
    }
    await customStatement('''
      INSERT OR REPLACE INTO invoice_delivery_quantity
      SELECT s.invoice_uuid, d.ware_uuid, COALESCE(d.color_uuid, ''), SUM(d.qty)
      FROM submit s JOIN submit_detail d ON d.submit_uuid = s.uuid
      WHERE s.invoice_uuid IS NOT NULL
        AND s.sync_status != 'deleted' AND d.sync_status != 'deleted'
      GROUP BY s.invoice_uuid, d.ware_uuid, COALESCE(d.color_uuid, '')
    ''');
  }
}

LazyDatabase _openConnection() {
  return openDatabaseConnection();
}

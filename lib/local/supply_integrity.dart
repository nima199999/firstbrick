import 'package:drift/drift.dart';
import 'package:khesht/local/database.dart';

/// SQLite owns the invariant. UI checks are only an early explanation.
/// Legacy links are resolved read-only and only when exactly one line matches.
class SupplyIntegrity {
  final AppDatabase db;
  SupplyIntegrity(this.db);

  static const _supplyTriggers = [
    'supply_guard_insert',
    'supply_capacity_insert',
    'supply_guard_update',
    'supply_capacity_update',
    'supply_sent_immutable',
    'supply_sent_no_delete',
    'supply_invoice_guard',
    'supply_line_no_delete',
    'supply_parent_guard',
    'supply_dispatch_insert',
    'supply_dispatch_update',
    'supply_direct_dispatch',
  ];

  /// Server restore can contain legacy rows whose references no longer match
  /// the local integrity rules. Import those rows without applying local edit
  /// guards, then restore the guards before normal user writes resume.
  Future<T> runServerImport<T>(Future<T> Function() action) async {
    for (final name in _supplyTriggers) {
      await db.customStatement('DROP TRIGGER IF EXISTS $name');
    }
    try {
      return await action();
    } finally {
      await install();
    }
  }

  Future<void> install() async {
    await db.customStatement(
      '''CREATE VIEW IF NOT EXISTS active_invoice_supply AS
      SELECT d.*, s.invoice_uuid, s.is_temp,
        COALESCE(d.invoice_detail_uuid, (
          SELECT CASE WHEN COUNT(*)=1 THEN MIN(i.uuid) END
          FROM invoice_detail i WHERE i.invoice_uuid=s.invoice_uuid
          AND i.ware_uuid=d.ware_uuid
          AND COALESCE(i.color_uuid,'')=COALESCE(d.color_uuid,'')
          AND i.sync_status NOT IN ('deleted','deleted_synced')
        )) AS line_uuid
      FROM submit_detail d JOIN submit s ON s.uuid=d.submit_uuid
      WHERE d.sync_status NOT IN ('deleted','deleted_synced')
      AND s.sync_status NOT IN ('deleted','deleted_synced')
      AND s.invoice_uuid IS NOT NULL''',
    );
    await db.customStatement(
      '''CREATE TABLE IF NOT EXISTS supply_dispatch_event (
      detail_uuid TEXT PRIMARY KEY, submit_uuid TEXT NOT NULL,
      invoice_detail_uuid TEXT, supplier_uuid TEXT, warehouse_uuid TEXT,
      qty REAL NOT NULL CHECK(qty>0), confirmed_at INTEGER NOT NULL
    )''',
    );
    await db.customStatement(
      'CREATE INDEX IF NOT EXISTS supply_line_idx ON submit_detail(invoice_detail_uuid)',
    );
    const contentChanged = '''NEW.qty IS NOT OLD.qty OR NEW.invoice_detail_uuid IS NOT OLD.invoice_detail_uuid
      OR NEW.submit_uuid IS NOT OLD.submit_uuid OR NEW.ware_uuid IS NOT OLD.ware_uuid
      OR COALESCE(NEW.color_uuid,'')!=COALESCE(OLD.color_uuid,'')
      OR NEW.supplier_uuid IS NOT OLD.supplier_uuid OR NEW.ware_house_uuid IS NOT OLD.ware_house_uuid
      OR NEW.ware_house_type IS NOT OLD.ware_house_type''';
    const changed = '''$contentChanged
      OR (OLD.sync_status IN ('deleted','deleted_synced') AND NEW.sync_status NOT IN ('deleted','deleted_synced'))''';
    // Older rows may not have invoice_detail_uuid yet. Resolve them only when
    // the invoice contains exactly one line with the same ware/color identity.
    // Ambiguous legacy rows intentionally resolve to NULL and are rejected.
    final lineId = '''COALESCE(
      NEW.invoice_detail_uuid,
      (SELECT CASE WHEN COUNT(*)=1 THEN MIN(i.uuid) END
       FROM invoice_detail i
       WHERE i.invoice_uuid=(SELECT invoice_uuid FROM submit WHERE uuid=NEW.submit_uuid)
       AND i.ware_uuid=NEW.ware_uuid
       AND COALESCE(i.color_uuid,'')=COALESCE(NEW.color_uuid,'')
       AND i.sync_status NOT IN ('deleted','deleted_synced'))
    )''';
    final validate =
        '''
      SELECT CASE WHEN NEW.qty<=0 OR NEW.qty>1e100 THEN RAISE(ABORT,'SUPPLY_INVALID_QUANTITY') END;
      SELECT CASE WHEN NOT EXISTS (
        SELECT 1 FROM invoice_detail i JOIN invoice inv ON inv.uuid=i.invoice_uuid
        JOIN ware w ON w.uuid=i.ware_uuid JOIN category c ON c.uuid=w.category_uuid
        JOIN factory f ON f.uuid=c.factory_uuid
        JOIN submit s ON s.uuid=NEW.submit_uuid
        WHERE i.uuid=$lineId AND i.invoice_uuid=s.invoice_uuid
        AND inv.sync_status NOT IN ('deleted','deleted_synced')
        AND i.sync_status NOT IN ('deleted','deleted_synced')
        AND i.ware_uuid=NEW.ware_uuid
        AND COALESCE(i.color_uuid,'')=COALESCE(NEW.color_uuid,'')
      ) THEN RAISE(ABORT,'SUPPLY_INVALID_INVOICE_LINE') END;
      SELECT CASE WHEN EXISTS (
        SELECT 1 FROM active_invoice_supply a
        WHERE a.invoice_uuid=(SELECT invoice_uuid FROM submit WHERE uuid=NEW.submit_uuid)
        AND a.line_uuid IS NULL AND a.uuid!=NEW.uuid
      ) THEN RAISE(ABORT,'SUPPLY_LEGACY_REVIEW_REQUIRED') END;
      SELECT CASE WHEN NEW.qty + COALESCE((
        SELECT SUM(qty) FROM active_invoice_supply
        WHERE line_uuid=$lineId AND uuid!=NEW.uuid
      ),0) > (SELECT qty FROM invoice_detail WHERE uuid=$lineId)
      THEN RAISE(ABORT,'SUPPLY_LIMIT_EXCEEDED') END;
    ''';
    for (final event in ['INSERT', 'UPDATE']) {
      final extra = event == 'UPDATE'
          ? 'AND ($changed)'
          : '''AND NOT EXISTS (
        SELECT 1 FROM submit_detail old WHERE old.uuid=NEW.uuid)''';
      await db.customStatement(
        '''CREATE TRIGGER IF NOT EXISTS supply_guard_${event.toLowerCase()}
        BEFORE $event ON submit_detail WHEN NEW.sync_status NOT IN ('deleted','deleted_synced')
        AND NEW.submit_uuid IS NOT NULL $extra BEGIN
          SELECT CASE WHEN NOT EXISTS(SELECT 1 FROM submit WHERE uuid=NEW.submit_uuid)
            THEN RAISE(ABORT,'SUPPLY_MISSING_PARENT') END;
        END''',
      );
      await db.customStatement(
        '''CREATE TRIGGER IF NOT EXISTS supply_capacity_${event.toLowerCase()}
        BEFORE $event ON submit_detail WHEN NEW.sync_status NOT IN ('deleted','deleted_synced')
        AND EXISTS(SELECT 1 FROM submit WHERE uuid=NEW.submit_uuid AND invoice_uuid IS NOT NULL)
        $extra BEGIN $validate END''',
      );
    }
    await db.customStatement(
      '''CREATE TRIGGER IF NOT EXISTS supply_sent_immutable
      BEFORE UPDATE ON submit_detail WHEN ($contentChanged OR
        (OLD.sync_status IN ('deleted','deleted_synced') AND NEW.sync_status NOT IN ('deleted','deleted_synced')))
      AND EXISTS(SELECT 1 FROM submit s WHERE s.uuid=OLD.submit_uuid AND s.is_temp=0
        AND s.invoice_uuid IS NOT NULL AND s.sync_status NOT IN ('deleted','deleted_synced')
        AND NOT EXISTS(SELECT 1 FROM invoice i WHERE i.uuid=s.invoice_uuid
          AND i.sync_status IN ('deleted','deleted_synced')))
      BEGIN SELECT RAISE(ABORT,'SUPPLY_ALREADY_DISPATCHED'); END''',
    );
    await db.customStatement(
      '''CREATE TRIGGER IF NOT EXISTS supply_sent_no_delete
      BEFORE DELETE ON submit_detail WHEN EXISTS(SELECT 1 FROM supply_dispatch_event WHERE detail_uuid=OLD.uuid)
      BEGIN SELECT RAISE(ABORT,'SUPPLY_ALREADY_DISPATCHED'); END''',
    );
    await db.customStatement(
      '''CREATE TRIGGER IF NOT EXISTS supply_invoice_guard
      BEFORE UPDATE ON invoice_detail WHEN NEW.qty IS NOT OLD.qty OR NEW.ware_uuid IS NOT OLD.ware_uuid
        OR COALESCE(NEW.color_uuid,'')!=COALESCE(OLD.color_uuid,'') OR NEW.invoice_uuid IS NOT OLD.invoice_uuid
        OR NEW.sync_status IN ('deleted','deleted_synced')
        AND NOT EXISTS(SELECT 1 FROM invoice i WHERE i.uuid=OLD.invoice_uuid
          AND i.sync_status IN ('deleted','deleted_synced'))
      BEGIN
        SELECT CASE WHEN EXISTS(SELECT 1 FROM active_invoice_supply WHERE line_uuid=OLD.uuid)
        AND (NEW.ware_uuid IS NOT OLD.ware_uuid OR COALESCE(NEW.color_uuid,'')!=COALESCE(OLD.color_uuid,'')
          OR NEW.invoice_uuid IS NOT OLD.invoice_uuid OR NEW.sync_status IN ('deleted','deleted_synced')
          OR NEW.qty < (SELECT SUM(qty) FROM active_invoice_supply WHERE line_uuid=OLD.uuid))
        THEN RAISE(ABORT,'SUPPLY_INVOICE_BELOW_ALLOCATED') END;
      END''',
    );
    await db.customStatement(
      '''CREATE TRIGGER IF NOT EXISTS supply_line_no_delete
      BEFORE DELETE ON invoice_detail WHEN EXISTS(SELECT 1 FROM active_invoice_supply WHERE line_uuid=OLD.uuid)
      BEGIN SELECT RAISE(ABORT,'SUPPLY_INVOICE_HAS_ALLOCATIONS'); END''',
    );
    await db.customStatement('''CREATE TRIGGER IF NOT EXISTS supply_parent_guard
      BEFORE UPDATE ON submit WHEN NEW.invoice_uuid IS NOT OLD.invoice_uuid
        OR NEW.is_temp IS NOT OLD.is_temp OR NEW.sync_status IN ('deleted','deleted_synced')
        OR (OLD.sync_status IN ('deleted','deleted_synced') AND NEW.sync_status NOT IN ('deleted','deleted_synced'))
      BEGIN
        SELECT CASE WHEN OLD.is_temp=0 AND OLD.invoice_uuid IS NOT NULL
          AND (NEW.invoice_uuid IS NOT OLD.invoice_uuid OR NEW.sync_status IN ('deleted','deleted_synced'))
          AND NOT EXISTS(SELECT 1 FROM invoice i WHERE i.uuid=OLD.invoice_uuid
            AND i.sync_status IN ('deleted','deleted_synced'))
          AND EXISTS(SELECT 1 FROM submit_detail WHERE submit_uuid=OLD.uuid AND sync_status NOT IN ('deleted','deleted_synced'))
          THEN RAISE(ABORT,'SUPPLY_ALREADY_DISPATCHED') END;
        SELECT CASE WHEN NEW.invoice_uuid IS NOT OLD.invoice_uuid
          AND EXISTS(SELECT 1 FROM submit_detail WHERE submit_uuid=OLD.uuid)
          THEN RAISE(ABORT,'SUPPLY_PARENT_IDENTITY_CHANGED') END;
        SELECT CASE WHEN NEW.sync_status NOT IN ('deleted','deleted_synced') AND EXISTS(
          SELECT 1 FROM submit_detail d LEFT JOIN active_invoice_supply a ON a.uuid=d.uuid
          LEFT JOIN invoice_detail i ON i.uuid=a.line_uuid
          WHERE d.submit_uuid=NEW.uuid AND d.sync_status NOT IN ('deleted','deleted_synced') AND NEW.invoice_uuid IS NOT NULL
          AND (i.uuid IS NULL OR i.sync_status IN ('deleted','deleted_synced')
            OR i.ware_uuid!=d.ware_uuid OR COALESCE(i.color_uuid,'')!=COALESCE(d.color_uuid,'')
            OR (SELECT SUM(qty) FROM active_invoice_supply WHERE line_uuid=i.uuid)>i.qty)
        ) THEN RAISE(ABORT,'SUPPLY_LEGACY_REVIEW_REQUIRED') END;
      END''');
    // Independent immutable history; a retry cannot add another event.
    for (final event in ['INSERT', 'UPDATE']) {
      await db.customStatement(
        '''CREATE TRIGGER IF NOT EXISTS supply_dispatch_${event.toLowerCase()}
        AFTER $event ON submit WHEN NEW.is_temp=0 AND NEW.invoice_uuid IS NOT NULL
        AND NEW.sync_status NOT IN ('deleted','deleted_synced')
        ${event == 'UPDATE' ? 'AND OLD.is_temp=1' : ''}
        BEGIN INSERT INTO supply_dispatch_event
          (detail_uuid,submit_uuid,invoice_detail_uuid,supplier_uuid,warehouse_uuid,qty,confirmed_at)
          SELECT a.uuid,a.submit_uuid,a.line_uuid,a.supplier_uuid,a.ware_house_uuid,a.qty,CAST(strftime('%s','now') AS INTEGER)
          FROM active_invoice_supply a
          WHERE a.submit_uuid=NEW.uuid AND a.qty>0
            AND NOT EXISTS (
              SELECT 1 FROM supply_dispatch_event e WHERE e.detail_uuid=a.uuid
            ); END''',
      );
    }
    await db.customStatement(
      '''CREATE TRIGGER IF NOT EXISTS supply_direct_dispatch
      AFTER INSERT ON submit_detail WHEN NEW.sync_status NOT IN ('deleted','deleted_synced')
      AND EXISTS(SELECT 1 FROM submit WHERE uuid=NEW.submit_uuid AND is_temp=0 AND invoice_uuid IS NOT NULL)
      BEGIN INSERT INTO supply_dispatch_event
        (detail_uuid,submit_uuid,invoice_detail_uuid,supplier_uuid,warehouse_uuid,qty,confirmed_at)
        SELECT a.uuid,a.submit_uuid,a.line_uuid,a.supplier_uuid,a.ware_house_uuid,a.qty,CAST(strftime('%s','now') AS INTEGER)
        FROM active_invoice_supply a
        WHERE a.uuid=NEW.uuid
          AND NOT EXISTS (
            SELECT 1 FROM supply_dispatch_event e WHERE e.detail_uuid=a.uuid
          ); END''',
    );
  }

  /// Recreate triggers after a schema upgrade. `CREATE TRIGGER IF NOT EXISTS`
  /// cannot replace an older trigger definition.
  Future<void> reinstall() async {
    for (final name in _supplyTriggers) {
      await db.customStatement('DROP TRIGGER IF EXISTS $name');
    }
    await install();
  }

  Future<SubmitDetailCompanion> prepare(SubmitDetailCompanion item) async {
    if (!item.submitUuid.present ||
        item.submitUuid.value == null ||
        (item.syncStatus.present &&
            ['deleted', 'deleted_synced'].contains(item.syncStatus.value)))
      return item;
    final parent = await (db.select(
      db.submit,
    )..where((s) => s.uuid.equals(item.submitUuid.value!))).getSingleOrNull();
    if (parent?.invoiceUuid == null) return item;
    String? line = item.invoiceDetailUuid.present
        ? item.invoiceDetailUuid.value
        : null;
    final old = await (db.select(
      db.submitDetail,
    )..where((s) => s.uuid.equals(item.uuid.value))).getSingleOrNull();
    if (old != null &&
        old.qty == item.qty.value &&
        old.submitUuid == item.submitUuid.value &&
        old.wareUuid == item.wareUuid.value &&
        (old.colorUuid ?? '') == (item.colorUuid.value ?? '') &&
        old.supplierUuid == item.supplierUuid.value &&
        old.wareHouseUuid == item.wareHouseUuid.value &&
        old.wareHouseType == item.wareHouseType.value &&
        (line == null || line == old.invoiceDetailUuid))
      return item;
    line ??= old?.invoiceDetailUuid;
    if (line == null) {
      final matches = await db
          .customSelect(
            '''SELECT uuid FROM invoice_detail WHERE invoice_uuid=?
        AND ware_uuid=? AND COALESCE(color_uuid,'')=? AND sync_status NOT IN ('deleted','deleted_synced')''',
            variables: [
              Variable(parent!.invoiceUuid!),
              Variable(item.wareUuid.value),
              Variable(item.colorUuid.value ?? ''),
            ],
          )
          .get();
      if (matches.length != 1)
        throw StateError('ردیف یکتای فاکتور مشخص نیست؛ بررسی سوابق لازم است.');
      line = matches.single.read<String>('uuid');
    }
    final row = await db
        .customSelect(
          '''SELECT i.qty sold,
      COALESCE((SELECT SUM(a.qty) FROM active_invoice_supply a WHERE a.line_uuid=i.uuid AND a.uuid!=?),0) allocated
      FROM invoice_detail i WHERE i.uuid=?''',
          variables: [Variable(item.uuid.value), Variable(line)],
        )
        .getSingleOrNull();
    if (row != null && item.qty.present) {
      final sold = row.read<double>('sold'),
          allocated = row.read<double>('allocated');
      if (!item.qty.value.isFinite ||
          item.qty.value <= 0 ||
          allocated + item.qty.value > sold) {
        throw StateError(
          'مقدار فاکتور: $sold؛ تأمین قبلی: $allocated؛ حداکثر مقدار مجاز جدید: ${sold - allocated}. عملیات ثبت نشد.',
        );
      }
    }
    return item.copyWith(invoiceDetailUuid: Value(line));
  }
}

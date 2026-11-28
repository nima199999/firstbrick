import 'package:drift/drift.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/local/models/pay.dart';
import 'package:khesht/local/tables/cheque_table.dart';
import 'package:khesht/local/tables/pay_table.dart';
import 'package:khesht/utils/sync_status.dart';

part 'pay_dao.g.dart';

@DriftAccessor(tables: [Pay, Cheque])
class PayDao extends DatabaseAccessor<AppDatabase> with _$PayDaoMixin {
  final AppDatabase db;

  PayDao(this.db) : super(db);

  Future<int> correctSupplierDiscounts(
    String supplierUuid, {
    String targetType = 'PAY',
  }) async {
    final sourceTypes = targetType == 'PAY'
        ? "('DISCOUNT', 'RECEIVE')"
        : "('PAY')";
    return customUpdate(
      '''
      UPDATE pay SET type = ?, sync_status = ?, updated_at = ?
      WHERE person_uuid = ? AND pay_method = ?
        AND type IN $sourceTypes AND sync_status != ?
        AND EXISTS (
          SELECT 1 FROM person_role r
          WHERE r.person_uuid = pay.person_uuid AND r.role = 'supplier'
            AND r.sync_status != ?
        )
        AND NOT EXISTS (
          SELECT 1 FROM person_role r
          WHERE r.person_uuid = pay.person_uuid AND r.role = 'customer'
            AND r.sync_status != ?
        )
      ''',
      variables: [
        Variable(targetType),
        Variable(SyncStatus.pending),
        Variable(DateTime.now().millisecondsSinceEpoch ~/ 1000),
        Variable(supplierUuid),
        const Variable('تخفیف'),
        Variable(SyncStatus.deleted),
        Variable(SyncStatus.deleted),
        Variable(SyncStatus.deleted),
      ],
      updates: {pay},
    );
  }

  //دریافت همه
  Future<List<PayModel>> getAllPay() async {
    final payQuery = (select(pay))
        .join([leftOuterJoin(cheque, cheque.uuid.equalsExp(pay.chequeUuid))]);

    final payList = await payQuery.get();
    final List<PayModel> result = [];
    for (var element in payList) {
      result.add(
        PayModel(
          pay: element.readTable(pay),
          cheque: element.readTableOrNull(cheque),
        ),
      );
    }
    return result;
  }

  // دریافت رکوردهایی که نیاز به همگام‌سازی دارند
  Future<List<PayData>> getPendingRecords() async {
    return await (select(
      pay,
    )..where((tbl) => tbl.syncStatus.equals(SyncStatus.pending))).get();
  }

  // دریافت رکوردهایی که حذف شده اند
  Future<List<PayData>> getDeletedRecords() async {
    return await (select(
      pay,
    )..where((tbl) => tbl.syncStatus.equals(SyncStatus.deleted))).get();
  }

  // افزودن رکورد جدید
  Future<int> insertPay(PayCompanion item) async {
    return await into(pay).insert(item);
  }

  // افزودن لیستی از رکوردهای جدید
  Future<void> insertPays(List<PayCompanion> payList) async {
    await batch((batch) {
      batch.insertAllOnConflictUpdate(pay, payList);
    });
  }

  // آپدیت لیستی از رکوردهای جدید
  Future<void> updatePays(List<PayCompanion> payList) async {
    await batch((batch) {
      for (final p in payList) {
        batch.update(pay, p);
      }
    });
  }

  // به‌روزرسانی رکورد
  Future<bool> updatePay(PayCompanion item) async {
    return await update(pay)
        .replace(item.copyWith(syncStatus: const Value(SyncStatus.pending)));
  }

  // حذف رکورد
  Future<int> deletePay(String uuid) async {
    return await (delete(pay)..where((tbl) => tbl.uuid.equals(uuid))).go();
  }

  // به‌روزرسانی وضعیت همگام‌سازی
  Future<void> updateSyncStatus(
    String uuid,
    String status,
    DateTime updatedAt,
  ) async {
    await (update(pay)..where((tbl) => tbl.uuid.equals(uuid))).write(
      PayCompanion(syncStatus: Value(status), updatedAt: Value(updatedAt)),
    );
  }

  //  دریافت بزرگترین مقدار updated_at
  Future<DateTime?> getLatestUpdatedAt() async {
    // استفاده از کوئری سفارشی برای دریافت بزرگترین مقدار updated_at
    final query = selectOnly(pay)
      ..addColumns([pay.updatedAt])
      ..orderBy([
        OrderingTerm(expression: pay.updatedAt, mode: OrderingMode.desc),
      ])
      ..limit(1);

    final result = await query.getSingleOrNull();

    return result?.read(pay.updatedAt);
  }

  // تعداد ردیف های در انتظار ارسال به سرور
  Future<int> getPendingCount() async {
    final query = selectOnly(pay)
      ..addColumns([countAll()])
      ..where(pay.syncStatus.equals(SyncStatus.pending));

    final result = await query.getSingle();
    return result.read<int>(countAll()) ?? 0;
  }

  //گوش دادن به تغییرات بصورت دائمی
  Stream<List<String?>> watchPendingCount() {
    final query = selectOnly(pay)
      ..addColumns([pay.personUuid])
      ..where(
        pay.syncStatus.isIn([SyncStatus.pending, SyncStatus.deleted]) |
            pay.syncStatus.equals(SyncStatus.deleted),
      );

    return query.watch().map(
      (rows) => rows.map((r) {
        return r.read(pay.personUuid);
      }).toList(),
    );
  }

  //دریافت پرداخت های یک فرد
  Future<List<PayModel>> getPaysForPerson(String personUuid) async {
    final payQuery =
        (select(pay)..where((tbl) => tbl.personUuid.equals(personUuid))).join([
          leftOuterJoin(cheque, cheque.uuid.equalsExp(pay.chequeUuid)),
        ]);

    final payList = await payQuery.get();
    final List<PayModel> result = [];
    for (var element in payList) {
      result.add(
        PayModel(
          pay: element.readTable(pay),
          cheque: element.readTableOrNull(cheque),
        ),
      );
    }
    return result;
  }

  //دریافت آخرین پرداخت های یک فرد
  Future<PayModel?> lastPaysForPerson(String personUuid) async {
    final payQuery =
        (select(pay)..where((tbl) => tbl.personUuid.equals(personUuid))).join([
          leftOuterJoin(cheque, cheque.uuid.equalsExp(pay.chequeUuid)),
        ])..limit(1);

    final payRecord = await payQuery.getSingleOrNull();
    if (payRecord == null) {
      return null;
    }

    return PayModel(
      pay: payRecord.readTable(pay),
      cheque: payRecord.readTableOrNull(cheque),
    );
  }
}

import 'package:drift/drift.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/local/tables/bank_table.dart';
import 'package:khesht/utils/constants.dart';
import 'package:khesht/utils/sync_status.dart';

part 'bank_dao.g.dart';

@DriftAccessor(tables: [Bank])
class BankDao extends DatabaseAccessor<AppDatabase> with _$BankDaoMixin {
  final AppDatabase db;

  BankDao(this.db) : super(db);

  //دریافت همه
  Future<List<BankData>> getAllBank() =>
      (select(bank)..where(
            (tbl) =>
                tbl.uuid.equals(AppConstants.statementBankUuid).not() &
                tbl.syncStatus.isNotIn([
                  SyncStatus.deleted,
                  SyncStatus.deletedSynced,
                ]),
          ))
          .get();

  Future<List<BankData>> getPendingRecords() => (select(
    bank,
  )..where((tbl) => tbl.syncStatus.equals(SyncStatus.pending))).get();

  Future<List<BankData>> getDeletedRecords() => (select(
    bank,
  )..where((tbl) => tbl.syncStatus.equals(SyncStatus.deleted))).get();

  Stream<int> watchPendingCount() {
    final query = selectOnly(bank)
      ..addColumns([countAll()])
      ..where(bank.syncStatus.equals(SyncStatus.pending));
    return query.watchSingle().map((row) => row.read<int>(countAll()) ?? 0);
  }

  // افزودن رکورد جدید
  Future<int> insertBank(BankCompanion item) async {
    return await into(bank).insert(item);
  }

  // افزودن لیستی از رکوردهای جدید
  Future<void> insertBanks(List<BankCompanion> bankList) async {
    await batch((batch) {
      batch.insertAllOnConflictUpdate(bank, bankList);
    });
  }

  Future<void> updateSyncStatus(
    String uuid,
    String status,
    DateTime updatedAt,
  ) async {
    await (update(bank)..where((tbl) => tbl.uuid.equals(uuid))).write(
      BankCompanion(syncStatus: Value(status), updatedAt: Value(updatedAt)),
    );
  }

  Future<void> markBankDeleted(String uuid, DateTime updatedAt) async {
    await (update(bank)..where((tbl) => tbl.uuid.equals(uuid))).write(
      BankCompanion(
        syncStatus: const Value(SyncStatus.deleted),
        updatedAt: Value(updatedAt),
      ),
    );
  }

  // حذف رکورد
  Future<int> deleteBank(String uuid) async {
    return await (delete(bank)..where((tbl) => tbl.uuid.equals(uuid))).go();
  }
}

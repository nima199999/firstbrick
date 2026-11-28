import 'package:drift/drift.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/local/models/cheque.dart';
import 'package:khesht/local/models/pay.dart';
import 'package:khesht/local/tables/cheque_table.dart';
import 'package:khesht/local/tables/pay_table.dart';
import 'package:khesht/local/tables/person_table.dart';
import 'package:khesht/utils/sync_status.dart';

part 'cheque_dao.g.dart';

@DriftAccessor(tables: [Cheque,Pay,Person])
class ChequeDao extends DatabaseAccessor<AppDatabase> with _$ChequeDaoMixin {
  final AppDatabase db;

  ChequeDao(this.db) : super(db);

  //دریافت همه
  Future<List<ChequeModel>> getAllCheque()  async {
    try {
      final query = select(cheque).join([
        leftOuterJoin(
          pay,
          pay.chequeUuid.equalsExp(cheque.uuid),
        ),
        leftOuterJoin(
          person,
          person.uuid.equalsExp(pay.personUuid),
        ),
      ]);


      final rows = await query.get();

      List<ChequeModel> result = [];

      for (var row in rows) {
        final chequeData = row.readTable(cheque);
        final payData = row.readTableOrNull(pay);
        final personData = row.readTableOrNull(person);

        int i=result.indexWhere((c) => c.cheque.uuid==chequeData.uuid);
        if(i<0){
          result.add(ChequeModel(cheque: chequeData,pays: []));
          i = result.length - 1;
        }
        if (payData!=null) {
          result[i].pays!.add(PayModel(pay: payData,person: personData));
        }

      }


      return result;
    } catch (e) {
      return [];
    }
  }

  //دریافت چک ها با توجه به وضعیت
  Future<List<ChequeModel>> allChequesByStatus(String status)  async {
    try {
      final query = (select(cheque)..where((tbl) => tbl.status.equals(status))).join([
        leftOuterJoin(
          pay,
          pay.chequeUuid.equalsExp(cheque.uuid),
        ),
        leftOuterJoin(
          person,
          person.uuid.equalsExp(pay.personUuid),
        ),
      ]);


      final rows = await query.get();

      List<ChequeModel> result = [];

      for (var row in rows) {
        final chequeData = row.readTable(cheque);
        final payData = row.readTableOrNull(pay);
        final personData = row.readTableOrNull(person);

        int i=result.indexWhere((c) => c.cheque.uuid==chequeData.uuid);
        if(i<0){
          result.add(ChequeModel(cheque: chequeData,pays: []));
          i = result.length - 1;
        }
        if (payData!=null) {
          result[i].pays!.add(PayModel(pay: payData,person: personData));
        }

      }


      return result;
    } catch (e) {
      return [];
    }
  }


  // دریافت رکوردهایی که نیاز به همگام‌سازی دارند
  Future<List<ChequeData>> getPendingRecords() async {
    return await (select(cheque)..where((tbl) => tbl.syncStatus.equals(SyncStatus.pending))).get();
  }

  // دریافت رکوردهایی که حذف شده اند
  Future<List<ChequeData>> getDeletedRecords() async {
    return await (select(cheque)..where((tbl) => tbl.syncStatus.equals(SyncStatus.deleted))).get();
  }

  // افزودن رکورد جدید
  Future<int> insertCheque(ChequeCompanion item) async {
    return await into(cheque).insert(item);
  }

  // افزودن لیستی از رکوردهای جدید
  Future<void> insertCheques(List<ChequeCompanion> chequeList) async {
    await batch((batch) {
      batch.insertAllOnConflictUpdate(cheque, chequeList);
    });
  }

  // آپدیت لیستی از رکوردهای جدید
  Future<void> updateCheques(List<ChequeCompanion> chequeList) async {
    await batch((batch) {
      for(final p in chequeList){
        batch.update(cheque, p,);
      }
    });
  }

  // به‌روزرسانی رکورد
  Future<bool> updateCheque(ChequeCompanion item) async {
    return await update(cheque).replace(item.copyWith(syncStatus: const Value(SyncStatus.pending)));
  }

  // حذف رکورد
  Future<int> deleteCheque(String uuid) async {
    return await (delete(cheque)..where((tbl) => tbl.uuid.equals(uuid))).go();
  }

  // به‌روزرسانی وضعیت همگام‌سازی
  Future<void> updateSyncStatus(String uuid, String status, DateTime updatedAt) async {
    await (update(cheque)..where((tbl) => tbl.uuid.equals(uuid))).write(ChequeCompanion(syncStatus: Value(status),updatedAt: Value(updatedAt)));
  }


  //  دریافت بزرگترین مقدار updated_at
  Future<DateTime?> getLatestUpdatedAt() async {
    // استفاده از کوئری سفارشی برای دریافت بزرگترین مقدار updated_at
    final query = selectOnly(cheque)
      ..addColumns([cheque.updatedAt])
      ..orderBy([OrderingTerm(expression: cheque.updatedAt, mode: OrderingMode.desc)])
      ..limit(1);

    final result = await query.getSingleOrNull();

    return result?.read(cheque.updatedAt);
  }


  // تعداد ردیف های در انتظار ارسال به سرور
  Future<int> getPendingCount() async {
    final query = selectOnly(cheque)
      ..addColumns([countAll()])
      ..where(cheque.syncStatus.equals(SyncStatus.pending));

    final result = await query.getSingle();
    return result.read<int>(countAll()) ?? 0;
  }

  //گوش دادن به تغییرات بصورت دائمی
  Stream<int> watchPendingCount() {
    final query = selectOnly(cheque)
      ..addColumns([countAll()])
      ..where(cheque.syncStatus.isIn([SyncStatus.pending,SyncStatus.deleted]));

    return query.watchSingle().map((row) => row.read<int>(countAll()) ?? 0);
  }


}

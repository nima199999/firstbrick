import 'package:drift/drift.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/local/tables/summary_table.dart';
import 'package:khesht/local/tables/summary_table.dart';
import 'package:khesht/utils/sync_status.dart';

part 'summary_dao.g.dart';

@DriftAccessor(tables: [Summary])
class SummaryDao extends DatabaseAccessor<AppDatabase> with _$SummaryDaoMixin {
  final AppDatabase db;

  SummaryDao(this.db) : super(db);

  //دریافت همه
  Future<List<SummaryData>> getAllSummary() => select(summary).get();


  // افزودن رکورد جدید
  Future<int> insertSummary(SummaryCompanion item) async {
    return await into(summary).insert(item);
  }

  // افزودن لیستی از رکوردهای جدید
  Future<void> insertSummaries(List<SummaryCompanion> summaryList) async {
    await batch((batch) {
      batch.insertAllOnConflictUpdate(summary, summaryList);
    });
  }


  // حذف رکورد
  Future<int> deleteSummary(String uuid) async {
    return await (delete(summary)..where((tbl) => tbl.personUuid.equals(uuid))).go();
  }


}
import 'package:drift/drift.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/local/tables/monthly_report_table.dart';

part 'monthly_report_dao.g.dart';

@DriftAccessor(tables: [MonthlyReport])
class MonthlyReportDao extends DatabaseAccessor<AppDatabase> with _$MonthlyReportDaoMixin {
  final AppDatabase db;

  MonthlyReportDao(this.db) : super(db);

  //دریافت همه
  Future<List<MonthlyReportData>> getAllMonthlyReport() => select(monthlyReport).get();


  // افزودن رکورد جدید
  Future<int> insertMonthlyReport(MonthlyReportCompanion item) async {
    return await into(monthlyReport).insert(item);
  }

  // افزودن لیستی از رکوردهای جدید
  Future<void> insertMonthlyReports(List<MonthlyReportCompanion> monthlyReportList) async {
    await batch((batch) {
      batch.insertAllOnConflictUpdate(monthlyReport, monthlyReportList);
    });
  }


  // حذف رکورد
  Future<int> deleteMonthlyReport(int year,int month) async {
    return await (delete(monthlyReport)..where((tbl) => tbl.year.equals(year) & tbl.month.equals(month))).go();
  }


}
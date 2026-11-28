import 'package:drift/drift.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/local/tables/log_table.dart';
import 'package:khesht/local/tables/log_table.dart';
import 'package:khesht/local/tables/log_table.dart';
import 'package:khesht/utils/sync_status.dart';

part 'log_dao.g.dart';

@DriftAccessor(tables: [AppLog])
class AppLogDao extends DatabaseAccessor<AppDatabase> with _$AppLogDaoMixin {
  final AppDatabase db;

  AppLogDao(this.db) : super(db);

  //دریافت همه
  Future<List<AppLogData>> getAllAppLog() => select(appLog).get();


  // افزودن رکورد جدید
  Future<int> insertAppLog(AppLogCompanion item) async {
    return await into(appLog).insert(item);
  }

  // افزودن لیستی از رکوردهای جدید
  Future<void> insertAppLogs(List<AppLogCompanion> appLogList) async {
    await batch((batch) {
      batch.insertAllOnConflictUpdate(appLog, appLogList);
    });
  }


  // حذف رکورد
  Future<int> deleteAppLog(String uuid) async {
    return await (delete(appLog)..where((tbl) => tbl.uuid.equals(uuid))).go();
  }

  // به‌روزرسانی وضعیت همگام‌سازی



}
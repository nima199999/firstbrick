
import 'package:drift/drift.dart';
import 'package:intl/intl.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:uuid/uuid.dart';

class AppLog {
  String? uuid;
  String table;
  String kind;
  String log;
  DateTime logAt;

  AppLog({
    this.uuid,
    this.table="",
    this.kind="",
    this.log="",
    DateTime? appLogedAt,
  }) : logAt = appLogedAt ?? DateTime.now();


  //<editor-fold desc="توابع کمکی">

  // تبدیل تیبل به مدل
  static AppLog fromData(AppLogData tableData) {
    return AppLog(
      uuid: tableData.uuid,
      table: tableData.table,
      kind: tableData.kind,
      appLogedAt: tableData.logAt,
    );
  }

  // تبدیل تیبل به مدل از کامپنین
  static AppLog fromCompanion(AppLogCompanion tableData) {
    return AppLog(
      uuid: tableData.uuid.value,
      table: tableData.table.value,
      kind: tableData.kind.value,
      appLogedAt: tableData.logAt.value,
    );
  }

  // تبدیل مدل به تیبل
  static AppLogCompanion toCompanion(AppLog table) {
    return AppLogCompanion.insert(
      uuid: table.uuid ?? const Uuid().v4(),
      table: table.table,
      kind: table.kind,
      log: table.log,
      logAt: table.logAt,
    );
  }

//</editor-fold>
}
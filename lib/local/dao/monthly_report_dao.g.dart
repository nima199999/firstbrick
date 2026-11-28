// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'monthly_report_dao.dart';

// ignore_for_file: type=lint
mixin _$MonthlyReportDaoMixin on DatabaseAccessor<AppDatabase> {
  $MonthlyReportTable get monthlyReport => attachedDatabase.monthlyReport;
  MonthlyReportDaoManager get managers => MonthlyReportDaoManager(this);
}

class MonthlyReportDaoManager {
  final _$MonthlyReportDaoMixin _db;
  MonthlyReportDaoManager(this._db);
  $$MonthlyReportTableTableManager get monthlyReport =>
      $$MonthlyReportTableTableManager(_db.attachedDatabase, _db.monthlyReport);
}

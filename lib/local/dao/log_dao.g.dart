// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'log_dao.dart';

// ignore_for_file: type=lint
mixin _$AppLogDaoMixin on DatabaseAccessor<AppDatabase> {
  $AppLogTable get appLog => attachedDatabase.appLog;
  AppLogDaoManager get managers => AppLogDaoManager(this);
}

class AppLogDaoManager {
  final _$AppLogDaoMixin _db;
  AppLogDaoManager(this._db);
  $$AppLogTableTableManager get appLog =>
      $$AppLogTableTableManager(_db.attachedDatabase, _db.appLog);
}

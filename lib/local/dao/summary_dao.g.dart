// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'summary_dao.dart';

// ignore_for_file: type=lint
mixin _$SummaryDaoMixin on DatabaseAccessor<AppDatabase> {
  $SummaryTable get summary => attachedDatabase.summary;
  SummaryDaoManager get managers => SummaryDaoManager(this);
}

class SummaryDaoManager {
  final _$SummaryDaoMixin _db;
  SummaryDaoManager(this._db);
  $$SummaryTableTableManager get summary =>
      $$SummaryTableTableManager(_db.attachedDatabase, _db.summary);
}

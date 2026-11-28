// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ware_dao.dart';

// ignore_for_file: type=lint
mixin _$WareDaoMixin on DatabaseAccessor<AppDatabase> {
  $WareTable get ware => attachedDatabase.ware;
  $SubmitDetailTable get submitDetail => attachedDatabase.submitDetail;
  WareDaoManager get managers => WareDaoManager(this);
}

class WareDaoManager {
  final _$WareDaoMixin _db;
  WareDaoManager(this._db);
  $$WareTableTableManager get ware =>
      $$WareTableTableManager(_db.attachedDatabase, _db.ware);
  $$SubmitDetailTableTableManager get submitDetail =>
      $$SubmitDetailTableTableManager(_db.attachedDatabase, _db.submitDetail);
}

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ware_house_dao.dart';

// ignore_for_file: type=lint
mixin _$WareHouseDaoMixin on DatabaseAccessor<AppDatabase> {
  $WareHouseTable get wareHouse => attachedDatabase.wareHouse;
  $WareTable get ware => attachedDatabase.ware;
  $FactoryTable get factory => attachedDatabase.factory;
  $CategoryTable get category => attachedDatabase.category;
  $ColorTable get color => attachedDatabase.color;
  $SubmitDetailTable get submitDetail => attachedDatabase.submitDetail;
  WareHouseDaoManager get managers => WareHouseDaoManager(this);
}

class WareHouseDaoManager {
  final _$WareHouseDaoMixin _db;
  WareHouseDaoManager(this._db);
  $$WareHouseTableTableManager get wareHouse =>
      $$WareHouseTableTableManager(_db.attachedDatabase, _db.wareHouse);
  $$WareTableTableManager get ware =>
      $$WareTableTableManager(_db.attachedDatabase, _db.ware);
  $$FactoryTableTableManager get factory =>
      $$FactoryTableTableManager(_db.attachedDatabase, _db.factory);
  $$CategoryTableTableManager get category =>
      $$CategoryTableTableManager(_db.attachedDatabase, _db.category);
  $$ColorTableTableManager get color =>
      $$ColorTableTableManager(_db.attachedDatabase, _db.color);
  $$SubmitDetailTableTableManager get submitDetail =>
      $$SubmitDetailTableTableManager(_db.attachedDatabase, _db.submitDetail);
}

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'submit_detail_dao.dart';

// ignore_for_file: type=lint
mixin _$SubmitDetailDaoMixin on DatabaseAccessor<AppDatabase> {
  $SubmitDetailTable get submitDetail => attachedDatabase.submitDetail;
  $SubmitTable get submit => attachedDatabase.submit;
  $WareTable get ware => attachedDatabase.ware;
  $ColorTable get color => attachedDatabase.color;
  $CategoryTable get category => attachedDatabase.category;
  $FactoryTable get factory => attachedDatabase.factory;
  $InvoiceTable get invoice => attachedDatabase.invoice;
  $PersonTable get person => attachedDatabase.person;
  $WareHouseTable get wareHouse => attachedDatabase.wareHouse;
  SubmitDetailDaoManager get managers => SubmitDetailDaoManager(this);
}

class SubmitDetailDaoManager {
  final _$SubmitDetailDaoMixin _db;
  SubmitDetailDaoManager(this._db);
  $$SubmitDetailTableTableManager get submitDetail =>
      $$SubmitDetailTableTableManager(_db.attachedDatabase, _db.submitDetail);
  $$SubmitTableTableManager get submit =>
      $$SubmitTableTableManager(_db.attachedDatabase, _db.submit);
  $$WareTableTableManager get ware =>
      $$WareTableTableManager(_db.attachedDatabase, _db.ware);
  $$ColorTableTableManager get color =>
      $$ColorTableTableManager(_db.attachedDatabase, _db.color);
  $$CategoryTableTableManager get category =>
      $$CategoryTableTableManager(_db.attachedDatabase, _db.category);
  $$FactoryTableTableManager get factory =>
      $$FactoryTableTableManager(_db.attachedDatabase, _db.factory);
  $$InvoiceTableTableManager get invoice =>
      $$InvoiceTableTableManager(_db.attachedDatabase, _db.invoice);
  $$PersonTableTableManager get person =>
      $$PersonTableTableManager(_db.attachedDatabase, _db.person);
  $$WareHouseTableTableManager get wareHouse =>
      $$WareHouseTableTableManager(_db.attachedDatabase, _db.wareHouse);
}

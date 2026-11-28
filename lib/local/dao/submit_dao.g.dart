// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'submit_dao.dart';

// ignore_for_file: type=lint
mixin _$SubmitDaoMixin on DatabaseAccessor<AppDatabase> {
  $SubmitTable get submit => attachedDatabase.submit;
  $SubmitDetailTable get submitDetail => attachedDatabase.submitDetail;
  $PersonTable get person => attachedDatabase.person;
  $WareTable get ware => attachedDatabase.ware;
  $CategoryTable get category => attachedDatabase.category;
  $FactoryTable get factory => attachedDatabase.factory;
  $AddressTable get address => attachedDatabase.address;
  $MessageTable get message => attachedDatabase.message;
  SubmitDaoManager get managers => SubmitDaoManager(this);
}

class SubmitDaoManager {
  final _$SubmitDaoMixin _db;
  SubmitDaoManager(this._db);
  $$SubmitTableTableManager get submit =>
      $$SubmitTableTableManager(_db.attachedDatabase, _db.submit);
  $$SubmitDetailTableTableManager get submitDetail =>
      $$SubmitDetailTableTableManager(_db.attachedDatabase, _db.submitDetail);
  $$PersonTableTableManager get person =>
      $$PersonTableTableManager(_db.attachedDatabase, _db.person);
  $$WareTableTableManager get ware =>
      $$WareTableTableManager(_db.attachedDatabase, _db.ware);
  $$CategoryTableTableManager get category =>
      $$CategoryTableTableManager(_db.attachedDatabase, _db.category);
  $$FactoryTableTableManager get factory =>
      $$FactoryTableTableManager(_db.attachedDatabase, _db.factory);
  $$AddressTableTableManager get address =>
      $$AddressTableTableManager(_db.attachedDatabase, _db.address);
  $$MessageTableTableManager get message =>
      $$MessageTableTableManager(_db.attachedDatabase, _db.message);
}

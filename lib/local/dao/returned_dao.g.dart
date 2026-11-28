// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'returned_dao.dart';

// ignore_for_file: type=lint
mixin _$ReturnedDaoMixin on DatabaseAccessor<AppDatabase> {
  $ReturnedTable get returned => attachedDatabase.returned;
  $SubmitTable get submit => attachedDatabase.submit;
  $WareTable get ware => attachedDatabase.ware;
  $ColorTable get color => attachedDatabase.color;
  $CategoryTable get category => attachedDatabase.category;
  $FactoryTable get factory => attachedDatabase.factory;
  $InvoiceTable get invoice => attachedDatabase.invoice;
  $PersonTable get person => attachedDatabase.person;
  ReturnedDaoManager get managers => ReturnedDaoManager(this);
}

class ReturnedDaoManager {
  final _$ReturnedDaoMixin _db;
  ReturnedDaoManager(this._db);
  $$ReturnedTableTableManager get returned =>
      $$ReturnedTableTableManager(_db.attachedDatabase, _db.returned);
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
}

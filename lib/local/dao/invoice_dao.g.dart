// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'invoice_dao.dart';

// ignore_for_file: type=lint
mixin _$InvoiceDaoMixin on DatabaseAccessor<AppDatabase> {
  $InvoiceTable get invoice => attachedDatabase.invoice;
  $InvoiceDetailTable get invoiceDetail => attachedDatabase.invoiceDetail;
  $SubmitTable get submit => attachedDatabase.submit;
  $SubmitDetailTable get submitDetail => attachedDatabase.submitDetail;
  $WareTable get ware => attachedDatabase.ware;
  $ColorTable get color => attachedDatabase.color;
  $CategoryTable get category => attachedDatabase.category;
  $FactoryTable get factory => attachedDatabase.factory;
  $PersonTable get person => attachedDatabase.person;
  InvoiceDaoManager get managers => InvoiceDaoManager(this);
}

class InvoiceDaoManager {
  final _$InvoiceDaoMixin _db;
  InvoiceDaoManager(this._db);
  $$InvoiceTableTableManager get invoice =>
      $$InvoiceTableTableManager(_db.attachedDatabase, _db.invoice);
  $$InvoiceDetailTableTableManager get invoiceDetail =>
      $$InvoiceDetailTableTableManager(_db.attachedDatabase, _db.invoiceDetail);
  $$SubmitTableTableManager get submit =>
      $$SubmitTableTableManager(_db.attachedDatabase, _db.submit);
  $$SubmitDetailTableTableManager get submitDetail =>
      $$SubmitDetailTableTableManager(_db.attachedDatabase, _db.submitDetail);
  $$WareTableTableManager get ware =>
      $$WareTableTableManager(_db.attachedDatabase, _db.ware);
  $$ColorTableTableManager get color =>
      $$ColorTableTableManager(_db.attachedDatabase, _db.color);
  $$CategoryTableTableManager get category =>
      $$CategoryTableTableManager(_db.attachedDatabase, _db.category);
  $$FactoryTableTableManager get factory =>
      $$FactoryTableTableManager(_db.attachedDatabase, _db.factory);
  $$PersonTableTableManager get person =>
      $$PersonTableTableManager(_db.attachedDatabase, _db.person);
}

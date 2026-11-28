// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'invoice_detail_dao.dart';

// ignore_for_file: type=lint
mixin _$InvoiceDetailDaoMixin on DatabaseAccessor<AppDatabase> {
  $InvoiceDetailTable get invoiceDetail => attachedDatabase.invoiceDetail;
  InvoiceDetailDaoManager get managers => InvoiceDetailDaoManager(this);
}

class InvoiceDetailDaoManager {
  final _$InvoiceDetailDaoMixin _db;
  InvoiceDetailDaoManager(this._db);
  $$InvoiceDetailTableTableManager get invoiceDetail =>
      $$InvoiceDetailTableTableManager(_db.attachedDatabase, _db.invoiceDetail);
}

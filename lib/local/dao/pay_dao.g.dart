// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pay_dao.dart';

// ignore_for_file: type=lint
mixin _$PayDaoMixin on DatabaseAccessor<AppDatabase> {
  $PayTable get pay => attachedDatabase.pay;
  $ChequeTable get cheque => attachedDatabase.cheque;
  PayDaoManager get managers => PayDaoManager(this);
}

class PayDaoManager {
  final _$PayDaoMixin _db;
  PayDaoManager(this._db);
  $$PayTableTableManager get pay =>
      $$PayTableTableManager(_db.attachedDatabase, _db.pay);
  $$ChequeTableTableManager get cheque =>
      $$ChequeTableTableManager(_db.attachedDatabase, _db.cheque);
}

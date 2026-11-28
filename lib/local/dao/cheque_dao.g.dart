// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cheque_dao.dart';

// ignore_for_file: type=lint
mixin _$ChequeDaoMixin on DatabaseAccessor<AppDatabase> {
  $ChequeTable get cheque => attachedDatabase.cheque;
  $PayTable get pay => attachedDatabase.pay;
  $PersonTable get person => attachedDatabase.person;
  ChequeDaoManager get managers => ChequeDaoManager(this);
}

class ChequeDaoManager {
  final _$ChequeDaoMixin _db;
  ChequeDaoManager(this._db);
  $$ChequeTableTableManager get cheque =>
      $$ChequeTableTableManager(_db.attachedDatabase, _db.cheque);
  $$PayTableTableManager get pay =>
      $$PayTableTableManager(_db.attachedDatabase, _db.pay);
  $$PersonTableTableManager get person =>
      $$PersonTableTableManager(_db.attachedDatabase, _db.person);
}

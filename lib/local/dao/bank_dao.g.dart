// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bank_dao.dart';

// ignore_for_file: type=lint
mixin _$BankDaoMixin on DatabaseAccessor<AppDatabase> {
  $BankTable get bank => attachedDatabase.bank;
  BankDaoManager get managers => BankDaoManager(this);
}

class BankDaoManager {
  final _$BankDaoMixin _db;
  BankDaoManager(this._db);
  $$BankTableTableManager get bank =>
      $$BankTableTableManager(_db.attachedDatabase, _db.bank);
}

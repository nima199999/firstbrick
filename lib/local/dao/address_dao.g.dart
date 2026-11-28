// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'address_dao.dart';

// ignore_for_file: type=lint
mixin _$AddressDaoMixin on DatabaseAccessor<AppDatabase> {
  $PersonTable get person => attachedDatabase.person;
  $AddressTable get address => attachedDatabase.address;
  AddressDaoManager get managers => AddressDaoManager(this);
}

class AddressDaoManager {
  final _$AddressDaoMixin _db;
  AddressDaoManager(this._db);
  $$PersonTableTableManager get person =>
      $$PersonTableTableManager(_db.attachedDatabase, _db.person);
  $$AddressTableTableManager get address =>
      $$AddressTableTableManager(_db.attachedDatabase, _db.address);
}

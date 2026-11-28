// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'phone_dao.dart';

// ignore_for_file: type=lint
mixin _$PhoneDaoMixin on DatabaseAccessor<AppDatabase> {
  $PersonTable get person => attachedDatabase.person;
  $PhoneTable get phone => attachedDatabase.phone;
  PhoneDaoManager get managers => PhoneDaoManager(this);
}

class PhoneDaoManager {
  final _$PhoneDaoMixin _db;
  PhoneDaoManager(this._db);
  $$PersonTableTableManager get person =>
      $$PersonTableTableManager(_db.attachedDatabase, _db.person);
  $$PhoneTableTableManager get phone =>
      $$PhoneTableTableManager(_db.attachedDatabase, _db.phone);
}

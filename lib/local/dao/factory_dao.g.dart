// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'factory_dao.dart';

// ignore_for_file: type=lint
mixin _$FactoryDaoMixin on DatabaseAccessor<AppDatabase> {
  $FactoryTable get factory => attachedDatabase.factory;
  FactoryDaoManager get managers => FactoryDaoManager(this);
}

class FactoryDaoManager {
  final _$FactoryDaoMixin _db;
  FactoryDaoManager(this._db);
  $$FactoryTableTableManager get factory =>
      $$FactoryTableTableManager(_db.attachedDatabase, _db.factory);
}

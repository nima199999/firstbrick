// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'color_dao.dart';

// ignore_for_file: type=lint
mixin _$ColorDaoMixin on DatabaseAccessor<AppDatabase> {
  $ColorTable get color => attachedDatabase.color;
  ColorDaoManager get managers => ColorDaoManager(this);
}

class ColorDaoManager {
  final _$ColorDaoMixin _db;
  ColorDaoManager(this._db);
  $$ColorTableTableManager get color =>
      $$ColorTableTableManager(_db.attachedDatabase, _db.color);
}

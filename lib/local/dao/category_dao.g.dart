// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'category_dao.dart';

// ignore_for_file: type=lint
mixin _$CategoryDaoMixin on DatabaseAccessor<AppDatabase> {
  $CategoryTable get category => attachedDatabase.category;
  $CategoryColorTable get categoryColor => attachedDatabase.categoryColor;
  $ColorTable get color => attachedDatabase.color;
  $WareTable get ware => attachedDatabase.ware;
  CategoryDaoManager get managers => CategoryDaoManager(this);
}

class CategoryDaoManager {
  final _$CategoryDaoMixin _db;
  CategoryDaoManager(this._db);
  $$CategoryTableTableManager get category =>
      $$CategoryTableTableManager(_db.attachedDatabase, _db.category);
  $$CategoryColorTableTableManager get categoryColor =>
      $$CategoryColorTableTableManager(_db.attachedDatabase, _db.categoryColor);
  $$ColorTableTableManager get color =>
      $$ColorTableTableManager(_db.attachedDatabase, _db.color);
  $$WareTableTableManager get ware =>
      $$WareTableTableManager(_db.attachedDatabase, _db.ware);
}

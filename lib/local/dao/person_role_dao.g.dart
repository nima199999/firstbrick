// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'person_role_dao.dart';

// ignore_for_file: type=lint
mixin _$PersonRoleDaoMixin on DatabaseAccessor<AppDatabase> {
  $PersonRoleTable get personRole => attachedDatabase.personRole;
  PersonRoleDaoManager get managers => PersonRoleDaoManager(this);
}

class PersonRoleDaoManager {
  final _$PersonRoleDaoMixin _db;
  PersonRoleDaoManager(this._db);
  $$PersonRoleTableTableManager get personRole =>
      $$PersonRoleTableTableManager(_db.attachedDatabase, _db.personRole);
}

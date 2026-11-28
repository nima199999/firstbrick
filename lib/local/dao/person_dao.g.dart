// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'person_dao.dart';

// ignore_for_file: type=lint
mixin _$PersonDaoMixin on DatabaseAccessor<AppDatabase> {
  $PersonTable get person => attachedDatabase.person;
  $InvoiceTable get invoice => attachedDatabase.invoice;
  $SubmitTable get submit => attachedDatabase.submit;
  $AddressTable get address => attachedDatabase.address;
  $PersonRoleTable get personRole => attachedDatabase.personRole;
  $PhoneTable get phone => attachedDatabase.phone;
  $SummaryTable get summary => attachedDatabase.summary;
  PersonDaoManager get managers => PersonDaoManager(this);
}

class PersonDaoManager {
  final _$PersonDaoMixin _db;
  PersonDaoManager(this._db);
  $$PersonTableTableManager get person =>
      $$PersonTableTableManager(_db.attachedDatabase, _db.person);
  $$InvoiceTableTableManager get invoice =>
      $$InvoiceTableTableManager(_db.attachedDatabase, _db.invoice);
  $$SubmitTableTableManager get submit =>
      $$SubmitTableTableManager(_db.attachedDatabase, _db.submit);
  $$AddressTableTableManager get address =>
      $$AddressTableTableManager(_db.attachedDatabase, _db.address);
  $$PersonRoleTableTableManager get personRole =>
      $$PersonRoleTableTableManager(_db.attachedDatabase, _db.personRole);
  $$PhoneTableTableManager get phone =>
      $$PhoneTableTableManager(_db.attachedDatabase, _db.phone);
  $$SummaryTableTableManager get summary =>
      $$SummaryTableTableManager(_db.attachedDatabase, _db.summary);
}

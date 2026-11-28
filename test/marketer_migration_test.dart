import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/models/person_model.dart';

void main() {
  test(
    'version 5 upgrades without losing existing customer or invoice',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'khesht-marketer-migration-',
      );
      final file = File('${directory.path}/migration.sqlite');
      var database = AppDatabase.forTesting(NativeDatabase(file));
      const uuid = '00000000-0000-0000-0000-000000000001';
      await database.personDao.insertPersons([
        Person.toCompanion(Person(uuid: uuid, name: 'Existing customer')),
      ]);
      await database.customStatement(
        'INSERT INTO invoice (id, uuid, date, customer_uuid, total) VALUES (1, ?, ?, ?, 123456)',
        [
          '00000000-0000-0000-0000-000000000002',
          DateTime.now().millisecondsSinceEpoch ~/ 1000,
          uuid,
        ],
      );
      // Reconstruct the old schema in this disposable file, then exercise migration.
      await database.customStatement(
        'ALTER TABLE ware DROP COLUMN sale_price_updated_at',
      );
      await database.customStatement(
        'ALTER TABLE person DROP COLUMN marketer_uuid',
      );
      await database.customStatement(
        'ALTER TABLE person DROP COLUMN marketer_document_mode',
      );
      await database.customStatement(
        'ALTER TABLE person DROP COLUMN marketer_sms_copy_phone',
      );
      await database.customStatement(
        'ALTER TABLE invoice DROP COLUMN marketer_uuid',
      );
      await database.customStatement('PRAGMA user_version = 5');
      await database.close();
      database = AppDatabase.forTesting(NativeDatabase(file));
      try {
        expect(
          (await database.personDao.getPerson(uuid))!.name,
          'Existing customer',
        );
        final invoices = await database.select(database.invoice).get();
        expect(invoices.single.total, 123456);
        expect(invoices.single.marketerUuid, isNull);
        expect(
          (await database.customSelect('PRAGMA user_version').getSingle())
              .data
              .values
              .single,
          6,
        );
      } finally {
        await database.close();
        await file.delete();
        await directory.delete();
      }
    },
  );
}

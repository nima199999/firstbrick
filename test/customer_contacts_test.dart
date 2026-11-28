import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/models/person_model.dart';

void main() {
  test(
    'contact lookup only returns pending load people and their active phones',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      try {
        for (var id = 1; id <= 4; id++) {
          await db.personDao.insertPersons([
            Person.toCompanion(
              Person(
                id: id,
                uuid: '00000000-0000-0000-0000-00000000000$id',
                name: 'person$id',
              ),
            ),
          ]);
        }
        const customer = '00000000-0000-0000-0000-000000000001';
        const driver = '00000000-0000-0000-0000-000000000002';
        const supplier = '00000000-0000-0000-0000-000000000003';
        const oldDriver = '00000000-0000-0000-0000-000000000004';
        await db.customStatement(
          'INSERT INTO invoice (id,uuid,date,customer_uuid,total) VALUES (1,?,0,?,0)',
          ['invoice', customer],
        );
        await db.customStatement(
          'INSERT INTO submit (uuid,date,invoice_uuid,is_temp,driver_uuid) VALUES (?,0,?,1,?)',
          ['pending', 'invoice', driver],
        );
        await db.customStatement(
          'INSERT INTO submit (uuid,date,invoice_uuid,is_temp,driver_uuid) VALUES (?,0,?,0,?)',
          ['confirmed', 'invoice', oldDriver],
        );
        for (final load in ['pending', 'confirmed']) {
          await db.customStatement(
            '''INSERT INTO submit_detail
          (uuid,submit_uuid,ware_uuid,supplier_uuid,ware_house_type,qty,price,costs)
          VALUES (?,?,'ware',?,0,10,0,0)''',
            ['$load-item', load, supplier],
          );
        }
        await db.customStatement(
          "INSERT INTO phone (uuid,person_uuid,phone,tag) VALUES ('phone',?,'09120000001','driver')",
          [driver],
        );
        await db.customStatement(
          "INSERT INTO phone (uuid,person_uuid,phone,tag,sync_status) VALUES ('deleted-phone',?,'09120000002','driver','deleted')",
          [driver],
        );
        final contacts = await db.submitDao.pendingLoadCallContacts(customer);
        expect(contacts.map((c) => c.role).toSet(), {'راننده', 'تأمین‌کننده'});
        expect(contacts.map((c) => c.person!.uuid).toSet(), {driver, supplier});
        expect(
          contacts.firstWhere((c) => c.role == 'راننده').phones.single.phone,
          '09120000001',
        );
        const replacementDriver = '00000000-0000-0000-0000-000000000005';
        await db.personDao.insertPersons([
          Person.toCompanion(
            Person(id: 5, uuid: replacementDriver, name: 'replacement driver'),
          ),
        ]);
        await db.customStatement(
          "UPDATE submit SET driver_uuid=? WHERE uuid='pending'",
          [replacementDriver],
        );
        final afterReplacement = await db.submitDao.pendingLoadCallContacts(
          customer,
        );
        expect(
          afterReplacement
              .where((contact) => contact.role == 'راننده')
              .map((contact) => contact.person!.uuid),
          [replacementDriver],
        );
        expect(
          afterReplacement.map((contact) => contact.person!.uuid),
          isNot(contains(driver)),
        );
        await db.customStatement(
          "UPDATE submit SET driver_uuid=NULL WHERE uuid='pending'",
        );
        expect(
          (await db.submitDao.pendingLoadCallContacts(customer))
              .map((c) => c.role),
          contains('تماس با باربری'),
        );
        await db.customStatement(
          "UPDATE submit SET is_temp=0 WHERE uuid='pending'",
        );
        expect(await db.submitDao.pendingLoadCallContacts(customer), isEmpty);
      } finally {
        await db.close();
      }
    },
  );

  test('daily dropdown groups real invoices by customer and excludes other days and drafts', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    try {
      const uuid = '00000000-0000-0000-0000-000000000001';
      await db.personDao.insertPersons([
        Person.toCompanion(Person(id: 1, uuid: uuid, name: 'customer')),
      ]);
      final start = DateTime(2026, 10, 28);
      for (var id = 1; id <= 4; id++) {
        await db.customStatement(
          'INSERT INTO invoice (id,uuid,date,customer_uuid,total,is_temp) VALUES (?,?,?,?,?,?)',
          [
            id,
            'invoice$id',
            start.millisecondsSinceEpoch ~/ 1000 + (id == 4 ? 86400 : 0),
            uuid,
            id * 100,
            id == 3 ? 1 : 0,
          ],
        );
      }
      final rows = await db.invoiceDao.dailyInvoiceCustomers(
        start,
        DateTime(2026, 10, 29),
      );
      expect(rows.single.name, 'customer');
      expect(rows.single.sales, 300);
    } finally {
      await db.close();
    }
  });

  test('monthly customer ranking returns only the top ten customers', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    try {
      final start = DateTime(2026, 10, 28);
      for (var id = 1; id <= 12; id++) {
        final uuid =
            '00000000-0000-0000-0000-${id.toString().padLeft(12, '0')}';
        await db.personDao.insertPersons([
          Person.toCompanion(Person(id: id, uuid: uuid, name: 'customer$id')),
        ]);
        await db.customStatement(
          'INSERT INTO invoice (id,uuid,date,customer_uuid,total,is_temp) VALUES (?,?,?,?,?,?)',
          [
            id,
            'invoice$id',
            start.millisecondsSinceEpoch ~/ 1000,
            uuid,
            id * 100,
            0,
          ],
        );
      }
      await db.customStatement(
        'INSERT INTO invoice (id,uuid,date,customer_uuid,total,is_temp) VALUES (?,?,?,?,?,?)',
        [
          100,
          '00000000-0000-0000-0000-100000000012',
          start.subtract(const Duration(days: 31)).millisecondsSinceEpoch ~/
              1000,
          '00000000-0000-0000-0000-000000000012',
          5000,
          0,
        ],
      );

      final rows = await db.invoiceDao.customersBySales(
        start,
        DateTime(2026, 10, 29),
        limit: 10,
      );

      expect(rows, hasLength(10));
      expect(rows.first.name, 'customer12');
      expect(rows.last.name, 'customer3');
      expect(rows.map((row) => row.name), isNot(contains('customer2')));
      expect(rows.first.sales, 1200);

      final summary = await db.invoiceDao.salesSummary(
        start,
        DateTime(2026, 10, 29),
      );
      expect(summary.sales, 7800);
      expect(summary.invoiceCount, 12);
    } finally {
      await db.close();
    }
  });
}

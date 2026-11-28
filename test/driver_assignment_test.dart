import 'package:drift/native.dart';
import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khesht/controllers/invoice_controller.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/models/invoice_model.dart';
import 'package:khesht/models/person_model.dart';
import 'package:khesht/models/submit_model.dart';
import 'package:khesht/repositories/invoice_repository.dart';
import 'package:khesht/repositories/submit_repository.dart';

void main() {
  test(
    'changing a selected submit updates the invoice card and database',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      try {
        const oldDriverUuid = '00000000-0000-0000-0000-000000000001';
        const newDriverUuid = '00000000-0000-0000-0000-000000000002';
        await db.personDao.insertPersons([
          Person.toCompanion(Person(uuid: oldDriverUuid, name: 'old driver')),
          Person.toCompanion(Person(uuid: newDriverUuid, name: 'new driver')),
        ]);
        final submits = SubmitRepository(
          db.submitDao,
          db.submitDetailDao,
          db.returnedDao,
          db.messageDao,
          db.wareHouseDao,
        );
        final controller = InvoiceController(
          InvoiceRepository(db.invoiceDao, db.invoiceDetailDao, db.personDao),
          submits,
        );
        final target = Submit(
          uuid: '00000000-0000-0000-0000-000000000010',
          driverUuid: oldDriverUuid,
          isTemp: false,
        )..driver = Person(uuid: oldDriverUuid, name: 'old driver');
        controller.selectedInvoice = Invoice(uuid: 'invoice');
        controller.selectedInvoice.submits = [target];
        controller.selectSubmit(target);

        await controller.selectDriver(
          Person(uuid: newDriverUuid, name: 'new driver'),
        );

        expect(
          controller.selectedInvoice.submits.single.driverUuid,
          newDriverUuid,
        );
        expect(
          controller.selectedInvoice.submits.single.driver!.uuid,
          newDriverUuid,
        );
        final stored = await db
            .customSelect(
              'SELECT driver_uuid FROM submit WHERE uuid = ?',
              variables: const [
                Variable<String>('00000000-0000-0000-0000-000000000010'),
              ],
            )
            .getSingle();
        expect(stored.read<String>('driver_uuid'), newDriverUuid);
      } finally {
        await db.close();
      }
    },
  );
}

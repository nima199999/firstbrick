import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khesht/controllers/invoice_controller.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/models/invoice_model.dart';
import 'package:khesht/models/message_model.dart';
import 'package:khesht/models/person_model.dart';
import 'package:khesht/models/submit_model.dart';
import 'package:khesht/repositories/invoice_repository.dart';
import 'package:khesht/repositories/submit_repository.dart';
import 'package:khesht/services/sms_message_generator.dart';

class RecordingController extends InvoiceController {
  RecordingController(super.invoices, super.submits);
  final types = <MessageType>[];
  @override
  Future<void> sendSms(Submit submit, List<MessageType> selectedTypes) async {
    types.addAll(selectedTypes);
  }
}

void main() {
  test(
    'customer driver message formats fare in rials with slash separators',
    () {
      final submit = Submit(fare: 12000000)
        ..driver = Person(name: 'driver', phone: '09120000000');
      expect(
        SmsMessageGenerator.driverForCustomer(submit),
        contains('کرایه حمل مبلغ 12/000/000 ریال'),
      );
      expect(SmsMessageGenerator.fareForDriver(submit),
          'کرایه حمل و بارگیری شما به مشتری مبلغ 12/000/000 ریال اعلام گردید');
      submit.fare = 0;
      expect(SmsMessageGenerator.fareForDriver(submit), isEmpty);
      expect(
        SmsMessageGenerator.driverForCustomer(submit),
        isNot(contains('کرایه حمل مبلغ')),
      );
    },
  );

  for (final fare in <int?>[null, 0, 12000000]) {
    test(
      'driver selection sends customer introduction only for positive fare: $fare',
      () async {
        final db = AppDatabase.forTesting(NativeDatabase.memory());
        try {
          final repository = SubmitRepository(
            db.submitDao,
            db.submitDetailDao,
            db.returnedDao,
            db.messageDao,
            db.wareHouseDao,
          );
          final controller = RecordingController(
            InvoiceRepository(db.invoiceDao, db.invoiceDetailDao, db.personDao),
            repository,
          );
          final submit = Submit(uuid: '00000000-0000-0000-0000-000000000010');
          controller.selectedInvoice = Invoice(uuid: 'invoice')
            ..submits = [submit];
          controller.selectSubmit(submit);
          await controller.selectDriver(Person(name: 'driver'), fare: fare);
          expect(
            controller.types.contains(MessageType.driverForCustomer),
            fare != null && fare > 0,
          );
          final row = await db
              .customSelect('SELECT fare FROM submit')
              .getSingle();
          expect(row.read<int>('fare'), fare ?? 0);
        } finally {
          await db.close();
        }
      },
    );
  }
}

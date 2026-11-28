import 'package:flutter_test/flutter_test.dart';
import 'package:khesht/models/color_model.dart' as models;
import 'package:khesht/models/category_model.dart' as models;
import 'package:khesht/models/category_color_model.dart' as category_colors;
import 'package:khesht/models/factory_model.dart' as models;
import 'package:khesht/models/invoice_model.dart' as models;
import 'package:khesht/models/person_model.dart' as models;
import 'package:khesht/models/submit_detail_model.dart' as models;
import 'package:khesht/models/submit_model.dart' as models;
import 'package:khesht/models/ware_model.dart' as models;
import 'package:khesht/services/sms_message_generator.dart';

void main() {
  test('supplier SMS keeps distinct colors for the same product', () {
    final dark = models.Color(uuid: 'dark', name: 'تیره');
    final light = models.Color(uuid: 'light', name: 'روشن');
    final factory = models.Factory(uuid: 'factory', name: 'کارخانه');
    final ware = models.Ware(uuid: 'ware', name: 'آجر ۷×۳۲', unit: 'قالب')
      ..category = models.Category(name: 'آجر')
      ..category!.factory = factory
      ..category!.colors = [
        category_colors.CategoryColor(colorUuid: 'dark', color: dark),
        category_colors.CategoryColor(colorUuid: 'light', color: light),
      ];
    final supplier = models.Person(uuid: 'supplier', name: 'تأمین‌کننده');
    final submit = models.Submit(uuid: 'submit', invoiceUuid: 'invoice')
      ..details = [
        models.SubmitDetail(
          wareUuid: 'ware',
          ware: ware,
          colorUuid: dark.uuid,
          color: dark,
          supplierUuid: supplier.uuid,
          qty: 100,
        ),
        models.SubmitDetail(
          wareUuid: 'ware',
          ware: ware,
          colorUuid: light.uuid,
          color: light,
          supplierUuid: supplier.uuid,
          qty: 200,
        ),
      ];

    final message = SmsMessageGenerator.listForSupplier(
      models.Invoice(id: 1),
      submit,
      models.Person(name: 'مشتری'),
      supplier,
    );

    expect(message, contains('تیره'));
    expect(message, contains('روشن'));
    expect(message.indexOf('تیره'), isNot(message.indexOf('روشن')));
  });
}

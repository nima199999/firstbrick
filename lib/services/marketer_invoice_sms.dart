import 'package:khesht/models/invoice_model.dart';
import 'package:khesht/models/person_model.dart';
import 'package:khesht/services/sms_helper.dart';
import 'package:khesht/utils/jalali_date.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:khesht/utils/theme.dart';

typedef InvoiceSmsSender = Future<bool> Function({
  required String number,
  required String message,
});

class MarketerInvoiceSms {
  static String message(Invoice invoice, Person customer, String marketerName) {
    final text = StringBuffer(
      '${customer.name}\n${invoice.isTemp ? 'پیش‌فاکتور' : 'فاکتور'} شماره ${invoice.id}\nتاریخ ${AppDate.shortDate(invoice.date)}\n',
    );
    for (final detail in invoice.details.where(
      (line) => line.syncStatus != SyncStatus.deleted,
    )) {
      text.writeln(
        '${detail.ware?.fullNameWithColor(detail.color) ?? ''} — ${detail.qty.toFormattedString()} ${detail.ware?.unit ?? ''} × ${detail.price.toFormattedString()} ریال',
      );
    }
    if (invoice.address?.address?.isNotEmpty == true)
      text.writeln('آدرس: ${invoice.address!.address}');
    if (invoice.discount > 0)
      text.writeln('تخفیف: ${invoice.discount.toFormattedString()} ریال');
    text.writeln(
      'مبلغ: ${(invoice.total - invoice.discount).toFormattedString()} ریال',
    );
    text.write('بازاریاب: $marketerName');
    return text.toString();
  }

  static String normalizePhone(String value) {
    const persian = '۰۱۲۳۴۵۶۷۸۹';
    const arabic = '٠١٢٣٤٥٦٧٨٩';
    final output = StringBuffer();
    for (final char in value.split('')) {
      if (persian.contains(char))
        output.write(persian.indexOf(char));
      else if (arabic.contains(char))
        output.write(arabic.indexOf(char));
      else if (RegExp(r'[0-9+]').hasMatch(char))
        output.write(char);
    }
    return output.toString();
  }

  static bool validPhone(String value) =>
      RegExp(r'^\+?[0-9]{7,15}$').hasMatch(normalizePhone(value));

  static Future<Map<String, bool>> sendCopies({
    required String customerPhone,
    required String mainPhone,
    required String text,
    InvoiceSmsSender? sender,
  }) async {
    final numbers = {normalizePhone(customerPhone), normalizePhone(mainPhone)};
    if (numbers.any((number) => !validPhone(number)))
      throw ArgumentError('Invalid recipient');
    final results = <String, bool>{};
    for (final number in numbers) {
      if (sender != null) {
        results[number] = await sender(number: number, message: text);
      } else {
        final isCustomer = number == normalizePhone(customerPhone);
        final isMain = number == normalizePhone(mainPhone);
        results[number] = await SmsHelper.sendSms(
          number: number,
          message: text,
          title: isCustomer && isMain
              ? 'مشتری / حسابدار'
              : isCustomer
              ? 'مشتری'
              : 'حسابدار',
        );
      }
    }
    return results;
  }
}

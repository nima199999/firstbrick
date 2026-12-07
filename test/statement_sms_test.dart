import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khesht/models/address_model.dart';
import 'package:khesht/models/invoice_model.dart';
import 'package:khesht/models/pay_model.dart';
import 'package:khesht/models/person_model.dart';
import 'package:khesht/models/phone_model.dart';
import 'package:khesht/models/submit_model.dart';
import 'package:khesht/services/report_drawer.dart';
import 'package:khesht/services/sms_helper.dart';
import 'package:khesht/services/sms_message_generator.dart';
import 'package:khesht/ui/dialogs/statement_sms_dialog.dart';
import 'package:shamsi_date/shamsi_date.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const smsChannel = MethodChannel('me.sms/send');
  const permissionChannel = MethodChannel(
    'flutter.baseflow.com/permissions/methods',
  );
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  setUp(() {
    messenger.setMockMethodCallHandler(permissionChannel, (call) async {
      if (call.method == 'requestPermissions') return {13: 1};
      return 1;
    });
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(smsChannel, null);
    messenger.setMockMethodCallHandler(permissionChannel, null);
  });

  test('settlement detects a same-date payment after the invoice', () {
    final date = DateTime(2025, 6, 12);
    final settlement = ReportDrawer.lastSettlement(
      [
        Report(
          subject: 'دریافت - چـک',
          date: date,
          number: '',
          groupKey: 'pay:payment',
          credit: 100,
        ),
        Report(
          subject: 'کالا',
          date: date,
          number: '1',
          groupKey: 'invoice:invoice',
          debt: 100,
        ),
      ],
      through: Jalali.fromDateTime(date),
    );

    expect(settlement?.groupKey, 'pay:payment');
  });

  test('incomplete server payment does not get today as its date', () {
    final payment = Pay.fromJson({
      'uuid': '00000000-0000-0000-0000-000000000001',
      'person_uuid': '00000000-0000-0000-0000-000000000002',
      'amount': 100,
      'pay_method': Pay.cash,
      'type': Pay.receive,
    });

    expect(payment.date.millisecondsSinceEpoch, 0);
    expect(payment.date.difference(DateTime.now()).inDays, lessThan(0));
  });

  test('server Unix timestamps keep the original invoice and payment dates', () {
    const timestamp = 1759276800;
    final invoice = Invoice.fromJson({
      'id': 1,
      'uuid': '00000000-0000-0000-0000-000000000003',
      'date': timestamp,
      'customer_uuid': '00000000-0000-0000-0000-000000000002',
    });
    final payment = Pay.fromJson({
      'uuid': '00000000-0000-0000-0000-000000000004',
      'date': timestamp,
      'person_uuid': '00000000-0000-0000-0000-000000000002',
      'amount': 100,
      'pay_method': Pay.cash,
      'type': Pay.receive,
    });

    final expected = DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);
    expect(invoice.date, expected);
    expect(payment.date, expected);
  });

  test('zero server date uses a valid audit date instead of year 1348', () {
    final payment = Pay.fromJson({
      'uuid': '00000000-0000-0000-0000-000000000005',
      'date': 0,
      'created_at': 1638528749,
      'person_uuid': '00000000-0000-0000-0000-000000000002',
      'amount': 100,
      'pay_method': Pay.cash,
      'type': Pay.receive,
    });

    expect(payment.date, DateTime.fromMillisecondsSinceEpoch(1638528749 * 1000));
    expect(payment.date.year, greaterThan(1970));
  });

  test('settlement uses an overpayment that makes the customer a creditor', () {
    final date = DateTime(2025, 6, 12);
    final settlement = ReportDrawer.lastSettlement(
      [
        Report(
          subject: 'کالا',
          date: date,
          number: '1',
          groupKey: 'invoice:invoice',
          debt: 100,
        ),
        Report(
          subject: 'دریافت - چـک',
          date: date.add(const Duration(minutes: 1)),
          number: '',
          groupKey: 'pay:payment',
          credit: 150,
        ),
      ],
      through: Jalali.fromDateTime(date),
    );

    expect(settlement?.groupKey, 'pay:payment');
  });

  test('SMS recipient skips landlines and normalizes Persian and international digits', () {
    expect(
      SmsHelper.mobileRecipient(['02112345678', '۰۹۱۲ ۳۴۵-۶۷۸۹']),
      '09123456789',
    );
    expect(SmsHelper.mobileRecipient(['۰۰۹۸۹۱۲۳۴۵۶۷۸۹']), '+989123456789');
    expect(SmsHelper.mobileRecipient(['989123456789']), '+989123456789');
    expect(SmsHelper.mobileRecipient(['02112345678', null]), isEmpty);
  });

  test('customer address SMS includes the selected customer phone', () {
    final message = SmsMessageGenerator.customerForDriver(
      Submit()..address = Address(address: 'خیابان اصلی'),
      'مشتری آزمایشی',
      '09121234567',
    );

    expect(message, contains('آدرس مشتری : خیابان اصلی'));
    expect(message, contains('مشتری آزمایشی: 09121234567'));
    final customerWithoutPrimary = Person(name: 'مشتری فرعی')
      ..phones.add(Phone(phone: '09129876543'));
    expect(customerWithoutPrimary.selectedPhone, '09129876543');
  });

  test('selected date range includes its last day and is retained in the PDF link message', () {
    final from = Jalali(1404, 7, 1);
    final to = Jalali(1404, 7, 30);
    final selected = ReportDrawer.forDateRange(
      [
        Report(
          date: Jalali(1404, 6, 31).toDateTime(),
          debt: 100,
          subject: 'before',
          number: '',
        ),
        Report(date: from.toDateTime(), debt: 20, subject: 'first', number: ''),
        Report(
          date: Jalali(1404, 7, 30, 23, 59).toDateTime(),
          debt: 30,
          subject: 'last',
          number: '',
        ),
        Report(
          date: Jalali(1404, 8, 1).toDateTime(),
          debt: 40,
          subject: 'after',
          number: '',
        ),
      ],
      fromDate: from,
      toDate: to,
    );
    expect(selected.map((row) => row.subject), [
      'مانده از قبل',
      'first',
      'last',
    ]);
    final text = SmsMessageGenerator.statementLink(
      Person(uuid: 'customer', name: 'Test'),
      extension: 'pdf',
      fromDate: from.toDateTime(),
      toDate: to.toDateTime(),
    );
    expect(text, contains('1404/07/01'));
    expect(text, contains('1404/07/30'));
    expect(text, endsWith('/Person/customer.pdf'));
  });

  test('a long statement is saved as separate A4 PDF pages', () async {
    final directory = await Directory.systemTemp.createTemp(
      'statement-a4-test-',
    );
    const pathChannel = MethodChannel('plugins.flutter.io/path_provider');
    messenger.setMockMethodCallHandler(
      pathChannel,
      (_) async => directory.path,
    );
    try {
      final path = await ReportDrawer.drawReport(
        List.generate(
          130,
          (index) => Report(
            date: Jalali(1404, 7, 1).toDateTime(),
            subject: 'ردیف آزمایشی $index',
            number: '$index',
            debt: 1000,
          ),
        ),
        Person(uuid: 'a4-test', name: 'آزمون'),
        openFile: false,
        fromDate: Jalali(1404, 7, 1),
        toDate: Jalali(1404, 7, 30),
      );
      final pdf = latin1.decode(await File(path).readAsBytes());
      expect(RegExp(r'/Type\s*/Page\b').allMatches(pdf).length, greaterThan(1));
      final mediaBoxes = RegExp(
        r'/MediaBox\s*\[\s*0\s+0\s+([\d.]+)\s+([\d.]+)\s*\]',
      ).allMatches(pdf);
      expect(mediaBoxes, isNotEmpty);
      for (final box in mediaBoxes) {
        expect(double.parse(box.group(1)!), closeTo(595.28, 0.1));
        expect(double.parse(box.group(2)!), closeTo(841.89, 0.1));
      }
    } finally {
      messenger.setMockMethodCallHandler(pathChannel, null);
      await directory.delete(recursive: true);
    }
  });

  Future<void> openDialog(
    WidgetTester tester,
    Future<bool> Function() upload,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            return TextButton(
              onPressed: () => showDialog<bool>(
                context: context,
                builder: (_) => StatementSmsDialog(
                  phone: '۰۹۱۲۳۴۵۶۷۸۹',
                  message: 'selected dates\nhttps://example.test/customer.pdf',
                  uploadReport: upload,
                ),
              ),
              child: const Text('open'),
            );
          },
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'dialog opens before work and waits for upload and all SMS sent callbacks',
    (tester) async {
      var uploads = 0;
      final upload = Completer<bool>();
      final smsResult = Completer<bool>();
      MethodCall? sms;
      messenger.setMockMethodCallHandler(smsChannel, (call) {
        sms = call;
        return smsResult.future;
      });
      await openDialog(tester, () {
        uploads++;
        return upload.future;
      });
      expect(uploads, 0);
      expect(find.text('ارسال لینک صورت‌حساب'), findsOneWidget);
      await tester.tap(find.text('ارسال'));
      await tester.pump();
      expect(uploads, 1);
      expect(sms, isNull);
      upload.complete(true);
      await tester.pump();
      await tester.pump();
      expect(sms?.arguments['number'], '09123456789');
      expect(sms?.arguments['waitForSent'], isTrue);
      expect(find.text('در حال ارسال پیامک…'), findsOneWidget);
      expect(find.text('ارسال لینک صورت‌حساب'), findsOneWidget);
      smsResult.complete(true);
      await tester.pumpAndSettle();
      expect(find.text('ارسال لینک صورت‌حساب'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'failed upload does not send; carrier failure stays visible and can be retried',
    (tester) async {
      var uploads = 0;
      var sends = 0;
      messenger.setMockMethodCallHandler(smsChannel, (call) async {
        sends++;
        if (sends == 1)
          throw PlatformException(
            code: 'SMS_SEND_FAILED',
            message: 'سیم‌کارت سرویس ندارد.',
          );
        return true;
      });
      await openDialog(tester, () async => ++uploads > 1);
      await tester.tap(find.text('ارسال'));
      await tester.pumpAndSettle();
      expect(sends, 0);
      expect(
        find.textContaining('بارگذاری صورتحساب انجام نشد'),
        findsOneWidget,
      );
      await tester.tap(find.text('ارسال'));
      await tester.pumpAndSettle();
      expect(sends, 1);
      expect(find.text('سیم‌کارت سرویس ندارد.'), findsOneWidget);
      await tester.tap(find.text('ارسال'));
      await tester.pumpAndSettle();
      expect(uploads, 2);
      expect(sends, 2);
      expect(find.text('ارسال لینک صورت‌حساب'), findsNothing);
    },
  );
}

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khesht/controllers/person_controller.dart';
import 'package:khesht/models/activity_times_cache.dart';
import 'package:khesht/models/person_model.dart';
import 'package:khesht/models/phone_model.dart';
import 'package:khesht/repositories/person_repository.dart';
import 'package:khesht/repositories/phone_repository.dart';
import 'package:khesht/repositories/pay_repository.dart';
import 'package:khesht/repositories/invoice_repository.dart';
import 'package:khesht/repositories/submit_repository.dart';

class _People extends Fake implements PersonRepository {
  @override
  Future<ActivityTimesCache> incomingActivityCache(String kind) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    return ActivityTimesCache(
      times: kind == 'call'
          ? {
              '9120000001': now - const Duration(minutes: 2).inMilliseconds,
              '9120000002': now - const Duration(minutes: 1).inMilliseconds,
              '9120000009': now - const Duration(minutes: 4).inMilliseconds,
              '9120000010': now - const Duration(days: 365).inMilliseconds,
            }
          : {
              '9120000004': now - const Duration(minutes: 3).inMilliseconds,
              '9120000008': now - const Duration(minutes: 5).inMilliseconds,
            },
      fetchedAt: now,
    );
  }
}

class _Phones extends Fake implements PhoneRepository {}

class _Pays extends Fake implements PayRepository {}

class _Invoices extends Fake implements InvoiceRepository {}

class _Submits extends Fake implements SubmitRepository {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'call and SMS priorities ignore invoice-related secondary numbers',
    () async {
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      for (final channel in [
        'khesht/incoming_calls',
        'khesht/incoming_calls/events',
      ]) {
        messenger.setMockMethodCallHandler(
          MethodChannel(channel),
          (_) async => null,
        );
      }
      final controller = PersonController(
        _People(),
        _Phones(),
        _Pays(),
        _Invoices(),
        _Submits(),
      );
      final first = Person(uuid: 'first', phone: '09120000001');
      final second = Person(uuid: 'second', phone: '+989120000002');
      final unrelated = Person(uuid: 'unrelated', phone: '09120000003')
        ..phones = [
          Phone(phone: '09120000009', tag: 'راننده'),
          Phone(phone: '09120000008', tag: 'حسابدار'),
        ];
      final sms = Person(uuid: 'sms', phone: '09120000004');
      final stale = Person(uuid: 'stale', phone: '09120000010');
      controller.person.addAll([unrelated, first, second, sms, stale]);
      try {
        await controller.refreshIncomingCallPriority();
        expect(controller.person.take(3).map((person) => person.uuid), [
          'second',
          'first',
          'sms',
        ]);
        expect(controller.isActivityPriorityCustomer(unrelated), isFalse);
        expect(controller.isActivityPriorityCustomer(stale), isFalse);
        expect(controller.incomingActivityTimeFor(unrelated), isNull);
        expect(controller.isSmsPriorityCustomer(sms), isTrue);
        expect(controller.callPriorityPhoneFor(unrelated), '09120000003');
      } finally {
        controller.onClose();
        for (final channel in [
          'khesht/incoming_calls',
          'khesht/incoming_calls/events',
        ]) {
          messenger.setMockMethodCallHandler(MethodChannel(channel), null);
        }
      }
    },
  );

  test('newly registered invoices are ordered newest first', () async {
    final controller = PersonController(
      _People(),
      _Phones(),
      _Pays(),
      _Invoices(),
      _Submits(),
    );
    final first = Person(uuid: 'first', name: 'اول');
    final second = Person(uuid: 'second', name: 'دوم');
    controller.person.addAll([first, second]);

    try {
      await controller.prioritizeNewInvoiceCustomer(first.uuid!);
      await controller.prioritizeNewInvoiceCustomer(second.uuid!);

      expect(controller.person.take(2).map((person) => person.uuid), [
        'second',
        'first',
      ]);
    } finally {
      controller.onClose();
    }
  });

  test('only the five newest activities are prioritized', () async {
    final controller = PersonController(
      _People(),
      _Phones(),
      _Pays(),
      _Invoices(),
      _Submits(),
    );
    final customers = [
      for (var index = 1; index <= 6; index++)
        Person(uuid: 'customer-$index', name: '$index'),
    ];
    controller.person.addAll(customers);

    try {
      for (final customer in customers) {
        await controller.prioritizeNewInvoiceCustomer(customer.uuid!);
      }

      expect(controller.person.take(5).map((person) => person.uuid), [
        'customer-6',
        'customer-5',
        'customer-4',
        'customer-3',
        'customer-2',
      ]);
      expect(controller.person[5].uuid, 'customer-1');
    } finally {
      controller.onClose();
    }
  });
}

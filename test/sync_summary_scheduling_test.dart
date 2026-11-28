import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khesht/controllers/sync_controller.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/models/invoice_model.dart' as m;
import 'package:khesht/models/invoice_detail_model.dart' as m;
import 'package:khesht/models/submit_model.dart' as m;
import 'package:khesht/models/submit_detail_model.dart' as m;
import 'package:khesht/models/returned_model.dart' as m;
import 'package:khesht/models/pay_model.dart' as m;
import 'package:khesht/repositories/app_repository.dart';
import 'package:khesht/repositories/person_repository.dart';
import 'package:khesht/repositories/invoice_repository.dart';
import 'package:khesht/repositories/submit_repository.dart';
import 'package:khesht/repositories/pay_repository.dart';
import 'package:khesht/repositories/phone_repository.dart';
import 'package:khesht/repositories/ware_repository.dart';
import 'package:khesht/utils/constants.dart';
import 'package:khesht/utils/sync_status.dart';

class _Invoices extends Fake implements InvoiceRepository {
  int reads = 0;
  Completer<void>? gate;
  final started = Completer<void>();
  @override
  Future<List<m.Invoice>> allCustomerInvoices(String uuid) async {
    reads++;
    if (!started.isCompleted) started.complete();
    final snapshot = [
      m.Invoice(uuid: 'invoice', discount: 10)
        ..details = [m.InvoiceDetail(qty: 3, price: 100)],
    ];
    await gate?.future;
    return snapshot;
  }
}

class _Submits extends Fake implements SubmitRepository {
  @override
  Future<List<m.Returned>> allReturneds() async => [];
  @override
  Future<List<m.Submit>> invoiceSubmits(String uuid) async => [];
  @override
  Future<List<m.SubmitDetail>> allSupplierSubmitDetails(String uuid) async => [
    m.SubmitDetail(qty: 2, price: 25)..submit = m.Submit(isTemp: false),
  ];
}

class _Pays extends Fake implements PayRepository {
  int receive = 20;
  @override
  Future<List<m.Pay>> allPersonPays(String uuid) async => [
    m.Pay(amount: receive, type: m.Pay.receive),
    m.Pay(amount: 5, type: m.Pay.pay),
  ];
}

class _People extends Fake implements PersonRepository {}

class _Phones extends Fake implements PhoneRepository {}

class _Wares extends Fake implements WareRepository {}

class _Sync extends SyncController {
  _Sync(AppRepository app, _Invoices invoices, _Pays pays)
    : super(app, _People(), invoices, _Submits(), _Phones(), _Wares(), pays);
  @override
  void onInit() {}
  @override
  Future<int> customerDiscountFor(String uuid) async => 7;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;
  late AppRepository app;
  late _Invoices invoices;
  late _Pays pays;
  late _Sync sync;
  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    app = AppRepository(
      db.fetchDao,
      db.appLogDao,
      db.summaryDao,
      db.monthlyReportDao,
      db.bankDao,
    );
    invoices = _Invoices();
    pays = _Pays();
    sync = _Sync(app, invoices, pays);
  });
  tearDown(() async {
    sync.onClose();
    await db.close();
  });

  test(
    'duplicate notifications share calculation and preserve financial totals',
    () async {
      await Future.wait([
        sync.updatePeopleSummary(['person', 'person', null, '']),
        sync.updatePeopleSummary(['person']),
      ]);
      expect(invoices.reads, 1);
      final balance = (await app.allSummaries()).single;
      expect(balance.totalSell, 300);
      expect(balance.totalBuy, 50);
      expect(balance.totalDiscount, 10);
      expect(balance.totalReceive, 20);
      expect(balance.totalPay, 5);
      expect(balance.remain, 218);
    },
  );

  test(
    'an awaited save refresh commits the latest balance during active work',
    () async {
      invoices.gate = Completer<void>();
      final background = sync.updatePeopleSummary(['person']);
      await invoices.started.future;
      pays.receive = 45;
      final saved = sync.calculateSummary('person');
      invoices.gate!.complete();
      await Future.wait([background, saved]);
      expect(invoices.reads, 2);
      expect((await app.allSummaries()).single.remain, 193);
    },
  );

  test(
    'periodic counts include all 19 tables without loading record models',
    () async {
      final empty = await app.pendingRecordCounts();
      expect(empty, hasLength(19));
      expect(empty.values, everyElement(0));
      for (final status in [
        SyncStatus.pending,
        SyncStatus.synced,
        SyncStatus.deleted,
      ]) {
        await db.customStatement(
          'INSERT INTO person(id,uuid,name,organization,kind,sync_status) VALUES (?,?,?,0,0,?)',
          [
            [
                  SyncStatus.pending,
                  SyncStatus.synced,
                  SyncStatus.deleted,
                ].indexOf(status) +
                1,
            'person-$status',
            'person',
            status,
          ],
        );
        await db.customStatement(
          'INSERT INTO bank(uuid,name,sender,balance_key,sync_status) VALUES (?,?,?,?,?)',
          ['bank-$status', 'bank', 'sender', 'balance', status],
        );
      }
      final counts = await app.pendingRecordCounts();
      expect(
        counts[TableNames.personName],
        (await db.personDao.getPendingRecords()).length,
      );
      expect(
        counts[TableNames.bankName],
        (await db.bankDao.getPendingRecords()).length,
      );
      expect(counts.values.fold<int>(0, (a, b) => a + b), 2);
    },
  );
}

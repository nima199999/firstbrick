import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khesht/models/person_model.dart' as m;
import 'package:khesht/controllers/invoice_controller.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/models/ware_model.dart' as m;
import 'package:khesht/models/color_model.dart' as m;
import 'package:khesht/models/category_color_model.dart' as m;
import 'package:khesht/models/pay_model.dart' as m;
import 'package:khesht/models/cheque_model.dart' as m;
import 'package:khesht/models/invoice_model.dart' as m;
import 'package:khesht/models/invoice_detail_model.dart' as m;
import 'package:khesht/models/submit_model.dart' as m;
import 'package:khesht/models/submit_detail_model.dart' as m;
import 'package:khesht/models/warehouse_cost_basis.dart';
import 'package:khesht/models/returned_model.dart' as m;
import 'package:khesht/models/ware_house_model.dart' as m;
import 'package:khesht/repositories/invoice_repository.dart';
import 'package:khesht/repositories/pay_repository.dart';
import 'package:khesht/repositories/submit_repository.dart';

const personId = '00000000-0000-0000-0000-000000000001';

class _NoNavigationInvoiceController extends InvoiceController {
  _NoNavigationInvoiceController(super.invoices,super.submits);
  @override
  Future<void> goToInvoice(m.Invoice invoice) async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;
  late InvoiceRepository invoices;
  late SubmitRepository submits;
  late PayRepository pays;
  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    invoices = InvoiceRepository(
      db.invoiceDao,
      db.invoiceDetailDao,
      db.personDao,
    );
    submits = SubmitRepository(
      db.submitDao,
      db.submitDetailDao,
      db.returnedDao,
      db.messageDao,
      db.wareHouseDao,
    );
    pays = PayRepository(db.payDao, db.chequeDao);
    await db.customStatement(
      "INSERT INTO person(id,uuid,name,organization,kind) VALUES (1,?,'person',0,0)",
      [personId],
    );
  });
  tearDown(() async {
    await db.close();
  });

  test('quick-add keeps color identity and does not duplicate the line', () {
    final controller = InvoiceController(invoices, submits);
    final color = m.Color(uuid: 'color-uuid', name: 'red');
    final ware = m.Ware(uuid: 'ware-uuid', name: 'ware', salePrice: 100)
      ..qty = 2
      ..selectedCategoryColor = (m.CategoryColor()..color = color);
    controller.addWareToInvoice(ware);
    expect(controller.selectedInvoice.details.single.colorUuid, 'color-uuid');
    expect(controller.selectedInvoice.details.single.color?.name, 'red');
    ware.qty = 3;
    controller.addWareToInvoice(ware);
    expect(controller.selectedInvoice.details, hasLength(1));
    expect(controller.selectedInvoice.details.single.qty, 3);
  });

  test('invoice aggregate rolls back a partial write', () async {
    await expectLater(
      invoices.transaction(() async {
        await db.customStatement(
          "INSERT INTO invoice(id,uuid,date,customer_uuid,total) VALUES (1,'invoice',0,?,100)",
          [personId],
        );
        await db.customStatement('INSERT INTO missing_table VALUES (1)');
      }),
      throwsA(anything),
    );
    expect(await db.invoiceDao.getAllInvoice(), isEmpty);
  });

  test('warehouse return changes physical stock once and cancellation reverses it', () async {
    final controller = _NoNavigationInvoiceController(invoices, submits);
    controller.selectedCustomer = m.Person(uuid: personId);
    controller.selectedInvoice = m.Invoice(uuid: '00000000-0000-0000-0000-000000000002');
    final line = m.InvoiceDetail(wareUuid: 'ware', qty: 10,price: 100,buyPriceSnapshot: 50);
    final warehouse = m.WareHouse(uuid: 'warehouse',name: 'warehouse');
    expect(await controller.addInvoiceWareReturn(line,m.Returned.types[1],2,wareHouse: warehouse), isTrue);
    final submit = (await db.submitDao.getAllSubmit()).single;
    expect(submit.isTemp,isFalse);
    final qty = (await db.customSelect('SELECT qty FROM ware_house_stock').get()).single.read<double>('qty');
    expect(qty,2);
    final returned = (await submits.allReturneds()).single;
    expect(await controller.cancelInvoiceWareReturn(line,returned),isTrue);
    final rows = await db.customSelect('SELECT qty FROM ware_house_stock').get();
    expect(rows,isEmpty);
    expect(await controller.cancelInvoiceWareReturn(line,returned),isFalse);
  });

  test('failed warehouse return leaves neither return nor movement', () async {
    final controller = _NoNavigationInvoiceController(invoices, submits);
    controller.selectedCustomer = m.Person(uuid: personId);
    controller.selectedInvoice = m.Invoice(uuid: '00000000-0000-0000-0000-000000000002');
    await db.customStatement("CREATE TRIGGER reject_movement BEFORE INSERT ON submit_detail BEGIN SELECT RAISE(ABORT,'test'); END");
    await expectLater(controller.addInvoiceWareReturn(
      m.InvoiceDetail(wareUuid: 'ware',qty: 10,price: 100),m.Returned.types[1],2,
      wareHouse: m.WareHouse(uuid:'warehouse',name:'warehouse'),
    ),throwsA(anything));
    expect(await submits.allReturneds(),isEmpty);
    expect(await db.submitDao.getAllSubmit(),isEmpty);
  });

  testWidgets('invoice controller commits all rows before its success callback', (tester) async {
    await tester.pumpWidget(const GetMaterialApp(home: Scaffold()));
    final controller = InvoiceController(invoices, submits);
    controller.selectedCustomer = m.Person(uuid: personId);
    controller.selectedInvoice = m.Invoice(id: 1,uuid: '00000000-0000-0000-0000-000000000002')
      ..details = [m.InvoiceDetail(wareUuid: 'ware',qty: 5,price: 100)];
    var callbackRan = false;
    await controller.saveInvoice(() { callbackRan = true; });
    expect(callbackRan, isTrue);
    expect((await db.invoiceDao.getAllInvoice()).single.total, 500);
    expect((await db.invoiceDetailDao.getAllInvoiceDetail()).single.qty, 5);
    await tester.pumpWidget(const SizedBox());
    Get.reset();
  });

  testWidgets('invoice controller rolls back header when a line fails', (tester) async {
    await tester.pumpWidget(const GetMaterialApp(home: Scaffold()));
    const invoiceId = '00000000-0000-0000-0000-000000000002';
    await db.customStatement("INSERT INTO invoice(id,uuid,date,customer_uuid,total) VALUES (1,?,0,?,100)", [invoiceId,personId]);
    await db.customStatement("CREATE TRIGGER reject_line BEFORE INSERT ON invoice_detail BEGIN SELECT RAISE(ABORT,'test'); END");
    final controller = InvoiceController(invoices, submits);
    controller.selectedCustomer = m.Person(uuid: personId);
    controller.selectedInvoice = m.Invoice(id: 1,uuid: invoiceId,total: 100)
      ..details = [m.InvoiceDetail(wareUuid: 'ware',qty: 5,price: 100)];
    var callbackRan = false;
    await controller.saveInvoice(() { callbackRan = true; });
    expect(callbackRan, isFalse);
    expect((await db.invoiceDao.getAllInvoice()).single.total, 100);
    expect(await db.invoiceDetailDao.getAllInvoiceDetail(), isEmpty);
    expect(controller.selectedInvoice.uuid, invoiceId);
    await tester.pumpAndSettle();
    Get.closeAllSnackbars();
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox());
    Get.reset();
  });

  test('an invoice without optional color keeps its sale line in reports', () async {
    await db.customStatement(
      "INSERT INTO factory(uuid,name,is_active) VALUES ('factory','factory',1)",
    );
    await db.customStatement(
      "INSERT INTO category(uuid,factory_uuid,name,is_active) VALUES ('category','factory','category',1)",
    );
    await db.customStatement(
      "INSERT INTO ware(uuid,name,category_uuid,unit,is_service,is_active) VALUES ('ware','ware','category','عدد',0,1)",
    );
    await db.customStatement(
      "INSERT INTO invoice(id,uuid,date,customer_uuid,total) VALUES (1,'invoice',0,?,1000)",
      [personId],
    );
    await db.customStatement(
      "INSERT INTO invoice_detail(uuid,invoice_uuid,ware_uuid,row,qty,price) VALUES ('line','invoice','ware',0,10,100)",
    );
    expect(
      (await invoices.allCompleteInvoices()).single.details.single.totalPrice,
      1000,
    );
    expect(
      (await invoices.allCustomerInvoices(personId))
          .single
          .details
          .single
          .color,
      isNull,
    );
  });

  test('weighted warehouse costs freeze on confirmation and shortages remain provisional', () async {
    final now = DateTime.now();
    for (var i = 0; i < 2; i++) {
      await db.customStatement(
        "INSERT INTO submit(uuid,date,is_temp) VALUES (?, ?,0)",
        [
          'purchase-$i',
          now.subtract(Duration(days: 2 - i)).millisecondsSinceEpoch ~/ 1000,
        ],
      );
      await db.customStatement(
        '''INSERT INTO submit_detail
        (uuid,submit_uuid,ware_uuid,ware_house_uuid,ware_house_type,qty,price,costs)
        VALUES (?,?,'ware','warehouse',1,?,?,0)''',
        [
          'purchase-line-$i',
          'purchase-$i',
          i == 0 ? 600 : 400,
          i == 0 ? 100 : 200,
        ],
      );
    }
    final delivery =
        m.Submit(uuid: '00000000-0000-0000-0000-000000000002', date: now)
          ..details = [
            m.SubmitDetail(
              uuid: '00000000-0000-0000-0000-000000000003',
              wareUuid: 'ware',
              wareHouseUuid: 'warehouse',
              wareHouseType: -1,
              qty: 300,
              price: 999,
            ),
          ];
    await submits.priceWarehouseDelivery(delivery);
    expect(delivery.details.single.price, 140);
    expect(delivery.details.single.warehouseCostFinal, isTrue);
    // A later price change must not revalue a cost that was already fixed.
    await db.customStatement(
      "UPDATE submit_detail SET price = 999 WHERE ware_house_type = 1",
    );
    await submits.priceWarehouseDelivery(delivery);
    expect(delivery.details.single.price, 140);
    final shortage = m.Submit(date: now)
      ..details = [
        m.SubmitDetail(
          uuid: '00000000-0000-0000-0000-000000000004',
          wareUuid: 'ware',
          wareHouseUuid: 'warehouse',
          wareHouseType: -1,
          qty: 1300,
          price: 100,
        ),
      ];
    await submits.priceWarehouseDelivery(shortage);
    expect(shortage.details.single.warehouseCostFinal, isFalse);
  });

  test(
    'negative inventory arithmetic does not invent a historic purchase cost',
    () {
      final basis = WarehouseCostBasis()
        ..apply(qty: 600, direction: 1, price: 100)
        ..apply(qty: 1000, direction: -1, price: 100);
      expect(basis.quantity, -400);
      expect(basis.canPrice(1), isFalse);
      basis.apply(qty: 700, direction: 1, price: 200);
      expect(basis.quantity, 300);
      expect(basis.unitCost, 200);
      basis.apply(qty: 100, direction: 1, price: 0);
      expect(basis.canPrice(1), isFalse);
    },
  );

  test(
    'payment failure does not leave an orphan cheque or history event',
    () async {
      await db.customStatement(
        "CREATE TRIGGER reject_payment BEFORE INSERT ON pay BEGIN SELECT RAISE(ABORT,'test failure'); END",
      );
      final payment = m.Pay(
        personUuid: personId,
        payMethod: m.Pay.chequeMethod,
        type: m.Pay.pay,
      )..cheque = m.Cheque(amount: 100, owner: 'person');
      await expectLater(pays.savePayment(payment), throwsA(anything));
      expect(await pays.allPays(), isEmpty);
      expect(await pays.allCheques(), isEmpty);
      expect(
        await db.customSelect('SELECT * FROM cheque_status_history').get(),
        isEmpty,
      );
    },
  );

  test(
    'notes survive saving and an older server payload without notes',
    () async {
      final payment = m.Pay(
        personUuid: personId,
        amount: 100,
        desc: 'transport',
        type: m.Pay.pay,
      );
      final saved = (await pays.savePayment(payment)).single;
      expect((await pays.allPersonPays(personId)).single.desc, 'transport');
      final payload = saved.toJson()..remove('desc');
      await pays.insertPays([m.Pay.fromJson(payload)]);
      expect((await pays.allPersonPays(personId)).single.desc, 'transport');
      saved.desc = '';
      await pays.insertPays([saved]);
      expect((await pays.allPersonPays(personId)).single.desc, '');
    },
  );

  test(
    'cheque status is audited once per change without adding payments',
    () async {
      final cheque = (await pays.insertCheques([
        m.Cheque(amount: 100, owner: 'person'),
      ])).single;
      cheque.status = m.Cheque.returned;
      await pays.insertCheques([cheque]);
      await pays.insertCheques([cheque]);
      final events = await db
          .customSelect('SELECT * FROM cheque_status_history ORDER BY id')
          .get();
      expect(events, hasLength(2));
      expect(
        events.last.read<String>('previous_status'),
        isNot(m.Cheque.returned),
      );
      expect(events.last.read<String>('status'), m.Cheque.returned);
      expect(await pays.allPays(), isEmpty);
      await expectLater(
        db.customStatement('DELETE FROM cheque_status_history'),
        throwsA(anything),
      );
    },
  );

  test(
    'version 20 upgrade adds notes and audit without rewriting documents',
    () async {
      final directory = await Directory.systemTemp.createTemp('khesht-audit-');
      final file = File('${directory.path}/test.sqlite');
      var legacy = AppDatabase.forTesting(NativeDatabase(file));
      try {
        await legacy.customStatement(
          "INSERT INTO person(id,uuid,name,organization,kind) VALUES (1,?,'person',0,0)",
          [personId],
        );
        await legacy.customStatement(
          "INSERT INTO invoice(id,uuid,date,customer_uuid,total) VALUES (1,'invoice',0,?,12345)",
          [personId],
        );
        await legacy.customStatement('ALTER TABLE pay DROP COLUMN desc');
      await legacy.customStatement('ALTER TABLE submit_detail DROP COLUMN warehouse_cost_final');
        await legacy.customStatement('PRAGMA user_version = 20');
        await legacy.close();
        legacy = AppDatabase.forTesting(NativeDatabase(file));
        expect((await legacy.invoiceDao.getAllInvoice()).single.total, 12345);
        final columns = await legacy
            .customSelect('PRAGMA table_info(pay)')
            .get();
        expect(columns.any((c) => c.read<String>('name') == 'desc'), isTrue);
        expect(
          (await legacy.customSelect('PRAGMA user_version').get()).single
              .read<int>('user_version'),
          21,
        );
      } finally {
        await legacy.close();
        await directory.delete(recursive: true);
      }
    },
  );
}

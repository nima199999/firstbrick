import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/invoice_controller.dart';
import 'package:khesht/controllers/main_controller.dart';
import 'package:khesht/controllers/supplier_controller.dart';
import 'package:khesht/controllers/ware_house_controller.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/local/dao/submit_detail_dao.dart';
import 'package:khesht/local/models/submit_detail.dart';
import 'package:khesht/models/person_model.dart' as models;
import 'package:khesht/repositories/invoice_repository.dart';
import 'package:khesht/repositories/pay_repository.dart';
import 'package:khesht/repositories/person_repository.dart';
import 'package:khesht/repositories/submit_repository.dart';
import 'package:khesht/screens/supplier/supplier_list_screen.dart';
import 'package:shamsi_date/shamsi_date.dart';

class _ListController extends GetxController implements SupplierController {
  @override
  final filteredSuppliers = [
    models.Person(uuid: 'supplier', name: 'Supplier A'),
  ];
  @override
  final activeOnly = true.obs;
  @override
  bool get selectMode => false;
  int reportLoads = 0;
  int cardLoads = 0;
  final report = Completer<Map<String, double>>();

  @override
  Future<void> loadSuppliers({bool force = false}) async {}

  @override
  Future<Map<String, Map<String, double>>> annualSupplierAmounts(
    List<models.Person> suppliers,
  ) async {
    cardLoads++;
    return {
      'supplier': {'buy': 100, 'sales': 150, 'profit': 50},
    };
  }

  @override
  Future<Map<String, double>> annualCustomerTotals() {
    reportLoads++;
    return report.future;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Invoices extends GetxController implements InvoiceController {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Warehouse extends GetxController implements WareHouseController {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _CountedDetails extends SubmitDetailDao {
  _CountedDetails(super.db);
  int reads = 0;

  @override
  Future<List<SubmitDetailModel>> getSubmitDetailsForSuppliers(
    List<String> personUuids,
  ) {
    reads++;
    return super.getSubmitDetailsForSuppliers(personUuids);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('supplier cards do not wait for or reload the closed report', (
    tester,
  ) async {
    final controller = _ListController();
    Get.put<SupplierController>(controller);
    Get.put<InvoiceController>(_Invoices());
    Get.put<WareHouseController>(_Warehouse());
    Get.put(MainController());
    addTearDown(Get.reset);

    await tester.pumpWidget(
      const GetMaterialApp(home: Scaffold(body: SupplierListScreen())),
    );
    await tester.pumpAndSettle();
    expect(find.text('Supplier A'), findsOneWidget);
    expect(controller.cardLoads, 1);
    expect(controller.reportLoads, 0);

    await tester.tap(find.text('گزارش تأمین‌کنندگان'));
    await tester.pumpAndSettle();
    expect(controller.reportLoads, 1);
    final loadsAfterReport = controller.cardLoads;
    expect(find.text('Supplier A'), findsOneWidget);
    // A rebuild must reuse the existing card/report futures.
    controller.update();
    await tester.pump();
    expect(controller.cardLoads, loadsAfterReport);
    expect(controller.reportLoads, 1);
    controller.report.complete({'sales': 150, 'purchase': 100, 'profit': 50});
    await tester.pumpAndSettle();
    await tester.tap(find.text('گزارش تأمین‌کنندگان'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('گزارش تأمین‌کنندگان'));
    await tester.pumpAndSettle();
    expect(controller.reportLoads, 1);
    await tester.pumpWidget(const SizedBox());
  });

  test('batch supplier reads preserve purchases, returns and annual profit', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final countedDetails = _CountedDetails(db);
    final submits = SubmitRepository(
      db.submitDao,
      countedDetails,
      db.returnedDao,
      db.messageDao,
      db.wareHouseDao,
    );
    final people = PersonRepository(
      db.personDao,
      db.personRoleDao,
      db.addressDao,
    );
    final invoices = InvoiceRepository(
      db.invoiceDao,
      db.invoiceDetailDao,
      db.personDao,
    );
    final controller = SupplierController(
      people,
      PayRepository(db.payDao, db.chequeDao),
      submits,
      invoices,
    );
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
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
      "INSERT INTO color(uuid,name) VALUES ('color','color')",
    );
    await db.customStatement(
      "INSERT INTO person(id,uuid,name,organization,kind) VALUES (1,'customer','customer',0,0),(2,'a','a',0,0),(3,'b','b',0,0)",
    );
    await db.customStatement(
      "INSERT INTO invoice(id,uuid,date,customer_uuid,total,discount,is_temp) VALUES (1,'invoice',?,'customer',2000,200,0)",
      [now],
    );
    await db.customStatement('''INSERT INTO invoice_detail
      (uuid,invoice_uuid,ware_uuid,color_uuid,row,qty,price,buy_price_snapshot)
      VALUES ('line','invoice','ware','color',1,10,200,100)''');
    await db.customStatement(
      "INSERT INTO submit(uuid,date,invoice_uuid,is_temp) VALUES ('submit',?,'invoice',0)",
      [now],
    );
    await db.customStatement(
      '''INSERT INTO submit_detail
      (uuid,submit_uuid,ware_uuid,color_uuid,supplier_uuid,ware_house_type,qty,price,costs,sync_status)
      VALUES ('a-line','submit','ware','color','a',0,4,100,0,'synced'),
      ('b-line','submit','ware',NULL,'b',0,6,100,0,'synced'),
      ('deleted','submit','ware','color','a',0,100,100,0,'deleted'),
      ('deleted-synced','submit','ware','color','a',0,100,100,0,'deleted_synced')''',
    );
    await db.customStatement(
      '''INSERT INTO returned
      (uuid,customer_uuid,supplier_uuid,submit_details_uuid,ware_uuid,qty,price,type,date,is_temp)
      VALUES ('return','customer','a','a-line','ware',1,100,0,?,0)''',
      [now],
    );

    final bulk = await submits.supplierSubmitDetailsBySupplier([
      'a',
      'b',
      'empty',
    ]);
    expect(countedDetails.reads, 1);
    expect(bulk['empty'], isEmpty);
    expect(await submits.supplierSubmitDetailsBySupplier([]), isEmpty);
    for (final uuid in ['a', 'b']) {
      final individual = await submits.allSupplierSubmitDetails(uuid);
      expect(bulk[uuid]!.map((d) => d.uuid), individual.map((d) => d.uuid));
      expect(
        bulk[uuid]!.map((d) => d.totalPrice),
        individual.map((d) => d.totalPrice),
      );
      expect(
        bulk[uuid]!.map((d) => d.returnedQty),
        individual.map((d) => d.returnedQty),
      );
    }
    expect(bulk['a'], hasLength(1));
    expect(bulk['a']!.single.returnedQty, 1);
    expect(bulk['b']!.single.color, isNull);
    final yearStart = Jalali(Jalali.now().year, 1, 1).toDateTime();
    expect(DateTime.now().isBefore(yearStart), isFalse);
    final amounts = await controller.annualSupplierAmounts([
      models.Person(uuid: 'a'),
      models.Person(uuid: 'b'),
      models.Person(uuid: 'empty'),
    ]);
    expect(amounts['a'], {'buy': 300.0, 'sales': 540.0, 'profit': 240.0});
    expect(amounts['b'], {'buy': 600.0, 'sales': 1080.0, 'profit': 480.0});
    expect(amounts['empty'], {'buy': 0.0, 'sales': 0.0, 'profit': 0.0});

    final full = await invoices.allCompleteInvoices();
    final lightweight = await invoices.allCompleteInvoices(
      includeDeliveryQuantities: false,
    );
    expect(lightweight.single.total, full.single.total);
    expect(lightweight.single.discount, full.single.discount);
    expect(
      lightweight.single.details.single.totalPrice,
      full.single.details.single.totalPrice,
    );
    // A large supplier list still needs one source query per bounded batch,
    // including suppliers with no purchases, rather than one per card.
    countedDetails.reads = 0;
    final many = await submits.supplierSubmitDetailsBySupplier([
      'a',
      'b',
      for (var i = 0; i < 60; i++) 'empty-$i',
    ]);
    expect(many, hasLength(62));
    expect(countedDetails.reads, 1);
    expect(many['a']!.single.returnedQty, 1);
  });
}

import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:khesht/controllers/main_controller.dart';
import 'package:khesht/controllers/invoice_controller.dart';
import 'package:khesht/controllers/person_controller.dart';
import 'package:khesht/controllers/report_controller.dart';
import 'package:khesht/controllers/supplier_controller.dart';
import 'package:khesht/controllers/sync_controller.dart';
import 'package:khesht/controllers/ware_controller.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/models/invoice_detail_model.dart';
import 'package:khesht/models/invoice_model.dart';
import 'package:khesht/models/marketer_document_policy.dart';
import 'package:khesht/models/person_model.dart';
import 'package:khesht/models/pay_model.dart';
import 'package:khesht/models/summary_model.dart';
import 'package:khesht/models/person_role_model.dart';
import 'package:khesht/repositories/app_repository.dart';
import 'package:khesht/repositories/invoice_repository.dart';
import 'package:khesht/repositories/marketer_repository.dart';
import 'package:khesht/repositories/pay_repository.dart';
import 'package:khesht/repositories/person_repository.dart';
import 'package:khesht/repositories/phone_repository.dart';
import 'package:khesht/repositories/submit_repository.dart';
import 'package:khesht/repositories/ware_repository.dart';
import 'package:khesht/screens/marketer/marketer_app_screen.dart';
import 'package:khesht/screens/marketer/marketer_profiles_screen.dart';
import 'package:khesht/services/marketer_catalog_seed.dart';
import 'package:khesht/services/marketer_invoice_sms.dart';
import 'package:khesht/utils/constants.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:shamsi_date/shamsi_date.dart';

class _Fixture {
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  late final people = PersonRepository(
    db.personDao,
    db.personRoleDao,
    db.addressDao,
  );
  late final invoices = InvoiceRepository(
    db.invoiceDao,
    db.invoiceDetailDao,
    db.personDao,
  );
  late final phones = PhoneRepository(db.phoneDao);
  late final pays = PayRepository(db.payDao, db.chequeDao);
  late final submits = SubmitRepository(
    db.submitDao,
    db.submitDetailDao,
    db.returnedDao,
    db.messageDao,
    db.wareHouseDao,
  );
  late final wares = WareRepository(
    db.wareDao,
    db.factoryDao,
    db.categoryDao,
    db.categoryColorDao,
    db.colorDao,
  );
  late final app = AppRepository(
    db.fetchDao,
    db.appLogDao,
    db.summaryDao,
    db.monthlyReportDao,
    db.bankDao,
  );
  late final marketer = MarketerRepository(db, people);
  late final personController = PersonController(
    people,
    phones,
    pays,
    invoices,
    submits,
  );
  late final invoiceController = InvoiceController(invoices, submits);
  late final reports = ReportController(people, pays, invoices, submits, app);

  Future<Person> customer(String name, {bool remote = false}) async {
    final customer = (await people.insertPersons([
      Person(
        name: name,
        marketerUuid: remote ? null : marketer.localUuid,
        syncStatus: remote ? SyncStatus.synced : SyncStatus.pending,
      ),
    ])).single;
    await people.insertPersonRoles([
      PersonRole(personUuid: customer.uuid, role: PersonRole.customer),
    ]);
    return customer;
  }
}

class _TestPaths extends PathProviderPlatform {
  @override
  Future<String?> getApplicationDocumentsPath() async =>
      '${Directory.systemTemp.path}/khesht-marketer-widget-test';
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _Fixture fixture;
  late PathProviderPlatform originalPaths;
  setUp(() {
    Get.testMode = true;
    fixture = _Fixture();
    originalPaths = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _TestPaths();
  });
  tearDown(() async {
    Get.reset();
    await fixture.db.close();
    PathProviderPlatform.instance = originalPaths;
  });

  test('customer statement excludes proformas and their discounts', () async {
    final customer = Person(uuid: 'customer')
      ..pays = [Pay(amount: 0)]
      ..invoices = [
        Invoice(uuid: 'confirmed')
          ..details = [InvoiceDetail(qty: 1, price: 360537600)],
        Invoice(uuid: 'proforma', isTemp: true, discount: 500)
          ..details = [InvoiceDetail(qty: 110, price: 3900000)],
        Invoice(uuid: 'deleted', syncStatus: SyncStatus.deleted)
          ..details = [InvoiceDetail(qty: 1, price: 123)],
      ];
    final rows = await fixture.personController.createReport(customer);
    expect(
      rows.fold<int>(0, (sum, row) => sum + row.debt - row.credit),
      360537600,
    );
    expect(rows.where((row) => row.unitPrice == 3900000), isEmpty);
  });

  test('report nets both signs within the correct account role', () async {
    Future<void> add(
      String uuid,
      String name,
      int remain,
      List<String> roles, {
      bool deletedRole = false,
    }) async {
      uuid = uuid.padRight(36, '0');
      await fixture.people.insertPersons([Person(uuid: uuid, name: name)]);
      await fixture.people.insertPersonRoles([
        for (final role in roles)
          PersonRole(
            personUuid: uuid,
            role: role,
            syncStatus: deletedRole ? SyncStatus.deleted : SyncStatus.pending,
          ),
      ]);
      await fixture.app.insertSummary([
        Summary(personUuid: uuid, remain: remain),
      ]);
    }

    await add('c1', 'customer debtor', 100, [PersonRole.customer]);
    await add('c2', 'customer creditor', -20, [PersonRole.customer]);
    await add('s1', 'supplier creditor', -300, [PersonRole.supplier]);
    await add('s2', 'supplier advance', 120, [PersonRole.supplier]);
    await add('both', 'dual role', -50, [
      PersonRole.customer,
      PersonRole.supplier,
    ]);
    await add('removed', 'deleted role', 1000, [
      PersonRole.customer,
    ], deletedRole: true);
    await add('warehouse', 'انبار آزمایشی', 1000, [PersonRole.customer]);

    await fixture.reports.loadSummery(validateUndelivered: false);
    expect(fixture.reports.sumCredits, 80);
    expect(fixture.reports.sumDebts, 230);
    expect(fixture.reports.totalRemain, -150);
    await fixture.reports.creditDebts(false);
    expect(fixture.reports.allCreditDebts.map((s) => s.personUuid).toSet(), {
      'c1'.padRight(36, '0'),
      'c2'.padRight(36, '0'),
    });
    expect(
      fixture.reports.allCreditDebts.fold<int>(0, (sum, s) => sum + s.remain),
      80,
    );
    await fixture.reports.creditDebts(true);
    expect(fixture.reports.allCreditDebts.map((s) => s.personUuid).toSet(), {
      's1'.padRight(36, '0'),
      's2'.padRight(36, '0'),
      'both'.padRight(36, '0'),
    });
    expect(
      fixture.reports.allCreditDebts.fold<int>(0, (sum, s) => sum - s.remain),
      230,
    );
  });

  test('report nets supplier with matching customer account', () async {
    final supplierUuid = 'supplier-moradi'.padRight(36, '0');
    final customerUuid = 'customer-moradi'.padRight(36, '0');
    const phone = '09120000000';
    await fixture.people.insertPersons([
      Person(uuid: supplierUuid, name: 'مرادی', phone: phone),
      Person(uuid: customerUuid, name: 'مرادی مشتری', phone: phone),
    ]);
    await fixture.people.insertPersonRoles([
      PersonRole(personUuid: supplierUuid, role: PersonRole.supplier),
      PersonRole(personUuid: customerUuid, role: PersonRole.customer),
    ]);
    await fixture.app.insertSummary([
      Summary(personUuid: supplierUuid, remain: -557000000),
      Summary(personUuid: customerUuid, remain: 557000000),
    ]);

    await fixture.reports.loadSummery(validateUndelivered: false);
    expect(fixture.reports.sumDebts, 0);
    expect(fixture.reports.sumCredits, 0);
    await fixture.reports.creditDebts(true);
    expect(
      fixture.reports.allCreditDebts.map((summary) => summary.personUuid),
      isEmpty,
    );
  });

  test(
    'only own customers are loaded; original app customer is excluded',
    () async {
      await fixture.marketer.initializeSettings();
      await fixture.marketer.initializeLocalIdentity();
      final own = await fixture.customer('Own customer');
      await fixture.customer('Main app customer', remote: true);
      await fixture.personController.loadCustomers(
        force: true,
        includeActivityPriorities: false,
        marketerUuid: fixture.marketer.localUuid,
      );
      expect(fixture.personController.person.map((person) => person.uuid), [
        own.uuid,
      ]);
      expect(
        (await fixture.people.getAllPeopleByRole(PersonRole.customer)).length,
        2,
      );
      final secondLaunch = MarketerRepository(fixture.db, fixture.people);
      await secondLaunch.initializeLocalIdentity();
      expect(secondLaunch.localUuid, fixture.marketer.localUuid);
    },
  );

  test('deactivation persists and blocks both document types without deleting history', () async {
    await fixture.marketer.initializeLocalIdentity();
    final identity = fixture.marketer.localIdentity!;
    identity.marketerDocumentMode = MarketerDocumentPolicy.both.value;
    await fixture.marketer.saveMarketer(identity);
    final customer = await fixture.customer('Existing customer');
    final invoice = (await fixture.invoices.insertInvoices([
      Invoice(
        marketerUuid: identity.uuid,
        customerUuid: customer.uuid!,
        total: 123456,
      ),
    ])).single;
    expect(fixture.marketer.canSave(invoice), isTrue);
    await fixture.marketer.setMarketerActive(identity, false);
    expect(fixture.marketer.canSave(invoice), isFalse);
    expect(
      fixture.marketer.canSave(
        Invoice(marketerUuid: identity.uuid, isTemp: true),
      ),
      isFalse,
    );
    expect((await fixture.marketer.allMarketers()).single.isActive, isFalse);
    expect(
      (await fixture.marketer.invoicesFor(identity.uuid!)).single.total,
      123456,
    );
    expect(
      (await fixture.people.getAllPeopleByRole(PersonRole.customer))
          .single
          .uuid,
      customer.uuid,
    );
    final reopened = MarketerRepository(fixture.db, fixture.people);
    await reopened.initializeLocalIdentity();
    expect(reopened.isActive, isFalse);
    expect(reopened.policy, MarketerDocumentPolicy.both);
    await reopened.setMarketerActive(reopened.localIdentity!, true);
    expect(reopened.canSave(invoice), isTrue);
    expect(
      reopened.canSave(Invoice(marketerUuid: identity.uuid, isTemp: true)),
      isTrue,
    );
  });

  testWidgets(
    'main app can deactivate and reactivate a marketer from the profile',
    (tester) async {
      await tester.runAsync(() => fixture.marketer.initializeLocalIdentity());
      Get.put(fixture.marketer);
      await tester.pumpWidget(
        GetMaterialApp(
          home: MarketerProfileScreen(
            marketer: fixture.marketer.localIdentity!,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('بازاریاب فعال'), findsOneWidget);
      await tester.tap(find.byType(Switch));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pumpAndSettle();
      expect(find.text('غیرفعال'), findsOneWidget);
      expect(
        (await tester.runAsync(() => fixture.marketer.allMarketers()))!
            .single
            .isActive,
        isFalse,
      );
      await tester.tap(find.byType(Switch));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pumpAndSettle();
      expect(find.text('فعال'), findsOneWidget);
      expect(fixture.marketer.isActive, isTrue);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    },
  );

  test('proforma permission and monthly reports exclude proformas and other marketers', () async {
    await seedMarketerCatalog(fixture.db);
    await fixture.marketer.initializeLocalIdentity();
    final customer = await fixture.customer('Customer');
    fixture.marketer.localIdentity!.marketerDocumentMode =
        MarketerDocumentPolicy.proforma.value;
    expect(
      fixture.marketer.canSave(
        Invoice(marketerUuid: fixture.marketer.localUuid),
      ),
      isFalse,
    );
    expect(
      fixture.marketer.canSave(
        Invoice(marketerUuid: fixture.marketer.localUuid, isTemp: true),
      ),
      isTrue,
    );
    expect(
      fixture.marketer.canSave(
        Invoice(marketerUuid: 'another-marketer', isTemp: true),
      ),
      isFalse,
    );
    final ware = (await fixture.wares.allWares()).first;
    ware.buyPrice = 50000;
    await fixture.wares.insertWares([ware]);
    final color = (await fixture.db.colorDao.getAllColor()).first;
    final normal = Invoice(
      customerUuid: customer.uuid!,
      marketerUuid: fixture.marketer.localUuid,
      total: 300000,
    );
    final proforma = Invoice(
      customerUuid: customer.uuid!,
      marketerUuid: fixture.marketer.localUuid,
      total: 900000,
      isTemp: true,
    );
    final other = Invoice(
      customerUuid: customer.uuid!,
      marketerUuid: 'another-marketer',
      total: 900000,
    );
    final stored = await fixture.invoices.insertInvoices([
      normal,
      proforma,
      other,
    ]);
    for (var index = 0; index < stored.length; index++) {
      await fixture.invoices.insertInvoiceDetails([
        InvoiceDetail(
          invoiceUuid: stored[index].uuid!,
          wareUuid: ware.uuid!,
          colorUuid: color.uuid,
          qty: 2,
          price: index == 0 ? 150000 : 450000,
        ),
      ]);
    }
    final date = Jalali.fromDateTime(DateTime.now());
    final report = await fixture.reports.monthlySnapshot(
      date.year,
      date.month,
      date.day,
      marketerUuid: fixture.marketer.localUuid,
    );
    expect(report.sellCount, 1);
    expect(report.totalSell, 300000);
    expect(report.benefit, 200000);
    expect(proforma.payAble, 0);
    final sync = SyncController(
      fixture.app,
      fixture.people,
      fixture.invoices,
      fixture.submits,
      fixture.phones,
      fixture.wares,
      fixture.pays,
    );
    Get.put(fixture.personController);
    await sync.calculateSummary(customer.uuid!);
    final summary = (await fixture.app.allSummaries()).single;
    expect(
      summary.sellCount,
      2,
    ); // Includes the other real invoice, never the proforma.
    expect(summary.totalSell, 1200000);
  });

  test(
    'price date changes only with price and the saved invoice keeps its price',
    () async {
      await seedMarketerCatalog(fixture.db);
      final ware = (await fixture.wares.allWares()).first;
      ware.salePrice = 543210;
      ware.syncStatus = SyncStatus.pending;
      await fixture.wares.insertWares([ware]);
      final date = ware.salePriceUpdatedAt;
      expect(date, isNotNull);
      ware.name = '${ware.name} updated';
      await fixture.wares.insertWares([ware]);
      final loaded = (await fixture.wares.allWares()).firstWhere(
        (item) => item.uuid == ware.uuid,
      );
      expect(
        loaded.salePriceUpdatedAt!.millisecondsSinceEpoch ~/ 1000,
        date!.millisecondsSinceEpoch ~/ 1000,
      );
      await seedMarketerCatalog(fixture.db);
      expect(
        (await fixture.wares.allWares())
            .firstWhere((item) => item.uuid == ware.uuid)
            .salePrice,
        543210,
      );
    },
  );

  test(
    'main SMS setting persists and the same message is sent to two recipients',
    () async {
      await fixture.marketer.initializeSettings();
      await fixture.marketer.initializeLocalIdentity();
      await fixture.marketer.setMainSmsPhone('09120000000');
      expect(
        (await fixture.marketer.allMarketers()).single.marketerSmsCopyPhone,
        '09120000000',
      );
      final reopened = MarketerRepository(fixture.db, fixture.people);
      await reopened.initializeSettings();
      expect(reopened.mainSmsPhone, '09120000000');
      final sent = <String, String>{};
      final result = await MarketerInvoiceSms.sendCopies(
        customerPhone: '09121111111',
        mainPhone: reopened.mainSmsPhone,
        text: 'Invoice summary',
        sender: ({required number, required message}) async {
          sent[number] = message;
          return true;
        },
      );
      expect(result.values.every((value) => value), isTrue);
      expect(sent.keys.toSet(), {'09121111111', '09120000000'});
      expect(sent.values.toSet(), {'Invoice summary'});
    },
  );

  testWidgets(
    'home starts with customer registration then profile then invoice',
    (tester) async {
      await tester.runAsync(() async {
        await fixture.marketer.initializeSettings();
        await fixture.marketer.initializeLocalIdentity();
      });
      Get.put(fixture.marketer);
      Get.put(fixture.personController);
      Get.put(fixture.invoiceController);
      Get.put(WareController(fixture.wares));
      Get.put(
        SupplierController(
          fixture.people,
          fixture.pays,
          fixture.submits,
          fixture.invoices,
        ),
      );
      final navigation = Get.put(MainController());
      await tester.pumpWidget(const GetMaterialApp(home: MarketerAppScreen()));
      await tester.pumpAndSettle();
      expect(find.text('مشتری جدید'), findsOneWidget);
      expect(find.text('فاکتور جدید'), findsNothing);
      expect(find.text('کالاها'), findsNothing);
      await tester.tap(find.text('مشتری جدید'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).first, 'Test customer');
      await tester.tap(find.text('ثبت مشتری'));
      await tester.pumpAndSettle();
      expect(find.text('شماره تماس مشتری را وارد کنید.'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField).last, '+989121111111');
      await tester.tap(find.text('ثبت مشتری'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pumpAndSettle();
      expect(navigation.selectedScreen.value, ScreenNames.customer);
      expect(find.text('ثبت فاکتور جدید'), findsOneWidget);
      expect(
        fixture.invoiceController.selectedCustomer.marketerUuid,
        fixture.marketer.localUuid,
      );
      await tester.tap(find.text('ثبت فاکتور جدید'));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pumpAndSettle();
      expect(navigation.selectedScreen.value, ScreenNames.invoice);
      expect(find.text('افزودن آدرس'), findsOneWidget);
      expect(find.text('افزودن کالا به فاکتور'), findsOneWidget);
      expect(
        fixture.invoiceController.selectedInvoice.marketerUuid,
        fixture.marketer.localUuid,
      );
      await tester.runAsync(
        () => fixture.marketer.setMarketerActive(
          fixture.marketer.localIdentity!,
          false,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('حساب بازاریاب غیرفعال است'), findsOneWidget);
      expect(find.text('افزودن کالا به فاکتور'), findsNothing);
      expect(find.text('ثبت فاکتور'), findsNothing);
      await tester.runAsync(
        () => fixture.marketer.setMarketerActive(
          fixture.marketer.localIdentity!,
          true,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('افزودن کالا به فاکتور'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    },
  );
}

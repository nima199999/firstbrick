import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/pay_controller.dart';
import 'package:khesht/controllers/person_controller.dart';
import 'package:khesht/controllers/supplier_controller.dart';
import 'package:khesht/controllers/sync_controller.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/models/cheque_model.dart' as models;
import 'package:khesht/models/invoice_detail_model.dart' as models;
import 'package:khesht/models/invoice_model.dart' as models;
import 'package:khesht/models/pay_model.dart' as models;
import 'package:khesht/models/person_model.dart' as models;
import 'package:khesht/models/returned_model.dart' as models;
import 'package:khesht/models/submit_detail_model.dart' as models;
import 'package:khesht/models/submit_model.dart' as models;
import 'package:khesht/repositories/app_repository.dart';
import 'package:khesht/repositories/invoice_repository.dart';
import 'package:khesht/repositories/pay_repository.dart';
import 'package:khesht/repositories/person_repository.dart';
import 'package:khesht/repositories/phone_repository.dart';
import 'package:khesht/repositories/submit_repository.dart';
import 'package:khesht/repositories/ware_repository.dart';
import 'package:khesht/utils/sync_status.dart';

const supplierUuid = '00000000-0000-0000-0000-000000000001';
const customerUuid = '00000000-0000-0000-0000-000000000002';
const paymentUuid = '00000000-0000-0000-0000-000000000003';
const discountUuid = '00000000-0000-0000-0000-000000000004';
const deletedDiscountUuid = '00000000-0000-0000-0000-000000000005';

class _Invoices extends Fake implements InvoiceRepository {
  @override
  Future<List<models.Invoice>> allCustomerInvoices(String uuid) async =>
      uuid == customerUuid
      ? [
          models.Invoice(uuid: 'invoice')
            ..details = [models.InvoiceDetail(qty: 1, price: 10000)],
        ]
      : [];
}

class _Submits extends Fake implements SubmitRepository {
  @override
  Future<List<models.SubmitDetail>> allSupplierSubmitDetails(
    String uuid,
  ) async => uuid == supplierUuid
      ? [
          models.SubmitDetail(qty: 1, price: 3490401300)
            ..submit = models.Submit(isTemp: false),
        ]
      : [];

  @override
  Future<List<models.Returned>> allReturneds() async => [];

  @override
  Future<List<models.Submit>> invoiceSubmits(String uuid) async => [];
}

class _Phones extends Fake implements PhoneRepository {}

class _Wares extends Fake implements WareRepository {}

class _QuietPeople extends PersonController {
  _QuietPeople(
    super.people,
    super.phones,
    super.pays,
    super.invoices,
    super.submits,
  );
  @override
  void onInit() {}
}

class _QuietSync extends SyncController {
  _QuietSync(
    super.app,
    super.people,
    super.invoices,
    super.submits,
    super.phones,
    super.wares,
    super.pays,
  );
  @override
  void onInit() {}
  @override
  Future<int> customerDiscountFor(String uuid) async => 0;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;
  late PayRepository pays;
  late PersonRepository people;
  late SupplierController suppliers;
  late _QuietSync sync;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    pays = PayRepository(db.payDao, db.chequeDao);
    people = PersonRepository(db.personDao, db.personRoleDao, db.addressDao);
    final invoices = _Invoices();
    final submits = _Submits();
    final phones = _Phones();
    final app = AppRepository(
      db.fetchDao,
      db.appLogDao,
      db.summaryDao,
      db.monthlyReportDao,
      db.bankDao,
    );
    Get.put<PersonController>(
      _QuietPeople(people, phones, pays, invoices, submits),
    );
    sync = _QuietSync(app, people, invoices, submits, phones, _Wares(), pays);
    Get.put<SyncController>(sync);
    suppliers = SupplierController(people, pays, submits, invoices);
    await db.personDao.insertPersons([
      models.Person.toCompanion(
        models.Person(id: 1, uuid: supplierUuid, name: 'supplier'),
      ),
      models.Person.toCompanion(
        models.Person(id: 2, uuid: customerUuid, name: 'customer'),
      ),
    ]);
    await db.customStatement(
      "INSERT INTO person_role(uuid,person_uuid,role) VALUES ('supplier-role',?,'supplier'),('customer-role',?,'customer')",
      [supplierUuid, customerUuid],
    );
    await pays.insertPays([
      models.Pay(
        uuid: paymentUuid,
        personUuid: supplierUuid,
        amount: 3482201500,
        type: models.Pay.pay,
      ),
    ]);
  });

  tearDown(() async {
    suppliers.onClose();
    Get.reset();
    await db.close();
  });

  test(
    'statement includes customer payments and discounts only in combined mode',
    () {
      final supplier = models.Person(uuid: supplierUuid)
        ..submits = [
          models.SubmitDetail(qty: 1, price: 1000)
            ..submit = models.Submit(isTemp: false),
        ]
        ..pays = [models.Pay(amount: 200, type: models.Pay.pay)];
      final detail = models.InvoiceDetail(qty: 1, price: 500);
      final invoice = models.Invoice(uuid: 'invoice', discount: 50);
      suppliers.linkedCustomer = models.Person(uuid: customerUuid)
        ..pays = [models.Pay(amount: 100, type: models.Pay.receive)];
      suppliers.linkedCustomerPurchases.add((invoice: invoice, detail: detail));
      suppliers.linkedCustomerPurchases.add((
        invoice: models.Invoice(uuid: 'proforma', isTemp: true, discount: 20),
        detail: models.InvoiceDetail(qty: 1, price: 429000000),
      ));
      int balance(bool combined) => suppliers
          .createSupplierStatement(
            supplier,
            includeLinkedCustomer: combined,
            fullHistory: true,
          )
          .fold(0, (sum, row) => sum + row.debt - row.credit);
      expect(balance(false), -800);
      expect(balance(true), -450);
    },
  );

  test(
    'returned supplier cheque cancels its original payment in statement',
    () {
      final payment = models.Pay(amount: 250, type: models.Pay.pay)
        ..cheque = models.Cheque(status: models.Cheque.returned);
      final supplier = models.Person(uuid: supplierUuid)..pays = [payment];
      final rows = suppliers.createSupplierStatement(
        supplier,
        fullHistory: true,
      );
      expect(rows, hasLength(2));
      expect(rows.fold<int>(0, (sum, row) => sum + row.debt - row.credit), 0);
    },
  );

  test('existing discount settles stored and displayed supplier balances without duplication', () async {
    await pays.insertPays([
      models.Pay(
        uuid: discountUuid,
        personUuid: supplierUuid,
        amount: 8199800,
        type: models.Pay.discount,
        payMethod: models.Pay.discountMethod,
      ),
      models.Pay(
        uuid: deletedDiscountUuid,
        personUuid: supplierUuid,
        amount: 16399600,
        type: models.Pay.discount,
        payMethod: models.Pay.discountMethod,
        syncStatus: SyncStatus.deleted,
      ),
    ]);
    await sync.calculateSummary(supplierUuid);
    final supplier = (await people.personProfile(supplierUuid))!;
    expect(supplier.summary.remain, -16399600);
    var headerRefreshes = 0;
    suppliers.addListenerId(supplierUuid, () => headerRefreshes++);
    await suppliers.selectSupplier(supplier);
    expect(suppliers.selectedSupplier.summary.remain, 0);
    expect((await people.personProfile(supplierUuid))!.summary.remain, 0);
    expect(headerRefreshes, 1);
    expect(suppliers.monthRemains.values.last, 0);
    final records = await pays.allPersonPays(supplierUuid);
    expect(records.length, 3);
    expect(
      records.singleWhere((p) => p.uuid == discountUuid).type,
      models.Pay.pay,
    );
    expect(
      records.singleWhere((p) => p.uuid == deletedDiscountUuid).syncStatus,
      SyncStatus.deleted,
    );
    await suppliers.selectSupplier(suppliers.selectedSupplier);
    expect(suppliers.selectedSupplier.summary.remain, 0);
    expect((await pays.allPersonPays(supplierUuid)).length, 3);
  });

  test('new supplier discount survives sync while customer discount retains its direction', () async {
    final controller = PayController(pays);
    final supplier = (await people.personProfile(supplierUuid))!;
    expect(await controller.saveSupplierDiscount(supplier, 8199800), isTrue);
    expect((await people.personProfile(supplierUuid))!.summary.remain, 0);
    final discount = (await pays.allPersonPays(supplierUuid))
        .singleWhere((p) => p.isDiscount);
    final roundTrip = models.Pay.fromJson(discount.toJson());
    expect(roundTrip.type, models.Pay.pay);
    expect(roundTrip.isDiscount, isTrue);
    await pays.insertPays([roundTrip]);
    await suppliers.selectSupplier(supplier);
    expect(suppliers.selectedSupplier.summary.remain, 0);

    final customer = (await people.personProfile(customerUuid))!;
    expect(await controller.saveCustomerDiscount(customer, 5000), isTrue);
    expect(await pays.correctSupplierDiscounts(customerUuid), 0);
    await sync.calculateSummary(customerUuid);
    expect((await people.personProfile(customerUuid))!.summary.remain, 5000);
    expect(
      (await pays.allPersonPays(customerUuid)).single.type,
      models.Pay.discount,
    );
  });

  test('cheque save keeps the amount entered in the cheque form', () async {
    final controller = PayController(pays);
    final supplier = (await people.personProfile(supplierUuid))!;
    final cheque = models.Cheque(amount: 125000);
    controller.selectedPay.value = models.Pay(
      personUuid: supplierUuid,
      payMethod: models.Pay.chequeMethod,
      amount: 999999,
      type: models.Pay.pay,
    )..cheque = cheque;

    expect(await controller.savePay(supplier), isTrue);
    final saved = (await pays.allPersonPays(supplierUuid))
        .lastWhere((pay) => pay.payMethod == models.Pay.chequeMethod);
    expect(saved.amount, 125000);
    expect(saved.cheque?.amount, 125000);
  });
}

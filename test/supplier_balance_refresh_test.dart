import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/supplier_controller.dart';
import 'package:khesht/controllers/sync_controller.dart';
import 'package:khesht/models/person_model.dart';
import 'package:khesht/models/summary_model.dart';
import 'package:khesht/models/invoice_model.dart';
import 'package:khesht/models/returned_model.dart';
import 'package:khesht/models/submit_detail_model.dart';
import 'package:khesht/models/submit_model.dart';
import 'package:khesht/models/pay_model.dart';
import 'package:khesht/repositories/app_repository.dart';
import 'package:khesht/repositories/person_repository.dart';
import 'package:khesht/repositories/invoice_repository.dart';
import 'package:khesht/repositories/submit_repository.dart';
import 'package:khesht/repositories/pay_repository.dart';
import 'package:khesht/repositories/phone_repository.dart';
import 'package:khesht/repositories/ware_repository.dart';

class _People extends Fake implements PersonRepository {}
class _Phones extends Fake implements PhoneRepository {}
class _Wares extends Fake implements WareRepository {}
class _Invoices extends Fake implements InvoiceRepository {
  @override
  Future<List<Invoice>> allCustomerInvoices(String uuid) async => [];
}
class _Submits extends Fake implements SubmitRepository {
  @override
  Future<List<Returned>> allReturneds() async => [];
  @override
  Future<List<SubmitDetail>> allSupplierSubmitDetails(String uuid) async => [
    SubmitDetail(qty: 1, price: 1000)..submit = Submit(isTemp: false),
  ];
}
class _Pays extends Fake implements PayRepository {
  @override
  Future<List<Pay>> allPersonPays(String uuid) async => [];
}
class _App extends Fake implements AppRepository {
  final saving = Completer<void>();
  final release = Completer<void>();
  bool fail = false;
  @override
  Future<List<Summary>> insertSummary(List<Summary> summaries) async {
    saving.complete();
    await release.future;
    if (fail) throw StateError('save failed');
    return summaries;
  }
}
class _Suppliers extends SupplierController {
  _Suppliers(super.people, super.pays, super.submits, super.invoices);
  @override
  void onInit() {}
}
class _Sync extends SyncController {
  _Sync(super.app, super.people, super.invoices, super.submits,
      super.phones, super.wares, super.pays);
  @override
  void onInit() {}
  @override
  Future<int> customerDiscountFor(String uuid) async => 0;
}
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final background in [false, true]) {
    test('saved summary refreshes detached card and profile, background=$background', () async {
      final people = _People();
      final pays = _Pays();
      final submits = _Submits();
      final invoices = _Invoices();
      final app = _App();
      final controller = _Suppliers(people, pays, submits, invoices);
      Get.put<SupplierController>(controller);
      final sync = _Sync(app, people, invoices, submits, _Phones(), _Wares(), pays);
      addTearDown(() { sync.onClose(); Get.reset(); });
      final card = Person(uuid: 'supplier', name: 'Target');
      final other = Person(uuid: 'other', name: 'Other');
      other.summary.remain = -500;
      controller.person.addAll([card, other]);
      controller.selectedSupplier.uuid = 'supplier';
      controller.filterSuppliers('Target');
      expect(identical(card, controller.selectedSupplier), isFalse);
      final calculation = background
          ? sync.updatePeopleSummary(['supplier'])
          : sync.calculateSummary('supplier');
      await app.saving.future;
      expect(card.summary.remain, 0);
      app.release.complete();
      await calculation;
      expect(card.summary.remain, -1000);
      expect(controller.selectedSupplier.summary.remain, -1000);
      expect(controller.filteredSuppliers, [card]);
      expect(other.summary.remain, -500);
      expect(controller.person.first, card);
    });
  }
  test('failed persistence does not publish a new supplier balance', () async {
    final people = _People(); final pays = _Pays();
    final submits = _Submits(); final invoices = _Invoices();
    final app = _App()..fail = true;
    final controller = _Suppliers(people, pays, submits, invoices);
    Get.put<SupplierController>(controller);
    final sync = _Sync(app, people, invoices, submits, _Phones(), _Wares(), pays);
    addTearDown(() { sync.onClose(); Get.reset(); });
    final card = Person(uuid: 'supplier');
    controller.person.add(card);
    final calculation = sync.calculateSummary('supplier');
    final failure = expectLater(calculation, throwsStateError);
    await app.saving.future;
    app.release.complete();
    await failure;
    expect(card.summary.remain, 0);
  });
}

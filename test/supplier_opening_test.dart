import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/main_controller.dart';
import 'package:khesht/controllers/supplier_controller.dart';
import 'package:khesht/controllers/sync_controller.dart';
import 'package:khesht/controllers/invoice_controller.dart';
import 'package:khesht/controllers/ware_house_controller.dart';
import 'package:khesht/models/person_model.dart' as m;
import 'package:khesht/models/pay_model.dart' as m;
import 'package:khesht/models/returned_model.dart' as m;
import 'package:khesht/models/submit_detail_model.dart' as m;
import 'package:khesht/repositories/person_repository.dart';
import 'package:khesht/repositories/pay_repository.dart';
import 'package:khesht/repositories/submit_repository.dart';
import 'package:khesht/repositories/invoice_repository.dart';
import 'package:khesht/screens/supplier/supplier_list_screen.dart';
import 'package:khesht/ui/widgets/supplier_opening_view.dart';
import 'package:khesht/utils/constants.dart';

class _People extends Fake implements PersonRepository {
  bool? addressesRequested;
  @override
  Future<m.Person?> personProfile(String uuid) async => m.Person(uuid: uuid);
  @override
  Future<List<m.Person>> getAllPeopleByRole(
    String role, {
    bool includePhones = true,
    bool includeAddresses = true,
    bool includeLatestAddresses = true,
    bool includeLatestInvoiceType = false,
  }) async {
    addressesRequested =
        includeAddresses || includeLatestAddresses || includePhones;
    return [];
  }
}

class _Pays extends Fake implements PayRepository {
  @override
  Future<int> correctSupplierDiscounts(
    String uuid, {
    String targetType = 'PAY',
  }) async => 0;
  @override
  Future<List<m.Pay>> allPersonPays(String uuid) async => [];
}

class _Submits extends Fake implements SubmitRepository {
  final reads = <String>[];
  final gates = <String, Completer<List<m.SubmitDetail>>>{};
  int returnReads = 0;
  @override
  Future<List<m.SubmitDetail>> allSupplierSubmitDetails(String uuid) {
    reads.add(uuid);
    return gates.putIfAbsent(uuid, Completer<List<m.SubmitDetail>>.new).future;
  }

  @override
  Future<List<m.Returned>> allReturneds() async {
    returnReads++;
    return [];
  }
}

class _Invoices extends Fake implements InvoiceRepository {}

class _Sync extends GetxController implements SyncController {
  @override
  Future<void> calculateSummary(
    String uuid, {
    List<m.Returned>? preloadedReturns,
  }) async {}
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _List extends GetxController implements SupplierController {
  final gate = Completer<void>();
  int taps = 0;
  @override
  final activeOnly = true.obs;
  @override
  final filteredSuppliers = [m.Person(uuid: 'a', name: 'Supplier A')];
  @override
  bool get selectMode => false;
  @override
  Future<void> loadSuppliers({bool force = false}) async {}
  @override
  Future<void> selectSupplier(m.Person supplier) {
    taps++;
    return gate.future;
  }

  @override
  Future<Map<String, Map<String, double>>> annualSupplierAmounts(
    List<m.Person> people,
  ) async => {};
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _InvoiceController extends GetxController implements InvoiceController {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Warehouse extends GetxController implements WareHouseController {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(Get.reset);
  testWidgets('card opens the page before account loading completes', (
    tester,
  ) async {
    final list = Get.put<SupplierController>(_List()) as _List;
    Get.put<InvoiceController>(_InvoiceController());
    Get.put<WareHouseController>(_Warehouse());
    final main = Get.put(MainController())..changePage(ScreenNames.suppliers);
    await tester.pumpWidget(
      const GetMaterialApp(home: Scaffold(body: SupplierListScreen())),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Supplier A'));
    expect(main.selectedScreen.value, ScreenNames.supplier);
    expect(list.gate.isCompleted, false);
    expect(list.taps, 1);
    list.gate.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('account content waits for success and failed loads can retry', (
    tester,
  ) async {
    final first = Completer<void>();
    final retry = Completer<void>();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SupplierOpeningView(
            loading: first.future,
            onRetry: () => retry.future,
            builder: (_) => const Text('Account actions'),
          ),
        ),
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Account actions'), findsNothing);
    first.completeError(StateError('test failure'));
    await tester.pumpAndSettle();
    expect(find.text('تلاش دوباره'), findsOneWidget);
    expect(find.text('Account actions'), findsNothing);
    await tester.tap(find.text('تلاش دوباره'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    retry.complete();
    await tester.pumpAndSettle();
    expect(find.text('Account actions'), findsOneWidget);
  });

  test(
    'duplicate taps share loading; different accounts load in order',
    () async {
      Get.put<SyncController>(_Sync());
      final people = _People();
      final submits = _Submits();
      final cont = SupplierController(people, _Pays(), submits, _Invoices());
      final a = m.Person(uuid: 'a', name: 'A');
      final b = m.Person(uuid: 'b', name: 'B');
      final first = cont.selectSupplier(a);
      expect(identical(first, cont.selectSupplier(a)), true);
      final second = cont.selectSupplier(b);
      expect(cont.supplierDetailsReady, false);
      await Future<void>.delayed(Duration.zero);
      expect(submits.reads, ['a']);
      submits.gates['a']!.complete([]);
      await first;
      await Future<void>.delayed(Duration.zero);
      expect(submits.reads, ['a', 'b']);
      expect(cont.supplierDetailsReady, false);
      submits.gates['b']!.complete([]);
      await second;
      expect(cont.selectedSupplier.uuid, 'b');
      expect(cont.supplierDetailsReady, true);
    },
  );

  test(
    'unmatched phone skips returns and unnecessary customer addresses',
    () async {
      Get.put<SyncController>(_Sync());
      final people = _People();
      final submits = _Submits();
      final cont = SupplierController(people, _Pays(), submits, _Invoices());
      final loaded = cont.selectSupplier(
        m.Person(uuid: 'a', phone: '09121234567'),
      );
      await Future<void>.delayed(Duration.zero);
      submits.gates['a']!.complete([]);
      await loaded;
      expect(people.addressesRequested, false);
      expect(submits.returnReads, 0);
    },
  );

  test('a failed account stays unavailable until a successful retry', () async {
    Get.put<SyncController>(_Sync());
    final submits = _Submits();
    final cont = SupplierController(_People(), _Pays(), submits, _Invoices());
    final person = m.Person(uuid: 'a');
    final failed = expectLater(cont.selectSupplier(person), throwsStateError);
    await Future<void>.delayed(Duration.zero);
    submits.gates['a']!.completeError(StateError('test failure'));
    await failed;
    expect(cont.supplierDetailsReady, false);
    submits.gates.remove('a');
    final retried = cont.selectSupplier(person);
    await Future<void>.delayed(Duration.zero);
    submits.gates['a']!.complete([]);
    await retried;
    expect(cont.supplierDetailsReady, true);
  });
}

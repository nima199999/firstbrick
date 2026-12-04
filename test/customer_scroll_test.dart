import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/invoice_controller.dart';
import 'package:khesht/controllers/main_controller.dart';
import 'package:khesht/controllers/person_controller.dart';
import 'package:khesht/controllers/report_controller.dart';
import 'package:khesht/controllers/sync_controller.dart';
import 'package:khesht/models/daily_sales_summary.dart';
import 'package:khesht/models/person_model.dart';
import 'package:khesht/screens/customer/customer_list_screen.dart';
import 'package:khesht/ui/items/customer_list_item.dart';
import 'package:khesht/utils/getx_id.dart';
import 'package:khesht/utils/search_history.dart';

class _People extends GetxController implements PersonController {
  @override
  final unknownIncomingCallPending = false.obs;
  @override
  final incomingCallRevealVersion = 0.obs;
  @override
  final searchQuery = ''.obs;
  @override
  final waitDbBackup = false.obs;
  @override
  final filteredPersons = List.generate(
    30,
    (index) => Person(uuid: 'customer-$index', name: 'Customer $index'),
  );
  @override
  double get customersScrollOffset => 0;
  @override
  bool get hasPendingUnknownIncomingCallNumber => false;
  @override
  bool get hasLiveIncomingCallCustomers => false;
  @override
  bool isCallPriorityCustomer(Person customer) => false;
  @override
  bool isActivityPriorityCustomer(Person customer) => false;
  @override
  bool isLiveIncomingCallCustomer(Person customer) => false;
  @override
  bool hasPendingLoadForCustomer(String? uuid) => false;
  @override
  bool hasConfirmablePendingLoadForCustomer(String? uuid) => false;
  @override
  bool hasAssignedPendingLoadForCustomer(String? uuid) => false;
  @override
  double pendingLoadWeightForCustomer(String? uuid) => 0;
  @override
  void cancelIncomingCallOperations() {}
  @override
  Future<void> filterPersons(String query) async {
    searchQuery.value = query;
    update([AppGetxId.peopleList]);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Invoices extends GetxController implements InvoiceController {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Sync extends GetxController implements SyncController {
  @override
  final firstFetch = false.obs;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Reports extends GetxController implements ReportController {
  @override
  Future<DailySalesSummary> dailySalesSummary() async =>
      const DailySalesSummary(
        sales: 0,
        discount: 0,
        invoiceCount: 0,
        purchaseCost: 0,
        purchaseLines: [],
      );
  @override
  Future<DailySalesComparison> dailySalesComparisonToDate() async =>
      const DailySalesComparison(
        currentSales: 0,
        previousSales: 0,
        currentProfit: 0,
        previousProfit: 0,
      );
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('ending search after a drag preserves the visible customer', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(432, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    Get.put<PersonController>(_People());
    Get.put<InvoiceController>(_Invoices());
    Get.put<SyncController>(_Sync());
    Get.put<ReportController>(_Reports());
    Get.put(MainController()..initialHomeSyncStarted = true);
    addTearDown(Get.reset);
    const paths = MethodChannel('plugins.flutter.io/path_provider');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      paths,
      (_) async => null,
    );
    addTearDown(() {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        paths,
        null,
      );
    });
    await tester.runAsync(() async {
      for (var i = 0; i < 5; i++) {
        await SearchHistoryStore.add('customers', 'Customer $i');
      }
    });
    await tester.pumpWidget(
      const GetMaterialApp(home: Scaffold(body: CustomerListScreen())),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final scroll = tester.widget<CustomScrollView>(
      find.byType(CustomScrollView),
    );
    final controller = scroll.controller!;
    await tester.dragFrom(const Offset(200, 750), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(controller.offset, greaterThan(250));
    expect(tester.takeException(), isNull);
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final before = controller.offset;
    final gesture = await tester.startGesture(const Offset(200, 750));
    await gesture.moveBy(const Offset(0, -20));
    await tester.pump();
    await gesture.moveBy(const Offset(0, -300));
    await tester.pump(const Duration(milliseconds: 300));
    final visibleCard = find.byType(CustomerListItem).evaluate().firstWhere((
      element,
    ) {
      final top = tester.getTopLeft(find.byWidget(element.widget)).dy;
      return top > 200 && top < 700;
    }).widget;
    final cardFinder = find.byKey(visibleCard.key!);
    final beforeRelease = tester.getTopLeft(cardFinder).dy;
    await gesture.up();
    await tester.pumpAndSettle();
    expect(controller.offset, greaterThan(before + 150));
    expect(tester.takeException(), isNull);
    expect(tester.getTopLeft(cardFinder).dy, closeTo(beforeRelease, 1));
    await tester.pumpWidget(const SizedBox.shrink());
  });
}

import 'dart:async';

import 'package:get/get.dart';
import 'package:khesht/models/bank_model.dart';
import 'package:khesht/models/cheque_model.dart';
import 'package:khesht/models/dashboard_cache_entry.dart';
import 'package:khesht/models/invoice_model.dart';
import 'package:khesht/models/monthly_report_model.dart';
import 'package:khesht/models/daily_sales_summary.dart';
import 'package:khesht/controllers/ware_controller.dart';
import 'package:khesht/controllers/sync_controller.dart';
import 'package:khesht/controllers/supplier_controller.dart';
import 'package:khesht/models/pay_model.dart';
import 'package:khesht/models/person_role_model.dart';
import 'package:khesht/models/person_model.dart';
import 'package:khesht/controllers/ware_house_controller.dart';
import 'package:khesht/models/submit_detail_model.dart';
import 'package:khesht/models/submit_model.dart';
import 'package:khesht/models/summary_model.dart';
import 'package:khesht/repositories/app_repository.dart';
import 'package:khesht/repositories/invoice_repository.dart';
import 'package:khesht/repositories/pay_repository.dart';
import 'package:khesht/repositories/submit_repository.dart';
import 'package:khesht/utils/getx_id.dart';
import 'package:khesht/utils/jalali_date.dart';
import 'package:khesht/services/sms_helper.dart';
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:khesht/utils/invoice_purchase_cost.dart';
import 'package:shamsi_date/shamsi_date.dart';

import '../repositories/person_repository.dart';

typedef DashboardRanking = ({String name, int amount});
typedef DashboardFactoryOption = ({String uuid, String name});
typedef DashboardRankings = ({
  List<DashboardRanking> factories,
  List<DashboardRanking> suppliers,
  List<DashboardRanking> customers,
});

class _CustomerPeriodTotals {
  int sales = 0;
  int newCustomers = 0;
  int profit = 0;
  final Map<String, _CustomerPeriodCustomerTotals> customers = {};
}

class _CustomerPeriodCustomerTotals {
  final String uuid;
  final String name;
  int sales = 0;
  int profit = 0;

  _CustomerPeriodCustomerTotals({required this.uuid, required this.name});
}

class ReportController extends GetxController {
  static const _reportRefreshCooldown = Duration(seconds: 30);
  static const _bankReadTimeout = Duration(seconds: 8);
  static const _bankReadAttempts = 2;
  static const _peopleWithoutUndeliveredLoad = {
    '10fc22cf-cd25-11f1-9200-000c29914d50', // آقای حاجی حسینی
    '10fc1d46-cd25-11f1-9200-000c29914d50', // خانم بهاروند
  };
  final PersonRepository _personRepository;
  final PayRepository _payRepository;
  final InvoiceRepository _invoiceRepository;
  final SubmitRepository _submitRepository;
  final AppRepository _appRepository;
  Summary totalSummary = Summary(personUuid: '');
  List<Summary> allSummery = [];
  List<Summary> allCreditDebts = [];
  List<Summary> allNotDelivered = [];
  List<Cheque> allCheques = [];
  List<Cheque> allReceivedCheques = [];
  List<Cheque> allIssuedCheques = [];
  List<Pay> allPays = [];
  List<MonthlyReport> monthlyReports = [];
  List<Bank> banks = [];
  RxBool wait = false.obs;
  RxBool waitReport = false.obs;
  String state = '';
  double? calculatePercent;
  RxBool waitBank = false.obs;
  RxBool waitNotDelivered = false.obs;
  // The total card must rebuild when bankBalance changes asynchronously.
  final RxInt reportTotalsVersion = 0.obs;

  Future<void>? _reportRefreshInFlight;
  Future<void>? _bankBalanceRefreshInFlight;
  Future<void>? _notDeliveredRefreshInFlight;
  Future<void>? _warehousePurchaseRefreshInFlight;
  DateTime? _lastFullReportRefresh;
  Future<List<Invoice>>? _dashboardLastYearInvoicesFuture;
  int? _dashboardLastYearInvoicesVersion;

  int bankBalance = 0;
  int sumDebts = 0;
  int sumCredits = 0;
  int warehousePurchaseValue = 0;
  bool includeWarehousePurchaseInCredits = false;
  bool includeBankBalanceInCredits = true;
  int totalDebts = 0;
  int totalCredits = 0;
  int totalRemain = 0;
  Map<String, Person> _reportCustomers = {};
  Map<String, Person> _reportSuppliers = {};
  final Map<String, int> _reportRemainOverrides = {};
  final Set<String> _linkedSupplierCustomerUuids = <String>{};

  int get reportCustomerCount => allSummery
      .where(
        (summary) =>
            _reportCustomers.containsKey(summary.personUuid) &&
            reportRemainFor(summary) != 0,
      )
      .length;

  int get reportSupplierCount => allSummery
      .where(
        (summary) =>
            _reportSuppliers.containsKey(summary.personUuid) &&
            reportRemainFor(summary) != 0,
      )
      .length;

  int get reportNotDeliveredCount => allNotDelivered.isNotEmpty
      ? allNotDelivered.length
      : allSummery
            .where(
              (summary) =>
                  summary.notDeliveredAmount > 0 ||
                  summary.notDeliveredWeight > 0,
            )
            .length;

  int currentYear = 0;
  int yearBenefit = 0;
  int yearSell = 0;
  int yearSellAmount = 0;
  int monthlySellAmount = 0;
  int monthlyBenefit = 0;
  bool _monthlyReportsFormulaChecked = false;

  Future<List<Invoice>> _dashboardLastYearInvoices(int sourceVersion) {
    if (_dashboardLastYearInvoicesFuture != null &&
        _dashboardLastYearInvoicesVersion == sourceVersion) {
      return _dashboardLastYearInvoicesFuture!;
    }

    final from = DateTime.now().subtract(const Duration(days: 365));
    _dashboardLastYearInvoicesVersion = sourceVersion;
    _dashboardLastYearInvoicesFuture = _invoiceRepository.allCompleteInvoices(
      startDate: from,
    );
    return _dashboardLastYearInvoicesFuture!;
  }

  // Always derive the bank contribution from the loaded bank rows. This
  // prevents the result card from using a stale cached scalar while the bank
  // row itself already contains the refreshed SMS balance.
  int get effectiveBankBalance => banks.isEmpty
      ? bankBalance
      : banks.fold<int>(0, (total, bank) => total + bank.balance);

  int get reportTotalCredits =>
      (includeBankBalanceInCredits ? effectiveBankBalance : 0) +
      customerCreditsWithWarehouse +
      totalSummary.totalReceiveCheque.abs();

  int get customerCreditsWithWarehouse =>
      sumCredits +
      (includeWarehousePurchaseInCredits ? warehousePurchaseValue : 0);

  int get reportTotalDebts =>
      sumDebts +
      totalSummary.totalPayCheque.abs() +
      totalSummary.notDeliveredAmount.abs();

  int get reportTotalRemain => reportTotalDebts - reportTotalCredits;

  ReportController(
    this._personRepository,
    this._payRepository,
    this._invoiceRepository,
    this._submitRepository,
    this._appRepository,
  );

  void setIncludeWarehousePurchaseInCredits(bool value) {
    if (includeWarehousePurchaseInCredits == value) return;
    includeWarehousePurchaseInCredits = value;
    _recalculateReportTotals();
    update([AppGetxId.report]);
  }

  void setIncludeBankBalanceInCredits(bool value) {
    if (includeBankBalanceInCredits == value) return;
    includeBankBalanceInCredits = value;
    _recalculateReportTotals();
    update([AppGetxId.report]);
  }

  Future<int> _loadWarehousePurchaseValue() async {
    final warehouseController = Get.find<WareHouseController>();
    try {
      await warehouseController.loadWarehouseInventory().timeout(
        const Duration(seconds: 12),
      );
      final total = warehouseController.warehouseInventory
          .expand((warehouse) => warehouse.stocks)
          .where(
            (stock) =>
                stock.ware != null &&
                stock.qty > 0.000001 &&
                !(stock.ware?.category?.name.trim() == 'ارزش' &&
                    stock.ware?.name.trim() == 'افزوده'),
          )
          .fold<double>(
            0,
            (value, stock) =>
                value +
                stock.qty * (stock.purchasePrice ?? stock.ware?.buyPrice ?? 0),
          );
      return total.round();
    } catch (error) {
      // A warehouse read must not prevent the rest of the report from
      // opening. Keep the last calculated value and let the report refresh
      // again after the warehouse data becomes available.
      print('[REPORT] warehouse value unavailable: $error');
      final fallback = warehouseController.warehouseInventory
          .expand((warehouse) => warehouse.stocks)
          .where(
            (stock) =>
                stock.ware != null &&
                stock.qty > 0.000001 &&
                !(stock.ware?.category?.name.trim() == 'ارزش' &&
                    stock.ware?.name.trim() == 'افزوده'),
          )
          .fold<double>(
            0,
            (value, stock) =>
                value +
                stock.qty * (stock.purchasePrice ?? stock.ware?.buyPrice ?? 0),
          );
      return fallback > 0 ? fallback.round() : warehousePurchaseValue;
    }
  }

  Future<void> refreshWarehousePurchaseValue() async {
    final inFlight = _warehousePurchaseRefreshInFlight;
    if (inFlight != null) return inFlight;

    final refresh = _refreshWarehousePurchaseValue();
    _warehousePurchaseRefreshInFlight = refresh;
    try {
      await refresh;
    } finally {
      _warehousePurchaseRefreshInFlight = null;
    }
  }

  Future<void> _refreshWarehousePurchaseValue() async {
    warehousePurchaseValue = await _loadWarehousePurchaseValue();
    _recalculateReportTotals();
    update([AppGetxId.report]);
  }

  Future<DailySalesSummary> dailySalesSummary() async {
    final start = DateTime.now();
    final dayStart = DateTime(start.year, start.month, start.day);
    final invoices = await _invoiceRepository.allCompleteInvoices(
      startDate: dayStart,
      endDate: dayStart.add(const Duration(days: 1)),
    );
    var sales = 0;
    var discount = 0;
    var invoiceCount = 0;
    var purchaseCost = 0;
    final lines = <String, DailyPurchasePriceLine>{};
    for (final invoice in invoices) {
      if (!invoice.voidInvoice ||
          invoice.isTemp ||
          invoice.syncStatus == SyncStatus.deleted)
        continue;
      invoiceCount++;
      sales += invoice.total.toInt();
      discount += invoice.discount.toInt();
      final submits = await _submitRepository.invoiceSubmits(
        invoice.uuid ?? '',
      );
      for (final detail in invoice.details) {
        final ware = detail.ware;
        if (ware == null) continue;
        final key = detail.wareUuid;
        final deliveredDetails = InvoicePurchaseCost.submittedDetailsFor(
          detail,
          submits,
          invoiceDetails: invoice.details,
        ).where((submitted) => submitted.wareHouseUuid == null).toList();
        final priceDetails = InvoicePurchaseCost.submittedDetailsFor(
          detail,
          submits,
          invoiceDetails: invoice.details,
          includeTemporary: true,
        ).where((submitted) => submitted.wareHouseUuid == null).toList();
        purchaseCost += InvoicePurchaseCost.forSubmittedDetails(
          detail,
          deliveredDetails,
        );
        final line = lines.putIfAbsent(
          key,
          () => DailyPurchasePriceLine(
            key: key,
            ware: ware,
            colorName: null,
            colorUuid: '',
            quantity: 0,
            deliveredSupplierDetails: <SubmitDetail>[],
            priceDetails: <SubmitDetail>[],
          ),
        );
        line.quantity += detail.qty;
        line.deliveredSupplierDetails.addAll(deliveredDetails);
        line.priceDetails.addAll(priceDetails);
      }
    }
    return DailySalesSummary(
      sales: sales,
      discount: discount,
      invoiceCount: invoiceCount,
      purchaseCost: purchaseCost,
      purchaseLines: lines.values.toList(),
    );
  }

  Future<List<DailySalesCustomer>> dailyInvoiceCustomers() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final days = await _dailySalesForWeek(today, includeFuture: false);
    if (days.isEmpty) return const <DailySalesCustomer>[];

    final customers = await _personRepository.getAllPeopleByRole(
      PersonRole.customer,
      includeAddresses: false,
      includeLatestAddresses: false,
    );
    final names = <String, String>{
      for (final customer in customers)
        if (customer.uuid != null) customer.uuid!: customer.name,
    };
    return days.first.customers
        .map(
          (customer) => DailySalesCustomer(
            uuid: customer.uuid,
            name: names[customer.uuid] ?? customer.name,
            sales: customer.sales,
            profit: customer.profit,
          ),
        )
        .toList();
  }

  Future<List<DailySalesCustomer>> topCustomersForLastMonth() {
    final now = DateTime.now();
    final end = DateTime(now.year, now.month, now.day + 1);
    final start = end.subtract(const Duration(days: 30));
    return _invoiceRepository.topCustomersBySales(start, end, limit: 10);
  }

  Future<MonthlySalesSummary> salesSummaryForLastMonth() {
    final now = DateTime.now();
    final end = DateTime(now.year, now.month, now.day + 1);
    final start = end.subtract(const Duration(days: 30));
    return _invoiceRepository.salesSummary(start, end);
  }

  Future<List<CustomerPeriodSummary>> customerPeriodSummaries() async {
    final now = Jalali.now();
    final currentYear = now.year;
    final currentYearEnd = Jalali(
      now.year,
      now.month,
      now.day + 1,
    ).toDateTime();
    final currentYearStart = Jalali(currentYear, 1, 1).toDateTime();

    final customers = await _personRepository.getAllPeopleByRole(
      PersonRole.customer,
      includeLatestAddresses: false,
    );
    final monthlyReports = await _appRepository.allMonthlyReports();
    final invoices = monthlyReports.isEmpty
        ? await _invoiceRepository.allCompleteInvoices()
        : const <Invoice>[];
    final years = <int>{currentYear};
    for (final customer in customers) {
      final createdAt = customer.createdAt;
      if (createdAt != null) {
        years.add(Jalali.fromDateTime(createdAt).year);
      }
    }
    for (final invoice in invoices) {
      years.add(Jalali.fromDateTime(invoice.date).year);
    }
    for (final report in monthlyReports) {
      years.add(report.year);
    }
    years.removeAll(const {1399, 1348});

    final totals = <String, _CustomerPeriodTotals>{
      'year:$currentYear': _CustomerPeriodTotals(),
    };
    for (final year in years) {
      if (year != currentYear) {
        totals['year:$year'] = _CustomerPeriodTotals();
      }
    }

    String? keyFor(DateTime date) {
      final year = Jalali.fromDateTime(date).year;
      if (year == currentYear) {
        return date.isBefore(currentYearEnd) ? 'year:$currentYear' : null;
      }
      return 'year:$year';
    }

    for (final report in monthlyReports) {
      final monthStart = Jalali(report.year, report.month, 1).toDateTime();
      final key = keyFor(monthStart);
      final periodTotals = key == null ? null : totals[key];
      if (periodTotals == null) continue;
      periodTotals.sales += report.totalSell;
      periodTotals.profit += report.benefit;
    }

    for (final customer in customers) {
      final createdAt = customer.createdAt;
      if (createdAt == null) continue;
      final key = keyFor(createdAt);
      final periodTotals = key == null ? null : totals[key];
      if (periodTotals != null) periodTotals.newCustomers++;
    }

    for (final invoice in invoices) {
      if (!invoice.voidInvoice ||
          invoice.isTemp ||
          invoice.syncStatus == SyncStatus.deleted) {
        continue;
      }
      final key = keyFor(invoice.date);
      final periodTotals = totals[key];
      if (periodTotals == null) continue;
      final purchaseCost = await _purchaseCostForInvoice(invoice);
      final sales = invoice.total.toInt();
      final profit = sales - invoice.discount.toInt() - purchaseCost;
      periodTotals.sales += sales;
      periodTotals.profit += profit;
      final customerUuid = invoice.customerUuid;
      final customer = periodTotals.customers.putIfAbsent(
        customerUuid,
        () => _CustomerPeriodCustomerTotals(
          uuid: customerUuid,
          name: invoice.customer?.name ?? 'مشتری',
        ),
      );
      customer.sales += sales;
      customer.profit += profit;
    }

    final periodRanges = <String, (DateTime, DateTime)>{
      'year:$currentYear': (currentYearStart, currentYearEnd),
    };
    for (final year in years.where((year) => year != currentYear)) {
      periodRanges['year:$year'] = (
        Jalali(year, 1, 1).toDateTime(),
        Jalali(year + 1, 1, 1).toDateTime(),
      );
    }
    for (final entry in periodRanges.entries) {
      final periodTotals = totals[entry.key];
      if (periodTotals == null) continue;
      final customersInPeriod = await _invoiceRepository.topCustomersBySales(
        entry.value.$1,
        entry.value.$2,
        limit: 1000,
      );
      if (customersInPeriod.isEmpty) continue;
      periodTotals.customers
        ..clear()
        ..addEntries(
          customersInPeriod.map(
            (customer) => MapEntry(
              customer.uuid,
              _CustomerPeriodCustomerTotals(
                uuid: customer.uuid,
                name: customer.name,
              )..sales = customer.sales,
            ),
          ),
        );
    }

    final summaries = <CustomerPeriodSummary>[
      _summaryFromTotals(
        'مشتریان سال ${_persianDigits(currentYear.toString())}',
        totals['year:$currentYear']!,
      ),
    ];
    final previousYears = years.toList()
      ..remove(currentYear)
      ..sort((a, b) => b.compareTo(a));
    for (final year in previousYears) {
      summaries.add(
        _summaryFromTotals(
          'مشتریان سال ${_persianDigits(year.toString())}',
          totals['year:$year']!,
        ),
      );
    }
    return summaries;
  }

  String _persianDigits(String value) {
    const latin = '0123456789';
    const persian = '۰۱۲۳۴۵۶۷۸۹';
    return value.split('').map((char) {
      final index = latin.indexOf(char);
      return index < 0 ? char : persian[index];
    }).join();
  }

  CustomerPeriodSummary _summaryFromTotals(
    String title,
    _CustomerPeriodTotals totals,
  ) => CustomerPeriodSummary(
    title: title,
    sales: totals.sales,
    newCustomers: totals.newCustomers,
    profit: totals.profit,
    customers:
        totals.customers.values
            .map(
              (customer) => DailySalesCustomer(
                uuid: customer.uuid,
                name: customer.name,
                sales: customer.sales,
                profit: customer.profit,
              ),
            )
            .toList()
          ..sort((a, b) => b.sales.compareTo(a.sales)),
  );

  Future<int> _purchaseCostForInvoice(Invoice invoice) async {
    final submits = await _submitRepository.invoiceSubmits(invoice.uuid ?? '');
    return invoice.details.fold<int>(
      0,
      (total, detail) =>
          total +
          InvoicePurchaseCost.forDetail(
            detail,
            submits,
            invoiceDetails: invoice.details,
          ),
    );
  }

  Future<List<DailySalesDay>> dailySalesByCurrentMonth() async {
    final today = DateTime.now();
    final todayStart = DateTime(today.year, today.month, today.day);
    // The customer card always shows one complete seven-day window ending
    // today, so future days are never included.
    final weekStart = todayStart.subtract(const Duration(days: 6));
    return _dailySalesForWeek(weekStart, includeFuture: false);
  }

  Future<List<DailySalesDay>> dailySalesByPreviousMonthToDate() async {
    final now = Jalali.now();
    final weekStart = Jalali(
      now.year,
      now.month,
      now.day - (now.weekDay - 1),
    ).toDateTime();
    return _dailySalesForWeek(
      weekStart.subtract(const Duration(days: 7)),
      includeFuture: true,
    );
  }

  Future<List<DailySalesDay>> _dailySalesForWeek(
    DateTime startDate, {
    required bool includeFuture,
  }) async {
    final start = DateTime(startDate.year, startDate.month, startDate.day);
    final end = start.add(const Duration(days: 7));
    final today = DateTime.now();
    final todayStart = DateTime(today.year, today.month, today.day);
    final invoices = await _invoiceRepository.allCompleteInvoices(
      startDate: start,
      endDate: end,
    );
    final customers = await _personRepository.getAllPeopleByRole(
      PersonRole.customer,
    );
    final customerNames = <String, String>{
      for (final customer in customers)
        if (customer.uuid != null && customer.name.trim().isNotEmpty)
          customer.uuid!: customer.name.trim(),
    };
    final totals = <int, List<int>>{};
    final customersByDay = <int, Map<String, List<Object>>>{};
    for (var index = 0; index < 7; index++) {
      final date = start.add(Duration(days: index));
      totals[date.millisecondsSinceEpoch] = [0, 0, 0];
    }
    for (final invoice in invoices) {
      if (!invoice.voidInvoice ||
          invoice.isTemp ||
          invoice.syncStatus == SyncStatus.deleted) {
        continue;
      }
      final invoiceDate = DateTime(
        invoice.date.year,
        invoice.date.month,
        invoice.date.day,
      );
      if (!includeFuture && invoiceDate.isAfter(todayStart)) continue;
      final dayTotals = totals[invoiceDate.millisecondsSinceEpoch];
      if (dayTotals == null) continue;
      final dayKey = invoiceDate.millisecondsSinceEpoch;
      final invoiceSales = invoice.total.toInt();
      final invoiceDiscount = invoice.discount.toInt();
      var invoiceCost = 0;
      final submits = await _submitRepository.invoiceSubmits(
        invoice.uuid ?? '',
      );
      for (final detail in invoice.details) {
        final ware = detail.ware;
        if (ware == null) continue;
        invoiceCost += InvoicePurchaseCost.forDetail(
          detail,
          submits,
          invoiceDetails: invoice.details,
        );
      }
      dayTotals[0] += invoiceSales;
      dayTotals[1] += invoiceDiscount;
      dayTotals[2] += invoiceCost;
      final customerKey = invoice.customerUuid;
      final customerData = customersByDay
          .putIfAbsent(dayKey, () => {})
          .putIfAbsent(
            customerKey,
            () => [
              customerNames[customerKey] ??
                  invoice.customer?.name ??
                  'مشتری بدون نام',
              0,
              0,
              customerKey,
            ],
          );
      customerData[1] = (customerData[1] as int) + invoiceSales;
      customerData[2] =
          (customerData[2] as int) +
          invoiceSales -
          invoiceDiscount -
          invoiceCost;
    }
    return List.generate(7, (index) {
      final date = start.add(Duration(days: index));
      final row = totals[date.millisecondsSinceEpoch]!;
      return DailySalesDay(
        date: date,
        sales: row[0],
        discount: row[1],
        profit: row[0] - row[1] - row[2],
        customers: (customersByDay[date.millisecondsSinceEpoch]?.values ?? [])
            .map(
              (customer) => DailySalesCustomer(
                uuid: customer[3] as String,
                name: customer[0] as String,
                sales: customer[1] as int,
                profit: customer[2] as int,
              ),
            )
            .toList(),
      );
    });
  }

  Future<DailySalesComparison> dailySalesComparisonToDate() async {
    final now = Jalali.now();
    final currentStart = Jalali(now.year, now.month, 1).toDateTime();
    final currentEnd = Jalali(now.year, now.month, now.day + 1).toDateTime();
    final previousYear = now.month == 1 ? now.year - 1 : now.year;
    final previousMonth = now.month == 1 ? 12 : now.month - 1;
    final previousStart = Jalali(previousYear, previousMonth, 1).toDateTime();
    final previousMonthDays = Jalali(previousYear, previousMonth).monthLength;
    final previousEnd = Jalali(
      previousYear,
      previousMonth,
      (now.day < previousMonthDays ? now.day : previousMonthDays) + 1,
    ).toDateTime();
    final current = await _salesProfitForRange(currentStart, currentEnd);
    final previous = await _salesProfitForRange(previousStart, previousEnd);
    return DailySalesComparison(
      currentSales: current.$1,
      previousSales: previous.$1,
      currentProfit: current.$2,
      previousProfit: previous.$2,
    );
  }

  Future<(int, int)> _salesProfitForRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    final invoices = await _invoiceRepository.allCompleteInvoices(
      startDate: startDate,
      endDate: endDate,
    );
    var sales = 0;
    var discounts = 0;
    var purchaseCost = 0;
    for (final invoice in invoices) {
      if (!invoice.voidInvoice ||
          invoice.isTemp ||
          invoice.syncStatus == SyncStatus.deleted) {
        continue;
      }
      sales += invoice.total.toInt();
      discounts += invoice.discount.toInt();
      final submits = await _submitRepository.invoiceSubmits(
        invoice.uuid ?? '',
      );
      for (final detail in invoice.details) {
        final ware = detail.ware;
        if (ware == null) continue;
        purchaseCost += InvoicePurchaseCost.forDetail(
          detail,
          submits,
          invoiceDetails: invoice.details,
        );
      }
    }
    return (sales, sales - discounts - purchaseCost);
  }

  Future<void> updateDailyPurchasePrice(
    DailyPurchasePriceLine line,
    int price,
  ) async {
    await Get.find<WareController>().updateWareBuyPrice(line.ware, price);
    for (final detail in line.priceDetails) {
      detail.price = price;
      detail.syncStatus = SyncStatus.pending;
      detail.updatedAt = DateTime.now();
    }
    if (line.priceDetails.isNotEmpty) {
      await _submitRepository.insertSubmitDetails(line.priceDetails);
      final suppliers = line.priceDetails
          .map((e) => e.supplierUuid)
          .whereType<String>()
          .toSet();
      for (final uuid in suppliers) {
        await Get.find<SyncController>().calculateSummary(uuid);
      }

      // A supplier profile may already be open with its own cached submit
      // details. Reload the selected profile so the edited price is visible
      // immediately instead of waiting for the next profile open/refresh.
      if (Get.isRegistered<SupplierController>()) {
        final supplierController = Get.find<SupplierController>();
        final selectedUuid = supplierController.selectedSupplier.uuid;
        if (selectedUuid != null && suppliers.contains(selectedUuid)) {
          await supplierController.selectSupplier(
            supplierController.selectedSupplier,
          );
        }
      }
    }
  }

  Future<void> getBankBalance() {
    final inFlight = _bankBalanceRefreshInFlight;
    if (inFlight != null) return inFlight;

    final refresh = _getBankBalance();
    _bankBalanceRefreshInFlight = refresh;
    return refresh.whenComplete(() {
      _bankBalanceRefreshInFlight = null;
    });
  }

  Future<void> _getBankBalance() async {
    waitBank.value = true;
    try {
      await _loadStoredBankBalance();
      await Future.wait(
        banks.map((element) async {
          final balanceMessage = await _readBankBalance(element);
          if (balanceMessage != null) {
            element.balance = balanceMessage.values.first;
            element.balanceDate = balanceMessage.keys.first;
          }
        }),
      );
      bankBalance = banks.fold<int>(0, (total, bank) => total + bank.balance);
      await _appRepository.insertBank(banks);
      _recalculateReportTotals();
      update([AppGetxId.report]);
    } finally {
      waitBank.value = false;
    }
  }

  Future<Map<DateTime, int>?> _readBankBalance(
    Bank bank, {
    DateTime? startDate,
  }) async {
    for (var attempt = 0; attempt < _bankReadAttempts; attempt++) {
      try {
        final result = await SmsHelper.readBankBalance(
          sender: bank.sender,
          balanceKey: bank.balanceKey,
          accountNumber: bank.accountNumber,
          startDate: startDate,
        ).timeout(_bankReadTimeout);
        if (result != null) return result;
      } on TimeoutException {
        // A blocked platform-channel call must not keep the report in loading
        // state forever. The next attempt acts as the refresh/reconnect.
      } catch (_) {
        // Keep the last stored balance for this bank and let other banks load.
      }
      if (attempt + 1 < _bankReadAttempts) {
        await Future<void>.delayed(const Duration(milliseconds: 250));
      }
    }
    return null;
  }

  /// موجودی بانک را به درخواست کاربر از پیامک‌ها تازه‌سازی می‌کند و
  /// اعداد وابسته در گزارش را دوباره محاسبه می‌کند.
  Future<void> refreshBankBalance() async {
    await getBankBalance();
    await loadSummery(validateUndelivered: false);
  }

  Future<void> _loadStoredBankBalance() async {
    banks = await _appRepository.allBanks();
    bankBalance = banks.fold<int>(0, (total, bank) => total + bank.balance);
    _recalculateReportTotals();
  }

  /// موجودی بانک باید قبل از محاسبه نتیجه کلی گزارش آماده شده باشد؛
  /// در غیر این صورت نتیجه با مقدار صفر بانک محاسبه می‌شود.
  Future<void> refreshReportSummary() async {
    final inFlight = _reportRefreshInFlight;
    if (inFlight != null) return inFlight;

    waitReport.value = true;
    final now = DateTime.now();
    final recentlyRefreshed =
        _lastFullReportRefresh != null &&
        now.difference(_lastFullReportRefresh!) < _reportRefreshCooldown;

    final refresh = _refreshReportSummary(rebuildSummaries: !recentlyRefreshed);
    _reportRefreshInFlight = refresh;
    try {
      await refresh;
    } finally {
      _reportRefreshInFlight = null;
      waitReport.value = false;
    }
  }

  Future<void> _refreshReportSummary({required bool rebuildSummaries}) async {
    // ابتدا خلاصه و موجودی ذخیره‌شده را سریع نمایش بده تا صفحه منتظر
    // بازسازی تک‌تک اشخاص و خواندن پیامک‌ها نماند.
    await Future.wait([
      _loadStoredBankBalance(),
      loadSummery(
        validateUndelivered: false,
        waitForWarehousePurchaseValue: false,
      ),
    ]);
    // صفحه را با دادهٔ ذخیره‌شده باز کن؛ موجودی پیامک بانک و خلاصه‌های دقیق
    // در ادامه به‌صورت غیرهمزمان جایگزین می‌شوند و نتیجه را دوباره به‌روز می‌کنند.
    waitReport.value = false;

    // موجودی بانک از دیتابیس خوانده شده است؛ فقط بانک‌هایی که هنوز هیچ
    // موجودی ذخیره‌شده‌ای ندارند، برای اولین بار از پیامک خوانده می‌شوند.
    final hasUncachedBankBalance = banks.any(
      (bank) => bank.balanceDate == null,
    );
    final refreshTasks = <Future<void>>[];
    if (hasUncachedBankBalance) refreshTasks.add(getBankBalance());
    if (rebuildSummaries) {
      refreshTasks.add(Get.find<SyncController>().updateAllPeopleSummary());
    }
    await Future.wait(refreshTasks);

    // فقط بعد از آماده‌شدن بانک و خلاصه‌ها، مقدار نهایی گزارش را بساز.
    await loadSummery(
      validateUndelivered: false,
      waitForWarehousePurchaseValue: false,
    );
    if (rebuildSummaries) _lastFullReportRefresh = DateTime.now();
  }

  List<int> temp = [];
  Future<void> loadSummery({
    bool validateUndelivered = true,
    bool waitForWarehousePurchaseValue = true,
  }) async {
    allSummery = await _appRepository.allSummaries();
    if (validateUndelivered && Get.isRegistered<SyncController>()) {
      // Stored summaries can still contain the old amount when a legacy
      // colorless delivery row was previously ignored. Recompute customer
      // summaries before publishing the undelivered-load list.
      final customerUuids = allSummery
          .where(
            (summary) =>
                summary.notDeliveredAmount > 0 ||
                summary.notDeliveredWeight > 0,
          )
          .map((summary) => summary.personUuid)
          .where((uuid) => uuid.trim().isNotEmpty)
          .toSet();
      final allReturns = await _submitRepository.allReturneds();
      await Future.wait(
        customerUuids.map(
          (uuid) => Get.find<SyncController>().calculateSummary(
            uuid,
            preloadedReturns: allReturns,
          ),
        ),
      );
      allSummery = await _appRepository.allSummaries();
    }
    if (waitForWarehousePurchaseValue) {
      await refreshWarehousePurchaseValue();
    } else {
      unawaited(refreshWarehousePurchaseValue());
    }
    final roleData = await Future.wait([
      _personRepository.getAllPeopleByRole(PersonRole.customer),
      _personRepository.getAllPeopleByRole(PersonRole.supplier),
    ]);
    final activeRoles = (await _personRepository.allPersonRoles())
        .where((role) => role.syncStatus != SyncStatus.deleted)
        .toList();
    Set<String> activeFor(String role) => activeRoles
        .where((entry) => entry.role == role)
        .map((entry) => entry.personUuid)
        .whereType<String>()
        .toSet();
    Map<String, Person> eligible(List<Person> people, Set<String> ids) => {
      for (final person in people)
        if (person.uuid != null &&
            ids.contains(person.uuid) &&
            person.syncStatus != SyncStatus.deleted &&
            !person.name.trim().startsWith('انبار'))
          person.uuid!: person,
    };
    _reportSuppliers = eligible(roleData[1], activeFor(PersonRole.supplier));
    _reportCustomers = eligible(roleData[0], activeFor(PersonRole.customer))
      ..removeWhere((uuid, _) => _reportSuppliers.containsKey(uuid));
    await _prepareUnifiedSupplierRemains(
      suppliers: roleData[1],
      customers: roleData[0],
      summaries: allSummery,
    );
    _reportCustomers.removeWhere(
      (uuid, _) => _linkedSupplierCustomerUuids.contains(uuid),
    );
    totalSummary = Summary(personUuid: '');
    sumDebts = 0;
    sumCredits = 0;
    totalDebts = 0;
    totalCredits = 0;
    totalRemain = 0;
    temp = [];

    // چک‌ها در مانده‌ی شخص لحاظ شده‌اند و در ردیف مستقل خودشان هم نمایش داده
    // می‌شوند؛ بنابراین باید ردیف بستانکاری/بدهکاری را از مانده‌ی خام بخوانیم
    // و مبلغ چک را دوباره به مانده‌ی شخص اضافه یا از آن کم نکنیم.
    final pendingCheques = await _activePendingCheques();

    // خلاصه‌ی ذخیره‌شده ممکن است بعد از تکمیل بارنامه قدیمی مانده باشد.
    // قبل از جمع گزارش، فقط مشتریانی را نگه می‌داریم که واقعاً بار فعال
    // و تحویل‌نشده دارند.
    if (validateUndelivered) {
      for (final summary in allSummery.where(
        (item) => item.notDeliveredAmount > 0 || item.notDeliveredWeight > 0,
      )) {
        if (_peopleWithoutUndeliveredLoad.contains(summary.personUuid) ||
            !await _hasCurrentUndeliveredLoad(summary.personUuid)) {
          summary.notDeliveredAmount = 0;
          summary.notDeliveredWeight = 0;
        }
      }
    }

    for (var element in allSummery) {
      totalSummary.totalPay += element.totalPay;
      totalSummary.totalPayCheque += element.totalPayCheque;
      totalSummary.totalReceiveCheque += element.totalReceiveCheque;
      totalSummary.totalReceive += element.totalReceive;
      totalSummary.totalDiscount += element.totalDiscount;
      totalSummary.totalSell += element.totalSell;
      totalSummary.totalBuy += element.totalBuy;
      totalSummary.sellCount += element.sellCount;
      totalSummary.receiveChequeCount += element.receiveChequeCount;
      totalSummary.payChequeCount += element.payChequeCount;
      totalSummary.notDeliveredWeight += element.notDeliveredWeight;
      totalSummary.notDeliveredAmount += element.notDeliveredAmount;
      final remainForReport = reportRemainFor(element);
      if (_reportCustomers.containsKey(element.personUuid)) {
        sumCredits += remainForReport;
      } else if (_reportSuppliers.containsKey(element.personUuid)) {
        sumDebts -= remainForReport;
      }
      totalSummary.remain += element.remain;
    }

    // مبلغ چک باید از خود رکورد چک خوانده شود تا عدد سربرگ گزارش دقیقاً با
    // مبالغی که در لیست چک‌ها نمایش داده می‌شود یکی باشد. مبلغ پرداختیِ چک
    // قبلاً در remain هر شخص لحاظ شده است.
    totalSummary.receiveChequeCount = 0;
    totalSummary.totalReceiveCheque = 0;
    totalSummary.payChequeCount = 0;
    totalSummary.totalPayCheque = 0;
    for (final cheque in pendingCheques) {
      final chequePay = _chequePay(cheque);
      if (chequePay == null) continue;
      final amount = cheque.amount.abs();
      if (chequePay.isReceive) {
        totalSummary.receiveChequeCount++;
        totalSummary.totalReceiveCheque += amount;
      } else {
        totalSummary.payChequeCount++;
        totalSummary.totalPayCheque += amount;
      }
    }

    _recalculateReportTotals();

    update([AppGetxId.report]);
  }

  Future<void> _prepareUnifiedSupplierRemains({
    required List<Person> suppliers,
    required List<Person> customers,
    required List<Summary> summaries,
  }) async {
    _reportRemainOverrides.clear();
    _linkedSupplierCustomerUuids.clear();

    SupplierController? supplierController;
    if (Get.isRegistered<SupplierController>()) {
      supplierController = Get.find<SupplierController>();
      await supplierController.loadSuppliers();
    }

    final summaryByUuid = <String, Summary>{
      for (final summary in summaries) summary.personUuid: summary,
    };
    final customersByPhone = <String, Person>{};
    for (final customer in customers) {
      final phone = _normalizePhone(customer.phone);
      if (phone.isNotEmpty) customersByPhone.putIfAbsent(phone, () => customer);
    }

    for (final supplier in suppliers) {
      final supplierUuid = supplier.uuid;
      if (supplierUuid == null || supplierUuid.isEmpty) continue;

      final customer = supplierController != null
          ? supplierController.customerWithSharedPhone(supplier)
          : customersByPhone[_normalizePhone(supplier.phone)];
      final customerUuid = customer?.uuid;
      if (customerUuid == null ||
          customerUuid.isEmpty ||
          customerUuid == supplierUuid) {
        continue;
      }

      final supplierSummary = summaryByUuid[supplierUuid];
      final customerSummary = summaryByUuid[customerUuid];
      if (supplierSummary == null || customerSummary == null) continue;

      // The supplier list and supplier profile show supplier + customer
      // accounts with the same phone as one net account. The report must use
      // that same balance and must not count the customer a second time.
      _reportRemainOverrides[supplierUuid] =
          supplierSummary.remain + customerSummary.remain;
      _reportRemainOverrides[customerUuid] = 0;
      _linkedSupplierCustomerUuids.add(customerUuid);
    }
  }

  String _normalizePhone(String? value) {
    return (value ?? '')
        .replaceAll('۰', '0')
        .replaceAll('۱', '1')
        .replaceAll('۲', '2')
        .replaceAll('۳', '3')
        .replaceAll('۴', '4')
        .replaceAll('۵', '5')
        .replaceAll('۶', '6')
        .replaceAll('۷', '7')
        .replaceAll('۸', '8')
        .replaceAll('۹', '9')
        .replaceAll('٠', '0')
        .replaceAll('١', '1')
        .replaceAll('٢', '2')
        .replaceAll('٣', '3')
        .replaceAll('٤', '4')
        .replaceAll('٥', '5')
        .replaceAll('٦', '6')
        .replaceAll('٧', '7')
        .replaceAll('٨', '8')
        .replaceAll('٩', '9')
        .replaceAll(RegExp(r'[^0-9]'), '');
  }

  void _recalculateReportTotals() {
    // گروه بالایی گزارش: موجودی بانک + بستانکاری‌ها + چک‌های دریافتی.
    totalCredits = reportTotalCredits;

    // گروه پایینی گزارش: بدهکاری‌ها + چک‌های صادره + بارهای ارسال‌نشده.
    totalDebts = reportTotalDebts;

    // نتیجه گزارش = جمع گروه پایین - جمع گروه بالا.
    totalRemain = reportTotalRemain;
    reportTotalsVersion.value++;
  }

  Future<void> loadMonthlyReports() async {
    if (!wait.value) {
      currentYear = 0;
      yearBenefit = 0;
      yearSell = 0;
      yearSellAmount = 0;
      monthlySellAmount = 0;
      monthlyBenefit = 0;
      currentYear = Jalali.now().year;
      update([AppGetxId.monthlyReport]);

      var allReports = await _appRepository.allMonthlyReports();
      final shouldRefreshFormula = !_monthlyReportsFormulaChecked;
      _monthlyReportsFormulaChecked = true;
      monthlyReports
        ..clear()
        ..assignAll(allReports);

      // گزارش ذخیره‌شده را فوراً نشان بده. تحلیل ماهانه نباید برای هر ماه
      // پیامک‌های بانکی را بخواند؛ موجودی بانک در بخش مستقل گزارش دستی
      // تازه‌سازی می‌شود.
      _recalculateMonthlyReportStats();
      update([AppGetxId.monthlyReport]);

      if (shouldRefreshFormula) {
        unawaited(calculateAllMonthlyReports());
      }
    }
  }

  Future<bool> currentMonthlyReportNeedsRefresh() async {
    final now = Jalali.now();
    MonthlyReport? currentReport;
    for (final report in monthlyReports) {
      if (report.year == now.year && report.month == now.month) {
        currentReport = report;
        break;
      }
    }
    if (currentReport == null) return false;

    final latestDataVersion = await _dashboardRankingSourceVersion();
    return currentReport.updatedAt.millisecondsSinceEpoch < latestDataVersion;
  }

  Future<List<({String name, int amount})>> topFactoryPurchasesLastYear({
    int limit = 7,
  }) async {
    return _topPurchaseTotalsLastYear(limit: limit, groupByFactory: true);
  }

  Future<List<({String name, int amount})>> topSupplierPurchasesLastYear({
    int limit = 7,
  }) async {
    return _topPurchaseTotalsLastYear(limit: limit, groupByFactory: false);
  }

  Future<List<({String name, int amount})>> _topPurchaseTotalsLastYear({
    required bool groupByFactory,
    required int limit,
  }) async {
    final from = DateTime.now().subtract(const Duration(days: 365));
    final invoices = await _invoiceRepository.allCompleteInvoices(
      startDate: from,
    );
    final people = _reportSuppliers.isEmpty
        ? await _personRepository.getAllPeopleByRole(PersonRole.supplier)
        : _reportSuppliers.values.toList();
    final supplierNames = {
      for (final person in people)
        if (person.uuid != null) person.uuid!: person.name,
    };
    final totals = <String, ({String name, int amount})>{};

    for (final invoice in invoices) {
      if (!invoice.voidInvoice) continue;
      final factoryByWare = {
        for (final detail in invoice.details)
          if (detail.ware?.category?.factory != null)
            detail.wareUuid: detail.ware!.category!.factory!,
      };
      final submits = await _submitRepository.invoiceSubmits(
        invoice.uuid ?? '',
      );
      for (final submit in submits) {
        if (submit.isTemp ||
            submit.syncStatus == SyncStatus.deleted ||
            submit.date.isBefore(from)) {
          continue;
        }
        for (final detail in submit.details) {
          if (detail.syncStatus == SyncStatus.deleted) continue;
          String? key;
          String? name;
          if (groupByFactory) {
            final factory = factoryByWare[detail.wareUuid];
            key = factory?.uuid;
            name = factory?.name;
          } else {
            key = detail.supplierUuid;
            name = supplierNames[key] ?? detail.supplier?.name;
          }
          if (key == null || key.isEmpty || name == null) continue;

          var amount = detail.totalPrice;
          for (final returned in detail.returneds) {
            if (returned.syncStatus != SyncStatus.deleted) {
              amount -= (returned.qty * detail.price).toInt();
            }
          }
          if (amount <= 0) continue;

          final previous = totals[key];
          totals[key] = (
            name: name.trim().isEmpty ? 'بدون نام' : name,
            amount: (previous?.amount ?? 0) + amount,
          );
        }
      }
    }

    final result = totals.values.toList()
      ..sort((a, b) => b.amount.compareTo(a.amount));
    return result.take(limit).toList();
  }

  Future<List<({String name, int amount})>> topCustomerPurchasesLastYear({
    int limit = 7,
  }) async {
    final from = DateTime.now().subtract(const Duration(days: 365));
    final invoices = await _invoiceRepository.allCompleteInvoices(
      startDate: from,
    );
    final people = _reportCustomers.isEmpty
        ? await _personRepository.getAllPeopleByRole(PersonRole.customer)
        : _reportCustomers.values.toList();
    final customerNames = {
      for (final person in people)
        if (person.uuid != null) person.uuid!: person.name,
    };
    final totals = <String, ({String name, int amount})>{};

    for (final invoice in invoices) {
      if (!invoice.voidInvoice || invoice.date.isBefore(from)) continue;
      final key = invoice.customerUuid;
      if (key.isEmpty) continue;
      final previous = totals[key];
      totals[key] = (
        name: customerNames[key] ?? 'مشتری بدون نام',
        amount: (previous?.amount ?? 0) + invoice.payAble,
      );
    }

    final result = totals.values.toList()
      ..sort((a, b) => b.amount.compareTo(a.amount));
    return result.take(limit).toList();
  }

  Future<DashboardRankings> dashboardRankingsLastYear() async {
    final sourceVersion = await _dashboardRankingSourceVersion();
    final cachedFactories = await _appRepository.readDashboardCache(
      'ranked_factories',
      sourceVersion,
    );
    final cachedSuppliers = await _appRepository.readDashboardCache(
      'ranked_suppliers',
      sourceVersion,
    );
    final cachedCustomers = await _appRepository.readDashboardCache(
      'ranked_customers',
      sourceVersion,
    );
    if (cachedFactories != null &&
        cachedSuppliers != null &&
        cachedCustomers != null) {
      List<DashboardRanking> convert(List<DashboardCacheEntry> entries) => [
        for (final entry in entries) (name: entry.name, amount: entry.amount),
      ];
      return (
        factories: convert(cachedFactories),
        suppliers: convert(cachedSuppliers),
        customers: convert(cachedCustomers),
      );
    }

    final rankings = await _calculateDashboardRankingsLastYear(
      sourceVersion: sourceVersion,
    );
    List<DashboardCacheEntry> entries(List<DashboardRanking> values) => [
      for (var index = 0; index < values.length; index++)
        DashboardCacheEntry(
          key: '$index',
          name: values[index].name,
          amount: values[index].amount,
        ),
    ];
    await _appRepository.writeDashboardCache(
      'ranked_factories',
      sourceVersion,
      entries(rankings.factories),
    );
    await _appRepository.writeDashboardCache(
      'ranked_suppliers',
      sourceVersion,
      entries(rankings.suppliers),
    );
    await _appRepository.writeDashboardCache(
      'ranked_customers',
      sourceVersion,
      entries(rankings.customers),
    );
    return rankings;
  }

  Future<List<DashboardFactoryOption>> salesFactoriesLastYear() async {
    final sourceVersion = await _dashboardRankingSourceVersion();
    final cached = await _appRepository.readDashboardCache(
      'sales_factories',
      sourceVersion,
    );
    if (cached != null) {
      return [for (final entry in cached) (uuid: entry.key, name: entry.name)];
    }

    final from = DateTime.now().subtract(const Duration(days: 365));
    final invoices = await _dashboardLastYearInvoices(sourceVersion);
    final factories = <String, DashboardFactoryOption>{};

    for (final invoice in invoices) {
      if (!invoice.voidInvoice || invoice.date.isBefore(from)) continue;
      for (final detail in invoice.details) {
        final factory = detail.ware?.category?.factory;
        final uuid = factory?.uuid;
        final name = factory?.name.trim() ?? '';
        if (uuid == null || uuid.isEmpty || name.isEmpty) continue;
        factories[uuid] = (uuid: uuid, name: name);
      }
    }

    final result = factories.values.toList()
      ..sort((a, b) => a.name.compareTo(b.name));
    await _appRepository.writeDashboardCache('sales_factories', sourceVersion, [
      for (final factory in result)
        DashboardCacheEntry(key: factory.uuid, name: factory.name, amount: 0),
    ]);
    return result;
  }

  Future<List<DashboardRanking>> topSellingProductsLastYear({
    required String factoryUuid,
    int limit = 7,
  }) async {
    final sourceVersion = await _dashboardRankingSourceVersion();
    final cacheKind = 'sales_products:$factoryUuid';
    final cached = await _appRepository.readDashboardCache(
      cacheKind,
      sourceVersion,
    );
    if (cached != null) {
      return [
        for (final entry in cached.take(limit))
          (name: entry.name, amount: entry.amount),
      ];
    }

    final from = DateTime.now().subtract(const Duration(days: 365));
    final invoices = await _dashboardLastYearInvoices(sourceVersion);
    final totals = <String, DashboardRanking>{};

    for (final invoice in invoices) {
      if (!invoice.voidInvoice || invoice.date.isBefore(from)) continue;
      final details = invoice.details
          .where(
            (detail) =>
                detail.ware?.category?.factory?.uuid == factoryUuid &&
                detail.syncStatus != SyncStatus.deleted,
          )
          .toList();
      if (details.isEmpty) continue;

      final grossInvoice = invoice.details
          .where((detail) => detail.syncStatus != SyncStatus.deleted)
          .fold<int>(0, (total, detail) => total + detail.totalPrice);
      final discountRatio = grossInvoice > 0
          ? (invoice.payAble / grossInvoice).clamp(0.0, 1.0)
          : 1.0;

      for (final detail in details) {
        final rawProductName = detail.ware?.name.trim() ?? '';
        final baseProductName = _salesProductBaseName(rawProductName);
        final categoryName = detail.ware?.category?.name.trim() ?? '';
        final productName = categoryName.isEmpty
            ? baseProductName
            : '$categoryName - $baseProductName';
        final categoryKey =
            detail.ware?.category?.uuid ?? detail.ware?.categoryUuid ?? '';
        final key = '$categoryKey|${baseProductName.toLowerCase()}';
        if (key.isEmpty || productName.isEmpty) continue;
        final amount = (detail.totalPrice * discountRatio).round();
        if (amount <= 0) continue;
        final previous = totals[key];
        totals[key] = (
          name: productName,
          amount: (previous?.amount ?? 0) + amount,
        );
      }
    }

    final result = totals.values.toList()
      ..sort((a, b) => b.amount.compareTo(a.amount));
    await _appRepository.writeDashboardCache(cacheKind, sourceVersion, [
      for (var index = 0; index < result.length; index++)
        DashboardCacheEntry(
          key: '$index',
          name: result[index].name,
          amount: result[index].amount,
        ),
    ]);
    return result.take(limit).toList();
  }

  String _salesProductBaseName(String name) {
    final withoutNumbers = name.replaceAll(
      RegExp(r'[0-9۰-۹]+(?:[.,٫][0-9۰-۹]+)?'),
      ' ',
    );
    final withoutPackageUnits = withoutNumbers.replaceAll(
      RegExp(
        r'(لیتری|لیتر|کیلوگرمی|کیلو|گرمی|گرم|تنی|تن|متری|متر|تایی|عدد)',
        caseSensitive: false,
      ),
      ' ',
    );
    final normalized = withoutPackageUnits
        .replaceAll('ي', 'ی')
        .replaceAll('ك', 'ک')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return normalized.isEmpty ? name : normalized;
  }

  Future<int> _dashboardRankingSourceVersion() async {
    final dates = await Future.wait<DateTime?>([
      _invoiceRepository.getLatestInvoiceUpdatedAt(),
      _submitRepository.getLatestSubmitUpdatedAt(),
      _submitRepository.getLatestSubmitDetailUpdatedAt(),
    ]);
    var latest = 0;
    for (final date in dates) {
      if (date != null && date.millisecondsSinceEpoch > latest) {
        latest = date.millisecondsSinceEpoch;
      }
    }
    return latest;
  }

  Future<DashboardRankings> _calculateDashboardRankingsLastYear({
    required int sourceVersion,
  }) async {
    final from = DateTime.now().subtract(const Duration(days: 365));
    final invoices = await _dashboardLastYearInvoices(sourceVersion);
    final people = await Future.wait([
      _personRepository.getAllPeopleByRole(PersonRole.customer),
      _personRepository.getAllPeopleByRole(PersonRole.supplier),
    ]);
    final customerNames = {
      for (final person in people[0])
        if (person.uuid != null) person.uuid!: person.name,
    };
    final supplierNames = {
      for (final person in people[1])
        if (person.uuid != null) person.uuid!: person.name,
    };
    final factoryTotals = <String, DashboardRanking>{};
    final supplierTotals = <String, DashboardRanking>{};
    final customerTotals = <String, DashboardRanking>{};

    void add(
      Map<String, DashboardRanking> totals,
      String? key,
      String? name,
      int amount,
    ) {
      if (key == null || key.isEmpty || amount <= 0) return;
      final previous = totals[key];
      totals[key] = (
        name: name?.trim().isNotEmpty == true ? name!.trim() : 'بدون نام',
        amount: (previous?.amount ?? 0) + amount,
      );
    }

    final eligibleInvoices = invoices
        .where((invoice) => invoice.voidInvoice && !invoice.date.isBefore(from))
        .toList();

    for (final invoice in eligibleInvoices) {
      add(
        customerTotals,
        invoice.customerUuid,
        customerNames[invoice.customerUuid],
        invoice.payAble,
      );
    }

    // Fetch submit data concurrently. The previous implementation waited for
    // every invoice before starting the next one, which made the dashboard
    // ranking charts appear much later than the rest of the report.
    final submitsByInvoice = <List<Submit>>[];
    const rankingBatchSize = 8;
    for (
      var start = 0;
      start < eligibleInvoices.length;
      start += rankingBatchSize
    ) {
      final batch = eligibleInvoices.sublist(
        start,
        start + rankingBatchSize < eligibleInvoices.length
            ? start + rankingBatchSize
            : eligibleInvoices.length,
      );
      submitsByInvoice.addAll(
        await Future.wait(
          batch.map(
            (invoice) => _submitRepository.invoiceSubmits(invoice.uuid ?? ''),
          ),
        ),
      );
    }

    for (var index = 0; index < eligibleInvoices.length; index++) {
      final invoice = eligibleInvoices[index];
      final factoryByWare = {
        for (final detail in invoice.details)
          if (detail.ware?.category?.factory != null)
            detail.wareUuid: detail.ware!.category!.factory!,
      };
      final submits = submitsByInvoice[index];
      for (final submit in submits) {
        if (submit.isTemp ||
            submit.syncStatus == SyncStatus.deleted ||
            submit.date.isBefore(from)) {
          continue;
        }
        for (final detail in submit.details) {
          if (detail.syncStatus == SyncStatus.deleted) continue;
          var amount = detail.totalPrice;
          for (final returned in detail.returneds) {
            if (returned.syncStatus != SyncStatus.deleted) {
              amount -= (returned.qty * detail.price).toInt();
            }
          }
          if (amount <= 0) continue;

          final factory = factoryByWare[detail.wareUuid];
          add(factoryTotals, factory?.uuid, factory?.name, amount);
          add(
            supplierTotals,
            detail.supplierUuid,
            supplierNames[detail.supplierUuid] ?? detail.supplier?.name,
            amount,
          );
        }
      }
    }

    List<DashboardRanking> top(
      Map<String, DashboardRanking> values,
      int limit,
    ) {
      final result = values.values.toList()
        ..sort((a, b) => b.amount.compareTo(a.amount));
      return result.take(limit).toList();
    }

    return (
      factories: top(factoryTotals, 7),
      suppliers: top(supplierTotals, 7),
      customers: top(customerTotals, 7),
    );
  }

  void _recalculateMonthlyReportStats() {
    yearBenefit = 0;
    yearSell = 0;
    yearSellAmount = 0;

    // محاسبه مانده تجمعی از ابتدای هر سال شمسی؛ سال جدید از صفر شروع می‌شود.
    monthlyReports.sort(
      (a, b) => a.year == b.year
          ? a.month.compareTo(b.month)
          : a.year.compareTo(b.year),
    );
    int status = 0;
    int? statusYear;
    for (final element in monthlyReports) {
      if (statusYear != element.year) {
        status = 0;
        statusYear = element.year;
      }
      status += element.totalRemain;
      element.previewsStatus = status;
    }
    monthlyReports.sort(
      (a, b) => a.year == b.year
          ? b.month.compareTo(a.month)
          : b.year.compareTo(a.year),
    );
    for (final element in monthlyReports) {
      if (element.year < currentYear) continue;
      yearBenefit += element.benefit;
      yearSell += element.totalSell;
      yearSellAmount += element.totalSellAmount;
    }
    final month = Jalali.now().month;
    monthlySellAmount = month == 0 ? 0 : yearSellAmount ~/ month;
    monthlyBenefit = month == 0 ? 0 : yearBenefit ~/ month;
    // Dashboard cards and charts observe this version so they refresh when
    // the cached monthly reports are replaced by the corrected calculation.
    reportTotalsVersion.value++;
  }

  Future<MonthlyReport> monthlySnapshot(
    int year,
    int month,
    int throughDay, {
    String? marketerUuid,
  }) async {
    final endDay = throughDay
        .clamp(1, AppDate.lastDayInMonth(year, month))
        .toInt();
    final cutoff = Jalali(year, month, endDay, 23, 59, 59).toDateTime();
    final report = MonthlyReport(year: year, month: month);
    final invoices = await _invoiceRepository.allCompleteInvoices(
      marketerUuid: marketerUuid,
      startDate: Jalali(year, month, 1).toDateTime(),
      endDate: cutoff.add(const Duration(seconds: 1)),
    );
    for (final invoice in invoices) {
      final date = Jalali.fromDateTime(invoice.date);
      if (!invoice.voidInvoice ||
          date.year != year ||
          date.month != month ||
          invoice.date.isAfter(cutoff)) {
        continue;
      }
      report.totalSell += invoice.payAble;
      report.sellCount++;
      final submits = await _submitRepository.invoiceSubmits(
        invoice.uuid ?? '',
      );
      for (final invoiceDetail in invoice.details) {
        report.totalBuy += InvoicePurchaseCost.forDetail(
          invoiceDetail,
          submits,
          invoiceDetails: invoice.details,
          returnedThrough: cutoff,
        );
      }
    }

    if (marketerUuid != null) {
      report.benefit = report.totalSell - report.totalBuy;
      return report;
    }
    final pays = await _payRepository.allPays();
    for (final payment in pays) {
      final date = Jalali.fromDateTime(payment.date);
      if (!payment.voidPay ||
          date.year != year ||
          date.month != month ||
          payment.date.isAfter(cutoff)) {
        continue;
      }
      if (payment.isReceive) {
        report.totalReceive += payment.amount;
      } else {
        report.totalPay += payment.amount;
      }
    }
    report.benefit = report.totalSell - report.totalBuy;
    return report;
  }

  /// Loads the invoice-level rows used by an expandable month on the
  /// dashboard. The aggregate monthly report intentionally stores only
  /// totals, so the customer name and per-invoice profit are calculated from
  /// the same complete invoice data and purchase-cost formula here.
  Future<List<MonthlyInvoiceSummary>> monthlyInvoiceSummaries(
    int year,
    int month,
  ) async {
    final monthStart = Jalali(year, month, 1).toDateTime();
    final nextMonth = month == 12
        ? Jalali(year + 1, 1, 1).toDateTime()
        : Jalali(year, month + 1, 1).toDateTime();
    final invoices = await _invoiceRepository.allCompleteInvoices(
      startDate: monthStart,
      endDate: nextMonth,
    );
    final customers = await _personRepository.getAllPeopleByRole(
      PersonRole.customer,
      includePhones: false,
      includeAddresses: false,
      includeLatestAddresses: false,
    );
    final customerNames = {
      for (final customer in customers)
        if (customer.uuid?.isNotEmpty == true) customer.uuid!: customer.name,
    };

    final monthInvoices = invoices.where((invoice) {
      final date = Jalali.fromDateTime(invoice.date);
      return date.year == year &&
          date.month == month &&
          invoice.voidInvoice &&
          !invoice.isTemp &&
          invoice.syncStatus != SyncStatus.deleted;
    }).toList();

    final rows = await Future.wait(
      monthInvoices.map((invoice) async {
        final purchaseCost = await _purchaseCostForInvoice(invoice);
        final customerName =
            (customerNames[invoice.customerUuid] ??
                    invoice.customer?.name ??
                    '')
                .trim();
        return MonthlyInvoiceSummary(
          invoiceId: invoice.id,
          invoiceUuid: invoice.uuid,
          customerName: customerName.isEmpty ? 'مشتری بدون نام' : customerName,
          sales: invoice.payAble,
          profit: invoice.payAble - purchaseCost,
        );
      }),
    );
    rows.sort((a, b) => (b.invoiceId ?? 0).compareTo(a.invoiceId ?? 0));
    return rows;
  }

  Future<Invoice?> invoiceForMonthlySummary(
    MonthlyInvoiceSummary summary,
  ) async {
    final uuid = summary.invoiceUuid?.trim();
    if (uuid != null && uuid.isNotEmpty) {
      final invoices = await _invoiceRepository.allCompleteInvoices(
        uuidFilter: [uuid],
      );
      if (invoices.isNotEmpty) return invoices.first;
    }

    final invoiceId = summary.invoiceId;
    if (invoiceId == null) return null;
    final invoices = await _invoiceRepository.allCompleteInvoices();
    for (final invoice in invoices) {
      if (invoice.id == invoiceId) return invoice;
    }
    return null;
  }

  Future<void> calculateAllMonthlyReports() async {
    _monthlyReportsFormulaChecked = true;
    wait.value = true;
    calculatePercent = null;

    await _updateProgressState('استخراج اطلاعات : فاکتورها');
    var allInvoices = await _invoiceRepository.allCompleteInvoices();

    await _updateProgressState('استخراج اطلاعات : دریافت / پرداخت ها');
    var allPays = await _payRepository.allPays();

    List<MonthlyReport> reports = [];

    for (int i = 0; i < allInvoices.length; i++) {
      var invoice = allInvoices[i];
      await _updateProgressState(
        'محاسبات : فاکتورها',
        progress: i / allInvoices.length,
        delay: true,
      );
      if (invoice.voidInvoice) {
        var date = Jalali.fromDateTime(invoice.date);
        int index = reports.indexWhere(
          (mr) => mr.year == date.year && mr.month == date.month,
        );
        if (index < 0) {
          reports.add(MonthlyReport(month: date.month, year: date.year));
          index = reports.length - 1;
        }

        await _calculationOnInvoice(
          invoice,
          reports[index],
          reports[index].year,
          reports[index].month,
        );
      }
    }

    //شمارش تعداد مشتریان (یکتا) در هر ماه
    final customersByMonth = <String, Set<String>>{};
    for (final invoice in allInvoices) {
      if (invoice.isTemp || invoice.syncStatus == SyncStatus.deleted) continue;
      final date = Jalali.fromDateTime(invoice.date);
      customersByMonth
          .putIfAbsent('${date.year}-${date.month}', () => <String>{})
          .add(invoice.customerUuid);
    }
    for (final report in reports) {
      report.customerCount =
          customersByMonth['${report.year}-${report.month}']?.length ?? 0;
    }

    for (int i = 0; i < allPays.length; i++) {
      var pay = allPays[i];
      await _updateProgressState(
        'محاسبات : دریافت / پرداخت ها',
        progress: i / allPays.length,
        delay: true,
      );
      if (pay.voidPay) {
        var date = Jalali.fromDateTime(pay.date);
        int i = reports.indexWhere(
          (mr) => mr.year == date.year && mr.month == date.month,
        );
        if (i < 0) {
          reports.add(MonthlyReport(month: date.month, year: date.year));
          i = reports.length - 1;
        }
        await _calculationOnPay(
          pay,
          reports[i],
          reports[i].year,
          reports[i].month,
        );
      }
    }

    for (final element in reports) {
      element.benefit = element.totalSell - element.totalBuy;
    }

    await _appRepository.insertMonthlyReport(reports);

    wait.value = false;
    state = '';
    calculatePercent = null;

    await loadMonthlyReports();
  }

  Future<void> calculateOneMonthlyReports(int year, int month) async {
    wait.value = true;
    calculatePercent = null;

    await _updateProgressState(
      'استخراج اطلاعات : فاکتورها',
      updateId: '$month $year',
    );
    var allInvoices = await _invoiceRepository.allCompleteInvoices();

    await _updateProgressState(
      'استخراج اطلاعات : دریافت / پرداخت ها',
      updateId: '$month $year',
    );
    var allPays = await _payRepository.allPays();

    await loadSummery();
    MonthlyReport report = MonthlyReport(year: year, month: month);

    //شمارش تعداد مشتریان یکتا در ماه
    report.customerCount = allInvoices
        .where((element) {
          if (!element.isTemp && element.syncStatus != SyncStatus.deleted) {
            var date = Jalali.fromDateTime(element.date);
            return date.year == report.year && date.month == report.month;
          } else {
            return false;
          }
        })
        .map((f) => f.customerUuid)
        .toSet()
        .length;

    for (int i = 0; i < allInvoices.length; i++) {
      var invoice = allInvoices[i];
      await _updateProgressState(
        'محاسبات : فاکتورها',
        progress: i / allInvoices.length,
        delay: true,
        updateId: '$month $year',
      );
      await _calculationOnInvoice(invoice, report, year, month);
    }

    report.benefit = report.totalSell - report.totalBuy;

    for (int i = 0; i < allPays.length; i++) {
      var pay = allPays[i];
      await _updateProgressState(
        'محاسبات : دریافت / پرداخت ها',
        progress: i / allPays.length,
        delay: true,
        updateId: '$month $year',
      );
      await _calculationOnPay(pay, report, year, month);
    }

    await _appRepository.insertMonthlyReport([report]);

    wait.value = false;
    state = '';
    calculatePercent = null;
    update(['$month $year']);

    await loadMonthlyReports();

    update([AppGetxId.report]);
  }

  /// Keeps a saved monthly report in sync when an existing invoice discount changes.
  Future<void> applyInvoiceDiscountChange(
    Invoice invoice,
    double previousDiscount,
  ) async {
    if (invoice.isTemp || invoice.syncStatus == SyncStatus.deleted) return;

    final jalaliDate = Jalali.fromDateTime(invoice.date);
    final reports = await _appRepository.allMonthlyReports();
    final reportIndex = reports.indexWhere(
      (item) => item.year == jalaliDate.year && item.month == jalaliDate.month,
    );

    if (reportIndex < 0) {
      await calculateOneMonthlyReports(jalaliDate.year, jalaliDate.month);
      return;
    }

    final report = reports[reportIndex];
    final oldPayable = (invoice.total - previousDiscount).toInt();
    report.totalSell += invoice.payAble - oldPayable;
    report.totalDiscount += invoice.discount.toInt() - previousDiscount.toInt();
    // Invoice payable is already net of its discount, so profit is net sales less cost.
    report.benefit = report.totalSell - report.totalBuy;
    await _appRepository.insertMonthlyReport([report]);
    await loadMonthlyReports();
  }

  _calculationOnInvoice(
    Invoice invoice,
    MonthlyReport report,
    int year,
    int month,
  ) async {
    var date = Jalali.fromDateTime(invoice.date);
    if (invoice.voidInvoice) {
      //به جهت محاسبه حساب ماه های قبل (جمع بدهی و طلب)
      if (date.year == year && date.month <= month) {
        invoice.submits = await _submitRepository.invoiceSubmits(
          invoice.uuid ?? '',
        );
        for (var s in invoice.submits) {
          for (var sd in s.details) {
            report.sumDebts += (sd.qty * sd.price).toInt();
          }
        }
        report.sumCredits += invoice.payAble;
      }

      //محاسبه مجموع در ماه جاری
      if (date.year == year && date.month == month) {
        report.sellCount++;
        report.totalDiscount += invoice.discount.toInt();
        report.totalSell += invoice.payAble;
        if (invoice.date.compareTo(
              report.lastSell ??
                  DateTime.now().add(const Duration(days: 10000)),
            ) >
            0) {
          report.lastSell = invoice.date;
        }

        // هزینه خرید متعلق به همان فاکتور فروش است؛ بنابراین نباید
        // فقط به خاطر اینکه ارسال در ماه دیگری ثبت شده، از سود این ماه حذف شود.
        for (var d in invoice.details) {
          final sds = InvoicePurchaseCost.submittedDetailsFor(
            d,
            invoice.submits,
            invoiceDetails: invoice.details,
          );
          double sentWeight = 0;
          double sentAmount = 0;
          if ((d.ware?.numberPerMeter ?? 0) > 0) {
            report.totalSellAmount += (d.qty ~/ d.ware!.numberPerMeter!);
          }
          for (var sent in sds) {
            if (sent.submit?.isTemp == true ||
                sent.syncStatus == SyncStatus.deleted) {
              continue;
            }
            sentWeight += sent.weight > 0
                ? sent.weight
                : sent.qty * (d.ware?.unitWeight ?? 0);
            sentAmount += sent.qty;
          }
          report.notDeliveredWeight += (d.totalWeight - sentWeight).toInt();
          final undeliveredQty = (d.qty - sentAmount)
              .clamp(0.0, d.qty)
              .toDouble();
          final undeliveredAmount =
              (undeliveredQty *
                      InvoicePurchaseCost.currentPriceForUndelivered(d))
                  .toInt();
          // The cost of undelivered goods still belongs to the invoice month.
          // Keep this in totalBuy as well as notDeliveredAmount so the monthly
          // profit matches monthlySnapshot and the current account summary.
          report.notDeliveredAmount += undeliveredAmount;
          report.totalBuy += InvoicePurchaseCost.forSubmittedDetails(d, sds);
        }
      }
    }
  }

  _calculationOnPay(Pay pay, MonthlyReport report, int year, int month) async {
    if (pay.syncStatus != SyncStatus.deleted && !pay.isDiscount) {
      var date = Jalali.fromDateTime(pay.date);

      //درصورتی که پرداختی در ماه و سال جاری به قبل باشد، از مبلغ کل طلبکاری یا بدهکاری کسر می شود
      if (date.year == year && date.month <= month && pay.voidPay) {
        if (pay.isReceive) {
          report.sumCredits -= pay.amount;
        } else {
          report.sumDebts -= pay.amount;
        }
      }

      if (date.year == year && date.month == month && pay.voidPay) {
        if (pay.isReceive) {
          report.totalReceive += pay.amount;
          if (pay.date.compareTo(
                report.lastReceiveDate ??
                    DateTime.now().add(const Duration(days: 10000)),
              ) >
              0) {
            report.lastReceiveDate = pay.date;
          }
          if (pay.payMethod == Pay.chequeMethod &&
              pay.cheque?.status == Cheque.wait) {
            report.receiveChequeCount++;
            report.totalReceiveCheque += pay.amount;
          }
        } else {
          report.totalPay += pay.amount;
          if (pay.date.compareTo(
                report.lastPayDate ??
                    DateTime.now().add(const Duration(days: 10000)),
              ) >
              0) {
            report.lastPayDate = pay.date;
          }
          if (pay.payMethod == Pay.chequeMethod &&
              pay.cheque?.status == Cheque.wait) {
            report.payChequeCount++;
            report.totalPayCheque += pay.amount;
          }
        }
      }
    }
  }

  _updateProgressState(
    String stateText, {
    double? progress,
    bool delay = true,
    String updateId = AppGetxId.monthlyReport,
  }) async {
    state = stateText;
    calculatePercent = progress;
    update([updateId]);
    if (delay) {
      await Future.delayed(Duration(microseconds: 100));
    }
  }

  List<MonthlyReport> lastYearsReports(int month) {
    return monthlyReports.where((element) => element.month == month).toList();
  }

  Future<void> creditDebts(bool debt) async {
    final rolePeople = debt ? _reportSuppliers : _reportCustomers;
    final candidates = allSummery.where((element) {
      final remain = reportRemainFor(element);
      return remain != 0 && rolePeople.containsKey(element.personUuid);
    }).toList();
    allCreditDebts = [];

    for (var element in candidates) {
      element.person = rolePeople[element.personUuid];
      allCreditDebts.add(element);
    }
    allCreditDebts.sort(
      (a, b) => reportRemainFor(b).abs().compareTo(reportRemainFor(a).abs()),
    );
    update([AppGetxId.allCreditDebts]);
  }

  int reportRemainFor(Summary summary) {
    return _reportRemainOverrides[summary.personUuid] ?? summary.remain;
  }

  Future<bool> _hasCurrentUndeliveredLoad(String personUuid) async {
    final invoices = await _invoiceRepository.allCustomerInvoices(personUuid);
    for (final invoice in invoices) {
      if (!invoice.voidInvoice) continue;
      invoice.submits = await _submitRepository.invoiceSubmits(
        invoice.uuid ?? '',
      );
      if (invoice.pendingSupplierWeight > 0.0001) return true;
    }
    return false;
  }

  Future<void> notDelivered() async {
    if (waitNotDelivered.value) return;
    waitNotDelivered.value = true;
    try {
      // The report dashboard may intentionally load cached summaries for
      // speed. Before showing the undelivered-load dialog, always reconcile
      // those summaries against the current confirmed submissions; otherwise
      // a completed load can remain visible until a later background refresh.
      await loadSummery(
        // Open immediately from the stored snapshot. The expensive legacy
        // reconciliation runs below in the background and republishes the
        // corrected list when it completes.
        validateUndelivered: false,
        waitForWarehousePurchaseValue: false,
      );
      await _publishNotDeliveredFromSummaries();
    } finally {
      waitNotDelivered.value = false;
    }
    // The report refresh/sync flow already rebuilds summaries. Do not start a
    // second full reconciliation on every expansion; it makes this menu feel
    // blocked and competes with the list rendering.
  }

  Future<void> _publishNotDeliveredFromSummaries() async {
    final candidates = allSummery
        .where(
          (element) =>
              element.notDeliveredAmount > 0 || element.notDeliveredWeight > 0,
        )
        .toList();
    allNotDelivered = [];
    for (var element in candidates) {
      element.person = _reportCustomers[element.personUuid];
      if (element.person == null) {
        element.person = await _personRepository.customerWithInvoice(
          element.personUuid,
        );
      }
      allNotDelivered.add(element);
    }
    allNotDelivered.sort(
      (a, b) =>
          b.notDeliveredAmount.abs().compareTo(a.notDeliveredAmount.abs()),
    );
    update([AppGetxId.allNotDelivered]);
  }

  void _startNotDeliveredBackgroundRefresh() {
    if (_notDeliveredRefreshInFlight != null) return;
    final refresh = _refreshNotDeliveredInBackground();
    _notDeliveredRefreshInFlight = refresh;
    unawaited(
      refresh.whenComplete(() {
        _notDeliveredRefreshInFlight = null;
      }),
    );
  }

  Future<void> _refreshNotDeliveredInBackground() async {
    try {
      await loadSummery();
      final syncController = Get.find<SyncController>();
      final summariesWithLoad = allSummery
          .where(
            (item) =>
                item.notDeliveredAmount > 0 || item.notDeliveredWeight > 0,
          )
          .map((item) => item.personUuid)
          .toSet();
      final uuidsToRefresh = <String>{};
      final invoices = await _invoiceRepository.allInvoices();
      for (final invoice in invoices) {
        if (invoice.voidInvoice &&
            invoice.remainWeight > 0.0001 &&
            !summariesWithLoad.contains(invoice.customerUuid)) {
          uuidsToRefresh.add(invoice.customerUuid);
        }
      }
      for (final uuid in uuidsToRefresh) {
        await syncController.calculateSummary(uuid);
      }
      if (uuidsToRefresh.isNotEmpty) await loadSummery();
      await _publishNotDeliveredFromSummaries();
    } catch (_) {}
  }

  Pay? _chequePay(Cheque cheque) {
    final activePays = cheque.pays
        .where((pay) => pay.syncStatus != SyncStatus.deleted)
        .toList();
    if (activePays.isEmpty) return null;

    // A cheque can have more than one historical payment row. Do not let an
    // unrelated/legacy row that happens to come first hide the real cheque
    // payment and make the cheque disappear from the report count.
    return activePays.firstWhereOrNull((pay) => pay.isCheque) ??
        activePays.first;
  }

  Future<List<Cheque>> _activePendingCheques() async {
    final cheques = await _payRepository.allChequesByStatus(Cheque.wait);
    return cheques.where((cheque) {
      if (cheque.syncStatus == SyncStatus.deleted) return false;
      return _chequePay(cheque) != null;
    }).toList();
  }

  unPassedCheque(bool received) async {
    final chequesForReport = <Cheque>[];
    var cheques = await _activePendingCheques();
    for (var element in cheques) {
      final chequePay = _chequePay(element);
      if (chequePay == null) continue;
      if ((chequePay.isReceive && received) ||
          (!chequePay.isReceive && !received)) {
        chequesForReport.add(element);
      }
    }
    chequesForReport.sort((a, b) => a.date.compareTo(b.date));
    if (received) {
      allReceivedCheques = chequesForReport;
    } else {
      allIssuedCheques = chequesForReport;
    }
    // Keep the legacy field populated for any existing consumers.
    allCheques = chequesForReport;
    update([AppGetxId.allCheques]);
  }

  pays(bool received, int year, int month) async {
    allPays.clear();
    var pays = await _payRepository.allPays();
    for (var element in pays) {
      if (!element.isDiscount &&
          ((element.isReceive && received) ||
              (!element.isReceive && !received))) {
        var d = Jalali.fromDateTime(element.date);
        if (d.year == year && d.month == month) {
          element.person = await _personRepository.customerWithInvoice(
            element.personUuid ?? '',
          );
          allPays.add(element);
        }
      }
    }
    allPays.sort((a, b) => b.date.compareTo(a.date));
    update([AppGetxId.allPay]);
  }
}

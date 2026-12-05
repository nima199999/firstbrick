import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/invoice_controller.dart';
import 'package:khesht/controllers/report_controller.dart';
import 'package:khesht/models/daily_sales_summary.dart';
import 'package:khesht/models/monthly_report_model.dart';
import 'package:khesht/models/person_model.dart';
import 'package:khesht/models/summary_model.dart';
import 'package:khesht/screens/invoice/invoice_screen.dart';
import 'package:khesht/ui/widgets/app_bar_actions.dart';
import 'package:khesht/utils/colors.dart';
import 'package:khesht/utils/constants.dart';
import 'package:khesht/utils/dimensions.dart';
import 'package:khesht/utils/theme.dart';
import 'package:shamsi_date/shamsi_date.dart';

class ReportDashboardScreen extends StatefulWidget {
  const ReportDashboardScreen({Key? key}) : super(key: key);

  @override
  State<ReportDashboardScreen> createState() => _ReportDashboardScreenState();
}

class _ReportDashboardScreenState extends State<ReportDashboardScreen> {
  ReportController get _controller => Get.find<ReportController>();
  List<_RankedData> _topFactories = [];
  List<_RankedData> _topSuppliers = [];
  List<_RankedData> _topCustomers = [];
  List<DashboardFactoryOption> _salesFactories = [];
  List<_RankedData> _topSellingProducts = [];
  String? _selectedSalesFactoryUuid;
  bool _loadingTopSellingProducts = true;
  bool _showRegisteredYears = false;
  final Set<String> _expandedMonthKeys = <String>{};
  final Map<String, Future<List<MonthlyInvoiceSummary>>> _monthlyInvoiceLoads =
      <String, Future<List<MonthlyInvoiceSummary>>>{};
  String? _highlightedInvoiceKey;
  Timer? _highlightTimer;

  @override
  void initState() {
    super.initState();
    unawaited(_loadDashboardData());
    unawaited(_loadSalesProducts());
  }

  @override
  void dispose() {
    _highlightTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadSalesProducts() async {
    try {
      final factories = await _controller.salesFactoriesLastYear();
      if (!mounted) return;
      final preferred = factories.where(
        (factory) => factory.name.trim() == 'دنیای اجر',
      );
      final selected = preferred.isNotEmpty
          ? preferred.first.uuid
          : (factories.isEmpty ? null : factories.first.uuid);
      setState(() {
        _salesFactories = factories;
        _selectedSalesFactoryUuid = selected;
        _topSellingProducts = [];
      });
      if (selected != null) {
        await _loadTopSellingProducts(selected);
      } else if (mounted) {
        setState(() => _loadingTopSellingProducts = false);
      }
    } catch (error) {
      debugPrint('Top-selling products loading failed: $error');
      if (mounted) setState(() => _loadingTopSellingProducts = false);
    }
  }

  Future<void> _loadTopSellingProducts(String factoryUuid) async {
    try {
      final products = await _controller.topSellingProductsLastYear(
        factoryUuid: factoryUuid,
      );
      if (!mounted || _selectedSalesFactoryUuid != factoryUuid) return;
      setState(() {
        _topSellingProducts = products
            .map((item) => _RankedData(item.name, item.amount))
            .toList();
        _loadingTopSellingProducts = false;
      });
    } catch (error) {
      debugPrint('Top-selling products loading failed: $error');
      if (mounted && _selectedSalesFactoryUuid == factoryUuid) {
        setState(() => _loadingTopSellingProducts = false);
      }
    }
  }

  void _selectSalesFactory(String? factoryUuid) {
    if (factoryUuid == null || factoryUuid == _selectedSalesFactoryUuid) {
      return;
    }
    setState(() {
      _selectedSalesFactoryUuid = factoryUuid;
      _topSellingProducts = [];
      _loadingTopSellingProducts = true;
    });
    unawaited(_loadTopSellingProducts(factoryUuid));
  }

  Future<void> _loadDashboardData() async {
    // Start both independent reads together so the ranking charts do not wait
    // for the monthly report section to finish loading first.
    final monthlyReportsFuture = _controller.loadMonthlyReports();
    final rankingsFuture = _controller.dashboardRankingsLastYear();

    try {
      await monthlyReportsFuture;
      if (!mounted) return;
      setState(() {});
      unawaited(_refreshCurrentMonthReport());
    } catch (error) {
      debugPrint('Monthly report loading failed: $error');
    }

    try {
      final rankings = await rankingsFuture;
      if (mounted) {
        setState(() {
          _topFactories = rankings.factories
              .map((item) => _RankedData(item.name, item.amount))
              .toList();
          _topSuppliers = rankings.suppliers
              .map((item) => _RankedData(item.name, item.amount))
              .toList();
          _topCustomers = rankings.customers
              .map((item) => _RankedData(item.name, item.amount))
              .toList();
        });
      }
    } catch (error) {
      debugPrint('Report ranking loading failed: $error');
    }
  }

  Future<void> _refreshCurrentMonthReport() async {
    if (!await _controller.currentMonthlyReportNeedsRefresh()) return;
    final now = Jalali.now();
    final hasCurrentMonth = _controller.monthlyReports.any(
      (report) => report.year == now.year && report.month == now.month,
    );
    if (!hasCurrentMonth) return;

    await _controller.calculateOneMonthlyReports(now.year, now.month);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5FA),
      appBar: AppBar(
        title: const Text('تحلیل گزارش مالی'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.navyText,
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Obx(() {
          _controller.reportTotalsVersion.value;
          return LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppDimensions.medium,
                  AppDimensions.small,
                  AppDimensions.medium,
                  AppDimensions.extraLarge,
                ),
                child: _content(context, constraints.maxWidth),
              );
            },
          );
        }),
      ),
    );
  }

  Widget _content(BuildContext context, double width) {
    final report = _controller.totalSummary;
    final allReports = List<MonthlyReport>.from(_controller.monthlyReports)
      ..sort((a, b) {
        final yearComparison = a.year.compareTo(b.year);
        return yearComparison == 0
            ? a.month.compareTo(b.month)
            : yearComparison;
      });
    final now = Jalali.now();
    final pastReports = allReports.where((item) {
      final isFuture =
          item.year > now.year ||
          (item.year == now.year && item.month > now.month);
      return !isFuture;
    }).toList();
    final reportsWithData = pastReports.where(_monthlyReportHasData).toList();
    // نمودار باید حتی برای گزارش‌های ذخیره‌شده‌ای که فعلاً همه شاخص‌هایشان
    // صفر است هم ماه‌ها را نشان بدهد؛ در غیر این صورت کارت نمودار کاملاً
    // خالی دیده می‌شود و به نظر می‌رسد کار نمی‌کند.
    final trendSource = reportsWithData.isNotEmpty
        ? reportsWithData
        : pastReports;
    final recentReports = trendSource.length > 12
        ? trendSource.sublist(trendSource.length - 12)
        : trendSource;
    final metrics = [
      _MetricData(
        'فروش کل',
        report.totalSell,
        Icons.shopping_cart_outlined,
        const Color(0xFF5B63D8),
      ),
      _MetricData(
        'خرید کل',
        report.totalBuy,
        Icons.shopping_basket_outlined,
        const Color(0xFF148AC6),
      ),
      _MetricData(
        'دریافتی‌ها',
        report.totalReceive,
        Icons.trending_up,
        const Color(0xFF27A85A),
      ),
      _MetricData(
        'پرداختی‌ها',
        report.totalPay,
        Icons.trending_down,
        const Color(0xFFE65A67),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _introCard(context),
        const SizedBox(height: AppDimensions.medium),
        _sectionTitle('خلاصه عملکرد'),
        const SizedBox(height: AppDimensions.small),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: metrics.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: width >= 700 ? 4 : 2,
            crossAxisSpacing: AppDimensions.small,
            mainAxisSpacing: AppDimensions.small,
            childAspectRatio: width >= 700 ? 1.65 : 1.35,
          ),
          itemBuilder: (context, index) => _metricCard(metrics[index]),
        ),
        const SizedBox(height: AppDimensions.medium),
        _financialStatusCard(context),
        const SizedBox(height: AppDimensions.medium),
        _trendCard(context, recentReports),
        const SizedBox(height: AppDimensions.medium),
        _latestTransactionsCard(context),
        const SizedBox(height: AppDimensions.medium),
        _rankedAnalyticsCard(context),
        const SizedBox(height: AppDimensions.medium),
        _recentMonthsCard(context, reportsWithData),
      ],
    );
  }

  bool _monthlyReportHasData(MonthlyReport report) {
    return report.totalSell != 0 ||
        report.totalSellAmount != 0 ||
        report.totalDiscount != 0 ||
        report.sellCount != 0 ||
        report.customerCount != 0 ||
        report.notDeliveredAmount != 0 ||
        report.totalReceive != 0 ||
        report.receiveChequeCount != 0 ||
        report.totalReceiveCheque != 0 ||
        report.totalBuy != 0 ||
        report.totalPay != 0 ||
        report.payChequeCount != 0 ||
        report.totalPayCheque != 0 ||
        report.benefit != 0 ||
        report.sumDebts != 0 ||
        report.sumCredits != 0 ||
        report.bankBalance != 0 ||
        report.lastSell != null ||
        report.lastReceiveDate != null ||
        report.lastBuy != null ||
        report.lastPayDate != null;
  }

  Widget _introCard(BuildContext context) {
    return _DashboardCard(
      color: const Color(0xFF102C53),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppDimensions.medium),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(AppDimensions.medium),
            ),
            child: const Icon(
              Icons.analytics_outlined,
              color: Color(0xFFFFC857),
              size: 34,
            ),
          ),
          const SizedBox(width: AppDimensions.medium),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'گزارش مالی و حسابداری',
                  style: AppTheme.titleLarge(context)
                      .copyWith(color: Colors.white),
                ),
                const SizedBox(height: AppDimensions.verySmall),
                Text(
                  'تحلیل داده‌های ثبت‌شده در اپ',
                  style: AppTheme.bodySmall(context)
                      .copyWith(color: Colors.white.withValues(alpha: 0.78)),
                ),
                const SizedBox(height: AppDimensions.verySmall),
                Text(
                  'مبالغ بر حسب واحد ۱۰٬۰۰۰٬۰۰۰ ریال',
                  style: AppTheme.bodySmall(context).copyWith(
                    color: Colors.white.withValues(alpha: 0.68),
                    fontSize: 9,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: AppColors.navyText,
        fontSize: 16,
        fontWeight: FontWeight.w800,
      ),
    );
  }

  Widget _metricCard(_MetricData metric) {
    return _DashboardCard(
      padding: const EdgeInsets.all(AppDimensions.small),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 17,
                backgroundColor: metric.color.withValues(alpha: 0.14),
                child: Icon(metric.icon, color: metric.color, size: 19),
              ),
              const SizedBox(width: AppDimensions.small),
              Expanded(
                child: Text(
                  metric.title,
                  style: const TextStyle(
                    color: AppColors.navyText,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.center,
            child: Text(
              _money(metric.value),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: metric.color,
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _financialStatusCard(BuildContext context) {
    final items = [
      _StatusData(
        'موجودی بانک',
        _controller.effectiveBankBalance,
        Icons.account_balance_outlined,
        const Color(0xFF2F80ED),
      ),
      _StatusData(
        'جمع مطالبات',
        _controller.sumCredits,
        Icons.savings_outlined,
        const Color(0xFF1FA463),
      ),
      _StatusData(
        'جمع بدهی‌ها',
        _controller.sumDebts,
        Icons.receipt_long_outlined,
        const Color(0xFFE35D6A),
      ),
      _StatusData(
        'مانده نهایی',
        _controller.reportTotalRemain,
        Icons.account_balance_wallet_outlined,
        const Color(0xFFF39C35),
      ),
    ];

    return _DashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _cardTitle(context, 'خلاصه وضعیت مالی', Icons.wallet_outlined),
          const SizedBox(height: AppDimensions.small),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: AppDimensions.small,
              mainAxisSpacing: AppDimensions.small,
              childAspectRatio: 3.2,
            ),
            itemBuilder: (context, index) {
              final item = items[index];
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.small,
                ),
                decoration: BoxDecoration(
                  color: item.color.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(AppDimensions.small),
                ),
                child: Row(
                  children: [
                    Icon(item.icon, color: item.color, size: 20),
                    const SizedBox(width: AppDimensions.small),
                    Expanded(
                      child: Text(
                        item.title,
                        style: const TextStyle(
                          color: AppColors.navyText,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Flexible(
                      child: Text(
                        _money(item.value),
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: item.color,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _trendCard(BuildContext context, List<MonthlyReport> reports) {
    return _DashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _cardTitle(context, 'روند فروش و سود ماهانه', Icons.bar_chart),
          const SizedBox(height: AppDimensions.small),
          Row(
            children: [
              _legendDot(const Color(0xFF2F80ED), 'فروش'),
              const SizedBox(width: AppDimensions.medium),
              _legendDot(const Color(0xFFF2A93B), 'سود'),
            ],
          ),
          const SizedBox(height: AppDimensions.small),
          SizedBox(height: 220, child: _TrendChart(reports: reports)),
        ],
      ),
    );
  }

  Widget _compositionCard(BuildContext context, Summary report) {
    final values = [
      _CompositionData('فروش', report.totalSell, const Color(0xFF2F80ED)),
      _CompositionData('خرید', report.totalBuy, const Color(0xFFF39C35)),
      _CompositionData('دریافت', report.totalReceive, const Color(0xFF1FA463)),
      _CompositionData('پرداخت', report.totalPay, const Color(0xFFE35D6A)),
    ];
    return _DashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _cardTitle(context, 'ترکیب گردش مالی', Icons.donut_large),
          const SizedBox(height: AppDimensions.small),
          Row(
            children: [
              SizedBox(
                width: 160,
                height: 180,
                child: _CompositionChart(values: values),
              ),
              const SizedBox(width: AppDimensions.medium),
              Expanded(
                child: Column(
                  children: values
                      .map(
                        (item) => Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppDimensions.verySmall,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: item.color,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: AppDimensions.small),
                              Expanded(
                                child: Text(
                                  item.title,
                                  style: const TextStyle(
                                    color: AppColors.navyText,
                                    fontSize: 11,
                                  ),
                                ),
                              ),
                              Text(
                                _money(item.value),
                                style: const TextStyle(
                                  color: AppColors.navyText,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _rankedAnalyticsCard(BuildContext context) {
    const colors = [
      Color(0xFF2F80ED),
      Color(0xFFF39C35),
      Color(0xFF1FA463),
      Color(0xFFE35D6A),
      Color(0xFF8E5BD9),
      Color(0xFF16A6A6),
      Color(0xFF65758B),
      Color(0xFFCB4C80),
      Color(0xFF7A9E37),
      Color(0xFFB7791F),
    ];
    List<_CompositionData> rankedValues(List<_RankedData> items) => [
      for (var index = 0; index < items.length; index++)
        _CompositionData(
          items[index].name,
          items[index].amount,
          colors[index % colors.length],
        ),
    ];

    return _DashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _cardTitle(
            context,
            'تحلیل فروش و خرید در یک سال اخیر',
            Icons.pie_chart_outline,
          ),
          const SizedBox(height: AppDimensions.small),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: AppDimensions.small,
            mainAxisSpacing: AppDimensions.small,
            mainAxisExtent: 390,
            children: [
              _topSellingProductsTile(context),
              _analysisTile(
                context,
                title: 'کارخانه‌های برتر',
                icon: Icons.factory_outlined,
                values: rankedValues(_topFactories),
                control: _annualPeriodBox(),
              ),
              _analysisTile(
                context,
                title: 'تأمین‌کنندگان برتر',
                icon: Icons.local_shipping_outlined,
                values: rankedValues(_topSuppliers),
              ),
              _analysisTile(
                context,
                title: 'مشتریان برتر',
                icon: Icons.people_alt_outlined,
                values: rankedValues(_topCustomers),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _topSellingProductsTile(BuildContext context) {
    const colors = [
      Color(0xFF2F80ED),
      Color(0xFFF39C35),
      Color(0xFF1FA463),
      Color(0xFFE35D6A),
      Color(0xFF8E5BD9),
      Color(0xFF16A6A6),
      Color(0xFF65758B),
    ];
    final values = [
      for (var index = 0; index < _topSellingProducts.length; index++)
        _CompositionData(
          _topSellingProducts[index].name,
          _topSellingProducts[index].amount,
          colors[index % colors.length],
        ),
    ];

    return _analysisTile(
      context,
      title: 'کالاهای پرفروش',
      icon: Icons.sell_outlined,
      values: values,
      loading: _loadingTopSellingProducts,
      control: _salesFactories.isEmpty
          ? const SizedBox.shrink()
          : DropdownButtonFormField<String>(
              value: _selectedSalesFactoryUuid,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'شرکت',
                isDense: true,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: AppDimensions.small,
                  vertical: AppDimensions.verySmall,
                ),
                border: OutlineInputBorder(),
              ),
              items: _salesFactories
                  .map(
                    (factory) => DropdownMenuItem<String>(
                      value: factory.uuid,
                      child: Text(
                        factory.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(),
              onChanged: _selectSalesFactory,
            ),
      emptyMessage: 'برای این شرکت کالایی ثبت نشده است.',
    );
  }

  Widget _annualPeriodBox() {
    return const InputDecorator(
      decoration: InputDecoration(
        labelText: 'بازه گزارش',
        isDense: true,
        contentPadding: EdgeInsets.symmetric(
          horizontal: AppDimensions.small,
          vertical: AppDimensions.verySmall,
        ),
        border: OutlineInputBorder(),
      ),
      child: Text(
        'یک‌سال اخیر',
        style: TextStyle(
          color: AppColors.navyText,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _analysisTile(
    BuildContext context, {
    required String title,
    required IconData icon,
    required List<_CompositionData> values,
    Widget? control,
    bool loading = false,
    String emptyMessage = 'برای یک سال اخیر داده‌ای وجود ندارد.',
  }) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.small),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFD),
        borderRadius: BorderRadius.circular(AppDimensions.medium),
        border: Border.all(color: const Color(0xFFE0E8F2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _cardTitle(context, title, icon),
          const SizedBox(height: AppDimensions.small),
          if (control != null) ...[
            control,
            const SizedBox(height: AppDimensions.small),
          ],
          if (loading)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else if (values.isEmpty)
            Expanded(child: Center(child: Text(emptyMessage)))
          else ...[
            SizedBox(height: 125, child: _CompositionChart(values: values)),
            const SizedBox(height: AppDimensions.verySmall),
            Expanded(
              child: Column(
                children: values
                    .map(
                      (item) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: item.color,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: AppDimensions.verySmall),
                            Expanded(
                              child: Text(
                                item.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppColors.navyText,
                                  fontSize: 9,
                                ),
                              ),
                            ),
                            Text(
                              _money(item.value),
                              style: const TextStyle(
                                color: AppColors.navyText,
                                fontSize: 8,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _latestTransactionsCard(BuildContext context) {
    final transactions = [
      _TransactionData(
        'فروش ثبت‌شده',
        _controller.totalSummary.totalSell,
        Icons.arrow_upward_rounded,
        const Color(0xFF1FA463),
      ),
      _TransactionData(
        'خرید ثبت‌شده',
        _controller.totalSummary.totalBuy,
        Icons.arrow_downward_rounded,
        const Color(0xFFE35D6A),
      ),
      _TransactionData(
        'دریافت از مشتریان',
        _controller.totalSummary.totalReceive,
        Icons.arrow_upward_rounded,
        const Color(0xFF2F80ED),
      ),
      _TransactionData(
        'پرداختی‌ها',
        _controller.totalSummary.totalPay,
        Icons.arrow_downward_rounded,
        const Color(0xFFF39C35),
      ),
    ];
    return _DashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _cardTitle(context, 'آخرین تراکنش‌های حساب', Icons.access_time),
          const SizedBox(height: AppDimensions.small),
          ...transactions.map(
            (item) => Container(
              margin: const EdgeInsets.only(bottom: AppDimensions.verySmall),
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.small,
                vertical: AppDimensions.verySmall,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFF7F9FC),
                borderRadius: BorderRadius.circular(AppDimensions.small),
              ),
              child: Row(
                children: [
                  Icon(item.icon, color: item.color, size: 19),
                  const SizedBox(width: AppDimensions.small),
                  Expanded(
                    child: Text(
                      item.title,
                      style: const TextStyle(
                        color: AppColors.navyText,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    _money(item.value),
                    style: TextStyle(
                      color: item.color,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _recentMonthsCard(BuildContext context, List<MonthlyReport> reports) {
    final monthlyReports = reports.length > 12
        ? reports.sublist(reports.length - 12)
        : reports;
    final yearlyReports = _registeredYearSummaries(reports);
    final hasRows = _showRegisteredYears
        ? yearlyReports.isNotEmpty
        : monthlyReports.isNotEmpty;
    final totalSales = _showRegisteredYears
        ? yearlyReports.fold<int>(0, (sum, report) => sum + report.sales)
        : monthlyReports.fold<int>(0, (sum, report) => sum + report.totalSell);
    final totalProfit = _showRegisteredYears
        ? yearlyReports.fold<int>(0, (sum, report) => sum + report.profit)
        : monthlyReports.fold<int>(0, (sum, report) => sum + report.benefit);

    return _DashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _recentReportsSelector(context),
          const SizedBox(height: AppDimensions.small),
          if (!hasRows)
            const Padding(
              padding: EdgeInsets.all(AppDimensions.medium),
              child: Center(
                child: Text('گزارش ماهانه‌ای برای نمایش وجود ندارد.'),
              ),
            )
          else ...[
            _reportSummaryHeader(expandable: !_showRegisteredYears),
            if (_showRegisteredYears)
              ...yearlyReports.map(
                (report) => _reportSummaryRow(
                  label: '${report.year}',
                  sales: report.sales,
                  profit: report.profit,
                ),
              )
            else
              ...monthlyReports.reversed.map(
                (report) => _expandableMonthSummary(context, report),
              ),
          ],
          if (hasRows) ...[
            const Divider(height: AppDimensions.medium),
            _reportSummaryRow(
              label: 'جمع کل',
              sales: totalSales,
              profit: totalProfit,
            ),
          ],
        ],
      ),
    );
  }

  Widget _reportSummaryHeader({required bool expandable}) {
    return Padding(
      padding: const EdgeInsets.only(
        left: AppDimensions.small,
        right: AppDimensions.small,
        bottom: AppDimensions.verySmall,
      ),
      child: Row(
        children: [
          if (expandable) ...[
            const SizedBox(width: 18),
            const SizedBox(width: AppDimensions.verySmall),
          ],
          const SizedBox(
            width: 90,
            child: Text(
              'دوره',
              style: TextStyle(
                color: AppColors.navyText,
                fontSize: 10,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const Expanded(
            child: Text(
              'فروش',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.navyText,
                fontSize: 10,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const Expanded(
            child: Text(
              'سود',
              textAlign: TextAlign.left,
              style: TextStyle(
                color: AppColors.navyText,
                fontSize: 10,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _recentReportsSelector(BuildContext context) {
    return Row(
      children: [
        const Icon(
          Icons.calendar_month,
          color: AppColors.primaryColor,
          size: 22,
        ),
        const SizedBox(width: AppDimensions.small),
        Expanded(
          child: DropdownButtonHideUnderline(
            child: DropdownButton<bool>(
              value: _showRegisteredYears,
              isExpanded: true,
              style: AppTheme.titleMedium(context).copyWith(
                color: AppColors.navyText,
                fontWeight: FontWeight.w700,
              ),
              items: const [
                DropdownMenuItem<bool>(
                  value: false,
                  child: Text('آخرین ماه‌های ثبت‌شده'),
                ),
                DropdownMenuItem<bool>(
                  value: true,
                  child: Text('سال‌های ثبت‌شده'),
                ),
              ],
              onChanged: (value) {
                if (value != null && value != _showRegisteredYears) {
                  setState(() => _showRegisteredYears = value);
                }
              },
            ),
          ),
        ),
      ],
    );
  }

  List<({int year, int sales, int profit})> _registeredYearSummaries(
    List<MonthlyReport> reports,
  ) {
    final totals = <int, ({int sales, int profit})>{};
    for (final report in reports) {
      final previous = totals[report.year];
      totals[report.year] = (
        sales: (previous?.sales ?? 0) + report.totalSell,
        profit: (previous?.profit ?? 0) + report.benefit,
      );
    }
    final result = [
      for (final entry in totals.entries)
        (year: entry.key, sales: entry.value.sales, profit: entry.value.profit),
    ];
    result.sort((a, b) => b.year.compareTo(a.year));
    return result;
  }

  Widget _reportSummaryRow({
    required String label,
    required int sales,
    required int profit,
    VoidCallback? onTap,
    bool expanded = false,
  }) {
    final content = Container(
      constraints: onTap == null ? null : const BoxConstraints(minHeight: 52),
      padding: EdgeInsets.symmetric(
        horizontal: AppDimensions.small,
        vertical: onTap == null ? AppDimensions.verySmall : AppDimensions.small,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F9FC),
        borderRadius: BorderRadius.circular(AppDimensions.small),
      ),
      child: Row(
        children: [
          if (onTap != null) ...[
            Icon(
              expanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
              size: 18,
              color: AppColors.primaryColor,
            ),
            const SizedBox(width: AppDimensions.verySmall),
          ],
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.navyText,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            child: Text(
              _money(sales),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
            ),
          ),
          Expanded(
            child: Text(
              _money(profit),
              textAlign: TextAlign.left,
              style: TextStyle(
                color: profit >= 0
                    ? const Color(0xFF1FA463)
                    : const Color(0xFFE35D6A),
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimensions.small),
      child: onTap == null
          ? content
          : InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(AppDimensions.small),
              child: content,
            ),
    );
  }

  Widget _expandableMonthSummary(BuildContext context, MonthlyReport report) {
    final key = '${report.year}-${report.month}';
    final expanded = _expandedMonthKeys.contains(key);
    final future = expanded
        ? (_monthlyInvoiceLoads[key] ??= _controller.monthlyInvoiceSummaries(
            report.year,
            report.month,
          ))
        : null;
    return Column(
      children: [
        _reportSummaryRow(
          label: '${_monthName(report.month)} ${report.year}',
          sales: report.totalSell,
          profit: report.benefit,
          expanded: expanded,
          onTap: () {
            setState(() {
              if (expanded) {
                _expandedMonthKeys.remove(key);
              } else {
                _expandedMonthKeys.add(key);
              }
            });
          },
        ),
        if (expanded && future != null)
          FutureBuilder<List<MonthlyInvoiceSummary>>(
            future: future,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.only(bottom: AppDimensions.small),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (snapshot.hasError) {
                return const Padding(
                  padding: EdgeInsets.only(bottom: AppDimensions.small),
                  child: Text('جزئیات فاکتورهای این ماه بارگذاری نشد.'),
                );
              }
              final rows = snapshot.data ?? const <MonthlyInvoiceSummary>[];
              if (rows.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.only(bottom: AppDimensions.small),
                  child: Text('فاکتور فعالی برای این ماه پیدا نشد.'),
                );
              }
              return _monthlyInvoiceDetails(context, rows);
            },
          ),
      ],
    );
  }

  Widget _monthlyInvoiceDetails(
    BuildContext context,
    List<MonthlyInvoiceSummary> rows,
  ) {
    final sortedRows = List<MonthlyInvoiceSummary>.from(rows)
      ..sort((a, b) {
        final salesComparison = b.sales.compareTo(a.sales);
        return salesComparison != 0
            ? salesComparison
            : b.profit.compareTo(a.profit);
      });

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: AppDimensions.small),
      padding: const EdgeInsets.all(AppDimensions.small),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F5FB),
        borderRadius: BorderRadius.circular(AppDimensions.small),
        border: Border.all(color: const Color(0xFFD8E3F0)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: AppDimensions.verySmall),
            child: Row(
              children: [
                const Expanded(
                  flex: 4,
                  child: Text(
                    'نام مشتری',
                    style: TextStyle(
                      color: AppColors.navyText,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const Expanded(
                  flex: 3,
                  child: Text(
                    'فروش',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.navyText,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const Expanded(
                  flex: 3,
                  child: Text(
                    'سود',
                    textAlign: TextAlign.end,
                    style: TextStyle(
                      color: AppColors.navyText,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
          for (final row in sortedRows)
            Padding(
              padding: const EdgeInsets.symmetric(
                vertical: AppDimensions.verySmall,
              ),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 350),
                decoration: BoxDecoration(
                  color: _highlightedInvoiceKey == _invoiceRowKey(row)
                      ? const Color(0xFFFFE8A1)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(AppDimensions.small),
                  border: _highlightedInvoiceKey == _invoiceRowKey(row)
                      ? Border.all(color: const Color(0xFFF2B705), width: 1.2)
                      : null,
                ),
                child: InkWell(
                  onTap: () => _openMonthlyInvoice(row),
                  borderRadius: BorderRadius.circular(AppDimensions.small),
                  child: SizedBox(
                    width: double.infinity,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppDimensions.verySmall,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 4,
                            child: Text(
                              row.customerName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 3,
                            child: Text(
                              _money(row.sales),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: row.sales == row.profit
                                    ? const Color(0xFFE35D6A)
                                    : null,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 3,
                            child: Text(
                              _invoiceProfitMoney(row.profit),
                              textAlign: TextAlign.end,
                              style: TextStyle(
                                color: row.profit >= 0
                                    ? const Color(0xFF1FA463)
                                    : const Color(0xFFE35D6A),
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _openMonthlyInvoice(MonthlyInvoiceSummary summary) async {
    final invoice = await _controller.invoiceForMonthlySummary(summary);
    if (!mounted) return;
    if (invoice == null) {
      Get.snackbar('فاکتور', 'اطلاعات این فاکتور پیدا نشد.');
      return;
    }

    final invoiceController = Get.find<InvoiceController>();
    final customer = Person(
      uuid: invoice.customerUuid,
      name: summary.customerName,
    );
    await invoiceController.selectCustomer(customer);
    await invoiceController.goToInvoice(invoice);
    if (!mounted) return;
    await Get.to<void>(
      () => Scaffold(
        appBar: AppBar(
          title: Text('${ScreenNames.invoice} ${invoice.id ?? ''}'.trim()),
          actions: InvoiceActions.actions,
        ),
        body: const InvoiceScreen(),
      ),
    );
    if (!mounted) return;
    _highlightTimer?.cancel();
    setState(() => _highlightedInvoiceKey = _invoiceRowKey(summary));
    _highlightTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _highlightedInvoiceKey = null);
    });
  }

  String _invoiceRowKey(MonthlyInvoiceSummary summary) =>
      summary.invoiceUuid ??
      'invoice-${summary.invoiceId ?? summary.customerName}';

  Widget _cardTitle(BuildContext context, String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primaryColor, size: 22),
        const SizedBox(width: AppDimensions.small),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.titleMedium(
              context,
            ).copyWith(color: AppColors.navyText, fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );
  }

  Widget _legendDot(Color color, String title) {
    return Row(
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: AppDimensions.verySmall),
        Text(title, style: const TextStyle(fontSize: 10)),
      ],
    );
  }

  String _money(int value) {
    if (value == 0) return '-';
    return value.abs().toReduceZeroMoneyFormattedString();
  }

  String _invoiceProfitMoney(int value) {
    if (value == 0) return '-';
    final amount = value.abs() / 10000000;
    if (amount < 1) {
      return value.abs().toReduceZeroMoneyWithDecimalsFormattedString();
    }
    return value.abs().toReduceZeroMoneyFormattedString();
  }

  String _monthName(int month) {
    const names = [
      'فروردین',
      'اردیبهشت',
      'خرداد',
      'تیر',
      'مرداد',
      'شهریور',
      'مهر',
      'آبان',
      'آذر',
      'دی',
      'بهمن',
      'اسفند',
    ];
    return month >= 1 && month <= names.length ? names[month - 1] : '$month';
  }
}

class _DashboardCard extends StatelessWidget {
  final Widget child;
  final Color? color;
  final EdgeInsetsGeometry padding;

  const _DashboardCard({
    required this.child,
    this.color,
    this.padding = const EdgeInsets.all(AppDimensions.medium),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _MetricData {
  final String title;
  final int value;
  final IconData icon;
  final Color color;

  const _MetricData(this.title, this.value, this.icon, this.color);
}

class _StatusData {
  final String title;
  final int value;
  final IconData icon;
  final Color color;

  const _StatusData(this.title, this.value, this.icon, this.color);
}

class _CompositionData {
  final String title;
  final int value;
  final Color color;

  const _CompositionData(this.title, this.value, this.color);
}

class _RankedData {
  final String name;
  final int amount;

  const _RankedData(this.name, this.amount);
}

class _TransactionData {
  final String title;
  final int value;
  final IconData icon;
  final Color color;

  const _TransactionData(this.title, this.value, this.icon, this.color);
}

class _TrendChart extends StatelessWidget {
  final List<MonthlyReport> reports;

  const _TrendChart({required this.reports});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _TrendChartPainter(reports),
      child: const SizedBox.expand(),
    );
  }
}

class _TrendChartPainter extends CustomPainter {
  final List<MonthlyReport> reports;

  _TrendChartPainter(this.reports);

  @override
  void paint(Canvas canvas, Size size) {
    final chart = Rect.fromLTWH(34, 12, size.width - 48, size.height - 76);
    final gridPaint = Paint()
      ..color = const Color(0xFFDDE5EF)
      ..strokeWidth = 1;
    for (var index = 0; index <= 4; index++) {
      final y = chart.top + chart.height * index / 4;
      canvas.drawLine(Offset(chart.left, y), Offset(chart.right, y), gridPaint);
    }

    if (reports.isEmpty) {
      _text(
        canvas,
        'داده‌ای برای نمودار وجود ندارد.',
        Offset(size.width / 2 - 55, size.height / 2 - 8),
        11,
        const Color(0xFF65758B),
      );
      return;
    }

    final maxValue = reports.fold<double>(
      1,
      (max, item) => math.max(
        max,
        math.max(
          item.totalSell.abs().toDouble(),
          item.benefit.abs().toDouble(),
        ),
      ),
    );
    final step = chart.width / reports.length;
    final barPaint = Paint()..color = const Color(0xFF2F80ED);
    final linePaint = Paint()
      ..color = const Color(0xFFF2A93B)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;
    final linePath = Path();

    for (var index = 0; index < reports.length; index++) {
      final report = reports[index];
      final x = chart.left + step * index + step / 2;
      final barHeight = chart.height * report.totalSell.abs() / maxValue;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            x - step * 0.22,
            chart.bottom - barHeight,
            step * 0.44,
            barHeight,
          ),
          const Radius.circular(5),
        ),
        barPaint,
      );
      final lineY = chart.bottom - chart.height * report.benefit / maxValue;
      final point = Offset(x, lineY.clamp(chart.top, chart.bottom).toDouble());
      if (index == 0) {
        linePath.moveTo(point.dx, point.dy);
      } else {
        linePath.lineTo(point.dx, point.dy);
      }
      canvas.drawCircle(point, 4, Paint()..color = const Color(0xFFF2A93B));
      _text(
        canvas,
        _monthName(report.month),
        Offset(x, chart.bottom + 36),
        11,
        const Color(0xFF334E68),
        vertical: true,
      );
    }
    canvas.drawPath(linePath, linePaint);
  }

  void _text(
    Canvas canvas,
    String value,
    Offset offset,
    double size,
    Color color, {
    bool vertical = false,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: value,
        style: TextStyle(
          color: color,
          fontSize: size,
          fontWeight: vertical ? FontWeight.w700 : FontWeight.normal,
        ),
      ),
      textDirection: TextDirection.rtl,
      maxLines: 1,
    )..layout(maxWidth: 90);
    if (!vertical) {
      painter.paint(canvas, offset);
      return;
    }

    canvas.save();
    canvas.translate(offset.dx, offset.dy);
    canvas.rotate(-math.pi / 2);
    painter.paint(canvas, Offset(-painter.width / 2, -painter.height / 2));
    canvas.restore();
  }

  String _monthName(int month) {
    const names = [
      'فروردین',
      'اردیبهشت',
      'خرداد',
      'تیر',
      'مرداد',
      'شهریور',
      'مهر',
      'آبان',
      'آذر',
      'دی',
      'بهمن',
      'اسفند',
    ];
    return month >= 1 && month <= names.length ? names[month - 1] : '$month';
  }

  @override
  bool shouldRepaint(covariant _TrendChartPainter oldDelegate) =>
      oldDelegate.reports != reports;
}

class _CompositionChart extends StatelessWidget {
  final List<_CompositionData> values;

  const _CompositionChart({required this.values});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _CompositionChartPainter(values),
      child: const SizedBox.expand(),
    );
  }
}

class _CompositionChartPainter extends CustomPainter {
  final List<_CompositionData> values;

  _CompositionChartPainter(this.values);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 8;
    final total = values.fold<double>(
      0,
      (sum, value) => sum + value.value.abs(),
    );
    var start = -math.pi / 2;
    for (final value in values) {
      final double sweep = total == 0
          ? 0.0
          : math.pi * 2 * value.value.abs() / total;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start,
        sweep,
        true,
        Paint()..color = value.color,
      );
      start += sweep;
    }
    canvas.drawCircle(center, radius * 0.56, Paint()..color = Colors.white);
    final text = total == 0
        ? '-'
        : total.toInt().toReduceZeroMoneyFormattedString();
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          color: AppColors.navyText,
          fontSize: 13,
          fontWeight: FontWeight.w900,
        ),
      ),
      textDirection: TextDirection.rtl,
    )..layout(maxWidth: radius);
    painter.paint(
      canvas,
      center - Offset(painter.width / 2, painter.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _CompositionChartPainter oldDelegate) =>
      oldDelegate.values != values;
}

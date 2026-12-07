import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/invoice_controller.dart';
import 'package:khesht/controllers/main_controller.dart';
import 'package:khesht/controllers/supplier_controller.dart';
import 'package:khesht/controllers/ware_house_controller.dart';
import 'package:khesht/models/person_model.dart';
import 'package:khesht/services/supplier_payment_info_service.dart';
import 'package:khesht/ui/items/supplier_list_item.dart';
import 'package:khesht/ui/widgets/search_history_button.dart';
import 'package:khesht/utils/constants.dart';
import 'package:khesht/utils/getx_id.dart';
import 'package:khesht/utils/jalali_date.dart';
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/search_history.dart';
import 'package:khesht/utils/theme.dart';
import 'package:shamsi_date/shamsi_date.dart';

class SupplierListScreen extends StatefulWidget {
  const SupplierListScreen({Key? key}) : super(key: key);

  @override
  State<SupplierListScreen> createState() => _SupplierListScreenState();
}

class _SupplierListScreenState extends State<SupplierListScreen> {
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();
  final List<String> _searchHistory = [];
  final _supplierController = Get.find<SupplierController>();
  final _wareHouseController = Get.find<WareHouseController>();
  final InvoiceController _invoiceController = Get.find();
  final MainController _mainController = Get.find();
  late final ScrollController _suppliersScrollController;
  String _supplierChartMode = 'profit';
  bool _supplierChartSortActive = false;
  bool _supplierReportExpanded = false;
  Future<Map<String, Map<String, double>>>? _annualAmountsFuture;
  String _annualAmountsSignature = '';
  Future<Map<String, double>>? _annualCustomerTotalsFuture;

  @override
  void initState() {
    super.initState();
    _supplierController.loadSuppliers();
    if (_supplierController.selectMode) _wareHouseController.loadWareHouses();
    _suppliersScrollController = ScrollController();
    _suppliersScrollController.addListener(_handleSearchScroll);
    _searchController.addListener(
      () => _supplierController.filterSuppliers(_searchController.text),
    );
    _searchFocusNode.addListener(() {
      if (mounted) setState(() {});
    });
    _loadSearchHistory();
  }

  double get _searchHistoryExtent =>
      _searchFocusNode.hasFocus && _searchHistory.isNotEmpty
      ? (_searchHistory.length > 3 ? 3 : _searchHistory.length) * 42.0 + 7
      : 0;

  Future<void> _loadSearchHistory() async {
    final history = await SearchHistoryStore.load('suppliers');
    if (mounted) {
      setState(() {
        _searchHistory
          ..clear()
          ..addAll(history.take(3));
      });
    }
  }

  void _finishSearch() {
    SearchHistoryStore.add('suppliers', _searchController.text).then((_) {
      if (mounted) _loadSearchHistory();
    });
    _searchFocusNode.unfocus();
  }

  void _handleSearchScroll() {
    if (_searchFocusNode.hasFocus) _finishSearch();
  }

  void _selectSearchHistory(String value) {
    _searchController.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
    _searchFocusNode.requestFocus();
    _searchFocusNode.unfocus();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    _suppliersScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_supplierController.selectMode) return _buildSelectMode(context);
    return _buildModernSuppliers(context);
  }

  Widget _buildModernSuppliers(BuildContext context) {
    return Container(
      color: const Color(0xFFF2F6FB),
      child: GetBuilder<SupplierController>(
        id: AppGetxId.suppliersList,
        builder: (cont) {
          final suppliers = cont.filteredSuppliers
              .where(
                (supplier) =>
                    supplier.name.trim() != 'انبار آجر' &&
                    (!_supplierController.activeOnly.value ||
                        supplier.isActive),
              )
              .toList();
          // Fetch card statistics once for the visible list. Starting one
          // shared request avoids a separate database query for every card
          // while the list is being built or scrolled.
          final annualAmountsFuture = _annualAmountsFor(suppliers);
          return FutureBuilder<Map<String, Map<String, double>>>(
            future: annualAmountsFuture,
            builder: (context, annualSnapshot) {
              final annualAmounts = annualSnapshot.data ??
                  const <String, Map<String, double>>{};
          if (_supplierChartSortActive) {
            _sortSuppliersByChartMode(suppliers, annualAmounts);
          } else {
            _sortSuppliersByBalance(suppliers);
          }
          return NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              if (notification is ScrollStartNotification) {
                _handleSearchScroll();
              }
              return false;
            },
            child: CustomScrollView(
              controller: _suppliersScrollController,
              physics: const ClampingScrollPhysics(),
              slivers: [
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _PinnedSupplierControlsDelegate(
                    extraExtent: _searchHistoryExtent,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildSearchBox(),
                        if (_searchHistoryExtent > 0)
                          SearchHistoryList(
                            history: _searchHistory,
                            onSelected: _selectSearchHistory,
                          ),
                      ],
                    ),
                  ),
                ),
                if (suppliers.isNotEmpty)
                  SliverToBoxAdapter(
                    child: RepaintBoundary(
                      child: FutureBuilder<Map<String, double>>(
                        // Only load the all-customer report when it is expanded.
                        future: _supplierReportExpanded
                            ? _annualCustomerTotalsFor()
                            : _annualCustomerTotalsFuture,
                        builder: (context, totalsSnapshot) =>
                            _supplierSummaryCard(
                          context,
                          suppliers,
                          annualAmounts,
                          totalsSnapshot.data ?? const <String, double>{},
                        ),
                      ),
                    ),
                  ),
                if (suppliers.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Text(
                        AppStrings.customerNotFound,
                        style: AppTheme.titleMedium(context),
                      ),
                    ),
                  )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(14, 6, 14, 22),
                      sliver: SliverReorderableList(
                        itemCount: suppliers.length,
                        onReorder: (oldIndex, newIndex) {
                          _supplierController.reorderSuppliers(
                            suppliers,
                            oldIndex,
                            newIndex,
                          );
                        },
                        itemBuilder: (context, index) {
                          final supplier = suppliers[index];
                          return ReorderableDelayedDragStartListener(
                            key: ValueKey(supplier.uuid ?? supplier.name),
                            index: index,
                            child: RepaintBoundary(
                              child: _ModernSupplierCard(
                                supplier: supplier,
                                annualBuy: _supplierBuy(supplier, annualAmounts),
                                annualProfit: _supplierProfit(
                                  supplier,
                                  annualAmounts,
                                ),
                                showActiveToggle:
                                    !_supplierController.activeOnly.value,
                                onToggleActive: () => _supplierController
                                    .toggleSupplierActive(supplier),
                                onTap: () {
                                  _searchFocusNode.unfocus();
                                  _supplierController.selectSupplier(supplier);
                                  _mainController.to(ScreenNames.supplier);
                                },
                              ),
                            ),
                          );
                        },
                      ),
                    ),
              ],
            ),
          );
            },
          );
        },
      ),
    );
  }

  Future<Map<String, Map<String, double>>> _annualAmountsFor(
    List<Person> suppliers,
  ) {
    final signature = suppliers
        .map(
          (supplier) =>
              '${supplier.uuid ?? supplier.name}:${supplier.summary.totalBuy}:${supplier.summary.totalSell}',
        )
        .join('|');
    if (_annualAmountsFuture == null || _annualAmountsSignature != signature) {
      _annualAmountsSignature = signature;
      _annualAmountsFuture = _supplierController.annualSupplierAmounts(
        suppliers,
      );
    }
    return _annualAmountsFuture!;
  }

  Future<Map<String, double>> _annualCustomerTotalsFor() {
    return _annualCustomerTotalsFuture ??= _supplierController
        .annualCustomerTotals();
  }

  void _sortSuppliersByChartMode(
    List<Person> suppliers,
    Map<String, Map<String, double>> annualAmounts,
  ) {
    suppliers.sort((a, b) {
      final valueOrder = _supplierChartMode == 'profit'
          ? _supplierProfit(b, annualAmounts).compareTo(
              _supplierProfit(a, annualAmounts),
            )
          : _supplierBuy(b, annualAmounts).compareTo(
              _supplierBuy(a, annualAmounts),
            );
      return valueOrder != 0 ? valueOrder : a.name.compareTo(b.name);
    });
  }

  void _sortSuppliersByBalance(List<Person> suppliers) {
    int group(Person supplier) {
      final remain = _supplierController.unifiedRemainForSupplier(supplier);
      return remain < 0 ? 0 : remain > 0 ? 1 : 2;
    }

    suppliers.sort((a, b) {
      final groupOrder = group(a).compareTo(group(b));
      if (groupOrder != 0) return groupOrder;

      final aRemain = _supplierController.unifiedRemainForSupplier(a);
      final bRemain = _supplierController.unifiedRemainForSupplier(b);
      final amountOrder = group(a) == 2
          ? _latestSupplierDate(b).compareTo(_latestSupplierDate(a))
          : group(a) == 0
          ? bRemain.abs().compareTo(aRemain.abs())
          : bRemain.compareTo(aRemain);
      if (amountOrder != 0) return amountOrder;
      return a.name.compareTo(b.name);
    });
  }

  DateTime _latestSupplierDate(Person supplier) {
    final dates = [
      supplier.summary.lastPayDate,
      supplier.summary.lastBuy,
    ].whereType<DateTime>();
    if (dates.isEmpty) return DateTime.fromMillisecondsSinceEpoch(0);
    return dates.reduce((a, b) => a.isAfter(b) ? a : b);
  }

  double _supplierBuy(
    Person supplier,
    Map<String, Map<String, double>> amounts,
  ) {
    return amounts[supplier.uuid]?['buy'] ?? supplier.summary.totalBuy.toDouble();
  }

  double _supplierSales(
    Person supplier,
    Map<String, Map<String, double>> amounts,
  ) {
    return amounts[supplier.uuid]?['sales'] ?? 0;
  }

  double _supplierProfit(
    Person supplier,
    Map<String, Map<String, double>> amounts,
  ) {
    return amounts[supplier.uuid]?['profit'] ?? 0;
  }

  Widget _supplierSummaryCard(
    BuildContext context,
    List<Person> suppliers,
    Map<String, Map<String, double>> annualAmounts,
    Map<String, double> annualCustomerTotals,
  ) {
    final totalSales = annualCustomerTotals['sales'] ?? 0;
    final totalBuy = annualCustomerTotals['purchase'] ?? 0;
    final totalProfit = annualCustomerTotals['profit'] ?? 0;
    final topSuppliers = suppliers.toList();
    _sortSuppliersByChartMode(topSuppliers, annualAmounts);
    final chartSuppliers = topSuppliers.take(10).toList();
    final slices = chartSuppliers
        .map(
          (supplier) => _SupplierSlice(
            name: supplier.name,
            sales: _supplierSales(supplier, annualAmounts),
            buy: _supplierBuy(supplier, annualAmounts),
            profit: _supplierProfit(supplier, annualAmounts),
          ),
        )
        .where(
          (item) =>
              item.sales.abs() > 0 ||
              item.buy.abs() > 0 ||
              item.profit.abs() > 0,
        )
        .toList();
    String money(double value) => _formatMoney(value.round());

    return Card(
      margin: const EdgeInsets.fromLTRB(14, 10, 14, 6),
      elevation: 4,
      shadowColor: const Color(0x300A2342),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(
              () => _supplierReportExpanded = !_supplierReportExpanded,
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 13, 14, 13),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'گزارش تأمین‌کنندگان',
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    turns: _supplierReportExpanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 180),
                    child: const Icon(Icons.keyboard_arrow_down_rounded),
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            child: _supplierReportExpanded
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                    child: Column(
                      children: [
            const SizedBox(height: 3),
            const Text(
              'از ابتدای سال؛ مبالغ با هفت صفر کمتر نمایش داده می‌شوند',
              style: TextStyle(fontSize: 11, color: Colors.black54),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _supplierValue(
                  context,
                  'فروش کل مشتریان',
                  totalSales,
                  const Color(0xFF203E73),
                ),
                _supplierValue(
                  context,
                  'خرید از تأمین‌کنندگان',
                  totalBuy,
                  const Color(0xFF27834C),
                ),
                _supplierValue(
                  context,
                  annualCustomerTotals.isEmpty
                      ? 'سود در حال محاسبه'
                      : annualCustomerTotals['profit_is_provisional'] == 1
                      ? 'سود موقت'
                      : 'سود قطعی',
                  totalProfit,
                  totalProfit < 0
                      ? const Color(0xFFB92F36)
                      : const Color(0xFF27834C),
                ),
              ],
            ),
            if (slices.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text(
                '۱۰ تأمین‌کننده برتر بر اساس بیشترین '
                '${_supplierChartMode == 'profit' ? 'سود' : 'خرید'}',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 150,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() {
                    _supplierChartMode =
                        _supplierChartMode == 'profit' ? 'buy' : 'profit';
                    _supplierChartSortActive = true;
                  }),
                  child: CustomPaint(
                    painter: _SupplierDonutPainter(
                      slices,
                      byProfit: _supplierChartMode == 'profit',
                    ),
                    child: Center(
                      child: Text(
                        _supplierChartMode == 'profit' ? 'سود' : 'خرید',
                        style: AppTheme.bodySmall(context),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              ...slices.asMap().entries.map(
                    (entry) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        children: [
                          Container(
                            width: 9,
                            height: 9,
                            decoration: BoxDecoration(
                              color: _SupplierDonutPainter.colors[
                                entry.key %
                                    _SupplierDonutPainter.colors.length
                              ],
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              '${entry.value.name} • ${_supplierChartMode == 'profit' ? 'سود' : 'خرید'} ${money(_supplierChartMode == 'profit' ? entry.value.profit : entry.value.buy)}',
                              textAlign: TextAlign.right,
                              style: const TextStyle(fontSize: 11),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
            ],
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _supplierValue(
    BuildContext context,
    String title,
    double value,
    Color color,
  ) {
    return Expanded(
      child: Column(
        children: [
          Text(title, style: AppTheme.bodySmall(context)),
          const SizedBox(height: 4),
          Text(
            _formatMoney(value.round()),
            style: AppTheme.titleMedium(context).copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHero() {
    return SafeArea(
      bottom: false,
      child: SizedBox(
        height: 190,
        child: Stack(
          children: [
            Positioned.fill(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(30),
                ),
                child: CustomPaint(
                  painter: _BrickArchPainter(),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
            Positioned(
              top: 18,
              right: 20,
              child: Row(
                textDirection: TextDirection.rtl,
                children: [
                  const Icon(
                    Icons.view_in_ar_rounded,
                    color: Color(0xFFF08B1D),
                    size: 43,
                  ),
                  const SizedBox(width: 7),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        'دنیای آجر',
                        style: TextStyle(
                          color: Color(0xFF0C1B35),
                          fontSize: 25,
                          fontWeight: FontWeight.w900,
                          height: 1,
                        ),
                      ),
                      Text(
                        'مدیریت خرید و فروش',
                        style: TextStyle(
                          color: const Color(0xFF0C1B35).withOpacity(.58),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Positioned(
              right: 20,
              bottom: 18,
              child: Row(
                textDirection: TextDirection.rtl,
                children: [
                  Container(
                    width: 53,
                    height: 53,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE4ECF7),
                      borderRadius: BorderRadius.circular(17),
                    ),
                    child: const Icon(
                      Icons.handshake_outlined,
                      color: Color(0xFF123A73),
                      size: 31,
                    ),
                  ),
                  const SizedBox(width: 11),
                  const Text(
                    'تأمین‌کنندگان',
                    style: TextStyle(
                      color: Color(0xFF0C1B35),
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBox() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 9),
      child: Container(
        height: 55,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(.92),
          borderRadius: BorderRadius.circular(19),
          border: Border.all(color: const Color(0xFFD3DDEB)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x180A2342),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: TextField(
          controller: _searchController,
          focusNode: _searchFocusNode,
          textDirection: TextDirection.rtl,
          onSubmitted: (_) => _finishSearch(),
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          decoration: InputDecoration(
            hintStyle: TextStyle(
              color: Color(0xFF8995A6),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
            suffixIcon: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(
                    _searchController.text.trim().isEmpty
                        ? Icons.search_rounded
                        : Icons.close,
                    color: Color(0xFF0C1B35),
                    size: 25,
                  ),
                  tooltip: _searchController.text.trim().isEmpty
                      ? 'جست‌وجو'
                      : 'پاک‌کردن جست‌وجو',
                  onPressed: () {
                    if (_searchController.text.trim().isNotEmpty) {
                      _searchController.clear();
                    }
                    _searchFocusNode.unfocus();
                  },
                ),
              ],
            ),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 15,
              vertical: 16,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStats(List<Person> suppliers) {
    final totalBuy = suppliers.fold<int>(
      0,
      (sum, supplier) => sum + supplier.summary.totalBuy,
    );
    final totalPay = suppliers.fold<int>(
      0,
      (sum, supplier) => sum + supplier.summary.totalPay,
    );
    final outstanding = suppliers.fold<int>(
      0,
      (sum, supplier) => sum + supplier.summary.remain,
    );
    final outstandingColor = outstanding < 0
        ? const Color(0xFFB92F36)
        : const Color(0xFF27834C);
    final outstandingBackground = outstanding < 0
        ? const Color(0xFFFFEDEF)
        : const Color(0xFFEAF7EE);
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 2, 14, 13),
      child: Row(
        children: [
          _StatCard(
            title: 'تعداد',
            value: _digits(suppliers.length.toString()),
            icon: Icons.people_alt_outlined,
            color: const Color(0xFF142B4A),
            background: const Color(0xFFEAF0F8),
          ),
          const SizedBox(width: 7),
          _StatCard(
            title: 'خرید کل',
            value: _formatMoney(totalBuy),
            suffix: 'میلیون تومان',
            icon: Icons.shopping_cart_outlined,
            color: const Color(0xFF27834C),
            background: const Color(0xFFEAF7EE),
          ),
          const SizedBox(width: 7),
          _StatCard(
            title: 'پرداختی',
            value: _formatMoney(totalPay),
            suffix: 'میلیون تومان',
            icon: Icons.credit_card_outlined,
            color: const Color(0xFF203E73),
            background: const Color(0xFFEAF0FB),
          ),
          const SizedBox(width: 7),
          _StatCard(
            title: 'مانده کل',
            value: _formatMoney(outstanding.abs()),
            suffix: 'میلیون تومان',
            icon: Icons.savings_outlined,
            color: outstandingColor,
            background: outstandingBackground,
          ),
        ],
      ),
    );
  }

  Widget _buildSelectMode(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
          Expanded(
            child: CustomScrollView(
              controller: _suppliersScrollController,
              slivers: [
                SliverToBoxAdapter(
                  child: GetBuilder<WareHouseController>(
                    id: AppGetxId.wareHouseList,
                    builder: (cont) {
                      // Keep the warehouse choice visible even when stock
                      // color metadata differs from the invoice item's color.
                      // Availability is checked in the warehouse supply step.
                      final warehouses = cont.wareHouses
                          .where(WareHouseController.isActiveWarehouse)
                          .toList();
                      return Column(
                        children: warehouses
                            .map(
                              (warehouse) => _SelectWarehouseCard(
                                name: warehouse.name,
                                onTap: () async {
                                  await _wareHouseController
                                      .loadWarehouseInventory();
                                  await _wareHouseController.selectWareHouse(
                                    warehouse,
                                  );
                                  _invoiceController.selectWareHouse(
                                    _wareHouseController.selectedWareHouse,
                                  );
                                  _mainController.to(
                                    ScreenNames.submitDetailSelect,
                                  );
                                },
                              ),
                            )
                            .toList(),
                      );
                    },
                  ),
                ),
                GetBuilder<SupplierController>(
                  id: AppGetxId.suppliersList,
                  builder: (cont) {
                    final suppliers = cont.filteredSuppliers
                        .where((supplier) => supplier.isActive)
                        .toList();
                    if (suppliers.isEmpty) {
                      return SliverFillRemaining(
                        child: Center(child: Text(AppStrings.customerNotFound)),
                      );
                    }
                    return SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) => SupplierListItem(
                          supplier: suppliers[index],
                          simple: true,
                          onTap: () =>
                              _supplierController.setSuppliersScrollOffset(
                                _suppliersScrollController.offset,
                              ),
                        ),
                        childCount: suppliers.length,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final String? suffix;
  final IconData icon;
  final Color color;
  final Color background;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    required this.background,
    this.suffix,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: 119,
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(21),
          boxShadow: const [
            BoxShadow(
              color: Color(0x170A2342),
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 25, color: color),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontSize: 17,
                fontWeight: FontWeight.w900,
              ),
            ),
            if (suffix != null)
              Text(
                suffix!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: color,
                  fontSize: 8,
                  fontWeight: FontWeight.w700,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PinnedSupplierControlsDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  final double extraExtent;

  _PinnedSupplierControlsDelegate({required this.child, this.extraExtent = 0});

  @override
  double get minExtent => 76 + extraExtent;

  @override
  double get maxExtent => 76 + extraExtent;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return ColoredBox(
      color: const Color(0xFFF2F6FB),
      child: DecoratedBox(
        decoration: BoxDecoration(
          boxShadow: overlapsContent
              ? const [
                  BoxShadow(
                    color: Color(0x180A2342),
                    blurRadius: 8,
                    offset: Offset(0, 3),
                  ),
                ]
              : const [],
        ),
        child: child,
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _PinnedSupplierControlsDelegate oldDelegate) =>
      oldDelegate.extraExtent != extraExtent;
}

class _ModernSupplierCard extends StatefulWidget {
  final Person supplier;
  final double annualBuy;
  final double annualProfit;
  final VoidCallback onTap;
  final bool showActiveToggle;
  final VoidCallback? onToggleActive;

  const _ModernSupplierCard({
    required this.supplier,
    required this.annualBuy,
    required this.annualProfit,
    required this.onTap,
    this.showActiveToggle = false,
    this.onToggleActive,
  });

  @override
  State<_ModernSupplierCard> createState() => _ModernSupplierCardState();
}

class _ModernSupplierCardState extends State<_ModernSupplierCard> {
  final SupplierController _supplierController = Get.find();
  bool _showBankInfo = false;
  bool _loadingBankInfo = false;
  SupplierPaymentInfo? _bankInfo;

  @override
  void didUpdateWidget(covariant _ModernSupplierCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.supplier.uuid != widget.supplier.uuid) {
      _showBankInfo = false;
      _loadingBankInfo = false;
      _bankInfo = null;
    }
  }

  Future<void> _toggleBankInfo() async {
    if (widget.supplier.summary.remain >= 0) return;
    if (_showBankInfo) {
      setState(() => _showBankInfo = false);
      return;
    }
    setState(() {
      _showBankInfo = true;
      _loadingBankInfo = true;
    });
    final info = await SupplierPaymentInfoService.load(
      widget.supplier.uuid ?? '',
    );
    if (!mounted) return;
    setState(() {
      _bankInfo = info;
      _loadingBankInfo = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final supplier = widget.supplier;
    final annualBuy = widget.annualBuy;
    final annualProfit = widget.annualProfit;
    final onTap = widget.onTap;
    final showActiveToggle = widget.showActiveToggle;
    final onToggleActive = widget.onToggleActive;
    final remain = _supplierController.unifiedRemainForSupplier(supplier);
    final lastBuy = supplier.summary.lastBuy;
    final description = supplier.desc?.trim().isNotEmpty == true
        ? supplier.desc!.trim()
        : 'نوع تأمین ثبت نشده';
    final statusColor = remain == 0
        ? const Color(0xFF536275)
        : remain > 0
        ? const Color(0xFF27834C)
        : const Color(0xFFB92F36);
    final statusBackground = remain == 0
        ? const Color(0xFFEAF0F8)
        : remain > 0
        ? const Color(0xFFE0F3E6)
        : const Color(0xFFFFE4E7);

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            elevation: 2,
            shadowColor: const Color(0x300A2342),
            child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: showActiveToggle ? 184 : 151,
            ),
            child: Row(
              textDirection: TextDirection.ltr,
              children: [
                SizedBox(
                  width: 126,
                  child: Container(
                    margin: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0F4F9),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.calendar_month_outlined,
                          color: Color(0xFF203E73),
                          size: 24,
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'آخرین خرید',
                          style: TextStyle(
                            color: Color(0xFF203E73),
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          lastBuy == null ? '—' : _jalaliDate(lastBuy),
                          style: const TextStyle(
                            color: Color(0xFF203E73),
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 6),
                        GestureDetector(
                          onTap: remain < 0 ? _toggleBankInfo : null,
                          child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 5),
                          decoration: BoxDecoration(
                            color: statusBackground,
                            borderRadius: BorderRadius.circular(13),
                          ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Column(
                                  children: [
                                    Text(
                                      'مانده حساب',
                                      style: TextStyle(
                                        color: statusColor,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    Text(
                                      remain == 0
                                          ? 'تسویه'
                                          : _formatMoney(remain.abs()),
                                      style: TextStyle(
                                        color: statusColor,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ],
                                ),
                                if (remain < 0) ...[
                                  const SizedBox(width: 6),
                                  Icon(
                                    _showBankInfo
                                        ? Icons.keyboard_arrow_up
                                        : Icons.keyboard_arrow_down,
                                    color: statusColor,
                                    size: 22,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(7, 16, 9, 16),
                    child: Row(
                      textDirection: TextDirection.ltr,
                      children: [
                        Expanded(
                          child: Directionality(
                            textDirection: TextDirection.rtl,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: Text(
                                    supplier.name,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.right,
                                    style: const TextStyle(
                                      color: Color(0xFF0C1B35),
                                      fontSize: 19,
                                      fontWeight: FontWeight.w900,
                                      height: 1.35,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 7),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: Text(
                                    description,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.right,
                                    style: const TextStyle(
                                      color: Color(0xFF64748B),
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: Text(
                                    'جمع خرید: ${_formatMoney(annualBuy.round())} میلیون تومان • سود: ${_formatMoney(annualProfit.round())}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.right,
                                    style: const TextStyle(
                                      color: Color(0xFF27834C),
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                if (showActiveToggle) ...[
                                  const SizedBox(height: 5),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: OutlinedButton.icon(
                                      onPressed: onToggleActive,
                                      icon: Icon(
                                        supplier.isActive
                                            ? Icons.toggle_on_outlined
                                            : Icons.toggle_off_outlined,
                                        size: 19,
                                      ),
                                      label: Text(
                                        supplier.isActive ? 'فعال' : 'غیرفعال',
                                      ),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: supplier.isActive
                                            ? const Color(0xFF287A52)
                                            : const Color(0xFFB92F36),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        minimumSize: Size.zero,
                                        tapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
            ),
          ),
          if (_showBankInfo) _supplierBankInfoCard(),
        ],
      ),
    );
  }

  Widget _supplierBankInfoCard() {
    if (_loadingBankInfo) {
      return const Padding(
        padding: EdgeInsets.only(top: 8),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    final info = _bankInfo;
    if (info == null) return const SizedBox.shrink();
    final entries = <({String label, String value})>[
      if (info.fullName.trim().isNotEmpty)
        (label: info.fullNameLabel, value: info.fullName),
      if (info.cardNumber.trim().isNotEmpty)
        (label: info.cardNumberLabel, value: info.cardNumber),
      if (info.shebaNumber.trim().isNotEmpty)
        (label: info.shebaNumberLabel, value: info.shebaNumber),
      if (info.nationalId.trim().isNotEmpty)
        (label: info.nationalIdLabel, value: info.nationalId),
      ...info.extraRows
          .where((row) => row.value.trim().isNotEmpty)
          .map((row) => (label: row.label, value: row.value)),
    ];
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD6E0EC)),
      ),
      child: entries.isEmpty
          ? const Text('اطلاعات بانکی ثبت نشده است.')
          : Column(
              children: entries
                  .map(
                    (entry) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () async {
                          await Clipboard.setData(
                            ClipboardData(text: entry.value.trim()),
                          );
                        },
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                entry.label.trim().isEmpty
                                    ? 'اطلاعات بانکی'
                                    : entry.label,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.right,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF52627A),
                                ),
                              ),
                              const SizedBox(height: 3),
                              SizedBox(
                                width: double.infinity,
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    entry.value,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textDirection: TextDirection.ltr,
                                    textAlign: TextAlign.left,
                                    style: const TextStyle(
                                      fontFamily: 'Roboto',
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF182B52),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
    );
  }
}

class _SupplierSlice {
  final String name;
  final double sales;
  final double buy;
  final double profit;

  const _SupplierSlice({
    required this.name,
    required this.sales,
    required this.buy,
    required this.profit,
  });
}

class _SupplierDonutPainter extends CustomPainter {
  static const colors = [
    Color(0xFF00897B),
    Color(0xFF1E88E5),
    Color(0xFFFFA000),
    Color(0xFF8E24AA),
    Color(0xFFE53935),
    Color(0xFF546E7A),
  ];

  final List<_SupplierSlice> slices;
  final bool byProfit;

  const _SupplierDonutPainter(this.slices, {required this.byProfit});

  @override
  void paint(Canvas canvas, Size size) {
    final total = slices.fold<double>(
      0,
      (sum, slice) => sum + (byProfit ? slice.profit.abs() : slice.buy.abs()),
    );
    if (total <= 0) return;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 12;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 24;
    var start = -math.pi / 2;
    for (var index = 0; index < slices.length; index++) {
      final amount = byProfit
          ? slices[index].profit.abs()
          : slices[index].buy.abs();
      final sweep = 2 * math.pi * amount / total;
      paint.color = colors[index % colors.length];
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        start,
        sweep,
        false,
        paint,
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _SupplierDonutPainter oldDelegate) =>
      oldDelegate.slices != slices || oldDelegate.byProfit != byProfit;
}

class _SelectWarehouseCard extends StatelessWidget {
  final String name;
  final VoidCallback onTap;

  const _SelectWarehouseCard({required this.name, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 18),
      height: 86,
      decoration: BoxDecoration(
        color: const Color(0xFFE5F3FF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF4A90C2), width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x224A90C2),
            blurRadius: 5,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.warehouse_outlined, color: Color(0xFF276B9A)),
            const SizedBox(width: 8),
            Text(
              'تأمین از انبار${name.isEmpty ? '' : ' $name'}',
              style: AppTheme.titleMedium(context).copyWith(
                color: const Color(0xFF194E73),
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BrickArchPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final background = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFE6EEF8), Color(0xFFF9FBFE)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, background);
    final brick = Paint()..color = const Color(0xFFD7A16E).withOpacity(.38);
    final darkBrick = Paint()..color = const Color(0xFFA96337).withOpacity(.25);
    final archWidth = size.width * .62;
    final base = size.height * .82;
    for (var i = 0; i < 4; i++) {
      final left = -archWidth * .3 + i * archWidth * .26;
      final rect = Rect.fromLTWH(
        left,
        size.height * .18,
        archWidth * .22,
        base,
      );
      canvas.drawRect(rect, brick);
      canvas.drawArc(
        Rect.fromLTWH(
          left,
          size.height * .02,
          archWidth * .22,
          archWidth * .36,
        ),
        3.14,
        3.14,
        false,
        brick,
      );
      canvas.drawLine(
        Offset(rect.left + 8, rect.top),
        Offset(rect.left + 8, base),
        darkBrick,
      );
    }
    final wash = Paint()
      ..shader = LinearGradient(
        colors: [Colors.transparent, const Color(0xFFF8FBFF).withOpacity(.9)],
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, wash);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

String _digits(String value) {
  const latin = '0123456789';
  const persian = '۰۱۲۳۴۵۶۷۸۹';
  return value.split('').map((char) {
    final index = latin.indexOf(char);
    return index < 0 ? char : persian[index];
  }).join();
}

String _formatMoney(int rial) {
  final value = (rial / 10000000).round().toString();
  final grouped = value.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (match) => '٬',
  );
  return _digits(grouped);
}

String _jalaliDate(DateTime date) {
  final jalali = AppDate.tryJalali(date) ?? Jalali.now();
  return _digits(
    '${jalali.year}/${jalali.month.toString().padLeft(2, '0')}/${jalali.day.toString().padLeft(2, '0')}',
  );
}

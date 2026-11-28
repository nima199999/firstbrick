import 'package:khesht/models/category_color_model.dart';

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:khesht/controllers/invoice_controller.dart';
import 'package:khesht/controllers/main_controller.dart';
import 'package:khesht/controllers/sync_controller.dart';
import 'package:khesht/controllers/ware_controller.dart';
import 'package:khesht/controllers/ware_house_controller.dart';
import 'package:khesht/models/category_model.dart';
import 'package:khesht/models/factory_model.dart';
import 'package:khesht/models/stock_model.dart';
import 'package:khesht/models/ware_model.dart';
import 'package:khesht/ui/dialogs/ware_dialogs.dart';
import 'package:khesht/ui/dialogs/warehouse_driver_picker_dialog.dart';
import 'package:khesht/ui/dialogs/warehouse_order_sms_dialog.dart';
import 'package:khesht/ui/items/customer_list_item.dart';
import 'package:khesht/ui/items/stock_list_item.dart';
import 'package:khesht/ui/dialogs/pending_warehouse_order_edit_dialog.dart';
import 'package:khesht/utils/constants.dart';
import 'package:khesht/utils/getx_id.dart';
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/syncing_progress_status.dart';
import 'package:khesht/utils/theme.dart';

class _WarehouseStoredPalette {
  static const navy = Color(0xFF101D2B);
  static const navySoft = Color(0xFF1C2D40);
  static const gold = Color(0xFFC9A35E);
  static const goldLight = Color(0xFFF2D9A3);
  static const cream = Color(0xFFF8F4ED);
}

class WareStoredListScreen extends StatefulWidget {
  const WareStoredListScreen({Key? key}) : super(key: key);

  @override
  _WareStoredListScreenState createState() => _WareStoredListScreenState();
}

class _WareStoredListScreenState extends State<WareStoredListScreen> {
  final _wareHouseController = Get.find<WareHouseController>();
  final _wareController = Get.find<WareController>();
  final _invoiceController = Get.find<InvoiceController>();
  final _mainController = Get.find<MainController>();
  late final ScrollController _scrollController;
  String? _expandedStockKey;
  bool _expandedReportVisible = false;
  bool _expandedStockPinned = false;
  bool _pendingOrdersExpanded = false;
  String? _highlightStockKey;
  static const double _pinnedStockHeaderExtent = 204;
  final GlobalKey _expandedStockHeaderKey = GlobalKey();
  final GlobalKey _expandedStockReportKey = GlobalKey();
  bool _warehouseReportExpanded = false;
  bool _warehouseChartByProfit = false;
  Future<Map<String, Map<String, double>>>? _salesAmountsFuture;
  String _salesAmountsSignature = '';

  String _stockKey(Stock stock) => _wareHouseController.warehouseStockKey(
    warehouseUuid: stock.wareHouse?.uuid,
    wareUuid: stock.ware?.uuid,
    colorUuid: stock.color?.uuid,
  );

  String _reportStockKey(Stock stock) =>
      _wareHouseController.warehouseReportStockKey(stock);

  void _scrollToExpandedReport() {
    if (!mounted || !_scrollController.hasClients) return;
    final reportObject = _expandedStockReportKey.currentContext
        ?.findRenderObject();
    if (reportObject == null) return;
    final viewport = RenderAbstractViewport.of(reportObject);
    if (viewport == null) return;

    final reportOffset = viewport.getOffsetToReveal(reportObject, 0).offset;
    final desiredOffset = (reportOffset - _pinnedStockHeaderExtent)
        .clamp(0.0, _scrollController.position.maxScrollExtent)
        .toDouble();
    _scrollController.animateTo(
      desiredOffset,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  void _setExpandedStock(String key, bool expanded) {
    setState(() {
      _expandedStockKey = expanded ? key : null;
      _expandedReportVisible = expanded;
      _expandedStockPinned = expanded;
    });
    if (expanded) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToExpandedReport();
        Future<void>.delayed(const Duration(milliseconds: 250), () {
          if (mounted) _scrollToExpandedReport();
        });
        Future<void>.delayed(const Duration(milliseconds: 700), () {
          if (mounted) _scrollToExpandedReport();
        });
      });
    }
  }

  Future<Map<String, Map<String, double>>> _salesAmountsFor(
    List<Stock> stocks,
  ) {
    final signature = stocks
        .map((stock) => '${_reportStockKey(stock)}:${stock.qty}')
        .join('|');
    if (_salesAmountsFuture == null || _salesAmountsSignature != signature) {
      _salesAmountsSignature = signature;
      _salesAmountsFuture = _wareHouseController.warehouseYearAmounts(stocks);
    }
    return _salesAmountsFuture!;
  }

  void _selectStockForInvoice(Stock stock) {
    final ware = stock.ware;
    if (ware == null || ware.uuid == null || stock.qty <= 0) return;

    final selectedWare = _wareController.selectWare(ware);
    _invoiceController.selectWare(selectedWare);
    WareDialogs.selectWareForInvoice(
      context,
      initialPrice: ware.salePrice,
      maxQty: stock.qty,
      singleColor: stock.color == null
          ? null
          : CategoryColor(
              color: stock.color,
              colorUuid: stock.color!.uuid ?? '',
            ),
      wareHouse: stock.wareHouse,
      allowWarehouseOverage: true,
      then: (saved) {
        if (!saved || !mounted) return;
        _wareController.changeSelectMode(false);
        _mainController.to(
          ScreenNames.invoice,
          forgetList: [
            ScreenNames.factories,
            ScreenNames.categories,
            ScreenNames.wares,
            ScreenNames.waresSearch,
            ScreenNames.wareStored,
            ScreenNames.buyHistory,
            ScreenNames.waresEdit,
          ],
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    _mainController.setNestedBackHandler(this, _closeExpandedStock);
    _scrollController = ScrollController();
    _scrollController.addListener(_handlePinnedStockScroll);
    _wareHouseController.loadWareHouseWares();
    _wareHouseController.loadPendingWarehouseOrders();
  }

  @override
  void dispose() {
    _mainController.clearNestedBackHandler(this);
    _scrollController.dispose();
    super.dispose();
  }

  bool _closeExpandedStock() {
    final key = _expandedStockKey;
    if (key == null) return false;
    _setExpandedStock(key, false);
    return true;
  }

  void _handlePinnedStockScroll() {
    if (!mounted || _expandedStockKey == null || _expandedReportVisible) {
      return;
    }
    if (!_scrollController.hasClients ||
        _scrollController.position.userScrollDirection !=
            ScrollDirection.reverse) {
      return;
    }
    _setExpandedStock(_expandedStockKey!, false);
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _WarehouseStoredBackgroundPainter(),
      child: GetBuilder<WareHouseController>(
        id: AppGetxId.wareStoredList,
        builder: (cont) {
          final entries = cont.wares.entries.where((entry) {
            // Positive balances are visible by default; an item disappears only
            // after the user explicitly removes it from the warehouse list.
            if (!_wareHouseController.isWarehouseStockVisible(entry.key)) {
              return false;
            }
            return true;
          }).toList()..sort((a, b) => b.key.qty.compareTo(a.key.qty));
          final pendingReturnKey =
              _wareHouseController.pendingWarehouseReturnStockKey;
          if (pendingReturnKey != null && _expandedStockKey == null) {
            MapEntry<Stock, List<Ware>>? targetEntry;
            for (final entry in entries) {
              if (_wareHouseController.matchesPendingWarehouseReturn(
                entry.key,
              )) {
                targetEntry = entry;
                break;
              }
            }
            if (targetEntry != null) {
              final targetKey = _stockKey(targetEntry.key);
              _wareHouseController.clearPendingWarehouseReturn();
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted && _expandedStockKey == null) {
                  setState(() => _highlightStockKey = targetKey);
                  _setExpandedStock(targetKey, true);
                  Future<void>.delayed(const Duration(milliseconds: 2800), () {
                    if (mounted && _highlightStockKey == targetKey) {
                      setState(() => _highlightStockKey = null);
                    }
                  });
                }
              });
            }
          }
          StockListItem stockItem(
            Stock stock, {
            Key? key,
            bool cardOnly = false,
            bool reportOnly = false,
            bool highlightOnOpen = false,
          }) => StockListItem(
            key: key,
            stock: stock,
            cardOnly: cardOnly,
            reportOnly: reportOnly,
            highlightOnOpen: highlightOnOpen,
            warehouseTheme: true,
            onExpansionChanged: (expanded) {
              final stockKey = _stockKey(stock);
              if (cardOnly && !expanded) {
                // A second tap releases the pin but keeps the card in the
                // scrollable list instead of removing it abruptly.
                setState(() {
                  _expandedReportVisible = false;
                  _expandedStockPinned = false;
                });
                return;
              }
              _setExpandedStock(stockKey, expanded);
            },
            onSelect: _wareController.selectMode
                ? () => _selectStockForInvoice(stock)
                : null,
            fixedInWarehouse: _wareHouseController.isFixedStock(stock),
            onFixedChanged: _wareController.selectMode
                ? null
                : (fixed) => _wareHouseController.setFixedStock(stock, fixed),
            onHide: _wareController.selectMode
                ? null
                : () {
                    if (mounted) {
                      setState(() => _expandedStockKey = null);
                    }
                    _wareHouseController.hideStock(stock);
                  },
          );

          Stock? expandedStock;
          if (_expandedStockKey != null) {
            for (final entry in entries) {
              if (_stockKey(entry.key) == _expandedStockKey) {
                expandedStock = entry.key;
                break;
              }
            }
          }
          final otherStocks = expandedStock == null
              ? entries.map((entry) => entry.key).toList()
              : entries
                    .map((entry) => entry.key)
                    .where((stock) => !identical(stock, expandedStock))
                    .toList();
          final listStocks = expandedStock != null && !_expandedStockPinned
              ? [expandedStock!, ...otherStocks]
              : otherStocks;

          if (entries.isEmpty && cont.wareStoredLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          return CustomScrollView(
            controller: _scrollController,
            slivers: [
              if (expandedStock != null && _expandedStockPinned)
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _PinnedStockCardDelegate(
                    child: Container(
                      key: _expandedStockHeaderKey,
                      color: _WarehouseStoredPalette.navy,
                      child: stockItem(
                        expandedStock!,
                        cardOnly: true,
                        highlightOnOpen:
                            _highlightStockKey == _stockKey(expandedStock!),
                      ),
                    ),
                  ),
                ),
              if (expandedStock != null && _expandedReportVisible)
                SliverToBoxAdapter(
                  child: Container(
                    key: _expandedStockReportKey,
                    color: _WarehouseStoredPalette.navy,
                    child: stockItem(expandedStock!, reportOnly: true),
                  ),
                ),
              if (expandedStock == null &&
                  cont.pendingWarehouseOrders.isNotEmpty)
                SliverToBoxAdapter(
                  child: _pendingOrders(cont.pendingWarehouseOrders),
                ),
              if (expandedStock == null || !_expandedStockPinned)
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => stockItem(
                      listStocks[index],
                      key: ValueKey((
                        listStocks[index].ware?.uuid,
                        listStocks[index].color?.uuid,
                        listStocks[index].wareHouse?.uuid,
                      )),
                    ),
                    childCount: listStocks.length,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _pendingOrders(List orders) {
    final latestDate = DateFormat('yyyy/MM/dd HH:mm').format(
      orders
          .map<DateTime>((order) => order.createdAt as DateTime)
          .reduce((a, b) => a.isAfter(b) ? a : b),
    );
    if (!_pendingOrdersExpanded) {
      return Align(
        alignment: Alignment.centerRight,
        child: IconButton(
          tooltip: 'نمایش سفارش‌های در انتظار دریافت',
          onPressed: () => setState(() => _pendingOrdersExpanded = true),
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: _WarehouseStoredPalette.goldLight,
            size: 30,
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            color: _WarehouseStoredPalette.navySoft,
            margin: EdgeInsets.zero,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: const BorderSide(color: _WarehouseStoredPalette.gold),
            ),
            elevation: 8,
            child: Column(
              children: [
                InkWell(
                  onTap: () => setState(
                    () => _pendingOrdersExpanded = !_pendingOrdersExpanded,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.local_shipping_outlined,
                          color: Colors.orange,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const Text(
                                'سفارش‌های در انتظار دریافت',
                                style: TextStyle(
                                  color: _WarehouseStoredPalette.goldLight,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${orders.length} سفارش • آخرین ثبت: $latestDate',
                                style: const TextStyle(
                                  color: Color(0xFFB9C2CC),
                                ),
                              ),
                            ],
                          ),
                        ),
                        AnimatedRotation(
                          turns: _pendingOrdersExpanded ? 0.5 : 0,
                          duration: const Duration(milliseconds: 220),
                          child: const Icon(Icons.keyboard_arrow_down_rounded),
                        ),
                      ],
                    ),
                  ),
                ),
                AnimatedSize(
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutCubic,
                  child: _pendingOrdersExpanded
                      ? Padding(
                          padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                          child: Column(
                            children: orders
                                .map<Widget>(_pendingOrderCard)
                                .toList(),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _pendingOrderCard(dynamic order) {
    final date = DateFormat('yyyy/MM/dd HH:mm').format(order.createdAt);
    return Card(
      color: const Color(0xFFFFF8E8),
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.local_shipping_outlined, color: Colors.orange),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'تأمین‌کننده: ${order.supplierName}',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                IconButton(
                  tooltip: 'ارسال پیامک سفارش',
                  onPressed: () => WarehouseOrderSmsDialog.show(context, order),
                  icon: const Icon(Icons.sms_outlined),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text('تاریخ سفارش: $date'),
            Text('انبار: ${order.warehouseName}'),
            const Divider(),
            ...order.items.map<Widget>(
              (item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Text(
                  '${item.categoryName} - ${item.displayName}: ${_pendingQty(item.qty)} ${item.unit}',
                  textAlign: TextAlign.right,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Directionality(
              textDirection: ui.TextDirection.ltr,
              child: Row(
                children: [
                  Expanded(
                    child: Directionality(
                      textDirection: ui.TextDirection.rtl,
                      child: OutlinedButton.icon(
                        onPressed: () => PendingWarehouseOrderEditDialog.show(
                          context,
                          order,
                        ),
                        icon: const Icon(Icons.edit_outlined),
                        label: const Text('ویرایش'),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Directionality(
                      textDirection: ui.TextDirection.rtl,
                      child: FilledButton.icon(
                        onPressed: () => _confirmPendingOrder(order),
                        icon: const Icon(Icons.verified_outlined),
                        label: const Text('تایید دریافت'),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Directionality(
                      textDirection: ui.TextDirection.rtl,
                      child: OutlinedButton.icon(
                        onPressed: () => _selectPendingOrderDriver(order),
                        icon: const Icon(Icons.person_add_alt_1_outlined),
                        label: Text(
                          order.driverName?.toString().trim().isNotEmpty == true
                              ? order.driverName.toString()
                              : 'انتخاب راننده',
                        ),
                      ),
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

  String _pendingQty(double value) => value == value.roundToDouble()
      ? value.toInt().toString()
      : value.toString();

  Future<void> _confirmPendingOrder(dynamic order) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('تأیید دریافت سفارش'),
        content: Text(
          'آیا دریافت سفارش تأمین‌کننده ${order.supplierName} در انبار تأیید می‌شود؟',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('خیر'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('بله'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (confirmed == false) {
      await _wareHouseController.discardPendingWarehouseOrder(order);
      return;
    }
    if (confirmed != true) return;
    final saved = await _wareHouseController.confirmPendingWarehouseOrder(
      order,
    );
    if (!mounted) return;
    Get.snackbar(
      'تأیید دریافت',
      saved
          ? 'دریافت سفارش ثبت شد و کارت حذف شد.'
          : 'ثبت دریافت سفارش انجام نشد.',
    );
  }

  Future<void> _selectPendingOrderDriver(dynamic order) async {
    final selection = await WarehouseDriverPickerDialog.show(context);
    if (!mounted || selection == null) return;
    await _wareHouseController.updatePendingWarehouseOrder(
      order.copyWith(
        driverUuid: selection.uuid,
        driverName: selection.name,
        driverPhone: selection.phone,
        replaceDriver: true,
      ),
    );
  }

  Widget _summaryCard(
    BuildContext context, {
    required double totalBuy,
    required double totalSell,
    required double totalProfit,
    required List<Stock> rankedStocks,
    required Map<String, double> saleAmounts,
    required Map<String, double> purchaseAmounts,
    required Map<String, double> profitAmounts,
  }) {
    String scaledValue(double value) =>
        (value / 10000000).round().toFormattedString();

    Widget valueColumn(String title, double value, Color color) {
      return Expanded(
        child: Column(
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppTheme.bodySmall(context),
            ),
            const SizedBox(height: 5),
            Text(
              scaledValue(value),
              textAlign: TextAlign.center,
              style: AppTheme.titleMedium(context)
                  .copyWith(color: color, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      );
    }

    final topSales = rankedStocks.take(6).toList();
    final lowSales = rankedStocks.reversed.take(3).toList();
    final hasSaleAmount = saleAmounts.values.any((amount) => amount.abs() > 0);
    final chartTitle = _warehouseChartByProfit
        ? 'سود'
        : hasSaleAmount
        ? 'فروش'
        : 'ارزش خرید';
    final chartAmounts = _warehouseChartByProfit
        ? profitAmounts
        : hasSaleAmount
        ? saleAmounts
        : purchaseAmounts;
    final chartStocks = <Stock>[];
    for (final stock in [...topSales, ...lowSales]) {
      if (!chartStocks.any(
        (item) => _reportStockKey(item) == _reportStockKey(stock),
      )) {
        chartStocks.add(stock);
      }
    }
    final slices = chartStocks
        .map(
          (stock) => _SalesSlice(
            label: _stockDisplayName(stock),
            amount: chartAmounts[_reportStockKey(stock)] ?? 0,
          ),
        )
        .toList();

    return Card(
      margin: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      color: _WarehouseStoredPalette.navySoft,
      elevation: 8,
      shadowColor: Colors.black54,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: _WarehouseStoredPalette.gold),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(
              () => _warehouseReportExpanded = !_warehouseReportExpanded,
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'گزارش انبار',
                      textAlign: TextAlign.right,
                      style: AppTheme.titleMedium(context).copyWith(
                        color: _WarehouseStoredPalette.goldLight,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    turns: _warehouseReportExpanded ? 0.5 : 0,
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
            child: _warehouseReportExpanded
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
                    child: Column(
                      children: [
                        const SizedBox(height: 3),
                        const Text(
                          'ارقام بر مبنای ۱۰٬۰۰۰٬۰۰۰ ریال',
                          style: TextStyle(fontSize: 11, color: Colors.black54),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            valueColumn(
                              'خرید کل',
                              totalBuy,
                              Colors.blueGrey.shade700,
                            ),
                            valueColumn(
                              'سود',
                              totalProfit,
                              totalProfit < 0
                                  ? Colors.red.shade700
                                  : Colors.green.shade700,
                            ),
                            valueColumn(
                              'فروش کل',
                              totalSell,
                              Colors.teal.shade700,
                            ),
                          ],
                        ),
                        if (slices.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          Text(
                            'نمودار اقلام بر اساس $chartTitle',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            width: double.infinity,
                            height: 150,
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => setState(
                                () => _warehouseChartByProfit =
                                    !_warehouseChartByProfit,
                              ),
                              child: CustomPaint(
                                painter: _SalesDonutPainter(slices),
                                child: Center(
                                  child: Text(
                                    chartTitle,
                                    style: AppTheme.bodySmall(context),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 10,
                            runSpacing: 6,
                            children: [
                              for (
                                var index = 0;
                                index < slices.length;
                                index++
                              )
                                _salesLegendItem(
                                  context,
                                  slices[index],
                                  _SalesDonutPainter.colors[index %
                                      _SalesDonutPainter.colors.length],
                                  scaledValue,
                                  chartTitle,
                                ),
                            ],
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

  double _chartAmount(
    Stock stock,
    Map<String, double> saleAmounts,
    Map<String, double> purchaseAmounts,
    Map<String, double> profitAmounts,
  ) {
    final hasSaleAmount = saleAmounts.values.any((amount) => amount.abs() > 0);
    final amounts = _warehouseChartByProfit
        ? profitAmounts
        : hasSaleAmount
        ? saleAmounts
        : purchaseAmounts;
    return amounts[_reportStockKey(stock)] ?? 0;
  }

  String _stockDisplayName(Stock stock) {
    final categoryName = stock.ware?.category?.name.trim() ?? '';
    final itemName = stock.ware?.name.trim().isNotEmpty == true
        ? stock.ware!.name.trim()
        : 'کالا';
    return categoryName.isEmpty ? itemName : '$categoryName $itemName';
  }

  Widget _salesLegendItem(
    BuildContext context,
    _SalesSlice slice,
    Color color,
    String Function(double) formatAmount,
    String metricTitle,
  ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          '${slice.label} • $metricTitle: ${formatAmount(slice.amount)}',
          style: AppTheme.bodySmall(context),
        ),
      ],
    );
  }
}

class _WarehouseStoredBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFEAF0FF), Color(0xFFF6F9FF)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(rect),
    );
    final paint = Paint()
      ..color = _WarehouseStoredPalette.gold.withOpacity(0.10)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final path = Path()
      ..moveTo(size.width * .9, -20)
      ..cubicTo(
        size.width * .7,
        size.height * .18,
        size.width * .4,
        size.height * .22,
        -20,
        size.height * .45,
      );
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _WarehouseStoredBackgroundPainter oldDelegate) =>
      false;
}

class _PinnedStockCardDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;

  _PinnedStockCardDelegate({required this.child});

  @override
  double get minExtent => 204;

  @override
  double get maxExtent => 204;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Material(
      color: _WarehouseStoredPalette.navy,
      elevation: overlapsContent ? 4 : 0,
      child: child,
    );
  }

  @override
  bool shouldRebuild(covariant _PinnedStockCardDelegate oldDelegate) => true;
}

class _SalesSlice {
  final String label;
  final double amount;

  const _SalesSlice({required this.label, required this.amount});
}

class _SalesDonutPainter extends CustomPainter {
  static const colors = [
    Color(0xFF00897B),
    Color(0xFF1E88E5),
    Color(0xFFFFA000),
    Color(0xFF8E24AA),
    Color(0xFFE53935),
    Color(0xFF546E7A),
  ];

  final List<_SalesSlice> slices;

  const _SalesDonutPainter(this.slices);

  @override
  void paint(Canvas canvas, Size size) {
    final total = slices.fold<double>(
      0,
      (sum, slice) => sum + slice.amount.abs(),
    );
    if (total <= 0) return;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 12;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 24
      ..strokeCap = StrokeCap.butt;
    var start = -math.pi / 2;
    for (var index = 0; index < slices.length; index++) {
      final sweep = 2 * math.pi * slices[index].amount.abs() / total;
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
  bool shouldRepaint(covariant _SalesDonutPainter oldDelegate) =>
      oldDelegate.slices != slices;
}

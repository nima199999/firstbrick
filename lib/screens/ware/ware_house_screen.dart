import 'package:khesht/models/category_color_model.dart';

import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/invoice_controller.dart';
import 'package:khesht/controllers/main_controller.dart';
import 'package:khesht/controllers/ware_controller.dart';
import 'package:intl/intl.dart';
import 'package:khesht/controllers/ware_house_controller.dart';
import 'package:khesht/models/stock_model.dart';
import 'package:khesht/ui/dialogs/ware_dialogs.dart';
import 'package:khesht/ui/dialogs/warehouse_driver_picker_dialog.dart';
import 'package:khesht/ui/dialogs/warehouse_order_sms_dialog.dart';
import 'package:khesht/ui/items/stock_list_item.dart';
import 'package:khesht/ui/dialogs/pending_warehouse_order_edit_dialog.dart';
import 'package:khesht/utils/constants.dart';
import 'package:khesht/utils/colors.dart';
import 'package:khesht/utils/getx_id.dart';
import 'package:khesht/utils/theme.dart';

class _WarehousePalette {
  static const navy = Color(0xFF101D2B);
  static const navySoft = Color(0xFF1C2D40);
  static const gold = Color(0xFFC9A35E);
  static const goldLight = Color(0xFFF2D9A3);
  static const copper = Color(0xFF984924);
  static const copperDark = Color(0xFF703019);
  static const cream = Color(0xFFF8F4ED);
  static const ink = Color(0xFF15191F);
}

class WareHouseScreen extends StatefulWidget {
  const WareHouseScreen({Key? key}) : super(key: key);

  @override
  _WareHouseScreenState createState() => _WareHouseScreenState();
}

class _WareHouseScreenState extends State<WareHouseScreen>
    with TickerProviderStateMixin {
  late final ScrollController _scrollController;
  String? _expandedStockKey;
  bool _expandedReportVisible = false;
  bool _expandedStockPinned = false;
  bool _pendingOrdersExpanded = false;
  String? _highlightStockKey;
  static const double _pinnedStockHeaderExtent = 204;
  final GlobalKey _expandedStockHeaderKey = GlobalKey();
  final GlobalKey _expandedStockReportKey = GlobalKey();
  final _wareController = Get.find<WareController>();
  final _invoiceController = Get.find<InvoiceController>();
  final _mainController = Get.find<MainController>();

  @override
  void initState() {
    super.initState();
    _mainController.setNestedBackHandler(this, _closeExpandedStock);
    _scrollController = ScrollController();
    _scrollController.addListener(_handlePinnedStockScroll);
    final warehouseController = Get.find<WareHouseController>();
    warehouseController.loadWarehouseInventory();
    warehouseController.loadPendingWarehouseOrders();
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

  String _stockKey(Stock stock, String? warehouseUuid) =>
      Get.find<WareHouseController>().warehouseStockKey(
        warehouseUuid: warehouseUuid,
        wareUuid: stock.ware?.uuid,
        colorUuid: stock.color?.uuid,
      );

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
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _WarehouseBackgroundPainter(),
      child: GetBuilder<WareHouseController>(
        id: AppGetxId.wareHouseStockList,
        builder: (cont) {
          final stocks = cont.selectedWareHouse.stocks
              .where(cont.isWarehouseStockVisible)
              .toList();
          final warehouseUuid = cont.selectedWareHouse.uuid;
          final pendingReturnKey = cont.pendingWarehouseReturnStockKey;
          if (pendingReturnKey != null && _expandedStockKey == null) {
            Stock? targetStock;
            for (final stock in stocks) {
              if (cont.matchesPendingWarehouseReturn(stock)) {
                targetStock = stock;
                break;
              }
            }
            if (targetStock != null) {
              final targetKey = _stockKey(targetStock, warehouseUuid);
              cont.clearPendingWarehouseReturn();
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
          final inventoryValue = stocks.fold<double>(
            0,
            (total, stock) => total + stock.qty * (stock.purchasePrice ?? 0),
          );
          final saleValue = stocks.fold<double>(
            0,
            (total, stock) => total + stock.qty * (stock.ware?.salePrice ?? 0),
          );
          final activeWarehouses = cont.warehouseInventory
              .where(WareHouseController.isActiveWarehouse)
              .toList();
          final reportWarehouseValue = activeWarehouses.isEmpty
              ? null
              : activeWarehouses.fold<double>(
                  0,
                  (total, warehouse) =>
                      total +
                      warehouse.stocks
                          .where(cont.isWarehouseStockVisible)
                          .fold<double>(
                            0,
                            (warehouseTotal, stock) =>
                                warehouseTotal +
                                stock.qty * (stock.purchasePrice ?? 0),
                          ),
                );

          final pendingOrders = cont.pendingWarehouseOrders
              .where(
                (order) => order.warehouseUuid == cont.selectedWareHouse.uuid,
              )
              .toList();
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
            onSelect: _wareController.selectMode
                ? () => _selectStockForInvoice(stock)
                : null,
            onExpansionChanged: (expanded) {
              final stockKey = _stockKey(stock, warehouseUuid);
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
            onHide: () {
              if (mounted) setState(() => _expandedStockKey = null);
              cont.hideStock(stock);
            },
          );
          Stock? expandedStock;
          if (_expandedStockKey != null) {
            for (final stock in stocks) {
              if (_stockKey(stock, warehouseUuid) == _expandedStockKey) {
                expandedStock = stock;
                break;
              }
            }
          }
          final otherStocks = expandedStock == null
              ? stocks
              : stocks
                    .where((stock) => !identical(stock, expandedStock))
                    .toList();
          final listStocks = expandedStock != null && !_expandedStockPinned
              ? [expandedStock!, ...otherStocks]
              : otherStocks;

          return CustomScrollView(
            controller: _scrollController,
            slivers: [
              if (expandedStock != null && _expandedStockPinned)
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _PinnedStockCardDelegate(
                    child: Container(
                      key: _expandedStockHeaderKey,
                      color: _WarehousePalette.navy,
                      child: stockItem(
                        expandedStock!,
                        cardOnly: true,
                        highlightOnOpen:
                            _highlightStockKey ==
                            _stockKey(expandedStock!, warehouseUuid),
                      ),
                    ),
                  ),
                ),
              if (expandedStock != null && _expandedReportVisible)
                SliverToBoxAdapter(
                  child: Container(
                    key: _expandedStockReportKey,
                    color: _WarehousePalette.navy,
                    child: stockItem(expandedStock!, reportOnly: true),
                  ),
                ),
              if (expandedStock == null && pendingOrders.isNotEmpty)
                SliverToBoxAdapter(child: _pendingOrders(pendingOrders)),
              if (expandedStock == null)
                SliverToBoxAdapter(
                  child: Container(
                    margin: const EdgeInsets.all(8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _WarehousePalette.navySoft,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: _WarehousePalette.gold),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x42000000),
                          blurRadius: 12,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Text(
                          'ارزش موجودی انبار (هر واحد = ۱۰٬۰۰۰٬۰۰۰ ریال)',
                          style: AppTheme.titleMedium(context).copyWith(
                            color: _WarehousePalette.goldLight,
                            fontWeight: FontWeight.w900,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            _valueColumn(
                              context,
                              'ارزش خرید این انبار',
                              inventoryValue,
                              _WarehousePalette.goldLight,
                            ),
                            if (reportWarehouseValue != null)
                              _valueColumn(
                                context,
                                'ارزش انبار در گزارش',
                                reportWarehouseValue,
                                AppColors.saveLight,
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            _valueColumn(
                              context,
                              'ارزش فروش موجودی',
                              saleValue,
                              AppColors.saveLight,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              if (expandedStock == null || !_expandedStockPinned)
                SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final stock = listStocks[index];
                    return stockItem(
                      stock,
                      key: ValueKey((
                        cont.selectedWareHouse.uuid,
                        stock.ware?.uuid,
                        stock.color?.uuid,
                      )),
                    );
                  }, childCount: listStocks.length),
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
            color: _WarehousePalette.goldLight,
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
            color: _WarehousePalette.navySoft,
            margin: EdgeInsets.zero,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: const BorderSide(color: _WarehousePalette.gold),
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
                                  color: _WarehousePalette.goldLight,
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
                            children: orders.map<Widget>((order) {
                              final date = DateFormat('yyyy/MM/dd HH:mm')
                                  .format(order.createdAt);
                              return Card(
                                color: _WarehousePalette.cream,
                                margin: const EdgeInsets.only(bottom: 8),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  side: const BorderSide(
                                    color: _WarehousePalette.gold,
                                  ),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              'تأمین‌کننده: ${order.supplierName}',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ),
                                          IconButton(
                                            tooltip: 'ارسال پیامک سفارش',
                                            onPressed: () =>
                                                WarehouseOrderSmsDialog.show(
                                                  context,
                                                  order,
                                                ),
                                            icon: const Icon(
                                              Icons.sms_outlined,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Text('تاریخ سفارش: $date'),
                                      Text('انبار: ${order.warehouseName}'),
                                      const Divider(),
                                      ...order.items.map<Widget>(
                                        (item) => Text(
                                          '${item.categoryName} - ${item.displayName}: ${_pendingQty(item.qty)} ${item.unit}',
                                          textAlign: TextAlign.right,
                                        ),
                                      ),
                                      Directionality(
                                        textDirection: ui.TextDirection.ltr,
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Directionality(
                                                textDirection:
                                                    ui.TextDirection.rtl,
                                                child: OutlinedButton.icon(
                                                  onPressed: () =>
                                                      PendingWarehouseOrderEditDialog.show(
                                                        context,
                                                        order,
                                                      ),
                                                  icon: const Icon(
                                                    Icons.edit_outlined,
                                                  ),
                                                  label: const Text('ویرایش'),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            Expanded(
                                              child: Directionality(
                                                textDirection:
                                                    ui.TextDirection.rtl,
                                                child: FilledButton.icon(
                                                  onPressed: () =>
                                                      _confirmPendingOrder(
                                                        order,
                                                      ),
                                                  icon: const Icon(
                                                    Icons.verified_outlined,
                                                  ),
                                                  label: const Text(
                                                    'تایید دریافت',
                                                  ),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            Expanded(
                                              child: Directionality(
                                                textDirection:
                                                    ui.TextDirection.rtl,
                                                child: OutlinedButton.icon(
                                                  onPressed: () =>
                                                      _selectPendingOrderDriver(
                                                        order,
                                                      ),
                                                  icon: const Icon(
                                                    Icons
                                                        .person_add_alt_1_outlined,
                                                  ),
                                                  label: Text(
                                                    order.driverName
                                                                ?.toString()
                                                                .trim()
                                                                .isNotEmpty ==
                                                            true
                                                        ? order.driverName
                                                              .toString()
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
                            }).toList(),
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

  String _pendingQty(double value) => value == value.roundToDouble()
      ? value.toInt().toString()
      : value.toString();

  Future<void> _confirmPendingOrder(dynamic order) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('تأیید دریافت سفارش'),
        content: Text(
          'آیا دریافت سفارش تأمین‌کننده ${order.supplierName} تأیید می‌شود؟',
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
    final controller = Get.find<WareHouseController>();
    if (confirmed == false) {
      await controller.discardPendingWarehouseOrder(order);
      return;
    }
    if (confirmed != true) return;
    final saved = await controller.confirmPendingWarehouseOrder(order);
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
    await Get.find<WareHouseController>().updatePendingWarehouseOrder(
      order.copyWith(
        driverUuid: selection.uuid,
        driverName: selection.name,
        driverPhone: selection.phone,
        replaceDriver: true,
      ),
    );
  }

  Widget _valueColumn(
    BuildContext context,
    String title,
    double value,
    Color color,
  ) {
    return Expanded(
      child: Column(
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTheme.bodySmall(context),
          ),
          const SizedBox(height: 4),
          Text(
            NumberFormat('#,##0').format((value / 10000000).round()),
            textAlign: TextAlign.center,
            style: AppTheme.titleMedium(context).copyWith(color: color),
          ),
          Text('واحد', style: AppTheme.bodySmall(context)),
          Text(
            '${value.round().toFormattedString()} ریال',
            textAlign: TextAlign.center,
            style: AppTheme.bodySmall(context),
          ),
        ],
      ),
    );
  }
}

class _WarehouseBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..color = const Color(0xFFEAF0FF));
  }

  @override
  bool shouldRepaint(covariant _WarehouseBackgroundPainter oldDelegate) =>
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
    return Material(color: _WarehousePalette.navy, child: child);
  }

  @override
  bool shouldRebuild(covariant _PinnedStockCardDelegate oldDelegate) => true;
}

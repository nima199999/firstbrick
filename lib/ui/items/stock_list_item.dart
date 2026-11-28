import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/invoice_controller.dart';
import 'package:khesht/controllers/main_controller.dart';
import 'package:khesht/controllers/ware_house_controller.dart';
import 'package:khesht/controllers/ware_controller.dart';
import 'package:khesht/models/stock_model.dart';
import 'package:khesht/models/submit_detail_model.dart';
import 'package:khesht/ui/dialogs/ware_house_dialogs.dart';
import 'package:khesht/ui/items/amount_item.dart';
import 'package:khesht/ui/items/cardex_list_item.dart';
import 'package:khesht/utils/colors.dart';
import 'package:khesht/utils/constants.dart';
import 'package:khesht/utils/dimensions.dart';
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/theme.dart';

class StockListItem extends StatefulWidget {
  final Stock stock;
  final Function()? onDelete;
  final ValueChanged<bool>? onExpansionChanged;
  final VoidCallback? onSelect;
  final bool fixedInWarehouse;
  final ValueChanged<bool>? onFixedChanged;
  final VoidCallback? onHide;
  final bool cardOnly;
  final bool reportOnly;
  final bool highlightOnOpen;
  final bool warehouseTheme;

  StockListItem({
    required this.stock,
    this.onDelete,
    this.onExpansionChanged,
    this.onSelect,
    this.fixedInWarehouse = false,
    this.onFixedChanged,
    this.onHide,
    this.cardOnly = false,
    this.reportOnly = false,
    this.highlightOnOpen = false,
    this.warehouseTheme = false,
    Key? key,
  }) : super(key: key);

  @override
  State<StockListItem> createState() => _CustomerListItemState();
}

class _CustomerListItemState extends State<StockListItem> {
  final WareHouseController controller = Get.find<WareHouseController>();
  bool _expanded = false;
  bool _operationsVisible = false;
  bool _highlighted = false;
  Timer? _highlightTimer;
  Future<List<SubmitDetail>>? _report;

  @override
  void initState() {
    super.initState();
    if (widget.reportOnly) {
      _report = controller.getWareHouseCardex(
        widget.stock.ware?.uuid ?? '',
        widget.stock.color?.uuid ?? '',
        warehouseUuid: widget.stock.wareHouse?.uuid,
      );
    }
    if (widget.highlightOnOpen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        setState(() => _highlighted = true);
        _highlightTimer = Timer(const Duration(milliseconds: 2400), () {
          if (mounted) setState(() => _highlighted = false);
        });
      });
    }
  }

  @override
  void dispose() {
    _highlightTimer?.cancel();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant StockListItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_expanded && !identical(oldWidget.stock, widget.stock)) {
      _report = controller.getWareHouseCardex(
        widget.stock.ware?.uuid ?? '',
        widget.stock.color?.uuid ?? '',
        warehouseUuid: widget.stock.wareHouse?.uuid,
      );
    }
  }

  Future<void> _openWareEdit() async {
    final ware = widget.stock.ware;
    if (ware == null || ware.uuid == null || ware.uuid!.isEmpty) return;

    final wareController = Get.find<WareController>();
    wareController.selectWareForWarehouseEdit(ware, widget.stock.qty);
    if (ware.category?.factory != null) {
      await wareController.selectFactory(ware.category!.factory!);
    }
    if (ware.category != null) {
      await wareController.selectCategory(ware.category!);
    }
    Get.find<MainController>().to(ScreenNames.waresEdit);
  }

  void _toggleReport() {
    final expanded = !_expanded;
    setState(() {
      _expanded = expanded;
      if (expanded) {
        _report = controller.getWareHouseCardex(
          widget.stock.ware?.uuid ?? '',
          widget.stock.color?.uuid ?? '',
          warehouseUuid: widget.stock.wareHouse?.uuid,
        );
      }
    });
    widget.onExpansionChanged?.call(expanded);
  }

  Future<void> _toggleFixedStock() async {
    if (widget.onFixedChanged == null) return;
    if (widget.fixedInWarehouse) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('حذف کالا از فهرست انبار'),
          content: const Text(
            'این کالا از فهرست کالاهای انبار حذف شود؟\n'
            'برای نمایش دوباره، باید دوباره به انبار افزوده شود.',
            textAlign: TextAlign.right,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('انصراف'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('حذف از فهرست'),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
    }
    widget.onFixedChanged?.call(!widget.fixedInWarehouse);
  }

  Widget _warehouseActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 4,
          runSpacing: 4,
          children: [
            TextButton.icon(
              onPressed: _openWareEdit,
              icon: const Icon(Icons.edit_outlined),
              label: const Text('ویرایش کالا'),
            ),
            IconButton(
              tooltip: widget.fixedInWarehouse
                  ? 'حذف از کالاهای ثابت'
                  : 'ثابت نگه‌داشتن در انبار',
              onPressed: widget.onFixedChanged == null
                  ? null
                  : _toggleFixedStock,
              icon: Icon(
                widget.fixedInWarehouse
                    ? Icons.star_rounded
                    : Icons.star_border_rounded,
                color: widget.fixedInWarehouse ? Colors.amber.shade700 : null,
              ),
            ),
            TextButton(
              onPressed: () =>
                  WareHouseDialogs.inventoryModification(context, widget.stock),
              child: const Text('اصلاح موجودی'),
            ),
          ],
        ),
        if (widget.onHide != null)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: widget.onHide,
              icon: const Icon(Icons.visibility_off_outlined),
              label: const Text('پنهان کردن'),
            ),
          ),
      ],
    );
  }

  Future<void> _openInvoiceForDetail(SubmitDetail detail) async {
    final invoice = detail.submit?.invoice;
    if (invoice == null) return;
    await Get.find<InvoiceController>().goToInvoice(invoice);
    if (!mounted) return;
    Get.find<MainController>().to(ScreenNames.invoice);
  }

  @override
  Widget build(BuildContext context) {
    final categoryName = widget.stock.ware?.category?.name.trim() ?? '';
    final companyName = widget.stock.ware?.category?.factory?.name.trim() ?? '';
    // Warehouse item labels are intentionally color-blind. Color is retained
    // in the underlying movement/history data, but it is not part of the
    // warehouse display or calculations.
    final itemName = widget.stock.ware?.name ?? '';
    final displayName = categoryName.isEmpty
        ? itemName
        : '$categoryName $itemName';

    return Column(
      children: [
        if (!widget.reportOnly)
          InkWell(
            onTap:
                widget.onSelect ??
                (widget.cardOnly
                    ? () => widget.onExpansionChanged?.call(false)
                    : _toggleReport),
            onDoubleTap: widget.onSelect == null && !widget.cardOnly
                ? () => setState(() => _operationsVisible = !_operationsVisible)
                : null,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 420),
              curve: Curves.easeInOut,
              constraints: widget.warehouseTheme && widget.cardOnly
                  ? const BoxConstraints(minHeight: 204)
                  : null,
              decoration: BoxDecoration(
                color: _highlighted
                    ? const Color(0xFFFFE082)
                    : widget.warehouseTheme
                    ? const Color(0xFFF8F4ED)
                    : Colors.white,
                border: _highlighted
                    ? Border.all(color: const Color(0xFFFFA000), width: 2)
                    : widget.warehouseTheme
                    ? Border.all(color: const Color(0xFFC9A35E), width: 1)
                    : null,
                borderRadius: BorderRadius.circular(
                  widget.warehouseTheme ? 18 : AppDimensions.medium,
                ),
                boxShadow: [
                  BoxShadow(
                    color: _highlighted
                        ? const Color(0x66FF9800)
                        : widget.warehouseTheme
                        ? const Color(0x52000000)
                        : AppColors.accentColor.withOpacity(0.22),
                    blurRadius: _highlighted ? 18 : 10,
                    spreadRadius: _highlighted ? 3 : 1,
                    offset: Offset(0, _highlighted ? 6 : 4),
                  ),
                ],
              ),
              margin: EdgeInsets.symmetric(
                vertical: widget.warehouseTheme
                    ? widget.cardOnly
                          ? 0
                          : 12
                    : AppDimensions.medium,
                horizontal: widget.warehouseTheme ? 20 : AppDimensions.medium,
              ),
              padding: EdgeInsets.symmetric(
                horizontal: AppDimensions.medium,
                vertical: widget.warehouseTheme && widget.cardOnly
                    ? AppDimensions.small
                    : AppDimensions.medium,
              ),
              child: Column(
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        displayName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: AppTheme.titleMedium(context).copyWith(
                          color: widget.warehouseTheme
                              ? const Color(0xFF15191F)
                              : null,
                          fontSize: widget.warehouseTheme ? 18 : null,
                          fontWeight: widget.warehouseTheme
                              ? FontWeight.w900
                              : null,
                        ),
                      ),
                      if (companyName.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            companyName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: AppTheme.bodySmall(context).copyWith(
                              color: widget.warehouseTheme
                                  ? const Color(0xFF526477)
                                  : const Color(0xFF64748B),
                              fontSize: 10,
                            ),
                          ),
                        ),
                    ],
                  ),
                  if (widget.warehouseTheme)
                    Divider(
                      color: const Color(0xFFD9D9D9),
                      height: widget.cardOnly ? 12 : 24,
                    ),
                  SizedBox(
                    height: widget.warehouseTheme && widget.cardOnly
                        ? AppDimensions.small
                        : AppDimensions.medium,
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: AmountItem(
                              title: AppStrings.buyPrice,
                              amount: (widget.stock.purchasePrice ?? 0)
                                  .toDouble(),
                            ),
                          ),
                        ),
                      ),
                      Flexible(
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 22,
                            vertical: widget.warehouseTheme && widget.cardOnly
                                ? 8
                                : 10,
                          ),
                          decoration: widget.warehouseTheme
                              ? BoxDecoration(
                                  color: const Color(0xFF102238),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: const Color(0xFFC9A35E),
                                    width: 1.4,
                                  ),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0x33000000),
                                      blurRadius: 5,
                                      offset: Offset(0, 3),
                                    ),
                                  ],
                                )
                              : null,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(
                                AppStrings.inventory,
                                textAlign: TextAlign.center,
                                style: AppTheme.bodySmall(context).copyWith(
                                  color: widget.warehouseTheme
                                      ? const Color(0xFFF2D9A3)
                                      : null,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                widget.stock.qty.toFormattedString(),
                                textAlign: TextAlign.center,
                                style: AppTheme.titleMedium(context).copyWith(
                                  color: widget.stock.qty < 0
                                      ? Colors.red.shade700
                                      : widget.warehouseTheme
                                      ? Colors.white
                                      : Colors.black,
                                  fontSize:
                                      (AppTheme.titleLarge(context).fontSize ??
                                          16) +
                                      2,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Expanded(
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: AmountItem(
                              title: AppStrings.salePrice,
                              amount: (widget.stock.ware?.salePrice ?? 0)
                                  .toDouble(),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: widget.warehouseTheme && widget.cardOnly
                        ? AppDimensions.small
                        : AppDimensions.medium,
                  ),
                ],
              ),
            ),
          ),
        if (!widget.cardOnly)
          AnimatedSize(
            duration: const Duration(milliseconds: 550),
            curve: Curves.easeInOutCubic,
            child: (widget.reportOnly || _expanded)
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                    child: FutureBuilder<List<SubmitDetail>>(
                      future: _report,
                      builder: (context, snapshot) {
                        if (snapshot.hasError) {
                          return const Text('بارگذاری گزارش انجام نشد.');
                        }
                        if (!snapshot.hasData) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }
                        final details = snapshot.data!;
                        final pending = details.where(
                          (detail) =>
                              detail.wareHouseType < 0 &&
                              detail.submit?.isTemp == true &&
                              detail.submit?.invoiceUuid?.trim().isNotEmpty ==
                                  true &&
                              detail.submit?.invoice?.customer?.name
                                      .trim()
                                      .isNotEmpty ==
                                  true,
                        );
                        final orderedDetails = [...details]
                          ..sort((a, b) {
                            final aDate =
                                a.warehouseMovementDate ??
                                DateTime.fromMillisecondsSinceEpoch(0);
                            final bDate =
                                b.warehouseMovementDate ??
                                DateTime.fromMillisecondsSinceEpoch(0);
                            return bDate.compareTo(aDate);
                          });
                        return Directionality(
                          textDirection: TextDirection.rtl,
                          child: Column(
                            children: [
                              ...orderedDetails.map<Widget>((detail) {
                                if (!pending.contains(detail)) {
                                  return CardexListItem(detail: detail);
                                }
                                final customerName = detail
                                    .submit!
                                    .invoice!
                                    .customer!
                                    .name
                                    .trim();
                                return InkWell(
                                  borderRadius: BorderRadius.circular(12),
                                  onTap: detail.submit?.invoice == null
                                      ? null
                                      : () => _openInvoiceForDetail(detail),
                                  child: Card(
                                    color: const Color(0xFFFFF8E1),
                                    child: ListTile(
                                      title: const Text('در انتظار تأیید'),
                                      subtitle: Text(customerName),
                                      trailing: Text(
                                        '${detail.qty.abs().toFormattedString()} ${widget.stock.ware?.unit ?? ''}',
                                        style: AppTheme.titleMedium(context)
                                            .copyWith(
                                              color: AppColors.errorLight,
                                              fontWeight: FontWeight.bold,
                                            ),
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            ],
                          ),
                        );
                      },
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        if (!widget.cardOnly && !widget.reportOnly)
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeInOut,
            child: _operationsVisible
                ? Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _warehouseActions(),
                  )
                : const SizedBox.shrink(),
          ),
      ],
    );
  }
}

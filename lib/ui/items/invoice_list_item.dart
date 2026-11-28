import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:khesht/controllers/invoice_controller.dart';
import 'package:khesht/controllers/main_controller.dart';
import 'package:khesht/controllers/ware_controller.dart';
import 'package:khesht/models/category_color_model.dart';
import 'package:khesht/models/invoice_detail_model.dart';
import 'package:khesht/models/invoice_model.dart';
import 'package:khesht/models/returned_model.dart';
import 'package:khesht/ui/dialogs/supplier_dialogs.dart';
import 'package:khesht/ui/dialogs/ware_dialogs.dart';
import 'package:khesht/ui/widgets/invoice_action_buttons.dart';
import 'package:khesht/ui/items/invoice_detail_values.dart';
import 'package:khesht/utils/colors.dart';
import 'package:khesht/utils/constants.dart';
import 'package:khesht/utils/jalali_date.dart';
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/theme.dart';
import 'package:khesht/utils/dimensions.dart';
import 'package:khesht/utils/invoice_purchase_cost.dart';

class InvoiceListItem extends StatefulWidget {
  Invoice invoice;
  final int internalNumber;
  Function()? onTap;

  InvoiceListItem({
    required this.invoice,
    required this.internalNumber,
    this.onTap,
    Key? key,
  }) : super(key: key);

  @override
  State<InvoiceListItem> createState() => _CustomerListItemState();
}

class _CustomerListItemState extends State<InvoiceListItem> {
  final InvoiceController _invoiceController = Get.find();
  final MainController _mainController = Get.find();

  bool _showAllItems = false;
  bool _showInvoiceActions = false;
  bool _showInvoiceDetailActions = false;
  bool _invoicePurchaseCostReady = false;

  @override
  void initState() {
    super.initState();
    _ensureInvoiceDetailsLoaded();
  }

  @override
  void didUpdateWidget(covariant InvoiceListItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.invoice.uuid != widget.invoice.uuid) {
      setState(() {
        _showInvoiceDetailActions = false;
        _showAllItems = false;
        _invoicePurchaseCostReady = false;
      });
      _ensureInvoiceDetailsLoaded();
    }
  }

  Future<void> _ensureInvoiceDetailsLoaded() async {
    try {
      await _invoiceController.ensureInvoiceDetailsLoaded(widget.invoice);
      await _invoiceController.ensureInvoiceSubmitsLoaded(widget.invoice);
      if (mounted) setState(() => _invoicePurchaseCostReady = true);
    } catch (_) {
      // The cached invoice remains visible if a background refresh fails.
    }
  }

  int _invoiceProfit() {
    if (widget.invoice.details.isEmpty) return 0;
    final totalCost = widget.invoice.details.fold<double>(
      0,
      (sum, detail) =>
          sum + InvoicePurchaseCost.forSubmittedDetails(detail, detail.submits),
    );
    return widget.invoice.payAble - totalCost.toInt();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<InvoiceController>(
      id: widget.invoice.uuid,
      builder: (cont) {
        Color? color = widget.invoice.selected
            ? AppColors.primaryColor
            : widget.invoice.isTemp
            ? AppColors.itemTagLight.withOpacity(0.1)
            : null;
        final invoiceProfit = _invoicePurchaseCostReady
            ? _invoiceProfit()
            : null;

        return Container(
          margin: const EdgeInsets.symmetric(
            vertical: AppDimensions.medium,
            horizontal: AppDimensions.large,
          ),
          child: Column(
            children: [
              GestureDetector(
                onLongPress: () {
                  _invoiceController.selectInvoice(widget.invoice);
                  setState(() => _showInvoiceActions = !_showInvoiceActions);
                },
                onTap: () async {
                  if (widget.invoice.selected) {
                    _invoiceController.selectInvoice(widget.invoice);
                    if (_showInvoiceActions) {
                      setState(() => _showInvoiceActions = false);
                    }
                    return;
                  }
                  await _invoiceController.goToInvoice(widget.invoice);
                  if (widget.onTap != null) widget.onTap!();
                  _mainController.to(ScreenNames.invoice);
                },
                child: Container(
                  decoration: AppTheme.itemDecoration.copyWith(
                    color: color == null
                        ? Colors.white
                        : color.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(AppDimensions.medium),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x22000000),
                        blurRadius: 6,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      //باکس بالا شامل شماره و تاریخ فاکتور
                      Container(
                        height: AppDimensions.large,
                        padding: EdgeInsets.symmetric(
                          horizontal: AppDimensions.large,
                        ),
                        decoration: AppTheme.invoiceIdDecoration.copyWith(
                          color: color,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Text(
                                  widget.internalNumber.toString(),
                                  style: AppTheme.titleMedium(context).copyWith(
                                    color: Colors.black,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(width: AppDimensions.small),
                                Text(
                                  widget.invoice.id?.toString() ?? "",
                                  style: AppTheme.titleMedium(context).copyWith(
                                    color: Colors.black.withOpacity(0.45),
                                  ),
                                ),
                                if (widget.invoice.isTemp)
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: AppDimensions.small,
                                    ),
                                    margin: EdgeInsets.symmetric(
                                      horizontal: AppDimensions.small,
                                    ),
                                    decoration: AppTheme.itemSmallDecoration,
                                    child: Text(
                                      AppStrings.isTempInvoice,
                                      style: AppTheme.titleMedium(
                                        context,
                                      ).copyWith(color: AppColors.errorLight),
                                    ),
                                  ),
                              ],
                            ),
                            PopupMenuButton<void>(
                              padding: EdgeInsets.zero,
                              tooltip: '',
                              child: Text(
                                AppDate.shortDate(widget.invoice.date),
                                style: AppTheme.bodySmall(context),
                              ),
                              itemBuilder: (context) => [
                                PopupMenuItem<void>(
                                  enabled: false,
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      maxWidth: 240,
                                    ),
                                    child: Text(
                                      widget.invoice.submitAddress ??
                                          AppStrings.nullAddress,
                                      maxLines: 4,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTheme.bodySmall(context),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      //لیست جزئیات فاکتور
                      if (widget.invoice.details.isNotEmpty)
                        Padding(
                          padding: EdgeInsets.all(AppDimensions.small),
                          child: InvoiceDetailHeader(
                            expanded: _showInvoiceDetailActions,
                            onTap: () => setState(
                              () => _showInvoiceDetailActions =
                                  !_showInvoiceDetailActions,
                            ),
                          ),
                        ),
                      AnimatedSize(
                        duration: const Duration(milliseconds: 180),
                        curve: Curves.easeInOut,
                        child: Column(
                          children: [
                            ...(_showAllItems
                                    ? widget.invoice.details
                                    : widget.invoice.details.take(3))
                                .map((detail) {
                                  return Padding(
                                    padding: const EdgeInsets.all(
                                      AppDimensions.small,
                                    ),
                                    child: Column(
                                      children: [
                                        InvoiceDetailValues(
                                          detail: detail,
                                          submittedQty: detail.submittedQty,
                                          purchaseCostLoading:
                                              !_invoicePurchaseCostReady,
                                        ),
                                        FutureBuilder<List<Returned>>(
                                          future: cont.invoiceReturnsForDetail(
                                            detail,
                                          ),
                                          builder: (context, snapshot) {
                                            final returned =
                                                snapshot.data ??
                                                const <Returned>[];
                                            if (returned.isEmpty) {
                                              return const SizedBox.shrink();
                                            }
                                            final unit = detail.ware?.unit
                                                .trim();
                                            final unitText =
                                                unit == null || unit.isEmpty
                                                ? AppStrings.qty
                                                : unit;
                                            return Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: returned
                                                  .map(
                                                    (item) => Padding(
                                                      padding:
                                                          const EdgeInsets.only(
                                                            top: AppDimensions
                                                                .verySmall,
                                                          ),
                                                      child: Text(
                                                        'مرجوعی: ${item.qty.toFormattedString()} $unitText | تاریخ: ${AppDate.shortDate(item.date)}\n${item.type == 1
                                                            ? 'به انبار مرجوع شد'
                                                            : item.type == 0
                                                            ? 'به تأمین‌کننده مرجوع شد'
                                                            : 'به‌صورت امانت نزد مشتری ثبت شد'}${item.desc?.trim().isNotEmpty == true ? ' | توضیح: ${item.desc!.trim()}' : ''}',
                                                        style:
                                                            AppTheme.bodySmall(
                                                              context,
                                                            ).copyWith(
                                                              color: Colors.red,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w700,
                                                            ),
                                                      ),
                                                    ),
                                                  )
                                                  .toList(),
                                            );
                                          },
                                        ),
                                        if (_showInvoiceDetailActions)
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              top: AppDimensions.small,
                                            ),
                                            child: InvoiceDetailActionRow(
                                              onEdit: () => _editInvoiceDetail(
                                                context,
                                                detail,
                                              ),
                                              onDelete: () =>
                                                  _deleteInvoiceDetail(
                                                    context,
                                                    detail,
                                                  ),
                                              onReturn:
                                                  !widget.invoice.isTemp &&
                                                      widget.invoice.uuid !=
                                                          null &&
                                                      cont.canReturnInvoiceDetail(
                                                        detail,
                                                      )
                                                  ? () => _returnInvoiceDetail(
                                                      context,
                                                      detail,
                                                    )
                                                  : null,
                                            ),
                                          ),
                                      ],
                                    ),
                                  );
                                }),
                            if (widget.invoice.details.length > 3)
                              TextButton(
                                onPressed: () => setState(
                                  () => _showAllItems = !_showAllItems,
                                ),
                                child: Text(_showAllItems ? 'کمتر' : 'بیشتر'),
                              ),
                          ],
                        ),
                      ),

                      //باکس پایین شامل جمع کل و چک باکس انتخاب آیتم
                      Container(
                        height: AppDimensions.large,
                        padding: EdgeInsets.symmetric(
                          horizontal: AppDimensions.medium,
                        ),
                        decoration: AppTheme.invoiceItemBottomDecoration
                            .copyWith(color: color),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    widget.invoice.total.toFormattedString(),
                                    style: AppTheme.bodySmall(context),
                                  ),
                                  if (!widget.invoice.isTemp)
                                    Text(
                                      invoiceProfit == null
                                          ? 'در حال محاسبه'
                                          : invoiceProfit.toFormattedString(),
                                      style: AppTheme.bodySmall(context)
                                          .copyWith(
                                            color: invoiceProfit != null &&
                                                    invoiceProfit < 0
                                                ? Colors.red
                                                : Colors.green,
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppDimensions.medium,
                          AppDimensions.small,
                          AppDimensions.medium,
                          AppDimensions.small,
                        ),
                        child: widget.invoice.remainingLoadWeight > 0.0001
                            ? Align(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  '${NumberFormat('#,##0.##', 'en_US').format(widget.invoice.remainingLoadWeight)} KG',
                                  style: AppTheme.bodySmall(context).copyWith(
                                    color: Colors.red,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              )
                            : const SizedBox(height: 14),
                      ),
                    ],
                  ),
                ),
              ),
              if (_showInvoiceActions)
                InvoiceActionButtons(
                  invoice: widget.invoice,
                  onActionSelected: () {
                    if (!mounted) return;
                    if (widget.invoice.selected) {
                      _invoiceController.selectInvoice(widget.invoice);
                    }
                    setState(() => _showInvoiceActions = false);
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _editInvoiceDetail(
    BuildContext context,
    InvoiceDetail detail,
  ) async {
    final ware = detail.ware;
    final color = detail.color;
    if (ware == null || color == null) {
      Get.snackbar('ویرایش کالا', 'اطلاعات رنگ یا کالا در دسترس نیست');
      return;
    }
    final wareController = Get.find<WareController>();
    if (ware.category != null) {
      await wareController.selectCategory(ware.category!);
    }
    final selectedWare = wareController.selectWare(ware);
    _invoiceController.selectWare(selectedWare);
    WareDialogs.selectWareForInvoice(
      context,
      qty: detail.qty,
      initialPrice: detail.price,
      initialColor: CategoryColor(color: color),
      editingDetail: detail,
    );
  }

  void _deleteInvoiceDetail(BuildContext context, InvoiceDetail detail) {
    if (detail.submittedQty > 0) {
      Get.snackbar('امکان حذف نیست', 'برای این کالا ارسال ثبت شده است');
      return;
    }
    _invoiceController.deleteInvoiceDetail(detail);
  }

  Future<void> _returnInvoiceDetail(
    BuildContext context,
    InvoiceDetail detail,
  ) => SupplierDialogs.returnInvoiceWare(context, detail);
}

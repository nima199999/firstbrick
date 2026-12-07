import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/ware_controller.dart';
import 'package:khesht/controllers/invoice_controller.dart';
import 'package:khesht/controllers/main_controller.dart';
import 'package:khesht/controllers/supplier_controller.dart';
import 'package:khesht/controllers/ware_house_controller.dart';
import 'package:khesht/models/category_color_model.dart';
import 'package:khesht/models/invoice_detail_model.dart';
import 'package:khesht/models/returned_model.dart';
import 'package:khesht/models/ware_model.dart';
import 'package:khesht/ui/items/amount_item.dart';
import 'package:khesht/ui/items/invoice_detail_values.dart';
import 'package:khesht/ui/dialogs/ware_dialogs.dart';
import 'package:khesht/ui/dialogs/supplier_dialogs.dart';
import 'package:khesht/utils/colors.dart';
import 'package:khesht/utils/constants.dart';
import 'package:khesht/utils/dimensions.dart';
import 'package:khesht/utils/jalali_date.dart';
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/theme.dart';

class InvoiceDetailListItem extends StatefulWidget {
  int index;
  InvoiceDetail detail;
  bool showCategory;
  bool deleteAble;
  bool compact;
  bool isExpanded;
  bool? selected;
  ValueChanged<bool>? onExpandedChanged;
  Function()? onClick;
  Function(bool? v)? onSelect;

  InvoiceDetailListItem({
    required this.index,
    required this.detail,
    this.onClick,
    this.showCategory = false,
    this.deleteAble = false,
    this.compact = false,
    this.isExpanded = false,
    this.selected,
    this.onExpandedChanged,
    this.onSelect,
    Key? key,
  }) : super(key: key);

  @override
  State<InvoiceDetailListItem> createState() => _InvoiceDetailListItemState();
}

class _InvoiceDetailListItemState extends State<InvoiceDetailListItem> {
  bool _showDetails = false;

  String _displayWareName() {
    final ware = widget.detail.ware ?? Ware();
    final name = ware.nameWithColor(widget.detail.color);
    final numberPerPack = ware.numberPerPack ?? 0;
    if (numberPerPack <= 0) return name;
    final packQty = widget.detail.qty ~/ numberPerPack;
    return '$name (${packQty.toFormattedString()} ${AppStrings.pack} ${numberPerPack.toFormattedString()} تایی)';
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<InvoiceController>(
      id: widget.detail.uuid,
      builder: (cont) {
        double newSubmitQty = 0;
        widget.detail.submits.forEach((element) {
          if (element.submitUuid == null) {
            newSubmitQty += element.qty;
          }
        });
        // Recalculate confirmed quantity from the loaded submits. The detail
        // snapshot can be stale after a confirmed load is downloaded again,
        // which used to show a false remaining quantity on invoices such as
        // 3754 even though the confirmed load matched the full line quantity.
        final confirmedSubmitQty = cont.selectedInvoice.deliveredQtyFor(
          widget.detail,
        );
        double totalSubmitQty = newSubmitQty + confirmedSubmitQty;

        final isExpanded = widget.onExpandedChanged != null
            ? widget.isExpanded
            : _showDetails;
        final isMiscellaneous = widget.detail.ware != null &&
            WareController.isMiscellaneousWare(widget.detail.ware!);
        final category = isMiscellaneous ? null : widget.detail.ware?.category;
        final factoryName = category?.factory?.name.trim() ?? '';

        final card = GestureDetector(
          onLongPress: () {},
          onTap: widget.compact ? () => _editItem(context) : widget.onClick,
          child: Container(
            decoration: AppTheme.invoiceCardDecoration,
            margin: const EdgeInsets.only(
              right: AppDimensions.medium,
              left: AppDimensions.medium,
              top: AppDimensions.large,
              bottom: AppDimensions.verySmall,
            ),
            padding: const EdgeInsets.symmetric(
              vertical: AppDimensions.medium,
              horizontal: AppDimensions.medium,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (!widget.compact && widget.onSelect != null)
                      Padding(
                        padding: const EdgeInsets.only(
                          left: AppDimensions.small,
                        ),
                        child: Checkbox(
                          value: widget.selected ?? newSubmitQty > 0,
                          onChanged: widget.onSelect,
                        ),
                      ),
                    if (!widget.compact &&
                        widget.deleteAble &&
                        totalSubmitQty == 0)
                      Padding(
                        padding: const EdgeInsets.only(
                          left: AppDimensions.small,
                        ),
                        child: IconButton(
                          visualDensity: VisualDensity.compact,
                          constraints: const BoxConstraints(),
                          padding: EdgeInsets.zero,
                          onPressed: () =>
                              cont.deleteInvoiceDetail(widget.detail),
                          icon: const Icon(
                            Icons.close,
                            size: AppDimensions.medium,
                          ),
                        ),
                      ),
                    if (widget.compact) ...[
                      Expanded(
                        child: InvoiceDetailValues(
                          detail: widget.detail,
                          submittedQty: totalSubmitQty,
                        ),
                      ),
                    ] else ...[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (factoryName.isNotEmpty)
                              Text(
                                factoryName,
                                style: AppTheme.bodySmall(context),
                              ),
                            Text(
                              _displayWareName(),
                              style: AppTheme.titleMedium(context),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppDimensions.small),
                      AmountItem(
                        title: AppStrings.price,
                        amount: widget.detail.price.toDouble(),
                      ),
                    ],
                  ],
                ),
                if (!widget.compact) ...[
                  if (newSubmitQty > 0)
                    Padding(
                      padding: const EdgeInsets.only(top: AppDimensions.small),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            'انتخاب برای تأمین',
                            style: AppTheme.bodySmall(context),
                          ),
                          const SizedBox(width: AppDimensions.medium),
                          AmountItem(
                            title: widget.detail.ware?.unit ?? AppStrings.qty,
                            amount: newSubmitQty,
                          ),
                          const SizedBox(width: AppDimensions.medium),
                          AmountItem(
                            title: AppStrings.totalWeight,
                            amount:
                                newSubmitQty *
                                (widget.detail.ware?.unitWeight ?? 0),
                          ),
                        ],
                      ),
                    ),
                  const Divider(height: AppDimensions.large),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppDimensions.medium,
                    runSpacing: AppDimensions.small,
                    children: [
                      AmountItem(
                        title: widget.detail.ware?.unit ?? AppStrings.qty,
                        amount: widget.detail.qty,
                        reverse: true,
                      ),
                      if ((widget.detail.ware?.numberPerPack ?? 0) > 0)
                        AmountItem(
                          title: AppStrings.pack,
                          amount:
                              (widget.detail.qty ~/
                                      widget.detail.ware!.numberPerPack!)
                                  .toDouble(),
                          reverse: true,
                        ),
                      if ((widget.detail.ware?.numberPerMeter ?? 0) > 0)
                        AmountItem(
                          title: AppStrings.meter,
                          amount:
                              (widget.detail.qty ~/
                                      widget.detail.ware!.numberPerMeter!)
                                  .toDouble(),
                          reverse: true,
                        ),
                      AmountItem(
                        title: AppStrings.totalPrice,
                        amount: widget.detail.totalPrice.toDouble(),
                        reverse: true,
                      ),
                    ],
                  ),

                  if (totalSubmitQty > 0)
                    Container(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          if (totalSubmitQty != widget.detail.qty)
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  LinearProgressIndicator(
                                    value: (totalSubmitQty / widget.detail.qty),
                                    color: totalSubmitQty == widget.detail.qty
                                        ? AppColors.primaryColor
                                        : AppColors.warningLight,
                                  ),
                                  if (totalSubmitQty < widget.detail.qty)
                                    Text(
                                      'باقیمانده: ${(widget.detail.qty - totalSubmitQty).toFormattedString()} ${widget.detail.ware?.unit ?? ''}',
                                      style: AppTheme.titleSmall(context)
                                          .copyWith(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.errorLight,
                                          ),
                                    ),
                                ],
                              ),
                            ),
                          SizedBox(width: AppDimensions.small),
                        ],
                      ),
                    ),
                ],
                if (widget.compact)
                  AnimatedSize(
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeInOut,
                    child: isExpanded
                        ? Padding(
                            padding: const EdgeInsets.only(
                              top: AppDimensions.small,
                            ),
                            child: Column(
                              children: [
                                const Divider(height: AppDimensions.medium),
                                if (widget.deleteAble)
                                  InvoiceDetailActionRow(
                                    onEdit: () => _handleItemAction(
                                      context,
                                      cont,
                                      'edit',
                                    ),
                                    onDelete: () => _handleItemAction(
                                      context,
                                      cont,
                                      'delete',
                                    ),
                                    onReturn:
                                        !cont.selectedInvoice.isTemp &&
                                            cont.selectedInvoice.uuid != null &&
                                            cont.canReturnInvoiceDetail(
                                              widget.detail,
                                            )
                                        ? () => _handleItemAction(
                                            context,
                                            cont,
                                            'return',
                                          )
                                        : null,
                                  ),
                                FutureBuilder<List<Returned>>(
                                  future: cont.invoiceReturnsForDetail(
                                    widget.detail,
                                  ),
                                  builder: (context, snapshot) {
                                    final returned =
                                        snapshot.data ?? const <Returned>[];
                                    if (returned.isEmpty) {
                                      return const SizedBox.shrink();
                                    }
                                    return Padding(
                                      padding: const EdgeInsets.only(
                                        top: AppDimensions.small,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: returned
                                            .map(
                                              (item) =>
                                                  _returnedLine(context, item),
                                            )
                                            .toList(),
                                      ),
                                    );
                                  },
                                ),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Center(
                                        child: AmountItem(
                                          title:
                                              widget.detail.ware?.unit ??
                                              AppStrings.qty,
                                          amount: widget.detail.qty,
                                          reverse: true,
                                        ),
                                      ),
                                    ),
                                    Expanded(
                                      child: Center(
                                        child: AmountItem(
                                          title: AppStrings.totalWeight,
                                          amount: widget.detail.totalWeight,
                                          reverse: true,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                if ((widget.detail.ware?.numberPerPack ?? 0) >
                                    0)
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      top: AppDimensions.small,
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          AppStrings.packQty,
                                          style: AppTheme.bodySmall(context),
                                        ),
                                        Text(
                                          '${(widget.detail.qty ~/ widget.detail.ware!.numberPerPack!).toFormattedString()} ${AppStrings.pack} ${widget.detail.ware!.numberPerPack!.toFormattedString()} تایی',
                                          style: AppTheme.titleSmall(context),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          )
                        : const SizedBox(width: double.infinity, height: 0),
                  ),
              ],
            ),
          ),
        );
        if (!widget.compact || !widget.deleteAble) return card;
        return card;
      },
    );
  }

  Widget _returnedLine(BuildContext context, Returned returned) {
    final unit = widget.detail.ware?.unit.trim();
    final unitText = unit == null || unit.isEmpty ? AppStrings.qty : unit;
    final destination = switch (returned.type) {
      0 => 'تأمین‌کننده',
      1 => 'انبار',
      _ => 'مشتری',
    };
    final destinationEffect = switch (returned.type) {
      0 => 'به تأمین‌کننده مرجوع شد',
      1 => 'به انبار مرجوع شد',
      _ => 'به‌صورت امانت نزد مشتری ثبت شد',
    };
    final description = returned.desc?.trim() ?? '';
    return InkWell(
      onTap: () => _openReturnDestination(context, returned),
      borderRadius: BorderRadius.circular(AppDimensions.small),
      child: Padding(
        padding: const EdgeInsets.only(top: AppDimensions.verySmall),
        child: Row(
          children: [
            const Icon(
              Icons.assignment_return_outlined,
              size: AppDimensions.medium,
              color: Colors.red,
            ),
            const SizedBox(width: AppDimensions.small),
            Expanded(
              child: Text(
                'مرجوعی: ${returned.qty.toFormattedString()} $unitText به $destination | تاریخ: ${AppDate.shortDate(returned.date)}\n$destinationEffect${description.isEmpty ? '' : ' | توضیح: $description'}',
                textDirection: TextDirection.rtl,
                style: AppTheme.bodySmall(context)
                    .copyWith(color: Colors.red, fontWeight: FontWeight.w700),
              ),
            ),
            PopupMenuButton<String>(
              tooltip: 'گزینه‌های مرجوعی',
              padding: EdgeInsets.zero,
              onSelected: (action) async {
                if (action == 'edit') {
                  await SupplierDialogs.returnInvoiceWare(
                    context,
                    widget.detail,
                    existingReturn: returned,
                  );
                } else if (action == 'cancel') {
                  await _cancelReturn(context, returned);
                }
              },
              itemBuilder: (context) => const [
                PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit_outlined),
                      SizedBox(width: AppDimensions.small),
                      Text('ویرایش مرجوعی'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'cancel',
                  child: Row(
                    children: [
                      Icon(Icons.undo_outlined),
                      SizedBox(width: AppDimensions.small),
                      Text('لغو مرجوعی'),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openReturnDestination(
    BuildContext context,
    Returned returned,
  ) async {
    final mainController = Get.find<MainController>();
    if (returned.type == 0 && returned.supplierUuid?.isNotEmpty == true) {
      final supplierController = Get.find<SupplierController>();
      await supplierController.loadSuppliers();
      final supplier = supplierController.person.firstWhereOrNull(
        (person) => person.uuid == returned.supplierUuid,
      );
      if (supplier == null) {
        Get.snackbar('مرجوعی', 'تأمین‌کننده این مرجوعی پیدا نشد.');
        return;
      }
      await supplierController.selectSupplier(supplier);
      mainController.to(ScreenNames.supplier);
      return;
    }

    if (returned.type == 1) {
      final warehouse = await Get.find<InvoiceController>()
          .warehouseForInvoiceReturn(returned);
      if (warehouse == null) {
        Get.snackbar('مرجوعی', 'انبار مقصد این مرجوعی پیدا نشد.');
        return;
      }
      final warehouseController = Get.find<WareHouseController>();
      await warehouseController.selectWareHouse(warehouse);
      mainController.to(ScreenNames.wareHouse);
      return;
    }

    if (context.mounted) {
      Get.snackbar('مرجوعی', 'برای این نوع مرجوعی حساب مقصدی ثبت نشده است.');
    }
  }

  Future<void> _cancelReturn(BuildContext context, Returned returned) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('لغو مرجوعی'),
          content: const Text(
            'این مرجوعی لغو شود؟ اثر آن در حساب و موجودی برگردانده می‌شود.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('انصراف'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('لغو مرجوعی'),
            ),
          ],
        ),
      ),
    );
    if (confirmed != true) return;
    final cancelled = await Get.find<InvoiceController>()
        .cancelInvoiceWareReturn(widget.detail, returned);
    if (!cancelled && context.mounted) {
      Get.snackbar('لغو مرجوعی', 'رکورد مرجوعی برای لغو پیدا نشد.');
    }
  }

  Future<void> _handleItemAction(
    BuildContext context,
    InvoiceController controller,
    String action,
  ) async {
    if (action == 'return') {
      await SupplierDialogs.returnInvoiceWare(context, widget.detail);
      return;
    }
    if (action == 'edit') {
      await _editItem(context);
      return;
    }
    if (action == 'delete') {
      if (controller.hasRegisteredSupplyFor(widget.detail)) {
        Get.snackbar('امکان حذف نیست', 'برای این کالا ارسال ثبت شده است');
        return;
      }
      controller.deleteInvoiceDetail(widget.detail);
    }
  }

  Future<void> _editItem(BuildContext context) async {
    final ware = widget.detail.ware;
    final color = widget.detail.color;
    if (ware == null) {
      Get.snackbar('ویرایش کالا', 'اطلاعات کالا در دسترس نیست');
      return;
    }

    final wareController = Get.find<WareController>();
    final invoiceController = Get.find<InvoiceController>();
    if (ware.category != null) {
      await wareController.selectCategory(ware.category!);
    }
    final selectedWare = wareController.selectWare(ware);
    invoiceController.selectWare(selectedWare);
    WareDialogs.selectWareForInvoice(
      context,
      qty: widget.detail.qty,
      initialPrice: widget.detail.price,
      initialColor: color == null ? null : CategoryColor(color: color),
      editingDetail: widget.detail,
    );
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/invoice_controller.dart';
import 'package:khesht/controllers/main_controller.dart';
import 'package:khesht/controllers/person_controller.dart';
import 'package:khesht/controllers/supplier_controller.dart';
import 'package:khesht/controllers/ware_controller.dart';
import 'package:khesht/controllers/ware_house_controller.dart';
import 'package:khesht/models/invoice_detail_model.dart';
import 'package:khesht/models/returned_model.dart';
import 'package:khesht/models/submit_detail_model.dart';
import 'package:khesht/models/ware_model.dart';
import 'package:khesht/ui/dialogs/app_dialogs.dart';
import 'package:khesht/ui/dialogs/supplier_dialogs.dart';
import 'package:khesht/ui/items/amount_item.dart';
import 'package:khesht/utils/colors.dart';
import 'package:khesht/utils/constants.dart';
import 'package:khesht/utils/dimensions.dart';
import 'package:khesht/utils/jalali_date.dart';
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:khesht/utils/theme.dart';

class SubmitDetailListItem extends StatefulWidget {
  int index;
  SubmitDetail detail;
  bool showCategory;
  bool deleteAble;
  bool forSupplierScreen;
  bool focused;
  Function()? onClick;

  SubmitDetailListItem({
    required this.index,
    required this.detail,
    this.onClick,
    this.showCategory = false,
    this.deleteAble = false,
    this.forSupplierScreen = false,
    this.focused = false,
    Key? key,
  }) : super(key: key);

  @override
  State<SubmitDetailListItem> createState() => _SubmitDetailListItemState();
}

class _SubmitDetailListItemState extends State<SubmitDetailListItem> {
  final PersonController _personController = Get.find();
  final InvoiceController _invoiceController = Get.find();
  final SupplierController _supplierController = Get.find();
  final WareController _wareController = Get.find();
  final MainController _mainController = Get.find();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<InvoiceController>(
      id: widget.detail.uuid,
      builder: (cont) {
        final isPendingSupplierDetail =
            widget.forSupplierScreen && widget.detail.submit?.isTemp == true;
        return GestureDetector(
          onLongPress: () {},
          onTap: widget.onClick,
          child: Container(
            decoration: widget.forSupplierScreen
                ? BoxDecoration(
                    color: widget.focused
                        ? const Color(0xFFE7F6E9)
                        : isPendingSupplierDetail
                        ? const Color(0xFFFFF2B8)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: widget.focused
                        ? Border.all(color: AppColors.saveLight, width: 2)
                        : isPendingSupplierDetail
                        ? Border.all(color: const Color(0xFFE5C449))
                        : Border.all(color: const Color(0xFFEFE4D1)),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x22000000),
                        blurRadius: 5,
                        offset: Offset(0, 2),
                      ),
                    ],
                  )
                : AppTheme.itemDecoration,
            margin: const EdgeInsets.symmetric(
              vertical: AppDimensions.medium,
              horizontal: AppDimensions.large,
            ),
            padding: const EdgeInsets.symmetric(
              vertical: AppDimensions.medium,
              horizontal: AppDimensions.small,
            ),
            child: widget.forSupplierScreen
                ? _supplierMode()
                : _noSupplierMode(),
          ),
        );
      },
    );
  }

  _supplierMode() {
    final isPendingSupplierDetail = widget.detail.submit?.isTemp == true;
    final isWarehousePurchase =
        widget.detail.wareHouseType > 0 &&
        widget.detail.wareHouseUuid?.trim().isNotEmpty == true &&
        widget.detail.submit?.isTemp != true &&
        widget.detail.syncStatus != SyncStatus.deleted;
    final warehouseName = widget.detail.wareHouse?.name.trim() ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        //نام کالا و قیمت واحد
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            //نام کالا و دکمه حذف
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _wareName(),
                  if (isWarehousePurchase)
                    Padding(
                      padding: const EdgeInsets.only(top: 5),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEAF3FF),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: const Color(0xFFB8D4F5),
                              ),
                            ),
                            child: const Text(
                              'انباری',
                              style: TextStyle(
                                color: Color(0xFF1565C0),
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          if (warehouseName.isNotEmpty) ...[
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                warehouseName,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Color(0xFF64748B),
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                ],
              ),
            ),

            if (isPendingSupplierDetail)
              Container(
                margin: const EdgeInsetsDirectional.only(
                  start: AppDimensions.small,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.small,
                  vertical: AppDimensions.verySmall,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFE082),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'در انتظار تأیید',
                  style: AppTheme.bodySmall(context)
                      .copyWith(color: const Color(0xFF795900)),
                ),
              )
            else if (widget.detail.submit != null)
              AmountStringItem(
                title: '',
                amount: AppDate.shortDate(widget.detail.submit!.date),
              ),
          ],
        ),
        const SizedBox(height: AppDimensions.medium),

        //ردیف اول دیتا
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            InkWell(
              onTap: isWarehousePurchase
                  ? _editWarehousePurchase
                  : _editSupplierDetail,
              child: _amounts(false),
            ),

            //قیمت واحد
            InkWell(
              onTap: isWarehousePurchase
                  ? _editWarehousePurchase
                  : _editSupplierDetail,
              child: AmountItem(
                title: AppStrings.buyPrice,
                amount: widget.detail.price.toDouble(),
              ),
            ),

            //قیمت کل
            AmountItem(
              title: AppStrings.totalPrice,
              amount: widget.detail.totalPrice.toDouble(),
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.medium),

        if (isPendingSupplierDetail)
          Align(
            alignment: Alignment.centerLeft,
            child: ElevatedButton.icon(
              onPressed: _confirmPendingSupplierLoad,
              icon: const Icon(Icons.fact_check_outlined),
              label: const Text('تأیید تأمین'),
            ),
          ),
        if (isPendingSupplierDetail)
          const SizedBox(height: AppDimensions.small),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            InkWell(
              onTap: () async {
                ///در صورتی که مشتری وجود داشته باشد با کلید بر روی شماره فاکتور و نام مشتری وارد صفحه فاکتور می شود
                /// برای اینکار میبایست اطلاعات مشتری و فاکتور در کنترلرهای مربوطه لود شود
                ///چون آبجک فاکتور در اینجا دارای جزئیات نیست، فاکتور در کنترلر فاکتورها میبایست از لیست فاکتورهای مشتری که لود شده دریافت شود
                ///
                ///

                if (widget.detail.submit!.invoice?.customer != null) {
                  await _personController.selectPerson(
                    person: widget.detail.submit!.invoice!.customer,
                  );
                  await _invoiceController.selectCustomer(
                    _personController.selectedPerson,
                  );
                  _invoiceController.goToInvoice(
                    _personController.selectedPerson.invoices.firstWhere(
                      (element) =>
                          element.uuid == widget.detail.submit!.invoice!.uuid,
                    ),
                  );
                  _mainController.to(ScreenNames.invoice);
                }
              },
              child: Text(
                '${AppStrings.invoice} ${widget.detail.submit!.invoice?.id?.toString() ?? ''} - ${widget.detail.submit!.invoice?.customer?.name ?? ''}',
                style: AppTheme.link(context),
              ),
            ),
            if (widget.detail.submit?.isTemp != true)
              const Icon(
                Icons.done_all,
                color: AppColors.saveLight,
                size: AppDimensions.medium,
              ),
          ],
        ),
      ],
    );
  }

  Future<void> _confirmPendingSupplierLoad() async {
    final submit = widget.detail.submit;
    if (submit == null || !submit.isTemp) return;

    final hasDriver =
        submit.driver != null ||
        submit.driverUuid?.trim().isNotEmpty == true ||
        submit.driverPhone?.trim().isNotEmpty == true;
    if (!hasDriver) {
      if (!submit.isByCustomer) {
        submit.isByCustomer = true;
        submit.syncStatus = SyncStatus.pending;
      }
      await _invoiceController.changeSubmitDelivery(submit);
      return;
    }

    final confirmed = await AppDialogs.confirmAlert(
      context,
      'ارسال بار تأیید شود؟',
      _invoiceController.submitDeliveryConfirmationMessage(submit),
      color: AppColors.saveLight,
    );
    if (confirmed != true || !mounted) return;

    await _invoiceController.changeSubmitDelivery(submit);
  }

  Future<void> _editWarehousePurchase() async {
    final qtyController = TextEditingController(
      text: widget.detail.qty.toString(),
    );
    final priceController = TextEditingController(
      text: widget.detail.price.toFormattedString(),
    );
    final values = await showDialog<({double qty, int price})>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('ویرایش خرید انبار'),
        content: Directionality(
          textDirection: TextDirection.rtl,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: qtyController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                autofocus: true,
                decoration: const InputDecoration(labelText: 'تعداد'),
              ),
              TextField(
                controller: priceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'مبلغ خرید'),
              ),
            ],
          ),
        ),
        actions: [
          if (widget.detail.uuid != null)
            TextButton(
              onPressed: () async {
                final deleted = await _deleteWarehousePurchase();
                if (deleted && dialogContext.mounted) {
                  Navigator.pop(dialogContext);
                }
              },
              child: const Text(
                'حذف خرید',
                style: TextStyle(color: Colors.red),
              ),
            ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('انصراف'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, (
              qty: qtyController.text.toDoubleFromFormatted(),
              price: priceController.text.toIntFromFormatted(),
            )),
            child: const Text('ذخیره'),
          ),
        ],
      ),
    );
    if (values == null || values.qty <= 0 || values.price < 0) return;

    final saved = await _supplierController.updateWarehousePurchase(
      widget.detail,
      quantity: values.qty,
      price: values.price,
    );
    if (saved && mounted) {
      setState(() {});
    } else if (mounted) {
      Get.snackbar('ویرایش خرید انبار', 'ذخیره تغییرات انجام نشد.');
    }
  }

  Future<bool> _deleteWarehousePurchase() async {
    final confirmed = await AppDialogs.confirmAlert(
      context,
      'حذف خرید انبار',
      'این خرید از سوابق تأمین‌کننده و موجودی انبار حذف شود؟',
      color: AppColors.errorLight,
    );
    if (confirmed != true || !mounted) return false;

    return _supplierController.deleteWarehousePurchase(widget.detail);
  }

  Future<void> _editSupplierDetail() async {
    final ware = widget.detail.ware ?? Ware();
    _wareController.selectWare(ware);
    await _invoiceController.selectInvoiceDetailFromData(
      widget.detail.submit?.invoice?.uuid ?? '',
      widget.detail,
    );
    if (!mounted) return;
    SupplierDialogs.selectWareForSupply(
      context,
      ware,
      submitDetail: widget.detail,
      then: (_) => _supplierController.selectSupplier(
        _supplierController.selectedSupplier,
      ),
    );
  }

  _noSupplierMode() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        //نام کالا و قیمت واحد
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            //نام کالا و دکمه حذف
            _wareName(),

            //قیمت واحد
            AmountItem(
              title: AppStrings.price,
              amount: widget.detail.price.toDouble(),
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.medium),

        //ردیف اول دیتا
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _amounts(true),

            //قیمت کل
            AmountItem(
              title: AppStrings.totalPrice,
              amount: widget.detail.totalPrice.toDouble(),
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.medium),

        //نام تامین کننده
        Row(
          children: [
            Text(AppStrings.supplier, style: AppTheme.bodySmall(context)),
            const SizedBox(width: AppDimensions.small),
            if (widget.detail.supplier?.uuid?.trim().isNotEmpty == true)
              InkWell(
                onTap: _openSupplierPurchase,
                borderRadius: BorderRadius.circular(4),
                child: Text(
                  widget.detail.supplier?.name ?? '',
                  style: AppTheme.link(context),
                ),
              )
            else
              Text(
                widget.detail.wareHouse?.name ?? '',
                style: AppTheme.titleMedium(context),
              ),
          ],
        ),
      ],
    );
  }

  Future<void> _openSupplierPurchase() async {
    final supplierUuid = widget.detail.supplier?.uuid ?? widget.detail.supplierUuid;
    if (supplierUuid?.trim().isNotEmpty != true) return;

    var supplier = widget.detail.supplier;
    if (supplier?.uuid != supplierUuid) {
      supplier = _supplierController.person.firstWhereOrNull(
        (person) => person.uuid == supplierUuid,
      );
    }
    if (supplier == null) {
      await _supplierController.loadSuppliers();
      supplier = _supplierController.person.firstWhereOrNull(
        (person) => person.uuid == supplierUuid,
      );
    }
    if (supplier == null) {
      Get.snackbar('تأمین‌کننده', 'تأمین‌کننده این بار پیدا نشد.');
      return;
    }

    _supplierController.focusedSubmitUuid =
        widget.detail.submitUuid ?? widget.detail.submit?.uuid;
    final selection = _supplierController.selectSupplier(supplier);
    _mainController.to(ScreenNames.supplier);
    await selection;
  }

  _wareName() {
    final ware = widget.detail.ware;
    final category = ware?.category;
    final itemName = widget.forSupplierScreen
        ? [
            category?.name,
            ware?.name,
            widget.detail.color?.displayName,
          ].where((part) => part?.trim().isNotEmpty == true).join(' ')
        : '${ware?.name ?? ""} ${widget.detail.color?.displayName ?? ""}'
              .trim();
    final secondaryName = widget.forSupplierScreen
        ? category?.factory?.name ?? ''
        : category?.fullName ?? '';
    final nameColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          itemName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: widget.forSupplierScreen
              ? AppTheme.titleSmall(context)
              : AppTheme.titleMedium(context),
        ),
        if (secondaryName.isNotEmpty)
          Text(
            secondaryName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.bodySmall(context)
                .copyWith(color: AppColors.textSecondary),
          ),
      ],
    );

    return Row(
      children: [
        //حذف آیتم
        if (widget.deleteAble)
          Padding(
            padding: const EdgeInsets.only(left: AppDimensions.medium),
            child: InkWell(
              onTap: () {
                //Todo
              },
              child: const Icon(Icons.close, size: AppDimensions.medium),
            ),
          ),

        //نام کالا، رنگ و دسته بندی
        if (widget.forSupplierScreen)
          Expanded(child: nameColumn)
        else
          nameColumn,
      ],
    );
  }

  _amounts(bool complete) {
    return Row(
      children: [
        //تعداد
        AmountItem(
          title: widget.detail.ware?.unit ?? "",
          amount: widget.detail.qty.toDouble(),
          reverse: true,
        ),

        //تعداد بر حسب بسته
        if (complete && (widget.detail.ware?.numberPerPack ?? 0) > 0)
          AmountItem(
            title: AppStrings.pack,
            amount: (widget.detail.qty ~/ widget.detail.ware!.numberPerPack!)
                .toDouble(),
            spacer: true,
            reverse: true,
          ),

        //تعداد بر حسب متر
        if ((widget.detail.ware?.numberPerMeter ?? 0) > 0 && complete)
          AmountItem(
            title: AppStrings.meter,
            amount: (widget.detail.qty ~/ widget.detail.ware!.numberPerMeter!)
                .toDouble(),
            spacer: true,
            reverse: true,
          ),

        //تعداد بر حسب متر
        if ((widget.detail.ware?.unitWeight ?? 0) > 0 && complete)
          AmountItem(
            title: AppStrings.kg,
            amount: (widget.detail.qty * widget.detail.ware!.unitWeight!)
                .toDouble(),
            spacer: true,
            reverse: true,
          ),
      ],
    );
  }
}

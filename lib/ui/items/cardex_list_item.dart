import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/invoice_controller.dart';
import 'package:khesht/controllers/main_controller.dart';
import 'package:khesht/controllers/person_controller.dart';
import 'package:khesht/controllers/ware_house_controller.dart';
import 'package:khesht/models/submit_detail_model.dart';
import 'package:khesht/utils/colors.dart';
import 'package:khesht/utils/constants.dart';
import 'package:khesht/utils/dimensions.dart';
import 'package:khesht/utils/jalali_date.dart';
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/theme.dart';

class CardexListItem extends StatefulWidget {
  final SubmitDetail detail;
  final Function()? onDelete;
  final VoidCallback? onTap;
  final bool plain;

  CardexListItem({
    required this.detail,
    this.onDelete,
    this.onTap,
    this.plain = false,
    Key? key,
  }) : super(key: key);

  @override
  State<CardexListItem> createState() => _CustomerListItemState();
}

class _CustomerListItemState extends State<CardexListItem> {
  Future<void> _openCustomerProfile() async {
    final customer = widget.detail.submit?.invoice?.customer;
    if (customer?.uuid?.isNotEmpty != true) return;

    await Get.find<PersonController>().selectPerson(person: customer);
    Get.find<InvoiceController>().selectCustomer(customer!);
    Get.find<MainController>().to(ScreenNames.customer);
  }

  Future<void> _openInvoice() async {
    final invoice = widget.detail.submit?.invoice;
    if (invoice == null) return;
    if (widget.detail.wareHouseUuid?.trim().isNotEmpty == true) {
      Get.find<WareHouseController>().rememberWarehouseReturn(widget.detail);
    }
    await Get.find<InvoiceController>().goToInvoice(invoice);
    if (!mounted) return;
    Get.find<MainController>().to(ScreenNames.invoice);
  }

  @override
  Widget build(BuildContext context) {
    String title = '';
    String operation = '+';
    final movementDescription = widget.detail.submit?.desc?.trim() ?? '';
    final isCustomerWarehouseReturn =
        movementDescription.startsWith('مرجوعی از آقای') ||
        movementDescription.startsWith('مرجوعی مشتری به انبار');
    if (widget.detail.wareHouseType > 0) {
      if (isCustomerWarehouseReturn) {
        title = movementDescription.replaceFirst(
          RegExp(r'\s*\[return:[^\]]+\]\s*$'),
          '',
        );
      } else {
        title = widget.detail.supplier?.name ?? '';
      }
    }
    if (widget.detail.wareHouseType < 0) {
      operation = '-';
      final invoice = widget.detail.submit?.invoice;
      final customerName = invoice?.customer?.name.trim() ?? '';
      if (customerName.isNotEmpty) {
        title = customerName;
      } else if (widget.detail.submit?.invoiceUuid?.trim().isNotEmpty == true) {
        // Keep an orphaned warehouse movement visible when its invoice was
        // removed locally or its customer row is no longer available.
        title = invoice == null ? 'فاکتور حذف‌شده' : 'مشتری نامشخص';
      }
    }

    if (widget.detail.submit?.invoiceUuid?.trim().isNotEmpty != true &&
        widget.detail.wareHouseType < 0) {
      title =
          "${AppStrings.inventoryModification} ( ${widget.detail.qty < 0 ? AppStrings.increase : AppStrings.decrease} )";

      operation = widget.detail.qty > 0 ? '-' : '+';
    }

    final customer = widget.detail.submit?.invoice?.customer;
    final hasCustomerProfile = customer?.uuid?.isNotEmpty == true;
    final hasInvoice = widget.detail.submit?.invoice != null;
    final dateText = Text(
      widget.detail.warehouseMovementDate == null
          ? 'تاریخ نامشخص'
          : isCustomerWarehouseReturn
          ? 'تاریخ مرجوعی: ${AppDate.shortDate(widget.detail.warehouseMovementDate)}'
          : AppDate.shortDate(widget.detail.warehouseMovementDate),
      style: AppTheme.bodySmall(context),
    );
    final titleText = Text(
      title,
      style: AppTheme.titleSmall(context).copyWith(
        color: hasCustomerProfile ? AppColors.primaryColor : null,
        decoration: hasCustomerProfile ? TextDecoration.underline : null,
      ),
    );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppDimensions.medium),
        onTap: widget.onTap ?? (hasInvoice ? _openInvoice : null),
        child: Container(
          margin: widget.plain
              ? EdgeInsets.zero
              : const EdgeInsets.symmetric(vertical: AppDimensions.small),
          padding: const EdgeInsets.symmetric(
            vertical: AppDimensions.medium,
            horizontal: AppDimensions.medium,
          ),
          decoration: plainDecoration(widget.plain),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (isCustomerWarehouseReturn) ...[
                      titleText,
                      const SizedBox(height: AppDimensions.small),
                      dateText,
                    ] else ...[
                      dateText,
                      const SizedBox(height: AppDimensions.small),
                      titleText,
                    ],
                  ],
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    widget.detail.qty.abs().toFormattedString() + operation,
                    style: AppTheme.titleMedium(context).copyWith(
                      color: operation == '+'
                          ? AppColors.saveLight
                          : AppColors.errorLight,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  BoxDecoration? plainDecoration(bool plain) => plain
      ? null
      : BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppDimensions.medium),
          boxShadow: [
            BoxShadow(
              color: AppColors.accentColor.withOpacity(0.22),
              blurRadius: 10,
              spreadRadius: 1,
              offset: const Offset(0, 4),
            ),
          ],
        );
}

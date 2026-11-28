import 'package:flutter/material.dart';
import 'package:khesht/controllers/ware_controller.dart';
import 'package:khesht/models/invoice_detail_model.dart';
import 'package:khesht/models/ware_model.dart';
import 'package:khesht/utils/constants.dart';
import 'package:khesht/utils/dimensions.dart';
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/theme.dart';
import 'package:khesht/utils/invoice_purchase_cost.dart';

class InvoiceDetailValues extends StatelessWidget {
  final InvoiceDetail detail;
  final double submittedQty;
  final bool purchaseCostLoading;

  const InvoiceDetailValues({
    super.key,
    required this.detail,
    required this.submittedQty,
    this.purchaseCostLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final isMiscellaneous = detail.ware != null &&
        WareController.isMiscellaneousWare(detail.ware!);
    final category = isMiscellaneous ? null : detail.ware?.category;
    final group = category?.name.trim() ?? '';
    final ware = detail.ware ?? Ware();
    final baseName = ware.nameWithColor(detail.color);
    final numberPerPack = ware.numberPerPack ?? 0;
    final name = numberPerPack > 0
        ? '$baseName (${(detail.qty ~/ numberPerPack).toFormattedString()} ${AppStrings.pack} ${numberPerPack.toFormattedString()} تایی)'
        : baseName;
    final factory = category?.factory?.name.trim() ?? '';
    final meterCount = detail.ware?.numberPerMeter ?? 0;
    final purchasePrice = purchaseCostLoading
        ? null
        : InvoicePurchaseCost.unitPriceForDetail(
            detail,
            submittedDetails: detail.submits,
          );
    final productName = group.isEmpty ? name : '$group $name';
    final displayName = factory.isEmpty
        ? productName
        : '$factory - $productName';
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                displayName,
                textAlign: TextAlign.center,
                style: AppTheme.bodySmall(context).copyWith(
                  color: const Color(0xFF303030),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const Divider(height: 12, color: Color(0xFFAAAAAA)),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _value(context, '', detail.qty.toFormattedString(), flex: 3),
            _value(
              context,
              '',
              (detail.qty - submittedQty)
                  .clamp(0.0, detail.qty)
                  .toDouble()
                  .toFormattedString(),
              flex: 3,
            ),
            _value(
              context,
              '',
              detail.price.toFormattedString(),
              flex: 3,
              alignment: CrossAxisAlignment.end,
            ),
          ],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _value(
              context,
              '',
              meterCount > 0
                  ? (detail.qty / meterCount).toFormattedString()
                  : '—',
              flex: 3,
            ),
            _value(context, '', submittedQty.toFormattedString(), flex: 3),
            _value(
              context,
              '',
              purchaseCostLoading
                  ? 'در حال محاسبه'
                  : purchasePrice!.toFormattedString(),
              flex: 3,
              alignment: CrossAxisAlignment.end,
              valueColor: purchaseCostLoading || purchasePrice == null
                  ? null
                  : purchasePrice > detail.price
                  ? Colors.red
                  : null,
            ),
          ],
        ),
      ],
    );
  }

  Widget _value(
    BuildContext context,
    String title,
    String value, {
    required int flex,
    int? maxLines = 2,
    CrossAxisAlignment alignment = CrossAxisAlignment.center,
    Color? valueColor,
  }) => Expanded(
    flex: flex,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: alignment,
      children: [
        if (title.isNotEmpty) Text(title, style: const TextStyle(fontSize: 11)),
        Text(
          value,
          maxLines: maxLines,
          overflow: maxLines == null
              ? TextOverflow.visible
              : TextOverflow.ellipsis,
          style: AppTheme.bodySmall(context).copyWith(
            color: valueColor ?? const Color(0xFF303030),
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}

class InvoiceDetailHeader extends StatelessWidget {
  final VoidCallback? onTap;
  final bool expanded;

  const InvoiceDetailHeader({
    super.key,
    this.onTap,
    this.expanded = false,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFE0E0E0),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 6),
            decoration: const BoxDecoration(
              color: Color(0xFFCFE3F5),
              borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Text('نام کالا', style: TextStyle(fontSize: 11)),
                Align(
                  alignment: Alignment.centerRight,
                  child: Icon(
                    expanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    size: 20,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: Text(
                  'سفارش\nمتر/مربع',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11),
                ),
              ),
              Expanded(
                flex: 3,
                child: Text(
                  'مانده\nارسالی',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11),
                ),
              ),
              Expanded(
                flex: 3,
                child: Text(
                  'قیمت فروش\nقیمت خرید',
                  textAlign: TextAlign.end,
                  style: TextStyle(fontSize: 11),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

class InvoiceDetailActionRow extends StatelessWidget {
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onReturn;

  const InvoiceDetailActionRow({
    super.key,
    this.onEdit,
    this.onDelete,
    this.onReturn,
  });

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    spacing: AppDimensions.small,
    children: [
      if (onEdit != null)
        TextButton.icon(
          onPressed: onEdit,
          icon: const Icon(Icons.edit_outlined),
          label: const Text('ویرایش'),
        ),
      if (onDelete != null)
        TextButton.icon(
          onPressed: onDelete,
          icon: const Icon(Icons.delete_outline),
          label: const Text('حذف'),
        ),
      if (onReturn != null)
        TextButton.icon(
          onPressed: onReturn,
          icon: const Icon(Icons.assignment_return_outlined),
          label: const Text('مرجوعی'),
        ),
    ],
  );
}

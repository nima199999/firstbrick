import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:khesht/controllers/invoice_controller.dart';
import 'package:khesht/controllers/main_controller.dart';
import 'package:khesht/controllers/pay_controller.dart';
import 'package:khesht/controllers/person_controller.dart';
import 'package:khesht/models/invoice_model.dart';
import 'package:khesht/models/pay_model.dart';
import 'package:khesht/models/person_model.dart';
import 'package:khesht/services/cheque_drawer.dart';
import 'package:khesht/ui/dialogs/app_dialogs.dart';
import 'package:khesht/ui/dialogs/pay_dialogs.dart';
import 'package:khesht/ui/items/amount_item.dart';
import 'package:khesht/ui/items/cheque_list_item.dart';
import 'package:khesht/utils/colors.dart';
import 'package:khesht/utils/constants.dart';
import 'package:khesht/utils/jalali_date.dart';
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/theme.dart';
import 'package:khesht/utils/dimensions.dart';

class PayListItem extends StatefulWidget {
  Pay pay;
  Person? person;
  Function()? onDelete;
  Function()? onTap;
  bool isSupplier = false;
  bool isSettlement = false;

  PayListItem({
    required this.pay,
    this.person,
    this.onDelete,
    this.onTap,
    this.isSupplier = false,
    this.isSettlement = false,
    Key? key,
  }) : super(key: key);

  @override
  State<PayListItem> createState() => _CustomerListItemState();
}

class _CustomerListItemState extends State<PayListItem> {
  final PayController _payController = Get.find();
  final MainController _mainController = Get.find();

  @override
  Widget build(BuildContext context) {
    return GetBuilder<InvoiceController>(
      id: widget.pay.uuid,
      builder: (cont) {
        final transactionLabel = widget.pay.isDiscount
            ? AppStrings.discount
            : [
                widget.pay.isReceive ? AppStrings.receive : AppStrings.pay,
                widget.pay.payMethod,
                if (!widget.isSupplier || widget.pay.cheque == null)
                  AppDate.shortDate(widget.pay.date),
              ].join(' - ');
        return GestureDetector(
          onLongPress: () {},
          onTap: () {
            if (widget.onTap != null) {
              widget.onTap!();
            }
          },
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x1F000000),
                  blurRadius: 7,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            margin: const EdgeInsets.symmetric(
              vertical: AppDimensions.medium,
              horizontal: AppDimensions.large,
            ),
            padding: const EdgeInsets.all(AppDimensions.medium),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    PopupMenuButton<String>(
                      tooltip: 'عملیات تراکنش',
                      icon: const Icon(Icons.keyboard_arrow_down),
                      onSelected: (action) async {
                        if (action == 'edit') {
                          final person =
                              widget.person ??
                              widget.pay.person ??
                              (widget.pay.personUuid ==
                                      Get.find<PersonController>()
                                          .selectedPerson
                                          .uuid
                                  ? Get.find<PersonController>().selectedPerson
                                  : null);
                          if (person != null) {
                            await PayDialogs.editPay(
                              context,
                              person: person,
                              pay: widget.pay,
                              isSupplier: widget.isSupplier,
                            );
                            widget.onDelete?.call();
                          }
                        } else if (action == 'delete') {
                          if ((widget.pay.cheque?.deleteForbidden ?? false) ==
                              false) {
                            final confirmed = await AppDialogs.deleteConfirm(
                              context,
                              widget.pay.isDiscount
                                  ? AppStrings.discount
                                  : widget.pay.isReceive
                                  ? AppStrings.receive
                                  : AppStrings.pay,
                            );
                            if (confirmed == true) {
                              await _payController.deletePay(widget.pay);
                              widget.onDelete?.call();
                            }
                          } else {
                            AppDialogs.errorAlert(
                              context,
                              AppStrings.errorDeletePay,
                            );
                          }
                        }
                      },
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          value: 'edit',
                          child: ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(Icons.edit_outlined),
                            title: Text('ویرایش'),
                          ),
                        ),
                        PopupMenuItem(
                          value: 'delete',
                          child: ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(Icons.delete_outline),
                            title: Text('حذف'),
                          ),
                        ),
                      ],
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            widget.pay.amount.toFormattedString(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.titleMedium(context).copyWith(
                              color:
                                  widget.pay.isReceive && !widget.pay.isDiscount
                                  ? AppColors.saveLight
                                  : AppColors.errorLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    DateFormat('HH:mm').format(widget.pay.date),
                    style: AppTheme.bodySmall(context).copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant
                          .withOpacity(0.65),
                    ),
                  ),
                ),
                SizedBox(height: AppDimensions.medium),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            transactionLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.bodySmall(context).copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant
                                  .withOpacity(0.65),
                            ),
                          ),
                          if (widget.isSettlement)
                            Text(
                              widget.isSupplier
                                  ? 'تسویه تأمین‌کننده'
                                  : 'تسویه مشتری',
                              style: const TextStyle(
                                color: Color(0xFF269B45),
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          if (widget.pay.desc?.trim().isNotEmpty == true)
                            Text(widget.pay.desc!, style: AppTheme.bodySmall(context)),
                          if (widget.isSupplier && widget.pay.cheque != null) ...[
                            Text(
                              'تاریخ ثبت چک: ${AppDate.shortDate(widget.pay.date)}',
                              style: AppTheme.bodySmall(context).copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant
                                    .withOpacity(0.8),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              'تاریخ سررسید چک: ${AppDate.shortDate(widget.pay.cheque!.date)}',
                              style: AppTheme.bodySmall(context).copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant
                                    .withOpacity(0.8),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                        ],
                        ],
                      ),
                    ),
                    if (widget.pay.cheque != null && !widget.isSupplier)
                      ChequeListItem.chequeStatus(
                        context,
                        widget.pay.cheque!,
                        onTap: () {
                          PayDialogs.showCheque(
                            context,
                            widget.pay.cheque!,
                          ).then((value) {
                            if (value != null) {
                              _payController.setCheque(value);
                              Get.find<PersonController>().reloadPerson();
                            }
                          });
                        },
                      ),
                    if (widget.pay.cheque != null && !widget.isSupplier)
                      TextButton.icon(
                        onPressed: () async {
                          var path = await ChequeDrawer().drawCheque(context, [
                            widget.pay.cheque!,
                          ]);
                          //var path = await ContractPdfGenerator.generateAndOpenFile([cont.filteredCheques[index],cont.filteredCheques[index],cont.filteredCheques[index],cont.filteredCheques[index],]);
                        },
                        icon: Icon(Icons.print),
                        label: Text(AppStrings.printCheque),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

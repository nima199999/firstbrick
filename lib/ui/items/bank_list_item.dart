import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/invoice_controller.dart';
import 'package:khesht/controllers/main_controller.dart';
import 'package:khesht/controllers/setting_controller.dart';
import 'package:khesht/models/bank_model.dart';
import 'package:khesht/models/pay_model.dart';
import 'package:khesht/ui/dialogs/app_dialogs.dart';
import 'package:khesht/ui/items/amount_item.dart';
import 'package:khesht/ui/items/amount_item_horizontal.dart';
import 'package:khesht/utils/colors.dart';
import 'package:khesht/utils/dimensions.dart';
import 'package:khesht/utils/jalali_date.dart';
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/theme.dart';

class BankListItem extends StatefulWidget {
  Bank bank;
  Function()? onDelete;

  BankListItem({required this.bank, this.onDelete, Key? key}) : super(key: key);

  @override
  State<BankListItem> createState() => _CustomerListItemState();

}

class _CustomerListItemState extends State<BankListItem> {
  final _settingController = Get.find<SettingController>();


  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.medium),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.bank.name,
                style: AppTheme.titleMedium(context),
              ),

              AmountItemHorizontal(title: AppStrings.sender, amount: widget.bank.sender),
              AmountItemHorizontal(title: AppStrings.accountNumber, amount: widget.bank.accountNumber),
              AmountItemHorizontal(title: AppStrings.balanceKey, amount: widget.bank.balanceKey),
              AmountItemHorizontal(title: AppStrings.balance, amount: widget.bank.balance.toFormattedString())


            ],
          ),
          Row(children: [
            InkWell(onTap:()=>AppDialogs.addBank(context,bank: widget.bank,then: _settingController.addBank),child: const Icon(Icons.edit),),
            const SizedBox(width: AppDimensions.medium,),
            InkWell(onTap:()=>AppDialogs.deleteConfirm(context,AppStrings.bank).then((value)=>value ? _settingController.deleteBank(widget.bank) : null),child: const Icon(Icons.delete),),
          ],)
        ],
      ),
    );
  }

}

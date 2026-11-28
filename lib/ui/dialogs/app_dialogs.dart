import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/person_controller.dart';
import 'package:khesht/models/bank_model.dart';
import 'package:khesht/ui/widgets/normal_input.dart';
import 'package:khesht/utils/colors.dart';
import 'package:khesht/utils/dimensions.dart';
import 'package:khesht/utils/theme.dart';

import '../../utils/strings.dart';

class AppDialogs {

  static deleteConfirm(BuildContext context,String subject,) {
    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Directionality(
              textDirection: TextDirection.rtl,
              child: Text(
                '${AppStrings.delete} $subject',
                style: AppTheme.titleMedium(context),
              )),
          content: Text(AppStrings.confirmDeleteMessage(subject)),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context,false);
              },
              child: Text(
                AppStrings.cancel,
                style: AppTheme.bodySmall(context),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context,true);

              },
              child:  Text('${AppStrings.delete} $subject', style: AppTheme.titleMedium(context).copyWith(color: AppColors.errorLight),),
            ),
          ],
        );
      },
    );
  }
  static errorAlert(BuildContext context,String message,) {
    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Directionality(
              textDirection: TextDirection.rtl,
              child: Text(message,
                style: AppTheme.titleMedium(context),
              )),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text(
                AppStrings.ok,
                style: AppTheme.bodySmall(context),
              ),
            ),
          ],
        );
      },
    );
  }
  static confirmAlert(BuildContext context,String title,String message,{Color color=AppColors.saveLight}) {
    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Directionality(
              textDirection: TextDirection.rtl,
              child: Text(title,
                style: AppTheme.titleMedium(context),
              )),
          content: Directionality(
            textDirection: TextDirection.rtl,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.55,
              ),
              child: SingleChildScrollView(
                child: Text(
                  message,
                  textAlign: TextAlign.right,
                  style: AppTheme.titleSmall(context),
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context,false);
              },
              child: Text(
                AppStrings.cancel,
                style: AppTheme.bodySmall(context),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context,true);
              },
              child: Text(
                AppStrings.yes,
                style: AppTheme.titleMedium(context).copyWith(color: color),
              ),
            ),
          ],
        );
      },
    );
  }


  ///افزودن/ویرایش کارخانه
  static addBank(BuildContext context,
      {Bank? bank, Function(Bank bank)? then}) {
    bank ??= Bank();
    final _formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: bank.name);
    final senderController = TextEditingController(text: bank.sender);
    final accountNumberController =
        TextEditingController(text: bank.accountNumber);
    final balanceKeyController = TextEditingController(text: bank.balanceKey);
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Directionality(
              textDirection: TextDirection.rtl,
              child: Text(
                AppStrings.addBankMessages,
                style: AppTheme.titleMedium(context),
              )),
          content: Directionality(
              textDirection: TextDirection.rtl,
              child: SizedBox(
                height: AppDimensions.dialogHeight,
                width: AppDimensions.dialogWidth,
                child: Form(
                  key: _formKey,
                  child: ListView(
                    children: [
                      AppNormalInput(controller: nameController,label: AppStrings.name,required: true,),
                      const SizedBox(height: AppDimensions.large),
                      AppNormalInput(controller: senderController,label: AppStrings.sender,),
                      const SizedBox(height: AppDimensions.large),
                      AppNormalInput(
                        controller: accountNumberController,
                        label: AppStrings.accountNumber,
                        required: true,
                      ),
                      const SizedBox(height: AppDimensions.large),
                      AppNormalInput(controller: balanceKeyController,label: AppStrings.balanceKey,hint: AppStrings.balanceKeyHint,),
                    ],
                  ),
                ),
              )),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text(
                AppStrings.cancel,
                style: AppTheme.bodySmall(context),
              ),
            ),
            TextButton(
              onPressed: () {
                if (_formKey.currentState!.validate()) {
                  bank!.name = nameController.text;
                  bank.balanceKey = balanceKeyController.text;
                  bank.accountNumber = accountNumberController.text.trim();
                  bank.sender =senderController.text;
                  Navigator.of(context).pop(bank);
                }
              },
              child: const Text(
                AppStrings.add,
              ),
            ),
          ],
        );
      },
    ).then((value) => value != null && then != null ? then(value) : null);
  }
  
}

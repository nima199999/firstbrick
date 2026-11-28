import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/invoice_controller.dart';
import 'package:khesht/controllers/main_controller.dart';
import 'package:khesht/models/color_model.dart' as m;
import 'package:khesht/models/person_model.dart';
import 'package:khesht/models/ware_model.dart';
import 'package:khesht/utils/colors.dart';
import 'package:khesht/utils/constants.dart';
import 'package:khesht/utils/dimensions.dart';
import 'package:khesht/utils/fonts.dart';
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/theme.dart';

class DriverName extends StatelessWidget {
  final Person? driver;
  final bool byCustomer;
  final Function()? onTap;
  final Function()? onCardTap;
  final bool expanded;
  final MainController _mainController = Get.find();
  final InvoiceController _invoiceController = Get.find();

  DriverName({
    required this.driver,
    this.onTap,
    this.onCardTap,
    this.expanded = false,
    this.byCustomer = false,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onCardTap ?? _openDriverPicker,
      child: Container(
        decoration: AppTheme.thinBorder.copyWith(
          border: Border.all(color: AppColors.primaryColor),
        ),
        padding: const EdgeInsets.symmetric(horizontal: AppDimensions.small),
        child: Row(
          mainAxisSize: MainAxisSize.max,
          children: [
            if (!byCustomer)
              IconButton(
                tooltip: 'انتخاب یا تغییر راننده',
                visualDensity: VisualDensity.compact,
                onPressed: _openDriverPicker,
                icon: const Icon(
                  Icons.local_shipping_rounded,
                  color: AppColors.textSecondary,
                ),
              ),
            const SizedBox(width: AppDimensions.small),

            //اطلاعات راننده
            if (driver != null && !byCustomer)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: AppDimensions.dialogWidth * 0.25,
                    child: Text(
                      driver!.name,
                      style: AppTheme.titleSmall(context),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (driver!.phones.isNotEmpty)
                    SizedBox(
                      width: AppDimensions.dialogWidth * 0.25,
                      child: Text(
                        driver!.phones.first.phone ?? "",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.bodySmall(context).copyWith(
                          fontFamily: AppFonts.yekan,
                        ),
                        textDirection: TextDirection.ltr,
                      ),
                    ),
                ],
              ),

            //انتخاب راننده
            if (byCustomer)
              Text(
                AppStrings.submitByCustomer,
                style: AppTheme.titleMedium(context),
              ),

            //انتخاب راننده
            if (driver == null && !byCustomer)
              TextButton(
                onPressed: _openDriverPicker,
                child: const Text(AppStrings.selectDriver),
              ),
            const SizedBox(width: AppDimensions.small),

            if (onCardTap != null)
              Icon(
                expanded ? Icons.expand_less : Icons.expand_more,
                color: AppColors.textSecondary,
              ),

            const SizedBox(width: AppDimensions.small),

            //حمل با مشتری
            InkWell(
              onTap: () {
                _invoiceController.submitByCustomer();
              },
              child: Icon(
                Icons.person_pin,
                size: AppDimensions.extraLarge,
                color: byCustomer
                    ? AppColors.primaryColor
                    : AppColors.itemTagLight,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openDriverPicker() {
    if (onTap != null) {
      onTap!();
    } else {
      _mainController.to(ScreenNames.drivers);
    }
  }
}

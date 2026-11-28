import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/invoice_controller.dart';
import 'package:khesht/controllers/person_controller.dart';
import 'package:khesht/controllers/supplier_controller.dart';
import 'package:khesht/models/person_model.dart';
import 'package:khesht/ui/items/amount_item.dart';
import 'package:khesht/utils/colors.dart';
import 'package:khesht/utils/constants.dart';
import 'package:khesht/utils/dimensions.dart';
import 'package:khesht/utils/jalali_date.dart';
import 'package:khesht/utils/fonts.dart';
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/theme.dart';

class DriverListItem extends StatefulWidget {
  Person driver;
  bool simple;

  DriverListItem({required this.driver, this.simple = true, Key? key})
    : super(key: key);

  @override
  State<DriverListItem> createState() => _DriverListItemState();
}

class _DriverListItemState extends State<DriverListItem> {
  final InvoiceController _invoiceController = Get.find();

  @override
  Widget build(BuildContext context) {
    return _completeItem();
  }

  _completeItem() {
    return InkWell(
      onTap: () {
        _invoiceController.selectDriver(widget.driver);
      },
      child: Container(
        decoration: AppTheme.itemDecoration,
        margin: const EdgeInsets.symmetric(
          vertical: AppDimensions.medium,
          horizontal: AppDimensions.large,
        ),
        padding: const EdgeInsets.symmetric(
          vertical: AppDimensions.medium,
          horizontal: AppDimensions.small,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            //نام راننده
            Row(
              children: [
                Icon(
                  Icons.person,
                  color: AppColors.textSecondary,
                  size: AppDimensions.medium,
                ),
                SizedBox(width: AppDimensions.small),
                Expanded(
                  child: Text(
                    widget.driver.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.titleMedium(context),
                  ),
                ),
              ],
            ),
            SizedBox(height: AppDimensions.small),

            //تلفن
            if (widget.driver.phones.isNotEmpty)
              Row(
                children: [
                  Icon(
                    Icons.phone,
                    color: AppColors.textSecondary,
                    size: AppDimensions.medium,
                  ),
                  SizedBox(width: AppDimensions.small),
                  Expanded(
                    child: Text(
                      widget.driver.phone ?? "",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.bodySmall(context)
                          .copyWith(fontFamily: AppFonts.yekan),
                      textDirection: TextDirection.ltr,
                    ),
                  ),
                ],
              ),
            SizedBox(height: AppDimensions.small),

            //پلاک
            if (widget.driver.plate?.isNotEmpty == true)
              Row(
                children: [
                  Icon(
                    Icons.tag,
                    color: AppColors.textSecondary,
                    size: AppDimensions.medium,
                  ),
                  SizedBox(width: AppDimensions.small),
                  Expanded(
                    child: Text(
                      widget.driver.plate!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.bodySmall(context),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

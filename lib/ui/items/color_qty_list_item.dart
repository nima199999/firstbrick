import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:khesht/controllers/invoice_controller.dart';
import 'package:khesht/controllers/main_controller.dart';
import 'package:khesht/controllers/person_controller.dart';
import 'package:khesht/controllers/ware_controller.dart';
import 'package:khesht/models/color_model.dart' as model;
import 'package:khesht/models/ware_model.dart';
import 'package:khesht/ui/dialogs/ware_dialogs.dart';
import 'package:khesht/ui/items/amount_item.dart';
import 'package:khesht/utils/colors.dart';
import 'package:khesht/utils/constants.dart';
import 'package:khesht/utils/jalali_date.dart';
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/theme.dart';
import 'package:khesht/utils/dimensions.dart';

class ColorQtyListItem extends StatelessWidget {
  MapEntry<model.Color, double> colorQty;
  Function()? onDelete;

  ColorQtyListItem({required this.colorQty, this.onDelete, super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: onDelete,
          child: Container(
            padding: EdgeInsets.all(AppDimensions.verySmall),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.only(
                bottomRight: Radius.circular(AppDimensions.small),
                topRight: Radius.circular(AppDimensions.small),
              ),
              color: AppColors.primaryColor,
            ),
            child: Icon(
              Icons.close,
              size: AppDimensions.medium,
              color: AppColors.itemLight,
            ),
          ),
        ),
        Container(
          padding: EdgeInsets.symmetric(horizontal: AppDimensions.small),
          constraints: const BoxConstraints(minWidth: 100, minHeight: 36),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(AppDimensions.small),
              topLeft: Radius.circular(AppDimensions.small),
            ),
            color: AppColors.itemLight,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (colorQty.key.displayName.isNotEmpty) ...[
                Text(colorQty.key.displayName),
                const Text(" : "),
              ],
              Text(
                colorQty.value.toFormattedString(),
                style: AppTheme.titleSmall(context).copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  color: AppColors.darkTextPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

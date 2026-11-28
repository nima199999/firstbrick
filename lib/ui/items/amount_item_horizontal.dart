import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:khesht/utils/colors.dart';
import 'package:khesht/utils/dimensions.dart';
import 'package:khesht/utils/theme.dart';

class AmountItemHorizontal extends StatelessWidget {
  final String title;
  final String amount;
  final bool error;
  final bool large;
  final bool reverse;
  final Color? titleColor;
  final Color? amountColor;
  final TextDirection? amountTextDirection;
  final bool fullWidth;

  const AmountItemHorizontal({
    required this.title,
    required this.amount,
    this.error = false,
    this.reverse = false,
    this.large = false,
    this.titleColor,
    this.amountColor,
    this.amountTextDirection,
    this.fullWidth = false,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    TextStyle amountStyle = AppTheme.titleSmall(context);
    if (large) {
      amountStyle = amountStyle.copyWith(fontSize: 22.sp);
    }
    if (error) {
      amountStyle = amountStyle.copyWith(color: AppColors.errorLight);
    }
    if (amountColor != null) {
      amountStyle = amountStyle.copyWith(color: amountColor);
    }
    return Row(
      textDirection: fullWidth ? TextDirection.rtl : null,
      verticalDirection: reverse
          ? VerticalDirection.up
          : VerticalDirection.down,
      mainAxisSize: fullWidth || large ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: fullWidth
          ? MainAxisAlignment.start
          : MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: AppTheme.bodySmall(context).copyWith(color: titleColor),
        ),
        const SizedBox(width: AppDimensions.small),
        Text(
          amount == '0' ? '-' : amount,
          style: amountStyle,
          textDirection: amountTextDirection,
        ),
      ],
    );
  }
}

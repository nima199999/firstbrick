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
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/theme.dart';

class RemainStatus extends StatelessWidget {
  final int remain;
  final bool statusReverse;
  final double? fontSize;
  final Color? color;
  final bool showStatus;

  RemainStatus({
    required this.remain,
    this.statusReverse = false,
    this.fontSize,
    this.color,
    this.showStatus = true,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    bool? isPositive = statusReverse ? remain < 0 : remain > 0;
    final amountColor = remain == 0
        ? null
        : color ??
              (statusReverse
                  ? (remain < 0 ? AppColors.errorLight : AppColors.saveLight)
                  : (remain > 0 ? AppColors.errorLight : AppColors.saveLight));
    final statusText = remain == 0
        ? AppStrings.remainZero
        : isPositive
        ? 'بس'
        : 'بد';
    final statusColor = statusText == 'بس' ? Colors.black : amountColor;
    return Row(
      children: [
        Text(
          remain == 0 ? '' : remain.abs().toFormattedString(),
          style: AppTheme.bodySmall(context).copyWith(
            color: amountColor,
            fontSize: fontSize,
            fontWeight: fontSize == null ? null : FontWeight.w800,
          ),
        ),
        if (showStatus)
          Text(
            statusText,
            style: AppTheme.bodySmall(context).copyWith(
              color: statusColor,
              fontSize: fontSize == null ? null : fontSize! - 4,
              fontWeight: fontSize == null ? null : FontWeight.w700,
            ),
          ),
      ],
    );
  }
}

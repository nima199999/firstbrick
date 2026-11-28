import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:khesht/utils/colors.dart';
import 'package:khesht/utils/dimensions.dart';
import 'package:khesht/utils/theme.dart';

class AmountItem extends StatelessWidget {
  final String title;
  final double amount;
  final bool amountSensitive;
  final bool spacer;
  final bool reverse;
  final bool reduceZero;
  final Function()? onClick;
  final bool large;

  const AmountItem({required this.title, required this.amount,this.amountSensitive=false,this.spacer=false,this.reverse=false,this.reduceZero=false,this.large=false,this.onClick,Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    TextStyle amountStyle= AppTheme.titleSmall(context);
    if(amountSensitive && amount!=0) {
      amountStyle=amountStyle.copyWith(color: amount>0 ? AppColors.saveLight :AppColors.errorLight);
    }


    return GestureDetector(
      onTap: onClick,
      child: Row(
        children: [
          if(spacer)
            Container(width: 1,height: AppDimensions.medium,color: AppColors.itemTagLight,margin: const EdgeInsets.symmetric(horizontal:
            AppDimensions.small),),
          Column(
            verticalDirection:reverse ? VerticalDirection.up : VerticalDirection.down,
            children: [
              Text(
                title,
                style: AppTheme.bodySmall(context).copyWith(color: onClick!=null ? AppColors.link : null,decoration: onClick!=null ? TextDecoration.underline : null),
              ),
              Text(
                amount==0.0 ? '-' : (reduceZero ? (amount ~/ 10000000) : amount).abs().toFormattedString(),
                style:amountStyle.copyWith(color: onClick!=null ? AppColors.link : null,fontSize: large ? 18.sp : null),
              ),
            ],
          ),

        ],
      ),
    );
  }


}


class AmountStringItem extends StatelessWidget {
  final String title;
  final String amount;
  final bool error;
  final bool spacer;
  final bool reverse;
  final Function()? onClick;
  final bool large;
  final bool largeTitle;
  final Color? amountColor;

  const AmountStringItem({required this.title, required this.amount,this.error=false,this.spacer=false,this.reverse=false,this.large=false,this.largeTitle=false,this.onClick,this.amountColor,Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    TextStyle amountStyle= AppTheme.titleSmall(context);
    if(error) {
      amountStyle=amountStyle.copyWith(color: AppColors.errorLight);
    }

    return GestureDetector(
      onTap: onClick,
      child: Row(
        children: [
          if(spacer)
            Container(width: 1,height: AppDimensions.medium,color: AppColors.itemTagLight,margin: const EdgeInsets.symmetric(horizontal:
            AppDimensions.small),),
          Column(
            verticalDirection:reverse ? VerticalDirection.up : VerticalDirection.down,
            children: [
              Text(
                title,
                style: (largeTitle ? AppTheme.titleSmall(context) : AppTheme.bodySmall(context)).copyWith(color: onClick!=null ? AppColors.link : null,decoration: onClick!=null ? TextDecoration.underline : null),
              ),
              Text(amount,
                style:amountStyle.copyWith(color: onClick!=null ? AppColors.link : amountColor,fontSize: large ? 22.sp : null),
              ),
            ],
          ),

        ],
      ),
    );
  }

}


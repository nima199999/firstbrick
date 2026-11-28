import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/main_controller.dart';
import 'package:khesht/controllers/report_controller.dart';
import 'package:khesht/models/monthly_report_model.dart';
import 'package:khesht/ui/dialogs/report_dialogs.dart';
import 'package:khesht/ui/items/amount_item.dart';
import 'package:khesht/ui/items/amount_item_horizontal.dart';
import 'package:khesht/utils/colors.dart';
import 'package:khesht/utils/dimensions.dart';
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/theme.dart';

class MonthlyReportListItem extends StatefulWidget {
  MonthlyReport monthlyReport;
  int status;
  Function()? onDelete;

  MonthlyReportListItem({required this.monthlyReport, required this.status, this.onDelete, Key? key}) : super(key: key);

  @override
  State<MonthlyReportListItem> createState() => _CustomerListItemState();
}

class _CustomerListItemState extends State<MonthlyReportListItem> {
  final ReportController _reportController = Get.find();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: AppTheme.itemDecoration,
      margin: const EdgeInsets.symmetric(vertical: AppDimensions.large),
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.medium, vertical: AppDimensions.large),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          //نوار پیشرفت محاسبه ماه یا تیتر
          GetBuilder<ReportController>(
              id: '${widget.monthlyReport.month} ${widget.monthlyReport.year}',
              builder: (cont){
            if (cont.wait.value) {
              return Column(children: [
              Text(cont.state + (cont.calculatePercent != null ? " ( ${(cont.calculatePercent! * 100).toFormattedString()} %)" : '')),
              const SizedBox(
                height: AppDimensions.extraLarge,
              ),
              LinearProgressIndicator(
                minHeight: AppDimensions.large,
                value: cont.calculatePercent,
              )
            ],);
            } else {
              return Container(
                alignment: Alignment.center,
                padding: const EdgeInsets.all(AppDimensions.small),
                decoration: AppTheme.itemSmallDecoration.copyWith(color: AppColors.primaryColor.withOpacity(1)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    InkWell(
                      onTap: ()=>ReportDialogs.lastYearsReport(context, widget.monthlyReport.month),
                      child: Text(
                        '${AppStrings.months[widget.monthlyReport.month - 1]} ${widget.monthlyReport.year}',
                        style: AppTheme.titleMedium(context).copyWith(color: AppColors.darkTextPrimary),
                      ),
                    ),
                    InkWell(
                      onTap: () => _reportController.calculateOneMonthlyReports(widget.monthlyReport.year, widget.monthlyReport.month),
                      child: const Icon(
                        Icons.refresh_rounded,
                        color: AppColors.itemTagLight,
                      ),
                    ),
                  ],
                ),
              );
            }
          }),
          const SizedBox(
            height: AppDimensions.small,
          ),

          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
            Text(widget.monthlyReport.sellCount.toString(),
              style:AppTheme.titleSmall(context),
            ),
            Text(AppStrings.invoice,
              style: AppTheme.bodySmall(context),
            ),
            Text(AppStrings.forCustomer,
              style: AppTheme.bodySmall(context),
            ),
            Text(widget.monthlyReport.customerCount.toString(),
              style:AppTheme.titleSmall(context),
            ),
            Text(AppStrings.customer,
              style: AppTheme.bodySmall(context),
            ),
          ],),
          const SizedBox(
            height: AppDimensions.extraLarge,
          ),

          //ردیف اول دیتا
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(width: AppDimensions.extraLarge,),
              InkWell(
                onTap: ()=>ReportDialogs.payList(context, false,widget.monthlyReport.year,widget.monthlyReport.month),
                child: AmountItem(
                  title: AppStrings.totalPay,
                  amount: (widget.monthlyReport.totalPay).toDouble(),
                  large: true,
                  reduceZero: true,
                ),
              ),
              InkWell(
                onTap: ()=>ReportDialogs.payList(context, true,widget.monthlyReport.year,widget.monthlyReport.month),
                child: AmountItem(
                  title: AppStrings.totalReceive,
                  amount: (widget.monthlyReport.totalReceive).toDouble(),
                  large: true,
                  reduceZero: true,
                ),
              ),
              SizedBox(width: AppDimensions.extraLarge,),
            ],
          ),
          const SizedBox(
            height: AppDimensions.large,
          ),

          //ردیف دوم دیتا
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(width: AppDimensions.extraLarge,),
              AmountItem(
                title: AppStrings.totalSell,
                amount: (widget.monthlyReport.totalSell).toDouble(),
                large: true,
                reduceZero: true,
              ),
              AmountItem(
                title: AppStrings.benefit,
                amount: (widget.monthlyReport.benefit).toDouble(),
                large: true,
                reduceZero: true,
              ),
              SizedBox(width: AppDimensions.extraLarge,),
            ],
          ),
          const SizedBox(
            height: AppDimensions.extraLarge,
          ),

          AmountItemHorizontal(
            title: AppStrings.bankBalance,
            amount: widget.monthlyReport.bankBalance.toReduceZeroMoneyFormattedString(),
            large: true,
          ),

          //جمع کل ماه و مقایسه با ماه قبل
          Container(
            alignment: Alignment.center,
            padding: const EdgeInsets.all(AppDimensions.small),
            decoration:
                BoxDecoration(border: Border.all(color: AppColors.itemTagLight, width: 1), borderRadius: BorderRadius.circular(AppDimensions.small)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                AmountItem(
                  title: ' ',
                  amount: (widget.status).toDouble(),
                  amountSensitive: true,
                  reduceZero: true,
                  large: true,
                ),
                AmountItem(
                  title: AppStrings.monthlyLevel,
                  amount: (widget.monthlyReport.totalRemain).toDouble(),
                  amountSensitive: true,
                  reduceZero: true,
                  large: true,
                ),
              ],
            ),
          ),

          AmountItemHorizontal(
            title: 'باقیمانده تا ماه قبل',
            amount: widget.monthlyReport.previewsStatus.toReduceZeroMoneyFormattedString(),
            large: true,
          ),
        ],
      ),
    );
  }
}

class MonthlyReportSimpleListItem extends StatelessWidget {
  MonthlyReport monthlyReport;
   MonthlyReportSimpleListItem({required this.monthlyReport, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: AppDimensions.medium),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(monthlyReport.year.toString(),
            style: AppTheme.titleMedium(context),
          ),
          AmountItem(
            title: '',
            amount: (monthlyReport.totalSell).toDouble(),
            large: true,
            reduceZero: true,
          ),
          AmountItem(
            title: '',
            amount: (monthlyReport.benefit).toDouble(),
            large: true,
            reduceZero: true,
          ),
        ],
      ),
    );
  }
}


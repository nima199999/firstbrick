import 'package:flutter/material.dart';
import 'package:khesht/models/monthly_report_model.dart';
import 'package:khesht/ui/items/amount_item.dart';
import 'package:khesht/utils/colors.dart';
import 'package:khesht/utils/dimensions.dart';
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/theme.dart';

class AnnualReportListItem extends StatelessWidget {
  final int year;
  final List<MonthlyReport> reports;

  const AnnualReportListItem({
    super.key,
    required this.year,
    required this.reports,
  });

  int _sum(int Function(MonthlyReport report) value) =>
      reports.fold(0, (total, report) => total + value(report));

  @override
  Widget build(BuildContext context) {
    final yearEnd = reports.reduce((a, b) => a.month > b.month ? a : b);

    return Container(
      decoration: AppTheme.itemDecoration.copyWith(
        border: Border.all(color: AppColors.primaryColor.withOpacity(0.45)),
      ),
      margin: const EdgeInsets.symmetric(vertical: AppDimensions.large),
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.medium,
        vertical: AppDimensions.large,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            alignment: Alignment.center,
            padding: const EdgeInsets.all(AppDimensions.small),
            decoration: AppTheme.itemSmallDecoration.copyWith(
              color: AppColors.primaryColor.withOpacity(1),
            ),
            child: Text(
              'گزارش جامع سالانه $year',
              style: AppTheme.titleMedium(context)
                  .copyWith(color: AppColors.darkTextPrimary),
            ),
          ),
          const SizedBox(height: AppDimensions.large),
          _row(
            AmountItem(
              title: AppStrings.totalSell,
              amount: _sum((report) => report.totalSell).toDouble(),
              large: true,
              reduceZero: true,
            ),
            AmountItem(
              title: AppStrings.totalBuy,
              amount: _sum((report) => report.totalBuy).toDouble(),
              large: true,
              reduceZero: true,
            ),
          ),
          const SizedBox(height: AppDimensions.large),
          _row(
            AmountItem(
              title: AppStrings.totalReceive,
              amount: _sum((report) => report.totalReceive).toDouble(),
              large: true,
              reduceZero: true,
            ),
            AmountItem(
              title: AppStrings.totalPay,
              amount: _sum((report) => report.totalPay).toDouble(),
              large: true,
              reduceZero: true,
            ),
          ),
          const SizedBox(height: AppDimensions.large),
          _row(
            AmountItem(
              title: AppStrings.benefit,
              amount: _sum((report) => report.benefit).toDouble(),
              amountSensitive: true,
              large: true,
              reduceZero: true,
            ),
            AmountItem(
              title: AppStrings.totalSellAmount,
              amount: _sum((report) => report.totalSellAmount).toDouble(),
              large: true,
              reduceZero: false,
            ),
          ),
          const SizedBox(height: AppDimensions.large),
          _row(
            AmountItem(
              title: AppStrings.invoice,
              amount: _sum((report) => report.sellCount).toDouble(),
              large: true,
            ),
            const SizedBox.shrink(),
          ),
          const SizedBox(height: AppDimensions.large),
          _row(
            AmountItem(
              title: AppStrings.bankBalance,
              amount: yearEnd.bankBalance.toDouble(),
              large: true,
              reduceZero: true,
            ),
            AmountItem(
              title: AppStrings.monthlyLevel,
              amount: yearEnd.totalRemain.toDouble(),
              amountSensitive: true,
              large: true,
              reduceZero: true,
            ),
          ),
          const SizedBox(height: AppDimensions.large),
          _row(
            AmountItem(
              title: AppStrings.receivedCheques,
              amount: _sum((report) => report.totalReceiveCheque).toDouble(),
              large: true,
              reduceZero: true,
            ),
            AmountItem(
              title: AppStrings.paiedCheques,
              amount: _sum((report) => report.totalPayCheque).toDouble(),
              large: true,
              reduceZero: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(Widget first, Widget second) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [first, second],
  );
}

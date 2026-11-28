import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/main_controller.dart';
import 'package:khesht/controllers/report_controller.dart';
import 'package:khesht/ui/items/annual_report_list_item.dart';
import 'package:khesht/ui/items/amount_item.dart';
import 'package:khesht/ui/items/monthly_report_list_item.dart';
import 'package:khesht/utils/dimensions.dart';
import 'package:khesht/utils/getx_id.dart';
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/theme.dart';
import 'package:shamsi_date/shamsi_date.dart';

class MonthlyReportScreen extends StatefulWidget {
  const MonthlyReportScreen({Key? key}) : super(key: key);

  @override
  State<MonthlyReportScreen> createState() => _MonthlyReportScreenState();
}

class _MonthlyReportScreenState extends State<MonthlyReportScreen>
    with SingleTickerProviderStateMixin {
  final ReportController _reportController = Get.find();
  final today = Jalali.now();

  @override
  void initState() {
    _reportController.loadMonthlyReports();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.medium),
          child: GetBuilder<ReportController>(
            id: AppGetxId.monthlyReport,
            builder: (cont) {
              final list =
                  cont.monthlyReports
                      .where((element) => element.year <= today.year)
                      .toList()
                    ..sort(
                      (a, b) => a.year == b.year
                          ? b.month.compareTo(a.month)
                          : b.year.compareTo(a.year),
                    );
              final reportItems = <Widget>[];
              for (var index = 0; index < list.length; index++) {
                final report = list[index];
                final isLastMonthOfYear =
                    index == list.length - 1 ||
                    list[index + 1].year != report.year;
                final hasEsfand = list.any(
                  (item) => item.year == report.year && item.month == 12,
                );
                final isCompletedYear = report.year < today.year;
                final isYearEndPosition = hasEsfand
                    ? report.month == 12
                    : isLastMonthOfYear;
                if (isCompletedYear && isYearEndPosition) {
                  final yearReports = list
                      .where((item) => item.year == report.year)
                      .toList();
                  reportItems.add(
                    AnnualReportListItem(
                      year: report.year,
                      reports: yearReports,
                    ),
                  );
                }

                reportItems.add(
                  MonthlyReportListItem(
                    monthlyReport: report,
                    status: index >= list.length - 1
                        ? 0
                        : (report.year == list[index + 1].year
                              ? report.totalRemain + list[index + 1].totalRemain
                              : 0),
                  ),
                );
              }
              return ListView(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.large,
                      vertical: AppDimensions.extraLarge,
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            AmountItem(
                              title: AppStrings.yearBenefit,
                              amount: cont.yearBenefit.toDouble(),
                              reduceZero: true,
                              large: true,
                            ),
                            AmountItem(
                              title: AppStrings.yearSell,
                              amount: cont.yearSell.toDouble(),
                              reduceZero: true,
                              large: true,
                            ),
                          ],
                        ),
                        SizedBox(height: AppDimensions.large),
                        Container(
                          alignment: Alignment.center,
                          padding: EdgeInsets.all(AppDimensions.thin),
                          decoration: AppTheme.itemDecoration,
                          child: Text(
                            '${AppStrings.monthlyAvg} ${cont.currentYear}',
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            AmountItem(
                              title: AppStrings.totalSellAmount,
                              amount: cont.monthlySellAmount.toDouble(),
                              reduceZero: true,
                              large: true,
                            ),
                            AmountItem(
                              title: AppStrings.benefit,
                              amount: cont.monthlyBenefit.toDouble(),
                              reduceZero: true,
                              large: true,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  ...reportItems,
                  if ((cont.wait.value && cont.state.isNotEmpty))
                    Padding(
                      padding: EdgeInsets.all(AppDimensions.large),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            cont.state +
                                (cont.calculatePercent != null
                                    ? " ( ${(cont.calculatePercent! * 100).toFormattedString()} %)"
                                    : ''),
                          ),
                          const SizedBox(height: AppDimensions.extraLarge),
                          LinearProgressIndicator(value: cont.calculatePercent),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

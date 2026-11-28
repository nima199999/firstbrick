import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/report_controller.dart';
import 'package:khesht/models/cheque_model.dart';
import 'package:khesht/models/monthly_report_model.dart';
import 'package:khesht/models/summary_model.dart';
import 'package:khesht/ui/items/monthly_report_list_item.dart';
import 'package:khesht/utils/colors.dart';
import 'package:khesht/utils/dimensions.dart';
import 'package:khesht/utils/getx_id.dart';
import 'package:khesht/utils/jalali_date.dart';
import 'package:khesht/utils/theme.dart';
import 'package:shamsi_date/shamsi_date.dart';

import '../../utils/strings.dart';

///دیالوگ های مربوط به صفحات لیست کالا
class ReportDialogs {
  static final ReportController reportController = Get.find<ReportController>();

  static lastYearsReport(BuildContext context, int month) {
    List<MonthlyReport> list = reportController.lastYearsReports(month);
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Directionality(
            textDirection: TextDirection.rtl,
            child: Column(
              children: [
                Text(
                  AppStrings.months[month - 1],
                  style: AppTheme.titleMedium(context),
                ),
                const SizedBox(height: AppDimensions.medium),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(AppStrings.year, style: AppTheme.bodySmall(context)),
                    Text(
                      AppStrings.totalSell,
                      style: AppTheme.bodySmall(context),
                    ),
                    Text(
                      AppStrings.benefit,
                      style: AppTheme.bodySmall(context),
                    ),
                  ],
                ),
              ],
            ),
          ),
          content: Directionality(
            textDirection: TextDirection.rtl,
            child: SizedBox(
              height: AppDimensions.dialogHeight,
              width: AppDimensions.dialogWidth,
              child: ListView(
                children: List.generate(
                  list.length,
                  (index) =>
                      MonthlyReportSimpleListItem(monthlyReport: list[index]),
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text(AppStrings.ok, style: AppTheme.bodySmall(context)),
            ),
          ],
        );
      },
    );
  }

  static creditDebtsList(BuildContext context, bool debt) {
    reportController.creditDebts(debt);
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Directionality(
            textDirection: TextDirection.rtl,
            child: Column(
              children: [
                Text(
                  debt ? AppStrings.allRemainMinus : AppStrings.allRemainPlus,
                  style: AppTheme.titleMedium(context),
                ),
                const SizedBox(height: AppDimensions.medium),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(AppStrings.name, style: AppTheme.bodySmall(context)),

                    Text(AppStrings.amount, style: AppTheme.bodySmall(context)),
                  ],
                ),
              ],
            ),
          ),
          content: Directionality(
            textDirection: TextDirection.rtl,
            child: SizedBox(
              height: AppDimensions.dialogHeight,
              width: AppDimensions.dialogWidth,
              child: GetBuilder<ReportController>(
                id: AppGetxId.allCreditDebts,
                builder: (cont) {
                  return ListView(
                    children: List.generate(cont.allCreditDebts.length, (
                      index,
                    ) {
                      bool isDifferent =
                          (debt && cont.allCreditDebts[index].totalBuy != 0) ||
                          (!debt && cont.allCreditDebts[index].totalSell != 0);
                      return ListTile(
                        title: Text(
                          cont.allCreditDebts[index].person?.name ?? '',
                          style: AppTheme.titleSmall(context),
                        ),
                        subtitle: isDifferent
                            ? Text(
                                debt
                                    ? AppStrings.supplier
                                    : AppStrings.customer,
                                style: AppTheme.bodySmall(context)
                                    .copyWith(color: AppColors.errorLight),
                              )
                            : null,
                        trailing: Text(
                          cont.allCreditDebts[index].remain
                              .abs()
                              .toFormattedString(),
                          style: AppTheme.titleMedium(context),
                        ),
                      );
                    }),
                  );
                },
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text(AppStrings.ok, style: AppTheme.bodySmall(context)),
            ),
          ],
        );
      },
    );
  }

  static notDeliveredList(BuildContext context) {
    reportController.notDelivered();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Directionality(
            textDirection: TextDirection.rtl,
            child: Column(
              children: [
                Text(
                  AppStrings.notDeliveredAmount,
                  style: AppTheme.titleMedium(context),
                ),
                const SizedBox(height: AppDimensions.medium),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${AppStrings.name} / ${AppStrings.weight}',
                      style: AppTheme.bodySmall(context),
                    ),

                    Text(AppStrings.amount, style: AppTheme.bodySmall(context)),
                  ],
                ),
              ],
            ),
          ),
          content: Directionality(
            textDirection: TextDirection.rtl,
            child: SizedBox(
              height: AppDimensions.dialogHeight,
              width: AppDimensions.dialogWidth,
              child: GetBuilder<ReportController>(
                id: AppGetxId.allNotDelivered,
                builder: (cont) {
                  return ListView(
                    children: List.generate(
                      cont.allNotDelivered.length,
                      (index) => ListTile(
                        title: Text(
                          cont.allNotDelivered[index].person?.name ?? '',
                          style: AppTheme.titleSmall(context),
                        ),
                        subtitle: Text(
                          '${cont.allNotDelivered[index].notDeliveredWeight.toFormattedString()} ${AppStrings.kg}',
                          style: AppTheme.bodySmall(context),
                        ),
                        trailing: Text(
                          cont.allNotDelivered[index].notDeliveredAmount
                              .abs()
                              .toFormattedString(),
                          style: AppTheme.titleMedium(context).copyWith(
                            color:
                                cont.allNotDelivered[index].notDeliveredAmount <
                                    0
                                ? AppColors.errorLight
                                : null,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text(AppStrings.ok, style: AppTheme.bodySmall(context)),
            ),
          ],
        );
      },
    );
  }

  static chequesList(BuildContext context, bool received) {
    reportController.unPassedCheque(received);
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Directionality(
            textDirection: TextDirection.rtl,
            child: Column(
              children: [
                Text(
                  received
                      ? AppStrings.receivedCheques
                      : AppStrings.paiedCheques,
                  style: AppTheme.titleMedium(context),
                ),
                const SizedBox(height: AppDimensions.medium),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      received
                          ? '${AppStrings.name} / ${AppStrings.date}'
                          : 'ماه / ${AppStrings.year}',
                      style: AppTheme.bodySmall(context),
                    ),

                    Text(
                      received ? AppStrings.amount : AppStrings.totalPrice,
                      style: AppTheme.bodySmall(context),
                    ),
                  ],
                ),
              ],
            ),
          ),
          content: Directionality(
            textDirection: TextDirection.rtl,
            child: SizedBox(
              height: AppDimensions.dialogHeight,
              width: AppDimensions.dialogWidth,
              child: GetBuilder<ReportController>(
                id: AppGetxId.allCheques,
                builder: (cont) {
                  if (!received) {
                    final monthlyCheques = <String, List<Cheque>>{};
                    final monthLabels = <String, String>{};
                    for (final cheque in cont.allCheques) {
                      final date = Jalali.fromDateTime(cheque.date);
                      final key = '${date.year}-${date.month}';
                      monthlyCheques.putIfAbsent(key, () => []).add(cheque);
                      monthLabels[key] =
                          '${AppStrings.months[date.month - 1]} ${date.year}';
                    }
                    final monthKeys = monthlyCheques.keys.toList()
                      ..sort((a, b) {
                        final aParts = a.split('-').map(int.parse).toList();
                        final bParts = b.split('-').map(int.parse).toList();
                        return aParts[0] == bParts[0]
                            ? bParts[1].compareTo(aParts[1])
                            : bParts[0].compareTo(aParts[0]);
                      });

                    return ListView(
                      children: monthKeys.map((key) {
                        final cheques = monthlyCheques[key]!;
                        final monthlyTotal = cheques.fold<int>(
                          0,
                          (total, cheque) => total + cheque.amount.abs(),
                        );
                        return ExpansionTile(
                          tilePadding: EdgeInsets.zero,
                          title: Text(
                            monthLabels[key]!,
                            style: AppTheme.titleSmall(context),
                          ),
                          subtitle: Text(
                            '${cheques.length} فقره',
                            style: AppTheme.bodySmall(context),
                          ),
                          trailing: Text(
                            monthlyTotal.toFormattedString(),
                            style: AppTheme.titleMedium(context),
                          ),
                          children: cheques
                              .map(
                                (cheque) => ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: AppDimensions.medium,
                                  ),
                                  title: Text(
                                    cheque.pays.first.person?.name ?? '',
                                    style: AppTheme.titleSmall(context),
                                  ),
                                  subtitle: Text(
                                    AppDate.shortDate(cheque.date),
                                    style: AppTheme.bodySmall(context),
                                  ),
                                  trailing: Text(
                                    cheque.amount.abs().toFormattedString(),
                                    style: AppTheme.bodySmall(context),
                                  ),
                                ),
                              )
                              .toList(),
                        );
                      }).toList(),
                    );
                  }

                  return ListView(
                    children: List.generate(
                      cont.allCheques.length,
                      (index) {
                        final cheque = cont.allCheques[index];
                        final pay = cheque.pays.isNotEmpty
                            ? cheque.pays.first
                            : null;
                        final payPerson = pay?.person?.name.trim();
                        final relatedPerson =
                            payPerson != null && payPerson.isNotEmpty
                            ? payPerson
                            : cheque.owner.trim();
                        final registrationDate =
                            pay?.date ?? cheque.createdAt ?? cheque.date;

                        return ListTile(
                          title: Text(
                            relatedPerson.isEmpty
                                ? 'شخص نامشخص'
                                : relatedPerson,
                            style: AppTheme.titleSmall(context),
                          ),
                          subtitle: Text(
                            'تاریخ ثبت: ${AppDate.shortDate(registrationDate)}',
                            style: AppTheme.bodySmall(context),
                          ),
                          trailing: Text(
                            cheque.amount.abs().toFormattedString(),
                            style: AppTheme.titleMedium(context),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text(AppStrings.ok, style: AppTheme.bodySmall(context)),
            ),
          ],
        );
      },
    );
  }

  static payList(BuildContext context, bool received, int year, int month) {
    reportController.pays(received, year, month);
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Directionality(
            textDirection: TextDirection.rtl,
            child: Column(
              children: [
                Text(
                  received ? AppStrings.receives : AppStrings.pays,
                  style: AppTheme.titleMedium(context),
                ),
                const SizedBox(height: AppDimensions.medium),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${AppStrings.name} / ${AppStrings.date}',
                      style: AppTheme.bodySmall(context),
                    ),

                    Text(AppStrings.amount, style: AppTheme.bodySmall(context)),
                  ],
                ),
              ],
            ),
          ),
          content: Directionality(
            textDirection: TextDirection.rtl,
            child: SizedBox(
              height: AppDimensions.dialogHeight,
              width: AppDimensions.dialogWidth,
              child: GetBuilder<ReportController>(
                id: AppGetxId.allPay,
                builder: (cont) {
                  return ListView(
                    children: List.generate(
                      cont.allPays.length,
                      (index) => ListTile(
                        title: Text(
                          cont.allPays[index].person?.name ?? '',
                          style: AppTheme.titleSmall(context),
                        ),
                        subtitle: Text(
                          AppDate.shortDate(cont.allPays[index].date),
                          style: AppTheme.bodySmall(context),
                        ),
                        trailing: Text(
                          cont.allPays[index].amount.abs().toFormattedString(),
                          style: AppTheme.titleMedium(context),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text(AppStrings.ok, style: AppTheme.bodySmall(context)),
            ),
          ],
        );
      },
    );
  }
}

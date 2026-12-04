import 'dart:async';
import 'dart:convert';

import 'package:khesht/utils/platform_io.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/main_controller.dart';
import 'package:khesht/controllers/pay_controller.dart';
import 'package:khesht/controllers/person_controller.dart';
import 'package:khesht/controllers/report_controller.dart';
import 'package:khesht/controllers/supplier_controller.dart';
import 'package:khesht/models/cheque_model.dart';
import 'package:khesht/models/person_model.dart';
import 'package:khesht/models/person_role_model.dart';
import 'package:khesht/screens/report/report_dashboard_screen.dart';
import 'package:khesht/ui/dialogs/pay_dialogs.dart';
import 'package:khesht/ui/items/cheque_list_item.dart';
import 'package:khesht/utils/colors.dart';
import 'package:khesht/utils/constants.dart';
import 'package:khesht/utils/dimensions.dart';
import 'package:khesht/utils/getx_id.dart';
import 'package:khesht/utils/jalali_date.dart';
import 'package:khesht/utils/responsive.dart';
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/theme.dart';
import 'package:khesht/utils/platform_io.dart';
import 'package:shamsi_date/shamsi_date.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({Key? key}) : super(key: key);

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen>
    with SingleTickerProviderStateMixin {
  final ReportController _reportController = Get.find();
  final MainController _mainController = Get.find();
  final PayController _payController = Get.find();
  final PersonController _personController = Get.find();
  final SupplierController _supplierController = Get.find();
  String? _expandedIssuedChequeMonthKey;
  String? _expandedReceivedChequeMonthKey;
  static const double _reportAmountColumnWidth = 104;
  static const List<_ReportSection> _defaultReportSectionOrder = [
    _ReportSection.customers,
    _ReportSection.receivedCheques,
    _ReportSection.total,
    _ReportSection.suppliers,
    _ReportSection.notDelivered,
    _ReportSection.issuedCheques,
    _ReportSection.dashboard,
  ];
  final List<_ReportSection> _reportSectionOrder = [
    ..._defaultReportSectionOrder,
  ];

  @override
  void initState() {
    super.initState();
    unawaited(_loadReportSectionOrder());
    _reportController.refreshReportSummary();
    _reportController.unPassedCheque(false);
    _reportController.unPassedCheque(true);
  }

  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: const TextScaler.linear(0.9),
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFF1F4FC),
        body: Directionality(
          textDirection: TextDirection.rtl,
          child: GetBuilder<ReportController>(
              id: AppGetxId.report,
              builder: (cont) {
                return Obx(
                  () => _reportController.waitReport.value
                      ? SizedBox(
                          height: AppResponsive.screenHeight(context),
                          child: const Center(
                            child: CircularProgressIndicator(),
                          ),
                        )
                      : SizedBox(
                          height: AppResponsive.screenHeight(context),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _reportHeader(context),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppDimensions.medium,
                                  ),
                                  child: ReorderableListView.builder(
                                    padding: const EdgeInsets.only(
                                      bottom: AppDimensions.bottomList,
                                    ),
                                    buildDefaultDragHandles: false,
                                    itemCount: _reportSectionOrder.length,
                                    onReorder: _reorderReportSections,
                                    itemBuilder: (context, index) {
                                      final section = _reportSectionOrder[index];
                                      return ReorderableDelayedDragStartListener(
                                        key: ValueKey(section),
                                        index: index,
                                        child: _reportSectionWidget(cont, section),
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                );
              },
            ),
        ),
      ),
    );
  }

  Widget _reportHeader(BuildContext context) {
    final today = DateTime.now();
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.medium,
        AppDimensions.small,
        AppDimensions.medium,
        AppDimensions.small,
      ),
      child: Row(
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Tooltip(
                message: 'به‌روزرسانی گزارش',
                child: GestureDetector(
                  onTap: _reportController.refreshBankBalance,
                  child: Container(
                    width: 48,
                    height: 48,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFF315DA9),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.bar_chart_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppDimensions.small),
              Text(
                'گزارش',
                style: AppTheme.titleLarge(context).copyWith(
                  color: const Color(0xFF111A2F),
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFE0E8FB),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  AppDate.shortDate(today),
                  style: AppTheme.titleMedium(context).copyWith(
                    color: const Color(0xFF111A2F),
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: 10),
                const Icon(
                  Icons.calendar_month_rounded,
                  color: Color(0xFF102B66),
                  size: 23,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _reportSectionWidget(ReportController cont, _ReportSection section) {
    switch (section) {
      case _ReportSection.bank:
        return const SizedBox.shrink();
      case _ReportSection.customers:
        return _expandableReportBox(
          title: '${AppStrings.customers} (${cont.reportCustomerCount} نفر)',
          amount: cont.sumCredits.toReduceZeroMoneyFormattedString(),
          debt: false,
          icon: _reportIcon(Icons.people_outline_rounded),
          onExpand: () => _reportController.creditDebts(false),
          child: _creditDebtsContent(false),
        );
      case _ReportSection.receivedCheques:
        return _expandableReportBox(
          title:
              '${AppStrings.receivedCheques}    (${cont.totalSummary.receiveChequeCount} فقره)',
          amount: cont.totalSummary.totalReceiveCheque
              .abs()
              .toReduceZeroMoneyFormattedString(),
          debt: false,
          icon: _reportIcon(Icons.edit_note_rounded),
          onExpand: () => _reportController.unPassedCheque(true),
          child: _chequesContent(true),
        );
      case _ReportSection.total:
        return Obx(() {
          // Read the version so the total card is rebuilt after the bank SMS
          // refresh, even when the surrounding GetBuilder was already built.
          _reportController.reportTotalsVersion.value;
          return _totalReportBox(cont);
        });
      case _ReportSection.suppliers:
        return _expandableReportBox(
          title: '${AppStrings.suppliers} (${cont.reportSupplierCount} نفر)',
          amount: cont.sumDebts.toReduceZeroMoneyFormattedString(),
          debt: true,
          icon: _reportIcon(Icons.handshake_outlined),
          onExpand: () => _reportController.creditDebts(true),
          child: _creditDebtsContent(true),
        );
      case _ReportSection.notDelivered:
        return _expandableReportBox(
          title:
              '${AppStrings.notDeliveredAmount} (${cont.reportNotDeliveredCount} مورد)',
          amount: cont.totalSummary.notDeliveredAmount
              .abs()
              .toReduceZeroMoneyFormattedString(),
          debt: true,
          icon: _reportIcon(Icons.local_shipping_outlined),
          onExpand: () => _reportController.notDelivered(),
          child: _notDeliveredContent(),
        );
      case _ReportSection.issuedCheques:
        return _expandableReportBox(
          title:
              '${AppStrings.paiedCheques}    (${cont.totalSummary.payChequeCount} فقره)',
          amount: cont.totalSummary.totalPayCheque
              .abs()
              .toReduceZeroMoneyFormattedString(),
          debt: true,
          icon: _reportIcon(Icons.edit_note_rounded),
          onExpand: () => _reportController.unPassedCheque(false),
          child: _chequesContent(false),
        );
      case _ReportSection.dashboard:
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: AppDimensions.small),
          child: Center(
            child: FloatingActionButton.small(
              heroTag: 'report-dashboard',
              tooltip: 'نمایش داشبورد گزارش',
              onPressed: _showReportDashboard,
              child: const Icon(Icons.dashboard_customize_outlined),
            ),
          ),
        );
    }
  }

  void _reorderReportSections(int oldIndex, int newIndex) {
    if (newIndex > oldIndex) newIndex -= 1;
    setState(() {
      final section = _reportSectionOrder.removeAt(oldIndex);
      _reportSectionOrder.insert(newIndex, section);
    });
    unawaited(_saveReportSectionOrder());
  }

  void _showReportDashboard() {
    Get.to(() => const ReportDashboardScreen());
  }

  Future<File> _reportSectionOrderFile() async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/report_section_order.json');
  }

  Future<void> _loadReportSectionOrder() async {
    try {
      final file = await _reportSectionOrderFile();
      if (!await file.exists()) return;
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! List) return;

      final stored = <_ReportSection>[];
      for (final value in decoded) {
        if (value is! String) continue;
        for (final section in _ReportSection.values) {
          if (section != _ReportSection.bank &&
              section.name == value &&
              !stored.contains(section)) {
            stored.add(section);
            break;
          }
        }
      }
      for (final section in _ReportSection.values) {
        if (section != _ReportSection.bank && !stored.contains(section)) {
          stored.add(section);
        }
      }
      if (!mounted) return;
      setState(() {
        _reportSectionOrder
          ..clear()
          ..addAll(stored);
      });
    } catch (_) {}
  }

  Future<void> _saveReportSectionOrder() async {
    try {
      final file = await _reportSectionOrderFile();
      await file.writeAsString(
        jsonEncode(_reportSectionOrder.map((section) => section.name).toList()),
      );
    } catch (_) {}
  }

  Widget _totalReportBox(ReportController cont) {
    final resultText =
        cont.reportTotalRemain.toReduceZeroMoneyFormattedString();
    // در گزارش، ماندهٔ بدهکار از تفاضل بدهی‌ها و بستانکاری‌ها به‌دست می‌آید؛
    // مقدار مثبت در اینجا یعنی وضعیت منفی برای نمایش کاربر.
    final resultIsNegative = cont.reportTotalRemain > 0;
    return Container(
      decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFEAF2FF), Color(0xFFC9DAF4)],
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
          ),
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: const Color(0x4D3A5D91),
              blurRadius: 22,
              spreadRadius: 1,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        margin: const EdgeInsets.symmetric(vertical: AppDimensions.large),
        padding: const EdgeInsets.all(14),
      child: Row(
        textDirection: TextDirection.ltr,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
            SizedBox(
              width: 112,
              child: Row(
                children: [
                  SizedBox(width: 54, child: _warehouseResultToggle(cont)),
                  const SizedBox(width: 4),
                  SizedBox(width: 54, child: _bankResultStat(cont)),
                ],
              ),
            ),
            _resultDivider(),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _resultFlow(
                    cont.reportTotalCredits.toReduceZeroMoneyFormattedString(),
                    Icons.arrow_downward_rounded,
                    const Color(0xFFD9F0DF),
                    const Color(0xFF4E9B70),
                  ),
                  const SizedBox(height: 12),
                  _resultFlow(
                    cont.reportTotalDebts.toReduceZeroMoneyFormattedString(),
                    Icons.arrow_upward_rounded,
                    const Color(0xFFF0D5DE),
                    const Color(0xFFB65A72),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            _resultDivider(),
            const SizedBox(width: 12),
            GestureDetector(
              onTap: () => _showResultAnalysis(cont.reportTotalRemain),
              child: SizedBox(
                width: 106,
                height: 82,
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF356DB9), Color(0xFF1E4D95)],
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x333A5D91),
                        blurRadius: 10,
                        offset: Offset(0, 5),
                      ),
                    ],
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      resultText,
                      style: AppTheme.titleLarge(context).copyWith(
                        color: resultIsNegative
                            ? const Color(0xFFFF9B9B)
                            : const Color(0xFF8EE7AA),
                        fontSize: 21,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _showResultAnalysis(int amount) {
    // reportTotalRemain is calculated as debts - credits, while the result
    // card describes the account from the opposite (net-result) perspective.
    final analyzedAmount = -amount;
    final status = analyzedAmount > 0
        ? 'بستانکار'
        : analyzedAmount < 0
        ? 'بدهکار'
        : 'تسویه';
    final amountColor = analyzedAmount < 0
        ? const Color(0xFFD32F2F)
        : analyzedAmount > 0
        ? const Color(0xFF2E8B57)
        : const Color(0xFF667085);
    Get.dialog<void>(
      Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          scrollable: true,
          title: const Text('نتیجه تحلیل'),
          content: Text.rich(
            TextSpan(
              children: [
                const TextSpan(
                  text:
                      'نتیجه آنالیز حساب شما با توجه به بدهکاران و بستانکاران شما تا این لحظه مبلغ ',
                ),
                TextSpan(
                  text: analyzedAmount.abs().toFormattedString(),
                  style: TextStyle(
                    color: amountColor,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                TextSpan(text: ' ریال $status می‌باشد.'),
              ],
            ),
            textAlign: TextAlign.right,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(),
              child: const Text('باشه'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _resultFlow(
    String amount,
    IconData icon,
    Color badgeColor,
    Color iconColor,
  ) {
    return Row(
      textDirection: TextDirection.ltr,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              amount,
              style: AppTheme.titleMedium(context).copyWith(
                color: const Color(0xFF213557),
                fontSize: 17,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        _arrowBadge(icon, badgeColor, iconColor: iconColor),
      ],
    );
  }

  Widget _resultDivider() {
    return Container(
      width: 1,
      height: 78,
      color: const Color(0x5C5B79A6),
    );
  }

  Widget _reportIcon(IconData icon) {
    return Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFFE6EEFF),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Icon(icon, color: const Color(0xFF102B66), size: 27),
    );
  }

  Widget _summaryAmount(String amount) {
    return Container(
      width: 104,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFF0F4FF), Color(0xFFDCE7FF)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(17),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          amount == '0' ? '-' : amount,
          style: AppTheme.titleLarge(context).copyWith(
            color: const Color(0xFF101C37),
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }

  Widget _arrowBadge(
    IconData icon,
    Color color, {
    Color iconColor = const Color(0xFF0E3C8B),
  }) {
    return Container(
      width: 32,
      height: 32,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, color: iconColor, size: 22),
    );
  }

  _boxH({
    String title = '',
    String amount = '',
    bool? debt,
    Widget? icon,
    bool wait = false,
    Function()? onTap,
  }) {
    final box = Container(
      width: AppResponsive.screenWidth(context),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
      margin: const EdgeInsets.symmetric(vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A5570B5),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        textDirection: TextDirection.ltr,
        children: [
          _summaryAmount(amount),
          Expanded(
            child: _fitReportTitle(
              title,
              AppTheme.titleMedium(context)
                  .copyWith(fontWeight: FontWeight.w800)
                  .copyWith(color: amount == '0' ? AppColors.itemLight : null),
            ),
          ),
          if (wait)
            const SizedBox(
              width: AppDimensions.medium,
              height: AppDimensions.medium,
              child: CircularProgressIndicator(),
            ),
          if (icon != null) icon,
        ],
      ),
    );
    return onTap == null ? box : InkWell(onTap: onTap, child: box);
  }

  Widget _expandableReportBox({
    required String title,
    required String amount,
    required bool debt,
    Widget? icon,
    required Future<void> Function() onExpand,
    required Widget child,
    String? calculation,
    Widget? amountWidget,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A5570B5),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        showTrailingIcon: false,
        trailing: _expandableTrailingIcon(icon),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide.none,
        ),
        collapsedShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide.none,
        ),
        backgroundColor: Colors.white,
        collapsedBackgroundColor: Colors.white,
        childrenPadding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.medium,
        ),
        title: Row(
          textDirection: TextDirection.ltr,
          children: [
            amountWidget ?? _summaryAmount(amount),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _fitReportTitle(
                    title,
                    AppTheme.titleLarge(context).copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  if (calculation != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Text(
                        calculation,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.bodySmall(
                          context,
                        ).copyWith(color: AppColors.itemTagLight, fontSize: 9),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        onExpansionChanged: (expanded) {
          if (expanded) onExpand();
        },
        children: [child],
      ),
    );
  }

  Widget _expandableTrailingIcon(Widget? icon) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        icon ?? const SizedBox(width: 44, height: 44),
        const SizedBox(height: 2),
        const Icon(
          Icons.expand_more_rounded,
          color: Color(0xFF4E6388),
          size: 22,
        ),
      ],
    );
  }

  Widget _creditDebtsContent(bool debt) => GetBuilder<ReportController>(
    id: AppGetxId.allCreditDebts,
    builder: (cont) => Column(
      children: [
        ...cont.allCreditDebts.map((summary) {
          final person = summary.person;
          final amount = debt
              ? -cont.reportRemainFor(summary)
              : cont.reportRemainFor(summary);
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: person == null
                ? null
                : () => _openPersonProfile(person, supplier: debt),
            onDoubleTap: person == null
                ? null
                : () => _openPersonProfile(person, supplier: debt),
            child: Card(
              margin: const EdgeInsets.symmetric(vertical: 4),
              elevation: 1,
              shadowColor: const Color(0x263A5D91),
              color: Colors.white,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: ListTile(
                dense: true,
                visualDensity: const VisualDensity(vertical: -2),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                minVerticalPadding: 0,
                title: _fitReportTitle(
                  person?.name ?? '',
                  AppTheme.titleMedium(context).copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                subtitle: !debt && summary.lastSell != null
                    ? Text(
                        'تاریخ آخرین فروش: ${AppDate.shortDate(summary.lastSell)}',
                        style: AppTheme.bodySmall(context).copyWith(
                          color: const Color(0xFF7B8495),
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                        ),
                      )
                    : null,
                trailing: _reportAmount(amount, prominent: true),
              ),
            ),
          );
        }),
      ],
    ),
  );

  Widget _warehouseResultToggle(ReportController cont) {
    final included = cont.includeWarehousePurchaseInCredits;
    return Tooltip(
      message: included
          ? 'ارزش انبار از مانده حذف شود'
          : 'ارزش انبار به مانده مثبت اضافه شود',
      child: InkWell(
        borderRadius: BorderRadius.circular(AppDimensions.medium),
        onTap: () {
          cont.setIncludeWarehousePurchaseInCredits(!included);
          Get.snackbar(
            'موجودی انبار',
            included
                ? 'موجودی انبار از محاسبات کم شد: '
                    '${cont.warehousePurchaseValue.toFormattedString()} ریال'
                : 'موجودی انبار به محاسبات اضافه شد: '
                    '${cont.warehousePurchaseValue.toFormattedString()} ریال',
            snackPosition: SnackPosition.BOTTOM,
          );
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(17),
                ),
                child: Icon(
                  Icons.home_outlined,
                  size: 34,
                  color: included
                      ? AppColors.saveLight
                      : const Color(0xFF5A6C88),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _warehousePurchaseDisplayValue(cont.warehousePurchaseValue),
                style: AppTheme.bodySmall(context).copyWith(
                  color: const Color(0xFF213557),
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bankResultStat(ReportController cont) {
    final included = cont.includeBankBalanceInCredits;
    return Tooltip(
      message: included
          ? 'موجودی بانک از نتیجه حذف شود'
          : 'موجودی بانک به نتیجه اضافه شود',
      child: InkWell(
        borderRadius: BorderRadius.circular(AppDimensions.medium),
        onTap: () {
          cont.setIncludeBankBalanceInCredits(!included);
          Get.snackbar(
            'موجودی بانک',
            included ? 'موجودی بانک خاموش شد.' : 'موجودی بانک روشن شد.',
            snackPosition: SnackPosition.BOTTOM,
          );
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.34),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(
                  Icons.account_balance_outlined,
                  size: 27,
                  color: included
                      ? AppColors.saveLight
                      : const Color(0xFF5A6C88),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                cont.effectiveBankBalance.toReduceZeroMoneyFormattedString(),
                style: AppTheme.bodySmall(context).copyWith(
                  color: const Color(0xFF213557),
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _warehousePurchaseDisplayValue(int value) {
    return (value / 10000000).round().toFormattedString();
  }

  Widget _chequesContent(bool received) => GetBuilder<ReportController>(
    id: AppGetxId.allCheques,
    builder: (cont) {
      final cheques = received
          ? cont.allReceivedCheques
          : cont.allIssuedCheques;
      final counterpartCheques = received
          ? cont.allIssuedCheques
          : cont.allReceivedCheques;
      final groups = _groupChequesByMonth(cheques);
      final counterpartGroups = {
        for (final group in _groupChequesByMonth(counterpartCheques))
          group.key: group.cheques,
      };
      final widgets = <Widget>[];
      for (final group in groups) {
        final isExpanded = received
            ? _expandedReceivedChequeMonthKey == group.key
            : _expandedIssuedChequeMonthKey == group.key;
        widgets.add(
          _chequeMonthCard(
            context,
            group,
            isExpanded,
            received: received,
            counterpartCheques: counterpartGroups[group.key] ?? const [],
            onTap: () {
              setState(() {
                if (received) {
                  _expandedReceivedChequeMonthKey = isExpanded
                      ? null
                      : group.key;
                } else {
                  _expandedIssuedChequeMonthKey = isExpanded ? null : group.key;
                }
              });
            },
          ),
        );
        widgets.add(
          AnimatedSize(
            duration: const Duration(milliseconds: 420),
            curve: Curves.easeInOutCubic,
            alignment: Alignment.topCenter,
            child: Column(
              children: isExpanded
                  ? group.cheques
                      .map(
                        (cheque) => _reportChequeItem(
                          context,
                          cheque,
                          received: received,
                        ),
                      )
                      .toList()
                  : const <Widget>[],
            ),
          ),
        );
      }
      return Column(children: widgets);
    },
  );

  List<_ReportChequeMonthGroup> _groupChequesByMonth(List<Cheque> cheques) {
    final grouped = <String, _ReportChequeMonthGroup>{};
    for (final cheque in cheques) {
      final jalaliDate = Jalali.fromDateTime(cheque.dueDate);
      final key = '${jalaliDate.year}-${jalaliDate.month}';
      grouped.putIfAbsent(
        key,
        () => _ReportChequeMonthGroup(
          key: key,
          year: jalaliDate.year,
          month: jalaliDate.month,
        ),
      );
      grouped[key]!.cheques.add(cheque);
    }

    final result = grouped.values.toList()
      ..sort((a, b) {
        final yearComparison = a.year.compareTo(b.year);
        return yearComparison == 0
            ? a.month.compareTo(b.month)
            : yearComparison;
      });
    for (final group in result) {
      group.cheques.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    }
    return result;
  }

  Widget _chequeMonthCard(
    BuildContext context,
    _ReportChequeMonthGroup group,
    bool isExpanded, {
    required bool received,
    required List<Cheque> counterpartCheques,
    required VoidCallback onTap,
  }) {
    final primaryAmount = group.cheques.fold<int>(
      0,
      (total, cheque) => total + cheque.amount.abs(),
    );
    final counterpartAmount = counterpartCheques.fold<int>(
      0,
      (total, cheque) => total + cheque.amount.abs(),
    );
    final receivedAmount = received ? primaryAmount : counterpartAmount;
    final issuedAmount = received ? counterpartAmount : primaryAmount;
    final receivedAmountStyle = received
        ? AppTheme.titleMedium(context)
              .copyWith(color: AppColors.saveLight, fontWeight: FontWeight.bold)
        : AppTheme.bodySmall(context).copyWith(
            color: AppColors.saveLight,
            fontSize: (AppTheme.bodySmall(context).fontSize ?? 10) * 0.8,
            fontWeight: FontWeight.w700,
          );
    final issuedAmountStyle = received
        ? AppTheme.bodySmall(
            context,
          ).copyWith(color: AppColors.errorLight, fontWeight: FontWeight.w700)
        : AppTheme.titleMedium(context).copyWith(
            color: AppColors.errorLight,
            fontSize: (AppTheme.titleMedium(context).fontSize ?? 14) * 1.05,
            fontWeight: FontWeight.bold,
          );

    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: AppDimensions.large,
        vertical: AppDimensions.small,
      ),
      elevation: 6,
      shadowColor: Theme.of(context).colorScheme.primary.withOpacity(0.24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.medium),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.medium,
            vertical: 28,
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary
                      .withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.calendar_month_rounded,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(width: AppDimensions.medium),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${AppStrings.months[group.month - 1]} ${group.year}',
                      style: AppTheme.titleMedium(context).copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: AppDimensions.small),
                    Text(
                      '${group.cheques.length} فقره چک',
                      style: AppTheme.bodySmall(context).copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'دریافتی: ${receivedAmount.toReduceZeroMoneyFormattedString()}',
                    style: receivedAmountStyle,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'پرداختی: ${issuedAmount.toReduceZeroMoneyFormattedString()}',
                    style: issuedAmountStyle,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _reportChequeItem(
    BuildContext context,
    Cheque cheque, {
    required bool received,
  }) {
    return ChequeListItem(
      cheque: cheque,
      onClick: () {
        PayDialogs.showCheque(context, cheque).then((value) {
          if (value != null) {
            _payController.setCheque(value);
            _payController.loadCheques();
            _reportController.unPassedCheque(received);
          }
        });
      },
    );
  }

  Widget _notDeliveredContent() => Obx(
    () => _reportController.waitNotDelivered.value
        ? const Padding(
            padding: EdgeInsets.all(AppDimensions.medium),
            child: Center(child: CircularProgressIndicator()),
          )
        : GetBuilder<ReportController>(
            id: AppGetxId.allNotDelivered,
            builder: (cont) => Column(
              children: cont.allNotDelivered.map((item) {
                final person = item.person;
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onDoubleTap: person == null
                      ? null
                      : () => _openPersonProfile(person),
                  child: Card(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    elevation: 1,
                    shadowColor: const Color(0x263A5D91),
                    color: Colors.white,
                    clipBehavior: Clip.antiAlias,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: ListTile(
                      dense: true,
                      visualDensity: const VisualDensity(vertical: -2),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      minVerticalPadding: 0,
                      title: _fitReportTitle(
                        person?.name ?? '',
                        AppTheme.titleMedium(context).copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      subtitle: Text(
                        '${item.notDeliveredWeight.toFormattedString()} ${AppStrings.kg}',
                        style: AppTheme.bodySmall(context).copyWith(
                          color: const Color(0xFF7B8495),
                          fontSize: 9,
                        ),
                      ),
                      trailing: _reportAmount(
                        item.notDeliveredAmount,
                        prominent: true,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
  );

  Widget _reportAmount(int amount, {bool prominent = false}) {
    final valueStyle =
        (prominent
                ? AppTheme.titleLarge(context)
                : AppTheme.titleSmall(context))
            .copyWith(fontWeight: prominent ? FontWeight.w900 : null);
    final value = amount.abs().toReduceZeroMoneyFormattedString();
    if (amount >= 0) {
      return _reportAmountColumn(Text(value, style: valueStyle));
    }

    return _reportAmountColumn(
      Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '-',
              style: valueStyle.copyWith(color: AppColors.errorLight),
            ),
            TextSpan(text: value, style: valueStyle),
          ],
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _reportAmountColumn(Widget child) {
    return SizedBox(
      width: _reportAmountColumnWidth,
      child: Padding(
        padding: const EdgeInsets.only(left: AppDimensions.medium),
        child: Align(
          alignment: Alignment.centerLeft,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: child,
          ),
        ),
      ),
    );
  }

  Widget _fitReportTitle(String title, TextStyle style) {
    return Align(
      alignment: Alignment.centerRight,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerRight,
        child: Text(
          title,
          maxLines: 1,
          softWrap: false,
          style: style,
        ),
      ),
    );
  }

  Future<void> _openPersonProfile(
    Person person, {
    bool supplier = false,
  }) async {
    if (supplier) {
      await _supplierController.selectSupplier(person);
      _mainController.to(ScreenNames.supplier);
      return;
    }

    await _personController.selectPerson(
      person: person,
      personRole: PersonRole(role: PersonRole.customer),
    );
    _mainController.to(ScreenNames.customer);
  }
}

class _ReportChequeMonthGroup {
  final String key;
  final int year;
  final int month;
  final List<Cheque> cheques = [];

  _ReportChequeMonthGroup({
    required this.key,
    required this.year,
    required this.month,
  });
}

enum _ReportSection {
  bank,
  customers,
  receivedCheques,
  total,
  suppliers,
  notDelivered,
  issuedCheques,
  dashboard,
}

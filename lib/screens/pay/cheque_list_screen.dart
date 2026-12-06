import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/main_controller.dart';
import 'package:khesht/controllers/pay_controller.dart';
import 'package:khesht/controllers/ware_controller.dart';
import 'package:khesht/models/cheque_model.dart';
import 'package:khesht/models/factory_model.dart';
import 'package:khesht/models/pay_model.dart';
import 'package:khesht/models/person_model.dart';
import 'package:khesht/services/cheque_drawer.dart';
import 'package:khesht/ui/dialogs/customer_dialogs.dart';
import 'package:khesht/ui/dialogs/pay_dialogs.dart';
import 'package:khesht/ui/dialogs/ware_dialogs.dart';
import 'package:khesht/ui/items/amount_item.dart';
import 'package:khesht/ui/items/amount_item_horizontal.dart';
import 'package:khesht/ui/items/cheque_list_item.dart';
import 'package:khesht/utils/colors.dart';
import 'package:khesht/utils/constants.dart';
import 'package:khesht/utils/dimensions.dart';
import 'package:khesht/utils/getx_id.dart';
import 'package:khesht/utils/jalali_date.dart';
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/theme.dart';
import 'package:shamsi_date/shamsi_date.dart';


class ChequeListScreen extends StatefulWidget {
  const ChequeListScreen({Key? key}) : super(key: key);

  @override
  _ChequeListScreenState createState() => _ChequeListScreenState();
}
class _ChequeListScreenState extends State<ChequeListScreen>
    with TickerProviderStateMixin {
  final _payController = Get.find<PayController>();
  final _mainController = Get.find<MainController>();
  final ScrollController _scrollController = ScrollController();
  bool _showPreviousCheques = false;
  String? _expandedCurrentMonthKey;
  String? _expandedHistoryMonthKey;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _togglePreviousCheques() {
    final shouldScrollToTop = _showPreviousCheques;
    setState(() {
      _showPreviousCheques = !_showPreviousCheques;
      if (!_showPreviousCheques) {
        _expandedHistoryMonthKey = null;
      }
    });
    if (shouldScrollToTop) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            0,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        }
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _payController.loadCheques();
  }

  @override
  Widget build(BuildContext context) {
    return  GetBuilder<PayController>(
      id: AppGetxId.chequeList,
      builder: (cont) {
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        bool isPreviousCheque(Cheque cheque) {
          if (AppDate.tryJalali(cheque.dueDate) == null) return false;
          final dueDate = DateTime(
            cheque.dueDate.year,
            cheque.dueDate.month,
            cheque.dueDate.day,
          );
          return !dueDate.isAfter(today) &&
              cheque.status != Cheque.wait &&
              cheque.status != Cheque.emptyAccount;
        }
        final currentCheques = cont.filteredCheques
            .where((cheque) => !isPreviousCheque(cheque))
            .toList();
        final visibleChequeIds = currentCheques
            .map((cheque) => cheque.uuid)
            .toSet();
        final previousCheques = cont.cheques
            .where(
              (cheque) =>
                  !visibleChequeIds.contains(cheque.uuid) &&
                  isPreviousCheque(cheque),
            )
            .toList()
          ..sort((a, b) => a.date.compareTo(b.date));
        final currentMonthGroups = _groupChequesByMonth(currentCheques);
        final historyMonthGroups = _groupChequesByMonth(previousCheques);
        return Stack(
          children: [
            Column(
              children: [
                if (_showPreviousCheques)
                  _previousChequesSummary(context, previousCheques),
                Expanded(
                  child: ListView(
                    controller: _scrollController,
                    children: [
                      if (!_showPreviousCheques) ...[
                        Container(
                          margin: const EdgeInsets.symmetric(
                            horizontal: AppDimensions.large,
                            vertical: AppDimensions.extraLarge,
                          ),
                          padding: const EdgeInsets.all(AppDimensions.medium),
                          decoration:
                              AppTheme.invoiceIconBoxDecoration.copyWith(
                            border: Border.all(
                              color: AppColors.itemLight,
                              width: 0.5,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    AppDate.longDate(DateTime.now()),
                                    style: AppTheme.titleMedium(context),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppDimensions.large),
                              AmountItemHorizontal(
                                title: AppStrings.receives,
                                amount:
                                    "${cont.receivedChequesAmount().toRoundedMoneyFormattedString()} (${cont.receivedChequesCount} فقره)",
                              ),
                              const SizedBox(height: AppDimensions.large),
                              AmountItemHorizontal(
                                title: AppStrings.pays,
                                amount:
                                    "${cont.payedChequesAmount().toRoundedMoneyFormattedString()} (${cont.payedChequesCount} فقره)",
                              ),
                            ],
                          ),
                        ),
                        ..._currentChequeMonthWidgets(
                          context,
                          currentMonthGroups,
                        ),
                        Center(
                          child: IconButton(
                            tooltip: 'سوابق چک‌ها',
                            onPressed: previousCheques.isEmpty
                                ? null
                                : _togglePreviousCheques,
                            icon: const Icon(Icons.keyboard_arrow_down),
                          ),
                        ),
                      ],
                      if (_showPreviousCheques)
                        ..._historyMonthWidgets(context, historyMonthGroups),
                    ],
                  ),
                ),
              ],
            ),
            if (_showPreviousCheques)
              Positioned(
                left: AppDimensions.large,
                bottom: AppDimensions.large,
                child: Material(
                  color: Theme.of(context).colorScheme.primary,
                  shape: const CircleBorder(),
                  elevation: 4,
                  child: IconButton(
                    tooltip: 'بازگشت به ابتدای چک‌ها',
                    color: Theme.of(context).colorScheme.onPrimary,
                    onPressed: _togglePreviousCheques,
                    icon: const Icon(Icons.keyboard_arrow_up),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  List<_ChequeMonthGroup> _groupChequesByMonth(List<Cheque> cheques) {
    final grouped = <String, _ChequeMonthGroup>{};
    for (final cheque in cheques) {
      final jalaliDate = AppDate.tryJalali(cheque.dueDate);
      final key = jalaliDate == null
          ? 'unknown-date'
          : '${jalaliDate.year}-${jalaliDate.month}';
      grouped.putIfAbsent(
        key,
        () => _ChequeMonthGroup(
          key: key,
          year: jalaliDate?.year ?? 9999,
          month: jalaliDate?.month ?? 1,
          hasValidDate: jalaliDate != null,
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

  List<Widget> _historyMonthWidgets(
    BuildContext context,
    List<_ChequeMonthGroup> groups,
  ) {
    final widgets = <Widget>[];
    for (final group in groups) {
      final isExpanded = _expandedHistoryMonthKey == group.key;
      widgets.add(
        _monthCard(
          context,
          group,
          isExpanded,
          onTap: () {
            setState(() {
              _expandedHistoryMonthKey = isExpanded ? null : group.key;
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
                    .map((cheque) => _chequeItem(context, cheque))
                    .toList()
                : const <Widget>[],
          ),
        ),
      );
    }
    return widgets;
  }

  List<Widget> _currentChequeMonthWidgets(
    BuildContext context,
    List<_ChequeMonthGroup> groups,
  ) {
    final widgets = <Widget>[];
    for (final group in groups) {
      final isExpanded = _expandedCurrentMonthKey == group.key;
      widgets.add(
        _monthCard(
          context,
          group,
          isExpanded,
          onTap: () {
            setState(() {
              _expandedCurrentMonthKey = isExpanded ? null : group.key;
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
                    .map((cheque) => _chequeItem(context, cheque))
                    .toList()
                : const <Widget>[],
          ),
        ),
      );
    }
    return widgets;
  }

  Widget _chequeItem(BuildContext context, Cheque cheque) {
    return ChequeListItem(
      cheque: cheque,
      onClick: () {
        PayDialogs.showCheque(context, cheque).then((value) {
          if (value != null) {
            _payController.setCheque(value);
            _payController.loadCheques();
          }
        });
      },
    );
  }

  Widget _monthCard(
    BuildContext context,
    _ChequeMonthGroup group,
    bool isExpanded, {
    required VoidCallback onTap,
  }) {
    final receivedAmount = _monthAmount(group, received: true);
    final paidAmount = _monthAmount(group, received: false);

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
                  color: Theme.of(context)
                      .colorScheme
                      .primary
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
                      group.hasValidDate
                          ? '${AppStrings.months[group.month - 1]} ${group.year}'
                          : 'تاریخ سررسید نامشخص',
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
                    style: AppTheme.titleMedium(context).copyWith(
                          color: AppColors.saveLight,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'پرداختی: ${paidAmount.toReduceZeroMoneyFormattedString()}',
                    style: AppTheme.bodySmall(context).copyWith(
                          color: AppColors.errorLight,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: AppDimensions.small),
                  AnimatedRotation(
                    duration: const Duration(milliseconds: 350),
                    curve: Curves.easeInOut,
                    turns: isExpanded ? 0.5 : 0,
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  int _monthAmount(
    _ChequeMonthGroup group, {
    required bool received,
  }) {
    return group.cheques
        .where(
          (cheque) => cheque.pays.any(
            (pay) => received ? pay.isReceive : pay.type == Pay.pay,
          ) &&
              !_isReturnedCheque(cheque),
        )
        .fold<int>(0, (total, cheque) => total + cheque.amount);
  }

  bool _isReturnedCheque(Cheque cheque) {
    return cheque.status == Cheque.returned ||
        cheque.status == Cheque.emptyAccount;
  }

  Widget _previousChequesSummary(
    BuildContext context,
    List<Cheque> cheques,
  ) {
    final issuedCheques = cheques
        .where(
          (cheque) =>
              !_isReturnedCheque(cheque) &&
              cheque.pays.any((pay) => pay.type == Pay.pay),
        )
        .toList();
    final receivedCheques = cheques
        .where(
          (cheque) =>
              !_isReturnedCheque(cheque) &&
              cheque.pays.any((pay) => pay.isReceive),
        )
        .toList();
    final issuedCount = issuedCheques.length;
    final receivedCount = receivedCheques.length;
    final issuedAmount = issuedCheques.fold<int>(
      0,
      (total, cheque) => total + cheque.amount,
    );
    final receivedAmount = receivedCheques.fold<int>(
      0,
      (total, cheque) => total + cheque.amount,
    );
    final passedCount =
        cheques.where((cheque) => cheque.status == Cheque.passed).length;

    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppDimensions.large,
        vertical: AppDimensions.medium,
      ),
      padding: const EdgeInsets.all(AppDimensions.medium),
      decoration: AppTheme.invoiceIconBoxDecoration.copyWith(
        border: Border.all(color: AppColors.itemLight, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('سوابق چک‌ها', style: AppTheme.titleMedium(context)),
          const SizedBox(height: AppDimensions.medium),
          AmountItemHorizontal(
            title: AppStrings.paiedCheques,
            amount:
                '${issuedAmount.toRoundedMoneyFormattedString()} ($issuedCount فقره)',
          ),
          const SizedBox(height: AppDimensions.small),
          AmountItemHorizontal(
            title: AppStrings.receives,
            amount:
                '${receivedAmount.toRoundedMoneyFormattedString()} ($receivedCount فقره)',
          ),
          const SizedBox(height: AppDimensions.small),
          AmountItemHorizontal(
            title: Cheque.passed,
            amount: passedCount.toString(),
          ),
        ],
      ),
    );
  }


}

class _ChequeMonthGroup {
  final String key;
  final int year;
  final int month;
  final bool hasValidDate;
  final List<Cheque> cheques = [];

  _ChequeMonthGroup({
    required this.key,
    required this.year,
    required this.month,
    required this.hasValidDate,
  });
}

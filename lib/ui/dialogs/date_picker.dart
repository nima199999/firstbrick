import 'package:flutter/material.dart';
import 'package:khesht/services/report_drawer.dart';
import 'package:khesht/utils/colors.dart';
import 'package:khesht/utils/theme.dart';
import 'package:shamsi_date/shamsi_date.dart';

Future<DateTime?> showJalaliDatePickerDialog({
  required BuildContext context,
  Jalali? selectedDate,
  bool useRootNavigator = true,
}) {
  return showDialog<DateTime>(
    context: context,
    useRootNavigator: useRootNavigator,
    builder: (context) =>
        _JalaliDatePickerDialog(initialSelectedDate: selectedDate),
  );
}

Future<Jalali?> showJalaliMonthPickerDialog({
  required BuildContext context,
  Jalali? selectedMonth,
}) {
  return showDialog<Jalali>(
    context: context,
    builder: (context) => _JalaliMonthPickerDialog(
      initialSelectedMonth: selectedMonth,
    ),
  );
}

Future<DateTimeRange?> showJalaliDateRangePickerDialog({
  required BuildContext context,
  Jalali? initialStartDate,
  Jalali? initialEndDate,
}) async {
  final start = await showJalaliDatePickerDialog(
    context: context,
    selectedDate: initialStartDate,
  );
  if (start == null || !context.mounted) return null;

  final end = await showJalaliDatePickerDialog(
    context: context,
    selectedDate: initialEndDate ?? Jalali.fromDateTime(start),
  );
  if (end == null) return null;

  final startDay = DateTime(start.year, start.month, start.day);
  final endDay = DateTime(end.year, end.month, end.day);
  if (endDay.isBefore(startDay)) return null;
  return DateTimeRange(start: startDay, end: endDay);
}

class StatementRangeSelection {
  final Jalali? startDate;
  final Jalali endDate;
  final String? startReportKey;
  final String? startReportTitle;

  const StatementRangeSelection({
    required this.startDate,
    required this.endDate,
    this.startReportKey,
    this.startReportTitle,
  });
}

/// انتخاب بازهٔ صورتحساب را در یک صفحه نگه می‌دارد تا کاربر بتواند بعد از
/// تعیین بازه، اولین تراکنش صورتحساب را هم از همان فهرست انتخاب کند.
Future<StatementRangeSelection?> showStatementRangePickerDialog({
  required BuildContext context,
  Jalali? initialStartDate,
  Jalali? initialEndDate,
  String? initialStartReportKey,
  bool highlightPreviousSettlement = false,
  required Future<List<Report>> Function(
    Jalali? start,
    Jalali end,
    String? startReportKey,
  )
  loadReports,
}) {
  return showDialog<StatementRangeSelection>(
    context: context,
    builder: (_) => _StatementRangePickerDialog(
      initialStartDate: initialStartDate,
      initialEndDate: initialEndDate,
      initialStartReportKey: initialStartReportKey,
      highlightPreviousSettlement: highlightPreviousSettlement,
      loadReports: loadReports,
    ),
  );
}

class _StatementRangePickerDialog extends StatefulWidget {
  final Jalali? initialStartDate;
  final Jalali? initialEndDate;
  final String? initialStartReportKey;
  final bool highlightPreviousSettlement;
  final Future<List<Report>> Function(
    Jalali? start,
    Jalali end,
    String? startReportKey,
  ) loadReports;

  const _StatementRangePickerDialog({
    required this.initialStartDate,
    required this.initialEndDate,
    required this.initialStartReportKey,
    required this.highlightPreviousSettlement,
    required this.loadReports,
  });

  @override
  State<_StatementRangePickerDialog> createState() =>
      _StatementRangePickerDialogState();
}

class _StatementRangePickerDialogState
    extends State<_StatementRangePickerDialog> {
  static const _weekdays = ['ش', 'ی', 'د', 'س', 'چ', 'پ', 'ج'];
  static const _monthNames = [
    'فروردین',
    'اردیبهشت',
    'خرداد',
    'تیر',
    'مرداد',
    'شهریور',
    'مهر',
    'آبان',
    'آذر',
    'دی',
    'بهمن',
    'اسفند',
  ];

  Jalali? _startDate;
  late Jalali _endDate;
  late Jalali _calendarMonth;
  List<Report> _reports = const [];
  Report? _previousSettlement;
  String? _selectedReportKey;
  String? _selectedReportTitle;
  bool _selectingStart = true;
  bool _loading = false;
  String? _error;
  int _pageCount = 1;
  bool _calendarExpanded = false;
  bool _rangeInitializedFromTransactions = false;
  bool _settlementAutoSelected = false;

  @override
  void initState() {
    super.initState();
    final today = Jalali.now();
    _startDate = widget.initialStartDate;
    _endDate = widget.initialEndDate ?? today;
    if (_startDate != null && _isAfter(_startDate!, _endDate)) {
      _endDate = _startDate!;
    }
    _calendarMonth = _startDate ?? today;
    _selectedReportKey = widget.initialStartReportKey;
    _rangeInitializedFromTransactions = _startDate != null;
    _settlementAutoSelected = _selectedReportKey != null;
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadTransactions());
  }

  bool _isAfter(Jalali left, Jalali right) =>
      left.toDateTime().isAfter(right.toDateTime());

  String _dateLabel(Jalali date) =>
      '${date.year}/${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}';

  String _rangeLabel() {
    final start = _startDate == null ? 'از ابتدا' : _dateLabel(_startDate!);
    return '$start تا ${_dateLabel(_endDate)}';
  }

  Future<void> _loadTransactions() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final loaded = await widget.loadReports(
        _startDate,
        _endDate,
        _selectedReportKey,
      );
      final history = widget.highlightPreviousSettlement
          ? await widget.loadReports(null, _endDate, null)
          : loaded;
      if (!mounted) return;
      final transactions = loaded
          .where(ReportDrawer.isFinancialTransaction)
          .toList()
        ..sort((a, b) => b.date.compareTo(a.date));
      final selectedStillExists = _selectedReportKey == null ||
          transactions.any(
            (report) => ReportDrawer.reportSelectionKey(report) ==
                _selectedReportKey,
          );
      final shouldInitializeRange =
          _startDate == null &&
          _selectedReportKey == null &&
          !_rangeInitializedFromTransactions &&
          transactions.isNotEmpty;
      final firstTransaction = transactions.isEmpty ? null : transactions.last;
      final previousSettlement = _findPreviousSettlement(history);
      final shouldAutoSelectSettlement =
          widget.highlightPreviousSettlement &&
          !_settlementAutoSelected &&
          _selectedReportKey == null &&
          previousSettlement != null;
      if (shouldAutoSelectSettlement) {
        final settlementKey = ReportDrawer.reportSelectionKey(
          previousSettlement,
        );
        final amount = previousSettlement.debt != 0
            ? previousSettlement.debt
            : previousSettlement.credit;
        setState(() {
          _selectedReportKey = settlementKey;
          _selectedReportTitle = 'تسویه - ${amount.toFormattedString()}';
          _startDate = Jalali.fromDateTime(previousSettlement.date);
          _calendarMonth = _startDate!;
          _rangeInitializedFromTransactions = true;
          _settlementAutoSelected = true;
          _loading = false;
        });
        await _loadTransactions();
        return;
      }
      setState(() {
        _reports = transactions;
        _previousSettlement = previousSettlement;
        _pageCount = ReportDrawer.pageCountForReports(loaded);
        if (shouldInitializeRange && firstTransaction != null) {
          _startDate = Jalali.fromDateTime(firstTransaction.date);
          _calendarMonth = _startDate!;
          _rangeInitializedFromTransactions = true;
        }
        if (!selectedStillExists) {
          _selectedReportKey = null;
          _selectedReportTitle = null;
        }
        if (widget.highlightPreviousSettlement &&
            !_settlementAutoSelected &&
            _selectedReportKey == null) {
          _settlementAutoSelected = true;
        }
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _reports = const [];
        _loading = false;
        _error = 'بارگذاری تراکنش‌های بازه انجام نشد.';
      });
    }
  }

  Report? _findPreviousSettlement(List<Report> reports) {
    if (!widget.highlightPreviousSettlement) return null;
    final endExclusive = _endDate.toDateTime().add(const Duration(days: 1));
    final sorted = List<Report>.from(reports)
      ..sort((a, b) {
        final dateOrder = a.date.compareTo(b.date);
        if (dateOrder != 0) return dateOrder;
        final aFinancial = ReportDrawer.isFinancialTransaction(a);
        final bFinancial = ReportDrawer.isFinancialTransaction(b);
        if (aFinancial == bFinancial) return 0;
        return aFinancial ? 1 : -1;
      });
    var balance = 0;
    Report? settlement;
    for (final report in sorted) {
      final previousBalance = balance;
      balance += report.credit - report.debt;
      if (report.date.isBefore(endExclusive) &&
          previousBalance != 0 &&
          balance == 0 &&
          _isSettlementPayment(report)) {
        settlement = report;
      }
    }
    return settlement;
  }

  bool _isSettlementPayment(Report report) {
    if (!ReportDrawer.isFinancialTransaction(report)) return false;
    final subject = report.subject.trim();
    return !subject.startsWith('عودت چک');
  }

  void _selectDay(int day) {
    final selected = Jalali(_calendarMonth.year, _calendarMonth.month, day);
    setState(() {
      if (_selectingStart) {
        _startDate = selected;
        if (_isAfter(_startDate!, _endDate)) _endDate = selected;
        _selectingStart = false;
      } else {
        if (_startDate == null || _isAfter(selected, _startDate!)) {
          _endDate = selected;
        } else {
          _startDate = selected;
          _endDate = selected;
        }
      }
      _selectedReportKey = null;
      _selectedReportTitle = null;
      _settlementAutoSelected = false;
    });
    _loadTransactions();
  }

  void _moveMonth(int delta) {
    var year = _calendarMonth.year;
    var month = _calendarMonth.month + delta;
    if (month < 1) {
      year--;
      month = 12;
    } else if (month > 12) {
      year++;
      month = 1;
    }
    setState(() => _calendarMonth = Jalali(year, month, 1));
  }

  Widget _dateChoice({required bool start}) {
    final selected = start ? _startDate : _endDate;
    final active = start == _selectingStart;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => setState(() => _selectingStart = start),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: active
                ? AppColors.primaryColor.withOpacity(.14)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: active ? AppColors.primaryColor : Colors.black12,
            ),
          ),
          child: Column(
            children: [
              Text(start ? 'شروع بازه' : 'پایان بازه'),
              const SizedBox(height: 2),
              Text(
                start && selected == null ? 'از ابتدا' : _dateLabel(selected!),
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _calendar() {
    final daysInMonth =
        Jalali(_calendarMonth.year, _calendarMonth.month).monthLength;
    final firstDay = Jalali(_calendarMonth.year, _calendarMonth.month, 1)
        .weekDay;
    final cells = <Widget>[...List.generate(firstDay % 7, (_) => const SizedBox())];
    for (var day = 1; day <= daysInMonth; day++) {
      final current = Jalali(_calendarMonth.year, _calendarMonth.month, day);
      final isStart = _startDate != null &&
          current.year == _startDate!.year &&
          current.month == _startDate!.month &&
          current.day == _startDate!.day;
      final isEnd = current.year == _endDate.year &&
          current.month == _endDate.month &&
          current.day == _endDate.day;
      final inRange = (_startDate == null || !_isAfter(current, _startDate!)) &&
          !_isAfter(_endDate, current);
      cells.add(
        InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => _selectDay(day),
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isStart || isEnd
                  ? AppColors.primaryColor
                  : inRange
                  ? AppColors.primaryColor.withOpacity(.12)
                  : AppColors.itemLight,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '$day',
              style: TextStyle(
                color: isStart || isEnd
                    ? AppColors.darkTextPrimary
                    : AppColors.textPrimary,
                fontWeight: isStart || isEnd ? FontWeight.bold : null,
              ),
            ),
          ),
        ),
      );
    }
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              tooltip: 'ماه قبل',
              onPressed: () => _moveMonth(-1),
              icon: const Icon(Icons.chevron_left),
            ),
            Text(
              '${_monthNames[_calendarMonth.month - 1]} ${_calendarMonth.year}',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            IconButton(
              tooltip: 'ماه بعد',
              onPressed: () => _moveMonth(1),
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: _weekdays
              .map((day) => Text(day, style: const TextStyle(fontWeight: FontWeight.bold)))
              .toList(),
        ),
        const SizedBox(height: 6),
        GridView.count(
          crossAxisCount: 7,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 4,
          crossAxisSpacing: 4,
          childAspectRatio: 1.35,
          children: cells,
        ),
      ],
    );
  }

  Widget _transactionList() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) return Center(child: Text(_error!));
    final previousSettlement = _previousSettlement;
    if (_reports.isEmpty && previousSettlement == null) {
      return const Center(child: Text('در این بازه تراکنش مالی وجود ندارد.'));
    }
    final previousSettlementKey = previousSettlement == null
        ? null
        : ReportDrawer.reportSelectionKey(previousSettlement);
    final settlementIsInList = previousSettlementKey != null &&
        _reports.any(
          (report) => ReportDrawer.reportSelectionKey(report) ==
              previousSettlementKey,
        );
    final settlementCount =
        previousSettlement == null || settlementIsInList ? 0 : 1;
    return Scrollbar(
      thumbVisibility: true,
      child: ListView.builder(
        itemCount: _reports.length + settlementCount,
        itemBuilder: (context, index) {
          final isSettlement = previousSettlement != null &&
              (index == 0 && settlementCount == 1 ||
                  ReportDrawer.reportSelectionKey(
                        _reports[index - settlementCount],
                      ) ==
                      previousSettlementKey);
          final report = isSettlement
              ? (settlementCount == 1
                    ? previousSettlement
                    : _reports[index - settlementCount])
              : _reports[index - settlementCount];
          return _transactionCard(report!, isSettlement: isSettlement);
        },
      ),
    );
  }

  Widget _transactionCard(Report report, {bool isSettlement = false}) {
    final key = ReportDrawer.reportSelectionKey(report);
    final selected = key == _selectedReportKey;
    final amount = report.debt != 0 ? report.debt : report.credit;
    final isDebt = report.debt != 0;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      elevation: selected || isSettlement ? 4 : 2,
      shadowColor: selected
          ? AppColors.primaryColor.withOpacity(.35)
          : isSettlement
          ? Colors.green.withOpacity(.25)
          : Colors.black26,
      color: isSettlement ? Colors.green.shade50 : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: selected
              ? AppColors.primaryColor
              : isSettlement
              ? Colors.green.shade500
              : Colors.black.withOpacity(.06),
          width: selected || isSettlement ? 1.2 : 0.6,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          setState(() {
            _selectedReportKey = key;
            _selectedReportTitle = isSettlement
                ? 'تسویه - ${amount.toFormattedString()}'
                : amount.toFormattedString();
          });
          _loadTransactions();
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (isSettlement) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'تسویه',
                    style: TextStyle(
                      color: Colors.green.shade800,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _dateLabel(Jalali.fromDateTime(report.date)),
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.black54,
                      ),
                    ),
                    if (isSettlement)
                      Text(
                        'پرداخت قبلی که مانده را صفر کرد',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.green.shade800,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                  ],
                ),
              ),
              Text(
                amount.toFormattedString(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: isDebt
                      ? Colors.red.shade700
                      : Colors.green.shade700,
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('بازه صورتحساب'),
      content: SizedBox(
        width: double.maxFinite,
        height: MediaQuery.sizeOf(context).height * .64,
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: _pageCount > 5
                      ? Colors.red.withOpacity(.10)
                      : Colors.green.withOpacity(.08),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: _pageCount > 5
                        ? Colors.red.withOpacity(.35)
                        : Colors.green.withOpacity(.25),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _pageCount > 5
                          ? Icons.warning_amber_rounded
                          : Icons.description_outlined,
                      size: 20,
                      color: _pageCount > 5
                          ? Colors.red.shade700
                          : Colors.green.shade700,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        _pageCount > 5
                            ? 'تعداد صفحات: $_pageCount — صورتحساب بیشتر از ۵ صفحه است.'
                            : 'تعداد صفحات صورتحساب: $_pageCount',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: _pageCount > 5
                              ? Colors.red.shade700
                              : Colors.green.shade700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'بازه: ${_rangeLabel()}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  IconButton(
                    tooltip: _calendarExpanded
                        ? 'بستن تقویم'
                        : 'انتخاب بازه با تقویم',
                    onPressed: () =>
                        setState(() => _calendarExpanded = !_calendarExpanded),
                    icon: Icon(
                      _calendarExpanded
                          ? Icons.calendar_month
                          : Icons.calendar_month_outlined,
                    ),
                  ),
                ],
              ),
              if (_calendarExpanded) ...[
                Row(
                  children: [
                    _dateChoice(start: true),
                    const SizedBox(width: 8),
                    _dateChoice(start: false),
                  ],
                ),
                const SizedBox(height: 10),
                Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: _calendar(),
                  ),
                ),
              ],
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'تراکنش‌های مالی این بازه',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          _selectedReportTitle == null
                              ? 'انتخاب تراکنش اختیاری است'
                              : 'شروع از: $_selectedReportTitle',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.indigo,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_selectedReportKey != null)
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _selectedReportKey = null;
                          _selectedReportTitle = null;
                          _settlementAutoSelected = true;
                        });
                        _loadTransactions();
                      },
                      child: const Text('فقط بازه تاریخ'),
                    ),
                ],
              ),
              const SizedBox(height: 5),
              Expanded(
                child: Card(
                  margin: EdgeInsets.zero,
                  clipBehavior: Clip.antiAlias,
                  child: _transactionList(),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('انصراف'),
        ),
        FilledButton(
          onPressed: _loading
              ? null
              : () => Navigator.pop(
                    context,
                    StatementRangeSelection(
                      startDate: _startDate,
                      endDate: _endDate,
                      startReportKey: _selectedReportKey,
                      startReportTitle: _selectedReportTitle,
                    ),
                  ),
          child: const Text('ثبت بازه'),
        ),
      ],
    );
  }
}

class _JalaliMonthPickerDialog extends StatefulWidget {
  final Jalali? initialSelectedMonth;

  const _JalaliMonthPickerDialog({this.initialSelectedMonth});

  @override
  State<_JalaliMonthPickerDialog> createState() =>
      _JalaliMonthPickerDialogState();
}

class _JalaliMonthPickerDialogState extends State<_JalaliMonthPickerDialog> {
  static const _monthNames = [
    'فروردین',
    'اردیبهشت',
    'خرداد',
    'تیر',
    'مرداد',
    'شهریور',
    'مهر',
    'آبان',
    'آذر',
    'دی',
    'بهمن',
    'اسفند',
  ];

  late int _year;
  late int _month;

  @override
  void initState() {
    super.initState();
    final selected = widget.initialSelectedMonth ?? Jalali.now();
    _year = selected.year;
    _month = selected.month;
  }

  @override
  Widget build(BuildContext context) {
    final now = Jalali.now();
    return AlertDialog(
      title: const Text('انتخاب ماه صورتحساب'),
      content: Directionality(
        textDirection: TextDirection.rtl,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButton<int>(
              value: _month,
              items: List.generate(12, (index) => index + 1)
                  .map(
                    (month) => DropdownMenuItem(
                      value: month,
                      child: Text(_monthNames[month - 1]),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _month = value);
              },
            ),
            const SizedBox(width: 16),
            DropdownButton<int>(
              value: _year,
              items: List.generate(21, (index) => now.year - 10 + index)
                  .map(
                    (year) => DropdownMenuItem(
                      value: year,
                      child: Text('$year'),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _year = value);
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('انصراف'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, Jalali(_year, _month, 1)),
          child: const Text('تایید'),
        ),
      ],
    );
  }
}

class _JalaliDatePickerDialog extends StatefulWidget {
  final Jalali? initialSelectedDate;

  const _JalaliDatePickerDialog({super.key, this.initialSelectedDate});

  @override
  State<_JalaliDatePickerDialog> createState() =>
      _JalaliDatePickerDialogState();
}

class _JalaliDatePickerDialogState extends State<_JalaliDatePickerDialog> {
  late Jalali _selectedDate;
  late int _selectedYear;
  late int _selectedMonth;

  final List<String> _weekdays = ['ش', 'ی', 'د', 'س', 'چ', 'پ', 'ج'];
  final List<String> _weekdays2 = [
    'شنبه',
    'یکشنبه',
    'دوشنبه',
    'سه شنبه',
    'چهارشنبه',
    'پنجشنبه',
    'جمعه',
  ];
  final List<String> _monthNames = [
    'فروردین',
    'اردیبهشت',
    'خرداد',
    'تیر',
    'مرداد',
    'شهریور',
    'مهر',
    'آبان',
    'آذر',
    'دی',
    'بهمن',
    'اسفند',
  ];
  final now = Jalali.now();

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.initialSelectedDate ?? now;
    _selectedYear = _selectedDate.year;
    _selectedMonth = _selectedDate.month;
  }

  @override
  Widget build(BuildContext context) {
    final daysInMonth = Jalali(_selectedYear, _selectedMonth).monthLength;
    final firstDayOfMonth = Jalali(_selectedYear, _selectedMonth, 1).weekDay;
    final emptyStart = List.filled(firstDayOfMonth % 7, null);
    final days = List.generate(daysInMonth, (i) => i + 1);

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      titlePadding: const EdgeInsets.all(8),
      title: Directionality(
        textDirection: TextDirection.rtl,
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // دکمه ماه بعد
                IconButton(
                  onPressed: () {
                    setState(() {
                      if (_selectedMonth == 1) {
                        _selectedMonth = 12;
                        _selectedYear--;
                      } else {
                        _selectedMonth--;
                      }
                    });
                  },
                  icon: const Icon(Icons.chevron_left),
                ),
                // انتخاب سال و ماه
                Row(
                  children: [
                    DropdownButton<int>(
                      value: _selectedYear,
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _selectedYear = val);
                        }
                      },
                      items: List.generate(30, (i) => 1400 + i)
                          .map(
                            (y) =>
                                DropdownMenuItem(value: y, child: Text('$y')),
                          )
                          .toList(),
                    ),
                    const SizedBox(width: 8),
                    DropdownButton<int>(
                      value: _selectedMonth,
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _selectedMonth = val);
                        }
                      },
                      items: List.generate(12, (i) => i + 1)
                          .map(
                            (m) => DropdownMenuItem(
                              value: m,
                              child: Text(_monthNames[m - 1]),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ),
                // دکمه ماه قبل
                IconButton(
                  onPressed: () {
                    setState(() {
                      if (_selectedMonth == 12) {
                        _selectedMonth = 1;
                        _selectedYear++;
                      } else {
                        _selectedMonth++;
                      }
                    });
                  },
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: _weekdays
                  .map(
                    (d) => Text(
                      d,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GridView.count(
              crossAxisCount: 7,
              shrinkWrap: true,
              mainAxisSpacing: 4,
              crossAxisSpacing: 4,
              children: [
                ...emptyStart.map((_) => const SizedBox()),
                ...days.map((day) {
                  final isSelected =
                      _selectedDate.year == _selectedYear &&
                      _selectedDate.month == _selectedMonth &&
                      _selectedDate.day == day;

                  final isToday =
                      now.year == _selectedYear &&
                      now.month == _selectedMonth &&
                      now.day == day;

                  return GestureDetector(
                    onTap: () {
                      final newDate = Jalali(
                        _selectedYear,
                        _selectedMonth,
                        day,
                      );
                      setState(() {
                        _selectedDate = newDate;
                      });
                      Navigator.of(context).pop(newDate.toDateTime());
                    },
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        border: isToday
                            ? Border.all(
                                color: AppColors.textPrimary,
                                width: 0.5,
                              )
                            : null,
                        color: isSelected
                            ? AppColors.primaryColor
                            : AppColors.itemLight,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '$day',
                        style: TextStyle(
                          color: isSelected
                              ? AppColors.darkTextPrimary
                              : AppColors.textPrimary,
                          fontWeight: (isSelected || isToday)
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),

            const SizedBox(height: 4),
            TextButton(
              onPressed: () {
                final newDate = Jalali(now.year, now.month, now.day);
                setState(() {
                  _selectedDate = newDate;
                });
                Navigator.of(context).pop(newDate.toDateTime());
              },
              child: Text('انتخاب امروز'),
            ),
          ],
        ),
      ),
    );
  }
}

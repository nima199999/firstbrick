import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/setting_controller.dart';
import 'package:khesht/models/cheque_model.dart';
import 'package:khesht/ui/dialogs/date_picker.dart';
import 'package:khesht/ui/widgets/money_input.dart';
import 'package:khesht/ui/widgets/normal_input.dart';
import 'package:khesht/ui/widgets/number_input.dart';
import 'package:khesht/utils/dimensions.dart';
import 'package:khesht/utils/jalali_date.dart';
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/theme.dart';
import 'package:shamsi_date/shamsi_date.dart';

/// فرم مستقل ثبت چک.
///
/// این فرم هیچ GetBuilder یا StatefulBuilder تو در تویی ندارد؛ فقط نتیجه‌ی
/// نهایی چک را به دیالوگ دریافت/پرداخت برمی‌گرداند.
class ChequeFormDialog extends StatefulWidget {
  final Cheque cheque;
  final bool isOutgoing;

  const ChequeFormDialog({
    required this.cheque,
    this.isOutgoing = false,
    super.key,
  });

  @override
  State<ChequeFormDialog> createState() => _ChequeFormDialogState();
}

class _ChequeFormDialogState extends State<ChequeFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late final TextEditingController _codeController;
  late final TextEditingController _seriesController;
  late final TextEditingController _bankController;
  late final TextEditingController _ownerController;

  late final Cheque _cheque;
  List<String> _outgoingBankNames = const [];
  int? _configuredBankBalance;

  @override
  void initState() {
    super.initState();
    _cheque = widget.cheque;
    _amountController = TextEditingController(
      text: _cheque.amount > 0 ? _cheque.amount.toFormattedString() : '',
    )..addListener(_syncAmount);
    _codeController = TextEditingController(text: _cheque.code ?? '')
      ..addListener(_syncCode);
    _seriesController = TextEditingController(text: _cheque.serie ?? '')
      ..addListener(_syncSeries);
    _bankController = TextEditingController(text: _cheque.bank ?? '')
      ..addListener(_syncBank);
    _ownerController = TextEditingController(text: _cheque.owner)
      ..addListener(_syncOwner);
    _loadOutgoingBanks();
  }

  Future<void> _loadOutgoingBanks() async {
    if (!widget.isOutgoing) return;
    final settings = Get.find<SettingController>();
    if (settings.banks.isEmpty) await settings.loadBanks();
    if (!mounted) return;

    final names = settings.banks
        .map((bank) => bank.name.trim())
        .where((name) => name.isNotEmpty)
        .toList();
    if (names.isNotEmpty && (_cheque.bank == null || _cheque.bank!.isEmpty)) {
      _cheque.bank = names.first;
      _bankController.text = names.first;
    }
    setState(() {
      _outgoingBankNames = names;
      _configuredBankBalance = settings.banks.fold<int>(
        0,
        (total, bank) => total + bank.balance,
      );
    });
  }

  void _syncAmount() =>
      _cheque.amount = _amountController.text.toIntFromFormatted();

  void _syncCode() => _cheque.code = _codeController.text.trim();

  void _syncSeries() => _cheque.serie = _seriesController.text.trim();

  void _syncBank() => _cheque.bank = _bankController.text.trim();

  void _syncOwner() => _cheque.owner = _ownerController.text.trim();

  @override
  void dispose() {
    _amountController.dispose();
    _codeController.dispose();
    _seriesController.dispose();
    _bankController.dispose();
    _ownerController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(FormFieldState<DateTime> field) async {
    final selected = await showJalaliDatePickerDialog(
      context: context,
      useRootNavigator: false,
      selectedDate: Jalali.fromDateTime(_cheque.date),
    );
    if (!mounted || selected == null) return;
    setState(() => _cheque.date = selected);
    field.didChange(selected);
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_cheque.amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('مبلغ چک باید بیشتر از صفر باشد.')),
      );
      return;
    }
    Navigator.of(context).pop(_cheque);
  }

  @override
  Widget build(BuildContext context) {
    final bankDropdownValue = _outgoingBankNames.contains(_cheque.bank)
        ? _cheque.bank
        : (_outgoingBankNames.isEmpty ? null : _outgoingBankNames.first);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        title: const Center(child: Text(AppStrings.addCheque)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FormField<DateTime>(
                    initialValue: _cheque.date,
                    validator: (value) => value == null
                        ? '${AppStrings.chequeDate} ${AppStrings.enterField}'
                        : null,
                    builder: (field) => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text(AppStrings.chequeDate),
                            TextButton(
                              onPressed: () => _selectDate(field),
                              child: Text(
                                AppDate.shortDate(_cheque.date),
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ),
                          ],
                        ),
                        if (field.hasError)
                          Text(
                            field.errorText!,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                              fontSize: 12,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppDimensions.medium),
                  AppMoneyInput(
                    controller: _amountController,
                    label: AppStrings.amount,
                    required: true,
                  ),
                  const SizedBox(height: AppDimensions.medium),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Row(
                      children: [
                        Expanded(
                          child: AppNumberInput(
                            controller: _codeController,
                            label: AppStrings.chequeCode,
                            required: true,
                          ),
                        ),
                        const SizedBox(width: AppDimensions.small),
                        Expanded(
                          child: AppNumberInput(
                            controller: _seriesController,
                            label: AppStrings.chequeSeries,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppDimensions.medium),
                  if (widget.isOutgoing && _outgoingBankNames.isNotEmpty)
                    DropdownButtonFormField<String>(
                      initialValue: bankDropdownValue,
                      decoration: InputDecoration(
                        labelText: AppStrings.bank,
                        labelStyle: AppTheme.labelMedium(context),
                      ),
                      items: _outgoingBankNames
                          .map(
                            (name) => DropdownMenuItem<String>(
                              value: name,
                              child: Text(name),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value == null) return;
                        setState(() => _cheque.bank = value);
                      },
                      validator: (value) => value == null || value.isEmpty
                          ? '${AppStrings.bank} ${AppStrings.enterField}'
                          : null,
                    )
                  else
                    AppNormalInput(
                      controller: _bankController,
                      label: AppStrings.bank,
                      required: true,
                    ),
                  if (_configuredBankBalance != null)
                    Align(
                      alignment: Alignment.centerRight,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          'موجودی بانک: ${_configuredBankBalance!.toFormattedString()} ریال',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.black54,
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: AppDimensions.medium),
                  AppNormalInput(
                    controller: _ownerController,
                    label: AppStrings.chequeOwner,
                    required: true,
                  ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(AppStrings.cancel),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            onPressed: _submit,
            child: const Text(AppStrings.save),
          ),
        ],
      ),
    );
  }
}

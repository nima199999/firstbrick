import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/invoice_controller.dart';
import 'package:khesht/controllers/pay_controller.dart';
import 'package:khesht/controllers/person_controller.dart';
import 'package:khesht/controllers/setting_controller.dart';
import 'package:khesht/controllers/sync_controller.dart';
import 'package:khesht/models/cheque_model.dart';
import 'package:khesht/models/invoice_model.dart';
import 'package:khesht/models/pay_model.dart';
import 'package:khesht/models/person_model.dart';
import 'package:khesht/services/sms_helper.dart';
import 'package:khesht/services/sms_message_generator.dart';
import 'package:khesht/ui/dialogs/date_picker.dart';
import 'package:khesht/ui/dialogs/cheque_form_dialog.dart';
import 'package:khesht/ui/items/amount_item_horizontal.dart';
import 'package:khesht/ui/items/cheque_list_item.dart';
import 'package:khesht/ui/widgets/money_input.dart';
import 'package:khesht/ui/widgets/normal_input.dart';
import 'package:khesht/ui/widgets/number_input.dart';
import 'package:khesht/ui/widgets/remain_status.dart';
import 'package:khesht/utils/colors.dart';
import 'package:khesht/utils/dimensions.dart';
import 'package:khesht/utils/getx_id.dart';
import 'package:khesht/utils/jalali_date.dart';
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:khesht/utils/theme.dart';
import 'package:shamsi_date/shamsi_date.dart';

///دیالوگ های مربوط به صفحات لیست کالا
class PayDialogs {
  static final PayController _payController = Get.find();
  static final InvoiceController _invoiceController = Get.find();
  static final PersonController _personController = Get.find();
  static final SyncController _syncController = Get.find();

  static Future<void> addPay(
    BuildContext context, {
    required Person person,
    bool isReceive = true,
    int? amount,
    int? balanceOverride,
    bool allowCustomerDiscount = false,
    bool isSupplierDiscount = false,
    bool isSupplier = false,
    Pay? existingPay,
  }) async {
    // هر بار فرم باز می‌شود، ارسال پیامک به‌صورت پیش‌فرض فعال باشد.
    _payController.setSendSms(true);
    if (existingPay == null) {
      _payController.newpay();
      _payController.setPayMethod(Pay.cash);
    } else {
      _payController.selectedPay.value = Pay(
        uuid: existingPay.uuid,
        date: existingPay.date,
        personUuid: existingPay.personUuid,
        payMethod: existingPay.payMethod,
        amount: existingPay.amount,
        desc: existingPay.desc,
        type: existingPay.type,
        chequeUuid: existingPay.chequeUuid,
        createdAt: existingPay.createdAt,
        updatedAt: existingPay.updatedAt,
        syncStatus: SyncStatus.pending,
      )..cheque = existingPay.cheque;
      _payController.update();
    }
    final _formKey = GlobalKey<FormState>();
    final defaultAmount =
        existingPay?.amount ??
        amount ??
        balanceOverride ??
        person.summary.remain;
    TextEditingController amountController = TextEditingController(
      text: defaultAmount.abs().toFormattedString(),
    );
    final discountController = TextEditingController();
    if (amountController.text.isNotEmpty) {
      _payController.setAmount(amountController.text);
    }
    TextEditingController descController = TextEditingController(text: existingPay?.desc ?? '');
    amountController.addListener(() {
      _payController.setAmount(amountController.text);
    });
    descController.addListener(() {
      _payController.setDesc(descController.text);
    });
    _payController.setType(
      existingPay != null
          ? existingPay.isReceive
          : defaultAmount != 0
          ? defaultAmount > 0
          : isReceive,
    );
    if (existingPay?.isDiscount == true) {
      // تخفیف ثبت‌شده باید با همان جهت حساب ذخیره شود؛ مخصوصاً تخفیف مشتری
      // نباید هنگام ویرایش به پرداخت تبدیل شود.
      _payController.selectedPay.value.type = existingPay!.type;
    }

    final pageContext = context;
    await showDialog(
      context: pageContext,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return Directionality(
            textDirection: TextDirection.rtl,
            child: GetBuilder<PayController>(
              builder: (cont) {
                isReceive = cont.selectedPay.value.type == Pay.receive;

                return AlertDialog(
                  backgroundColor: isReceive
                      ? Colors.green[50]
                      : Colors.red[50],
                  insetPadding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 24,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  titlePadding: const EdgeInsets.fromLTRB(22, 18, 22, 8),
                  contentPadding: const EdgeInsets.fromLTRB(22, 8, 22, 12),
                  actionsPadding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
                  title: TextButton(
                    onPressed: () async {
                      final selected = await showJalaliDatePickerDialog(
                        context: context,
                        selectedDate: Jalali.fromDateTime(
                          cont.selectedPay.value.date,
                        ),
                      );
                      if (selected != null) {
                        _payController.changePayDate(selected);
                      }
                    },
                    child: Text(
                      AppDate.shortDate(cont.selectedPay.value.date),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  content: SizedBox(
                    width: double.maxFinite,
                    child: SingleChildScrollView(
                      child: Form(
                        key: _formKey,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // انتخاب نوع تراکنش با ToggleButtons
                            ToggleButtons(
                              isSelected: [isReceive, !isReceive],
                              onPressed: (index) =>
                                  _payController.setType(index == 0),
                              borderRadius: BorderRadius.circular(8),
                              selectedColor: Colors.white,
                              fillColor: isReceive ? Colors.green : Colors.red,
                              children: const [
                                Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 16),
                                  child: Text(Pay.receiveText),
                                ),
                                Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 16),
                                  child: Text(Pay.payText),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            if (balanceOverride != null) ...[
                              Align(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  'مانده خالص تسویه: ${balanceOverride.abs().toFormattedString()} ریال',
                                  style: TextStyle(
                                    color: balanceOverride < 0
                                        ? Colors.red.shade700
                                        : Colors.green.shade700,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                            ],

                            // تنها گزینهٔ انتخابی روش پرداخت: چک
                            CheckboxListTile(
                              contentPadding: EdgeInsets.zero,
                              dense: true,
                              title: const Text(Pay.chequeMethod),
                              value:
                                  cont.selectedPay.value.payMethod ==
                                  Pay.chequeMethod,
                              onChanged: (checked) => cont.setPayMethod(
                                checked == true ? Pay.chequeMethod : Pay.cash,
                              ),
                            ),

                            // مبلغ
                            if (cont.selectedPay.value.payMethod !=
                                Pay.chequeMethod)
                              AppMoneyInput(
                                controller: amountController,
                                required: false,
                                label: AppStrings.amount,
                              ),

                            if (allowCustomerDiscount)
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Expanded(
                                    child: AppMoneyInput(
                                      controller: discountController,
                                      required: false,
                                      label: 'مبلغ تخفیف',
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  IconButton(
                                    iconSize: 28,
                                    color: isReceive
                                        ? Colors.green
                                        : Colors.red,
                                    tooltip: 'انتقال تمام مانده حساب به تخفیف',
                                    icon: const Icon(Icons.input),
                                    onPressed: () {
                                      final settlementBalance =
                                          balanceOverride ??
                                          person.summary.remain;
                                      final remainingBalance =
                                          settlementBalance.abs();
                                      // با انتخاب تسویهٔ کامل، دریافت/پرداخت
                                      // نباید جداگانه ذخیره شود؛ کل مانده فقط
                                      // به‌عنوان تخفیف ثبت می‌شود.
                                      amountController.clear();
                                      _payController.setAmount('');
                                      if (cont.selectedPay.value.payMethod ==
                                          Pay.chequeMethod) {
                                        _payController.setPayMethod(Pay.cash);
                                      }
                                      setState(() {
                                        discountController
                                            .value = TextEditingValue(
                                          text: remainingBalance
                                              .toFormattedString(),
                                          selection: TextSelection.collapsed(
                                            offset: remainingBalance
                                                .toFormattedString()
                                                .length,
                                          ),
                                        );
                                      });
                                    },
                                  ),
                                ],
                              ),

                            if (cont.selectedPay.value.cheque != null)
                              ChequeListItem(
                                cheque: cont.selectedPay.value.cheque!,
                                onDelete: () => _payController.setCheque(null),
                              ),

                            if (cont.selectedPay.value.payMethod ==
                                    Pay.chequeMethod &&
                                cont.selectedPay.value.cheque == null)
                              Row(
                                children: [
                                  TextButton.icon(
                                    onPressed: () async {
                                      final addedCheque = await addCheque(
                                        context,
                                        Cheque(
                                          owner: isReceive
                                              ? person.name
                                              : AppStrings.ownerName,
                                          receiver: !isReceive
                                              ? person.name
                                              : AppStrings.ownerName,
                                          amount: amountController.text
                                              .toIntFromFormatted(),
                                        ),
                                        isOutgoing: !isReceive,
                                      );
                                      if (addedCheque != null) {
                                        // هنگام بسته‌شدن دیالوگ فرزند، update
                                        // سراسری GetX نزن؛ rebuild همان فرم والد
                                        // کافی است و از deactivate شدن هم‌زمان
                                        // dependencyهای inherited جلوگیری می‌کند.
                                        _payController.selectedPay.value.cheque =
                                            addedCheque;
                                        if (context.mounted) setState(() {});
                                      }
                                    },
                                    label: const Text(AppStrings.addCheque),
                                    icon: const Icon(Icons.add),
                                  ),
                                  const SizedBox(width: AppDimensions.medium),
                                ],
                              ),

                            // توضیحات
                            TextFormField(
                              controller: descController,
                              decoration: const InputDecoration(
                                labelText: AppStrings.desc,
                              ),
                            ),

                            // ارسال پیامک
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                const Text(AppStrings.sendSms),
                                Switch(
                                  value: cont.sendSms,
                                  onChanged: cont.setSendSms,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  actions: [
                    Directionality(
                      textDirection: TextDirection.rtl,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isReceive
                                  ? Colors.green
                                  : Colors.red,
                              foregroundColor: Colors.white,
                              minimumSize: const Size(132, 48),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: cont.saving
                                ? null
                                : () async {
                              if (_formKey.currentState!.validate()) {
                                final enteredDiscount = discountController.text
                                    .toIntFromFormatted();
                                final enteredAmount = amountController.text
                                    .toIntFromFormatted();
                                final balanceBeforePayment =
                                    balanceOverride ?? person.summary.remain;
                                final discountRequested =
                                    allowCustomerDiscount &&
                                    enteredDiscount > 0 &&
                                    person.uuid != null;
                                var saved = false;
                                var paymentSaved = false;
                                final isChequePayment =
                                    cont.selectedPay.value.payMethod ==
                                    Pay.chequeMethod;
                                if (!discountRequested &&
                                    (isChequePayment
                                        ? cont.selectedPay.value.cheque != null
                                        : enteredAmount > 0)) {
                                  paymentSaved = await _payController.savePay(
                                    person,
                                  );
                                  saved = paymentSaved;
                                }
                                if (allowCustomerDiscount &&
                                    enteredDiscount > 0 &&
                                    person.uuid != null) {
                                  // Entering a discount is a full settlement:
                                  // do not save the prefilled receive/pay amount
                                  // as well, otherwise the balance is adjusted
                                  // twice. The discount direction follows the
                                  // current balance, for both customers and
                                  // suppliers.
                                  final balanceForDiscount =
                                      balanceBeforePayment;
                                  final discountAmount =
                                      balanceForDiscount.abs();
                                  final previousUnlistedDiscount =
                                      isSupplierDiscount
                                      ? 0
                                      : await _syncController
                                            .customerDiscountFor(person.uuid!);
                                  final discountSaved = isSupplierDiscount
                                      ? await _payController
                                            .saveSupplierDiscount(
                                              person,
                                              discountAmount,
                                              balanceForDiscount:
                                                  balanceForDiscount,
                                            )
                                      : await _payController
                                            .saveCustomerDiscount(
                                              person,
                                              discountAmount,
                                              balanceForDiscount:
                                                  balanceForDiscount,
                                            );
                                  if (discountSaved) {
                                    if (previousUnlistedDiscount > 0) {
                                      await _syncController.setCustomerDiscount(
                                        person.uuid!,
                                        0,
                                      );
                                    }
                                    unawaited(
                                      _syncController.calculateSummary(
                                        person.uuid!,
                                      ),
                                    );
                                    saved = true;
                                  }
                                }
                                if (saved) {
                                  final shouldSendSms =
                                      paymentSaved && cont.sendSms;
                                  final savedPay = cont.selectedPay.value;
                                  if (context.mounted) Navigator.pop(context);
                                  // فرم را سریع ببندیم؛ تأیید پیامک بعد از بسته‌شدن
                                  // فرم اصلی نمایش داده شود.
                                  if (shouldSendSms && pageContext.mounted) {
                                    await Future<void>.delayed(Duration.zero);
                                    await _confirmAndSendPaySms(
                                      pageContext,
                                      person: person,
                                      pay: savedPay,
                                      isSupplier: isSupplier,
                                    );
                                  }
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'مبلغ دریافت، پرداخت یا تخفیف را وارد کنید',
                                      ),
                                    ),
                                  );
                                }
                              }
                            },
                            child: cont.saving
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text(AppStrings.save),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('لغو'),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }

  static Future<void> _confirmAndSendPaySms(
    BuildContext context, {
    required Person person,
    required Pay pay,
    bool isSupplier = false,
  }) async {
    final phone =
        (person.phone?.trim().isNotEmpty == true
            ? person.phone
            : person.phones
                  .map((item) => item.phone?.trim() ?? '')
                  .firstWhere((item) => item.isNotEmpty, orElse: () => '')) ??
        '';
    if (phone.trim().isEmpty) {
      Get.snackbar(
        'ارسال پیامک',
        'برای ${person.name} شماره موبایل ثبت نشده است.',
      );
      return;
    }

    // The payment controller updates the in-memory summary immediately after
    // saving. Do not read the persisted summary here: its background
    // recalculation may not have finished yet and could restore the old
    // balance just before the SMS text is generated.
    final message = SmsMessageGenerator.payNotification(
      person,
      pay,
      isSupplier: isSupplier,
    );
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('تأیید ارسال پیامک دریافت/پرداخت'),
          content: SingleChildScrollView(
            child: Text(
              'پیامک زیر برای ${person.name} به شماره $phone ارسال شود؟\n\n$message',
            ),
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('تأیید و ارسال'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('لغو'),
            ),
          ],
        ),
      ),
    );
    if (confirmed != true) return;

    final sent = await SmsHelper.sendSms(
      number: phone,
      message: message,
      title: 'مشتری',
    );
    if (!context.mounted) return;
    Get.snackbar(
      sent ? 'ارسال پیامک' : 'خطا در ارسال پیامک',
      sent
          ? 'پیامک دریافت/پرداخت ارسال شد.'
          : (SmsHelper.lastError ?? 'ارسال پیامک انجام نشد.'),
    );
  }

  static Future<void> editPay(
    BuildContext context, {
    required Person person,
    required Pay pay,
    bool isSupplier = false,
  }) async {
    await addPay(
      context,
      person: person,
      existingPay: pay,
      isSupplier: isSupplier,
    );
  }

  static Future<void> settleCustomer(
    BuildContext context,
    Person person,
  ) async {
    final balance = person.summary.remain;
    if (balance == 0) {
      Get.snackbar('تسویه حساب', 'حساب این مشتری از قبل تسویه است.');
      return;
    }
    final customerOwes = balance > 0;

    final formKey = GlobalKey<FormState>();
    final discountController = TextEditingController();
    final amountController = TextEditingController(
      text: balance.abs().toFormattedString(),
    );
    String? validationMessage;
    final settlement = await showDialog<List<int>?>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: const Text('تسویه حساب مشتری'),
            content: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${customerOwes ? 'مانده بدهی مشتری' : 'مانده بستانکاری مشتری'}: ${balance.abs().toFormattedString()}',
                  ),
                  const SizedBox(height: 12),
                  if (customerOwes) ...[
                    AppMoneyInput(
                      controller: discountController,
                      label: 'مبلغ تخفیف',
                    ),
                    const SizedBox(height: 8),
                  ],
                  AppMoneyInput(
                    controller: amountController,
                    label: customerOwes ? 'مبلغ دریافتی' : 'مبلغ پرداختی',
                  ),
                  if (validationMessage != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      validationMessage!,
                      style: TextStyle(
                        color: Theme.of(dialogContext).colorScheme.error,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Text(
                    customerOwes
                        ? 'مبلغ تخفیف و دریافت را تا سقف مانده بدهی وارد کنید.'
                        : 'مبلغ پرداختی را تا سقف مانده بستانکاری وارد کنید.',
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text('انصراف'),
              ),
              ElevatedButton(
                onPressed: () {
                  if (!formKey.currentState!.validate()) return;
                  final discount = customerOwes
                      ? discountController.text.toIntFromFormatted()
                      : 0;
                  final amount = amountController.text.toIntFromFormatted();
                  if ((customerOwes && discount + amount > balance) ||
                      (customerOwes && discount == 0 && amount == 0) ||
                      (!customerOwes &&
                          (amount <= 0 || amount > balance.abs()))) {
                    setDialogState(() {
                      validationMessage = customerOwes
                          ? 'جمع تخفیف و دریافت نباید از مانده بدهی بیشتر باشد.'
                          : 'مبلغ پرداخت باید بیشتر از صفر و حداکثر برابر مانده بستانکاری باشد.';
                    });
                    return;
                  }
                  Navigator.of(dialogContext).pop([discount, amount]);
                },
                child: const Text('ثبت تسویه'),
              ),
            ],
          ),
        ),
      ),
    );
    discountController.dispose();
    amountController.dispose();
    if (settlement == null) return;
    final discount = settlement[0];
    final saved = await _payController.settleCustomer(
      person,
      discount,
      settlement[1],
    );
    if (context.mounted) {
      Get.snackbar(
        saved ? 'تسویه ثبت شد' : 'ثبت ناموفق',
        saved
            ? customerOwes
                  ? 'مبلغ دریافت و تخفیف ثبت شد.'
                  : 'مبلغ پرداخت ثبت شد.'
            : 'ثبت تسویه انجام نشد.',
      );
    }
  }

  static Future<void> addDiscount(
    BuildContext context,
    Invoice invoice,
    int totalRemain,
  ) async {
    final _formKey = GlobalKey<FormState>();
    TextEditingController amountController = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          double temp = totalRemain.abs() / 1000000;
          amountController.text =
              ((totalRemain.abs() - temp.toInt() * 1000000) + invoice.discount)
                  .toFormattedString();
          return Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
              title: Center(
                child: Text(
                  AppStrings.discount,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              content: SingleChildScrollView(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            AppStrings.remainStatus,
                            style: AppTheme.labelMedium(context),
                          ),
                          RemainStatus(remain: totalRemain.toInt()),
                        ],
                      ),
                      const SizedBox(height: AppDimensions.medium),
                      AppMoneyInput(
                        controller: amountController,
                        label: AppStrings.amount,
                        required: true,
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('لغو'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                  ),
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      var result = await _invoiceController.changeDiscount(
                        invoice,
                        amountController.text.toDoubleFromFormatted(),
                      );
                      _personController.selectPerson(
                        person: _personController.selectedPerson,
                      );
                      Navigator.pop(context);
                    }
                  },
                  child: const Text(AppStrings.save),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  static Future<Cheque?> addCheque(
    BuildContext context,
    Cheque cheque, {
    bool isOutgoing = false,
  }) {
    return showDialog<Cheque?>(
      context: context,
      useRootNavigator: false,
      builder: (_) => ChequeFormDialog(
        cheque: cheque,
        isOutgoing: isOutgoing,
      ),
    );
  }

  // فرم قبلی نگه داشته شده تا اطلاعات ویرایش‌های قبلی از بین نرود؛
  // مسیر فعال ثبت چک از ChequeFormDialog استفاده می‌کند.
  static Future<Cheque?> _legacyAddCheque(
    BuildContext context,
    Cheque cheque, {
    bool isOutgoing = false,
  }) async {
    int? configuredBankBalance;
    List<String> outgoingBankNames = [];
    if (isOutgoing) {
      final settings = Get.find<SettingController>();
      if (settings.banks.isEmpty) await settings.loadBanks();
      outgoingBankNames = settings.banks
          .map((bank) => bank.name.trim())
          .where((name) => name.isNotEmpty)
          .toList();
      if (settings.banks.isNotEmpty) {
        cheque.bank = outgoingBankNames.isNotEmpty
            ? outgoingBankNames.first
            : settings.banks.first.name;
        configuredBankBalance = settings.banks.fold<int>(
          0,
          (total, bank) => total + bank.balance,
        );
      }
    }
    final _formKey = GlobalKey<FormState>();
    TextEditingController bankController = TextEditingController(
      text: cheque.bank ?? "",
    );
    TextEditingController amountController = TextEditingController(
      text: cheque.amount > 0 ? cheque.amount.toFormattedString() : null,
    );
    TextEditingController codeController = TextEditingController(
      text: cheque.code ?? "",
    );
    TextEditingController seriesController = TextEditingController(
      text: cheque.serie ?? "",
    );
    TextEditingController ownerController = TextEditingController(
      text: cheque.owner,
    );

    amountController.addListener(() {
      cheque.amount = amountController.text.toIntFromFormatted();
    });
    codeController.addListener(() {
      cheque.code = codeController.text;
    });
    seriesController.addListener(() {
      cheque.serie = seriesController.text;
    });
    ownerController.addListener(() {
      cheque.owner = ownerController.text;
    });
    bankController.addListener(() {
      cheque.bank = bankController.text;
    });

    final result = await showDialog<Cheque?>(
      // این دیالوگ داخل فرم دریافت/پرداخت باز می‌شود. آن را روی همان
      // navigator محلی نگه می‌داریم تا هنگام بسته‌شدن، وابستگی‌های دیالوگ
      // والد در root navigator زودتر از فرزند deactivate نشوند.
      context: context,
      useRootNavigator: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
              title: Center(
                child: Text(
                  AppStrings.addCheque,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              insetPadding: const EdgeInsets.symmetric(horizontal: 24),
              content: SizedBox(
                width: double.maxFinite,
                child: SingleChildScrollView(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FormField<DateTime>(
                          initialValue: cheque.date,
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
                                    onPressed: () async {
                                      final selected =
                                          await showJalaliDatePickerDialog(
                                            context: context,
                                            useRootNavigator: false,
                                            selectedDate: Jalali.fromDateTime(
                                              cheque.date,
                                            ),
                                          );
                                      if (selected != null) {
                                        setState(() => cheque.date = selected);
                                        field.didChange(selected);
                                      }
                                    },
                                    child: Text(
                                      AppDate.shortDate(cheque.date),
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium,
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
                          controller: amountController,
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
                                  controller: codeController,
                                  label: AppStrings.chequeCode,
                                  required: true,
                                ),
                              ),
                              const SizedBox(width: AppDimensions.small),
                              Expanded(
                                child: AppNumberInput(
                                  controller: seriesController,
                                  label: AppStrings.chequeSeries,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppDimensions.medium),
                        if (isOutgoing && outgoingBankNames.isNotEmpty)
                          DropdownButtonFormField<String>(
                            value: outgoingBankNames.contains(cheque.bank)
                                ? cheque.bank
                                : outgoingBankNames.first,
                            decoration: InputDecoration(
                              labelText: AppStrings.bank,
                              labelStyle: AppTheme.labelMedium(context),
                            ),
                            items: outgoingBankNames
                                .map(
                                  (name) => DropdownMenuItem<String>(
                                    value: name,
                                    child: Text(name),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => cheque.bank = value);
                              }
                            },
                            validator: (value) => value == null || value.isEmpty
                                ? '${AppStrings.bank} ${AppStrings.enterField}'
                                : null,
                          )
                        else
                          AppNormalInput(
                            controller: bankController,
                            label: AppStrings.bank,
                            required: true,
                          ),
                        if (configuredBankBalance != null)
                          Align(
                            alignment: Alignment.centerRight,
                            child: Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                'موجودی بانک: ${configuredBankBalance.toFormattedString()} ریال',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.black54,
                                ),
                              ),
                            ),
                          ),
                        const SizedBox(height: AppDimensions.medium),
                        AppNormalInput(
                          controller: ownerController,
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
                  onPressed: () => Navigator.pop(context),
                  child: const Text(AppStrings.cancel),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                  ),
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      Navigator.pop(context, cheque);
                    }
                  },
                  child: const Text(AppStrings.save),
                ),
              ],
            ),
          );
        },
      ),
    );
    amountController.dispose();
    bankController.dispose();
    codeController.dispose();
    seriesController.dispose();
    ownerController.dispose();
    return result;
  }

  static Future<Cheque?> editChequeDetails(
    BuildContext context,
    Cheque cheque,
  ) async {
    final edited = cheque.copyWith();
    final formKey = GlobalKey<FormState>();
    final amountController = TextEditingController(
      text: edited.amount > 0 ? edited.amount.toFormattedString() : '',
    );
    final bankController = TextEditingController(text: edited.bank ?? '');
    final codeController = TextEditingController(text: edited.code ?? '');
    final seriesController = TextEditingController(text: edited.serie ?? '');
    final ownerController = TextEditingController(text: edited.owner);

    amountController.addListener(
      () => edited.amount = amountController.text.toIntFromFormatted(),
    );
    bankController.addListener(
      () => edited.bank = bankController.text.trim().isEmpty
          ? null
          : bankController.text.trim(),
    );
    codeController.addListener(
      () => edited.code = codeController.text.trim().isEmpty
          ? null
          : codeController.text.trim(),
    );
    seriesController.addListener(
      () => edited.serie = seriesController.text.trim().isEmpty
          ? null
          : seriesController.text.trim(),
    );
    ownerController.addListener(() => edited.owner = ownerController.text);

    final result = await showDialog<Cheque?>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            insetPadding: const EdgeInsets.symmetric(horizontal: 24),
            title: const Text('ویرایش جزئیات'),
            content: SizedBox(
              width: double.maxFinite,
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    children: [
                      FormField<DateTime>(
                        initialValue: edited.date,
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
                                  onPressed: () async {
                                    final selected =
                                        await showJalaliDatePickerDialog(
                                          context: context,
                                          selectedDate: Jalali.fromDateTime(
                                            edited.date,
                                          ),
                                        );
                                    if (selected != null) {
                                      setState(() => edited.date = selected);
                                      field.didChange(selected);
                                    }
                                  },
                                  child: Text(AppDate.shortDate(edited.date)),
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
                        controller: amountController,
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
                                controller: codeController,
                                label: AppStrings.chequeCode,
                                required: true,
                              ),
                            ),
                            const SizedBox(width: AppDimensions.small),
                            Expanded(
                              child: AppNumberInput(
                                controller: seriesController,
                                label: AppStrings.chequeSeries,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppDimensions.medium),
                      AppNormalInput(
                        controller: bankController,
                        label: AppStrings.bank,
                        required: true,
                      ),
                      const SizedBox(height: AppDimensions.medium),
                      AppNormalInput(
                        controller: ownerController,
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
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text(AppStrings.cancel),
              ),
              ElevatedButton(
                onPressed: () {
                  if (formKey.currentState?.validate() ?? false) {
                    Navigator.pop(dialogContext, edited);
                  }
                },
                child: const Text(AppStrings.save),
              ),
            ],
          ),
        ),
      ),
    );

    // صبر تا پایان انیمیشن خروج دیالوگ، سپس آزادسازی کنترلرهای فرم.
    await Future<void>.delayed(const Duration(milliseconds: 350));
    amountController.dispose();
    bankController.dispose();
    codeController.dispose();
    seriesController.dispose();
    ownerController.dispose();
    return result;
  }

  static Future<Cheque?> showCheque(BuildContext context, Cheque cheque) async {
    final _formKey = GlobalKey<FormState>();
    Cheque chequeTemp = cheque.copyWith();
    bool hasChange = false;

    return await showDialog<Cheque?>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          hasChange =
              cheque.status != chequeTemp.status ||
              cheque.amount != chequeTemp.amount ||
              cheque.date != chequeTemp.date ||
              cheque.bank != chequeTemp.bank ||
              cheque.bankCode != chequeTemp.bankCode ||
              cheque.code != chequeTemp.code ||
              cheque.serie != chequeTemp.serie ||
              cheque.owner != chequeTemp.owner ||
              cheque.receiver != chequeTemp.receiver ||
              cheque.receiverCode != chequeTemp.receiverCode ||
              cheque.sayad != chequeTemp.sayad;

          Future<void> editCurrentCheque() async {
            // فرم جزئیات را از کانتکست ناوبر اصلی باز کن تا
            // فرم تو‌در‌تو به inherited widgetهای AlertDialog قبلی وابسته نشود.
            final navigatorContext = Navigator.of(
              context,
              rootNavigator: true,
            ).context;
            final edited = await editChequeDetails(
              navigatorContext,
              chequeTemp,
            );
            if (edited != null) {
              try {
                final saved = await _payController.updateCheque(edited);
                if (!context.mounted) return;
                if (saved) {
                  setState(() => chequeTemp = edited);
                  Get.snackbar(
                    'ذخیره شد',
                    'جزئیات چک با موفقیت ذخیره شد',
                    snackPosition: SnackPosition.BOTTOM,
                  );
                } else {
                  Get.snackbar(
                    'خطا',
                    'ذخیره جزئیات چک انجام نشد',
                    snackPosition: SnackPosition.BOTTOM,
                  );
                }
              } catch (_) {
                if (!context.mounted) return;
                Get.snackbar(
                  'خطا',
                  'ذخیره جزئیات چک با خطا مواجه شد',
                  snackPosition: SnackPosition.BOTTOM,
                );
              }
            }
          }

          Future<void> deleteCurrentCheque() async {
            final receiver = chequeTemp.receiver?.trim();
            final beneficiary = receiver != null && receiver.isNotEmpty
                ? receiver
                : 'ثبت نشده';
            final issuer = chequeTemp.owner.trim().isEmpty
                ? 'ثبت نشده'
                : chequeTemp.owner.trim();
            final confirmed = await showDialog<bool>(
              context: context,
              builder: (dialogContext) => AlertDialog(
                title: const Text('حذف چک'),
                content: Text(
                  'آیا چک به مبلغ ${chequeTemp.amount.toFormattedString()} ریال '
                  'حذف شود؟\nذینفع: $beneficiary\nصادرکننده: $issuer',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext, false),
                    child: const Text(AppStrings.cancel),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext, true),
                    child: Text(
                      AppStrings.delete,
                      style: AppTheme.bodySmall(context)
                          .copyWith(color: AppColors.errorLight),
                    ),
                  ),
                ],
              ),
            );
            if (confirmed != true || !context.mounted) return;

            try {
              final deleted = await _payController.deleteCheque(chequeTemp);
              if (!context.mounted) return;
              if (deleted) {
                Navigator.pop(context, chequeTemp);
              } else {
                Get.snackbar(
                  'خطا',
                  'حذف چک انجام نشد',
                  snackPosition: SnackPosition.BOTTOM,
                );
              }
            } catch (_) {
              if (!context.mounted) return;
              Get.snackbar(
                'خطا',
                'حذف چک با خطا مواجه شد',
                snackPosition: SnackPosition.BOTTOM,
              );
            }
          }

          final nextChequeStatus = chequeTemp.status == Cheque.passed
              ? Cheque.wait
              : Cheque.passed;

          return Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
              title: Container(
                decoration: AppTheme.itemDecoration,
                padding: const EdgeInsets.all(AppDimensions.small),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AmountItemHorizontal(
                      title: AppStrings.chequeDate,
                      amount: AppDate.shortDate(chequeTemp.date),
                    ),
                    const SizedBox(height: AppDimensions.small),
                    AmountItemHorizontal(
                      title: AppStrings.amount,
                      amount: chequeTemp.amount.toFormattedString(),
                    ),
                    const SizedBox(height: AppDimensions.small),
                    AmountItemHorizontal(
                      title: AppStrings.bank,
                      amount: chequeTemp.bank ?? "-",
                    ),
                    const SizedBox(height: AppDimensions.small),
                    AmountItemHorizontal(
                      title: AppStrings.chequeOwner,
                      amount: chequeTemp.owner,
                    ),
                    const SizedBox(height: AppDimensions.small),
                  ],
                ),
              ),
              content: SingleChildScrollView(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppStrings.chequeStatus,
                            style: AppTheme.bodySmall(context),
                          ),
                          GestureDetector(
                            onTap: chequeTemp.status != Cheque.spent
                                ? () async {
                                    if (nextChequeStatus == Cheque.passed) {
                                      final confirmed = await showDialog<bool>(
                                        context: context,
                                        builder: (dialogContext) => AlertDialog(
                                          title: const Text('تأیید پاس شدن چک'),
                                          content: const Text(
                                            'آیا چک پاس شود؟',
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () => Navigator.pop(
                                                dialogContext,
                                                false,
                                              ),
                                              child: const Text(
                                                AppStrings.cancel,
                                              ),
                                            ),
                                            ElevatedButton(
                                              onPressed: () => Navigator.pop(
                                                dialogContext,
                                                true,
                                              ),
                                              child: const Text('بله'),
                                            ),
                                          ],
                                        ),
                                      );
                                      if (confirmed != true ||
                                          !context.mounted) {
                                        return;
                                      }
                                    }
                                    setState(() {
                                      chequeTemp.status = nextChequeStatus;
                                    });
                                  }
                                : null,
                            child: Chip(
                              label: Text(
                                nextChequeStatus == Cheque.passed
                                    ? 'پاس'
                                    : Cheque.wait,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppDimensions.medium),
                      Align(
                        alignment: Alignment.centerRight,
                        child: PopupMenuButton<String>(
                          tooltip: 'گزینه‌های بیشتر چک',
                          onSelected: (value) {
                            if (value == 'edit') {
                              editCurrentCheque();
                              return;
                            }
                            if (value == 'delete') {
                              if (!chequeTemp.deleteForbidden) {
                                deleteCurrentCheque();
                              }
                              return;
                            }
                            if (chequeTemp.status != Cheque.spent) {
                              setState(() => chequeTemp.status = value);
                            }
                          },
                          itemBuilder: (context) => [
                            const PopupMenuItem<String>(
                              value: 'edit',
                              child: ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: Icon(Icons.edit_outlined),
                                title: Text('ویرایش جزئیات'),
                              ),
                            ),
                            const PopupMenuDivider(),
                            PopupMenuItem<String>(
                              value: 'delete',
                              enabled: !chequeTemp.deleteForbidden,
                              child: const ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: Icon(Icons.delete_outline),
                                title: Text(AppStrings.delete),
                              ),
                            ),
                            const PopupMenuDivider(),
                            ...Cheque.statuses
                                .where(
                                  (status) =>
                                      status != Cheque.wait &&
                                      status != Cheque.passed,
                                )
                                .map(
                                  (status) => PopupMenuItem<String>(
                                    value: status,
                                    enabled: chequeTemp.status != Cheque.spent,
                                    child: Text(status),
                                  ),
                                ),
                          ],
                          child: OutlinedButton.icon(
                            onPressed: null,
                            icon: const Icon(Icons.more_horiz),
                            label: const Text('گزینه‌های بیشتر'),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppDimensions.large),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, cheque),
                  child: const Text(AppStrings.cancel),
                ),
                if (hasChange)
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                    ),
                    onPressed: () async {
                      if (!(_formKey.currentState?.validate() ?? true)) {
                        return;
                      }
                      try {
                        final saved = await _payController.updateCheque(
                          chequeTemp,
                        );
                        if (!context.mounted) return;
                        if (saved) {
                          Navigator.pop(context, chequeTemp);
                        } else {
                          Get.snackbar(
                            'خطا',
                            'ویرایش چک ذخیره نشد',
                            snackPosition: SnackPosition.BOTTOM,
                          );
                        }
                      } catch (error) {
                        if (!context.mounted) return;
                        Get.snackbar(
                          'خطا',
                          'ذخیره ویرایش چک با خطا مواجه شد',
                          snackPosition: SnackPosition.BOTTOM,
                        );
                      }
                    },
                    child: const Text(AppStrings.save),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  static Future<Cheque> chequesFilter(BuildContext context) async {
    return await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
              title: Text(AppStrings.chequesFilter),
              content: GetBuilder<PayController>(
                id: AppGetxId.chequeFilters,
                builder: (cont) {
                  return Wrap(
                    spacing: AppDimensions.small,
                    runSpacing: AppDimensions.small,
                    children: List.generate(
                      Cheque.statuses.length,
                      (index) => GestureDetector(
                        onTap: () => cont.checkStatus(Cheque.statuses[index]),
                        child: Chip(
                          backgroundColor:
                              _payController.chequeFilters.contains(
                                Cheque.statuses[index],
                              )
                              ? Colors.green
                              : null,
                          label: Text(Cheque.statuses[index]),
                        ),
                      ),
                    ),
                  );
                },
              ),
              actions: [
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: const Text(AppStrings.close),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/person_controller.dart';
import 'package:khesht/controllers/setting_controller.dart';
import 'package:khesht/controllers/ware_house_controller.dart';
import 'package:khesht/repositories/marketer_repository.dart';
import 'package:khesht/ui/dialogs/app_dialogs.dart';
import 'package:khesht/ui/items/bank_list_item.dart';
import 'package:khesht/services/statement_bank_settings.dart';
import 'package:khesht/ui/dialogs/backup_dialog.dart';
import 'package:khesht/utils/colors.dart';
import 'package:khesht/utils/dimensions.dart';
import 'package:khesht/utils/getx_id.dart';
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/theme.dart';

class SettingScreen extends StatefulWidget {
  const SettingScreen({super.key});

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _MarketerSmsPhoneDialog extends StatefulWidget {
  const _MarketerSmsPhoneDialog({required this.initial});
  final String initial;
  @override
  State<_MarketerSmsPhoneDialog> createState() =>
      _MarketerSmsPhoneDialogState();
}

class _MarketerSmsPhoneDialogState extends State<_MarketerSmsPhoneDialog> {
  final _form = GlobalKey<FormState>();
  late final _phone = TextEditingController(text: widget.initial);
  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: AlertDialog(
      title: const Text('شماره دریافت رونوشت پیامک'),
      content: Form(
        key: _form,
        child: TextFormField(
          controller: _phone,
          keyboardType: TextInputType.phone,
          textDirection: TextDirection.ltr,
          decoration: const InputDecoration(labelText: 'شماره برنامه اصلی'),
          validator: (value) =>
              RegExp(r'^\+?[0-9]{7,15}$').hasMatch(value?.trim() ?? '')
              ? null
              : 'شماره معتبر وارد کنید.',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('انصراف'),
        ),
        FilledButton(
          onPressed: () {
            if (_form.currentState!.validate())
              Navigator.pop(context, _phone.text.trim());
          },
          child: const Text('ذخیره'),
        ),
      ],
    ),
  );
}

class _SettingScreenState extends State<SettingScreen> {
  final SettingController _settingController = Get.find();
  final PersonController _personController = Get.find();
  final WareHouseController _wareHouseController = Get.find();

  @override
  void initState() {
    super.initState();
    _settingController.loadBanks();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: ListView(
        padding: const EdgeInsets.all(AppDimensions.medium),
        children: [
          _sectionTitle(
            context,
            Icons.tune_rounded,
            AppStrings.generalSettings,
          ),
          const SizedBox(height: AppDimensions.small),
          Card(
            child: ListTile(
              leading: const Icon(Icons.sms_outlined),
              title: const Text('شماره دریافت پیامک فاکتور بازاریابان'),
              subtitle: Text(
                Get.find<MarketerRepository>().mainSmsPhone,
                textDirection: TextDirection.ltr,
              ),
              trailing: const Icon(Icons.edit_outlined),
              onTap: _editMarketerSmsPhone,
            ),
          ),
          const SizedBox(height: AppDimensions.small),
          Container(
            decoration: AppTheme.itemDecoration,
            child: ListTile(
              leading: const Icon(Icons.backup_outlined),
              title: const Text('پشتیبان اطلاعات'),
              subtitle: const Text(
                'ذخیرهٔ خودکار سه نوبت روزانه و بازیابی نسخه‌های سه روز اخیر',
              ),
              trailing: const Icon(Icons.chevron_left_rounded),
              onTap: () => showDialog<void>(
                context: context,
                builder: (_) => const BackupDialog(),
              ),
            ),
          ),
          Container(
            decoration: AppTheme.itemDecoration,
            child: Obx(
              () => SwitchListTile(
                secondary: const Icon(Icons.inventory_2_outlined),
                title: const Text(AppStrings.onlyNonZeroWareHouseWares),
                subtitle: const Text(AppStrings.onlyNonZeroWareHouseWaresHint),
                value: _wareHouseController.justNoneZero.value,
                activeColor: AppColors.primaryColor,
                onChanged: _wareHouseController.setJustNoneZero,
              ),
            ),
          ),
          const SizedBox(height: AppDimensions.small),
          Container(
            decoration: AppTheme.itemDecoration,
            child: GetBuilder<SettingController>(
              id: SettingController.monthlyDisplayUnitUpdateId,
              builder: (controller) => ListTile(
                leading: const Icon(Icons.calculate_outlined),
                title: const Text('واحد نمایش مبالغ آنالیز ماهانه'),
                subtitle: Text(
                  'هر ${controller.monthlyDisplayUnit.toFormattedString()} ریال = ۱ واحد',
                ),
                trailing: const Icon(Icons.chevron_left_rounded),
                onTap: _editMonthlyDisplayUnit,
              ),
            ),
          ),
          const SizedBox(height: AppDimensions.small),
          Container(
            decoration: AppTheme.itemDecoration,
            child: ListTile(
              leading: const Icon(Icons.account_balance_outlined),
              title: const Text('اطلاعات بانکی صورتحساب'),
              subtitle: const Text(
                'ثبت شماره کارت، شماره شبا و نام بانک برای صورتحساب بدهکار',
              ),
              trailing: const Icon(Icons.edit_outlined),
              onTap: _editStatementBankInfo,
            ),
          ),
          const SizedBox(height: AppDimensions.extraLarge),
          _sectionTitle(
            context,
            Icons.call_received_rounded,
            'مرتب‌سازی با فعالیت‌های جدید',
          ),
          Container(
            decoration: AppTheme.itemDecoration,
            child: ListTile(
              leading: const Icon(Icons.call_received_rounded),
              title: const Text('دسترسی تاریخچه تماس'),
              subtitle: const Text(
                'پنج مشتری دارای جدیدترین تماس، پیامک یا فاکتور، به‌ترتیب جدیدترین فعالیت در ابتدای فهرست نمایش داده می‌شوند.',
              ),
              trailing: const Icon(Icons.chevron_left_rounded),
              onTap: () async {
                final updated = await _personController
                    .refreshIncomingCallPriority(
                      showPermissionMessage: true,
                      forcePermissionRequest: true,
                    );
                if (updated) {
                  Get.snackbar(
                    'دسترسی تماس‌ها',
                    'مرتب‌سازی پنج مشتری اول بر اساس جدیدترین فعالیت به‌روز شد.',
                  );
                }
              },
            ),
          ),
          const SizedBox(height: AppDimensions.extraLarge),
          _sectionTitle(context, Icons.sms_outlined, AppStrings.bankMessages),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  AppStrings.bankMessagesHint,
                  style: AppTheme.bodySmall(context),
                ),
              ),
              TextButton.icon(
                onPressed: () => AppDialogs.addBank(
                  context,
                  then: _settingController.addBank,
                ),
                icon: const Icon(Icons.add),
                label: const Text(AppStrings.add),
              ),
            ],
          ),
          AppTheme.horeizentalLine(context),
          GetBuilder<SettingController>(
            id: AppGetxId.bankList,
            builder: (controller) {
              if (controller.waitBanks) {
                return const Padding(
                  padding: EdgeInsets.all(AppDimensions.medium),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (controller.banks.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.all(AppDimensions.medium),
                  child: Text(
                    AppStrings.noBankMessages,
                    textAlign: TextAlign.center,
                    style: AppTheme.bodySmall(context),
                  ),
                );
              }
              return Column(
                children: List.generate(
                  controller.banks.length,
                  (index) => BankListItem(bank: controller.banks[index]),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _editMarketerSmsPhone() async {
    final repository = Get.find<MarketerRepository>();
    final phone = await showDialog<String>(
      context: context,
      builder: (_) => _MarketerSmsPhoneDialog(initial: repository.mainSmsPhone),
    );
    if (phone == null) return;
    try {
      await repository.setMainSmsPhone(phone);
      if (mounted) setState(() {});
    } catch (_) {
      Get.snackbar('تنظیم پیامک بازاریابان', 'ذخیرهٔ شماره انجام نشد.');
    }
  }

  Future<void> _editMonthlyDisplayUnit() async {
    final inputController = TextEditingController(
      text: _settingController.monthlyDisplayUnit.toString(),
    );
    final formKey = GlobalKey<FormState>();
    final value = await showDialog<int>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('واحد نمایش مبالغ'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: inputController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(
              labelText: 'هر چند ریال برابر یک واحد باشد؟',
            ),
            validator: (text) {
              final amount = int.tryParse(text ?? '');
              return amount == null || amount <= 0
                  ? 'یک عدد بزرگ‌تر از صفر وارد کنید'
                  : null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('انصراف'),
          ),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState?.validate() ?? false) {
                Navigator.pop(dialogContext, int.parse(inputController.text));
              }
            },
            child: const Text(AppStrings.save),
          ),
        ],
      ),
    );
    inputController.dispose();
    if (value == null) return;
    final saved = await _settingController.setMonthlyDisplayUnit(value);
    if (!saved && mounted) {
      Get.snackbar('تنظیمات', 'ذخیرهٔ واحد نمایش انجام نشد');
    }
  }

  Future<void> _editStatementBankInfo() async {
    final info = _settingController.statementBankInfo;
    final formKey = GlobalKey<FormState>();
    final cardController = TextEditingController(text: info.cardNumber);
    final shebaController = TextEditingController(text: info.shebaNumber);
    final bankController = TextEditingController(text: info.bankName);

    final value = await showDialog<StatementBankInfo>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('اطلاعات بانکی صورتحساب'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: cardController,
                  keyboardType: TextInputType.number,
                  textDirection: TextDirection.ltr,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(labelText: 'شماره کارت'),
                  validator: (text) => text?.trim().isEmpty == true
                      ? 'شماره کارت را وارد کنید.'
                      : null,
                ),
                TextFormField(
                  controller: shebaController,
                  keyboardType: TextInputType.number,
                  textDirection: TextDirection.ltr,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(labelText: 'شماره شبا'),
                  validator: (text) => text?.trim().isEmpty == true
                      ? 'شماره شبا را وارد کنید.'
                      : null,
                ),
                TextFormField(
                  controller: bankController,
                  decoration: const InputDecoration(
                    labelText: 'نام بانک / صاحب حساب',
                  ),
                  validator: (text) => text?.trim().isEmpty == true
                      ? 'نام بانک یا صاحب حساب را وارد کنید.'
                      : null,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('انصراف'),
          ),
          FilledButton(
            onPressed: () {
              if (!(formKey.currentState?.validate() ?? false)) return;
              Navigator.pop(
                dialogContext,
                StatementBankInfo(
                  cardNumber: cardController.text.trim(),
                  shebaNumber: shebaController.text.trim(),
                  bankName: bankController.text.trim(),
                ),
              );
            },
            child: const Text(AppStrings.save),
          ),
        ],
      ),
    );

    // showDialog completes as soon as Navigator.pop is called, while the
    // dialog route is still deactivating.  Wait for that transition before
    // disposing its controllers or notifying GetX, otherwise Flutter can
    // hit InheritedElement.debugDeactivated on Android.
    await Future<void>.delayed(const Duration(milliseconds: 350));
    cardController.dispose();
    shebaController.dispose();
    bankController.dispose();
    if (value == null) return;

    final saved = await _settingController.setStatementBankInfo(value);
    if (!saved && mounted) {
      Get.snackbar('تنظیمات', 'ذخیرهٔ اطلاعات بانکی انجام نشد.');
    }
  }

  Widget _sectionTitle(BuildContext context, IconData icon, String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppDimensions.small),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primaryColor),
          const SizedBox(width: AppDimensions.medium),
          Text(title, style: AppTheme.titleMedium(context)),
        ],
      ),
    );
  }
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/main_controller.dart';
import 'package:khesht/controllers/sync_controller.dart';
import 'package:khesht/services/sms_helper.dart';
import 'package:khesht/services/sms_routing_settings.dart';
import 'package:khesht/controllers/ware_controller.dart';
import 'package:khesht/controllers/ware_house_controller.dart';
import 'package:khesht/repositories/person_repository.dart';
import 'package:khesht/ui/dialogs/backup_dialog.dart';
import 'package:khesht/utils/constants.dart';
import 'package:khesht/utils/strings.dart';

class AppDrawer extends StatefulWidget {
  const AppDrawer({super.key});

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  final MainController controller = Get.find<MainController>();
  final SyncController _syncController = Get.find<SyncController>();
  final WareController _wareController = Get.find();
  final WareHouseController _wareHouseController = Get.find();
  final TextEditingController _personalPhoneController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadSmsSettings();
  }

  @override
  void dispose() {
    _personalPhoneController.dispose();
    super.dispose();
  }

  Future<void> _loadSmsSettings() async {
    await SmsRoutingSettings.ensureLoaded();
    if (!mounted) return;
    _personalPhoneController.text = SmsRoutingSettings.personalPhone;
    setState(() {});
  }

  String _normalizedPhone(String value) => SmsHelper.normalizeNumber(value);

  bool _isValidPhone(String value) =>
      RegExp(r'^\+?[0-9]{7,15}$').hasMatch(_normalizedPhone(value));

  Future<void> _savePersonalPhone() async {
    final phone = _normalizedPhone(_personalPhoneController.text);
    if (!_isValidPhone(phone)) {
      Get.snackbar('شمارهٔ شخصی', 'یک شمارهٔ موبایل معتبر وارد کنید.');
      return;
    }
    await SmsRoutingSettings.setPersonalPhone(phone);
    _personalPhoneController.value = TextEditingValue(
      text: phone,
      selection: TextSelection.collapsed(offset: phone.length),
    );
    if (mounted) {
      Get.snackbar('تنظیم پیامک', 'شمارهٔ دریافت پیامک ذخیره شد.');
    }
  }

  Future<void> _changeSmsRouting(bool enabled) async {
    if (!enabled && !_isValidPhone(_personalPhoneController.text)) {
      Get.snackbar(
        'تنظیم پیامک',
        'قبل از خاموش‌کردن، شمارهٔ شخصی دریافت پیامک را ثبت کنید.',
      );
      return;
    }
    if (!enabled) {
      await SmsRoutingSettings.setPersonalPhone(
        _normalizedPhone(_personalPhoneController.text),
      );
    }
    await SmsRoutingSettings.setEnabled(enabled);
  }

  void _startManualSync() {
    Navigator.pop(context);
    unawaited(_syncController.startSyncing(force: true, manual: true));
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        children: [
          DrawerHeader(
            child: Stack(
              children: [
                const Align(
                  alignment: Alignment.center,
                  child: Text(AppStrings.appTitle),
                ),
                Align(
                  alignment: Alignment.topLeft,
                  child: IconButton(
                    tooltip: ScreenNames.setting,
                    icon: const Icon(Icons.settings_outlined),
                    onPressed: () {
                      Navigator.pop(context);
                      controller.to(ScreenNames.setting);
                    },
                  ),
                ),
              ],
            ),
          ),
          ValueListenableBuilder<SmsRoutingState>(
            valueListenable: SmsRoutingSettings.notifier,
            builder: (context, smsState, _) => Column(
              children: [
                const Divider(),
                SwitchListTile(
                  secondary: Icon(
                    smsState.enabled
                        ? Icons.sms_outlined
                        : Icons.sms_failed_outlined,
                  ),
                  title: const Text('ارسال پیامک به مخاطب'),
                  subtitle: Text(
                    smsState.enabled
                        ? 'پیامک به شمارهٔ اصلی مخاطب ارسال می‌شود.'
                        : 'پیامک‌ها به شمارهٔ زیر ارسال می‌شوند.',
                  ),
                  value: smsState.enabled,
                  onChanged: _changeSmsRouting,
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: TextField(
                    controller: _personalPhoneController,
                    keyboardType: TextInputType.phone,
                    textDirection: TextDirection.ltr,
                    decoration: InputDecoration(
                      labelText: 'شمارهٔ شخصی دریافت پیامک',
                      prefixIcon: const Icon(Icons.phone_android_outlined),
                      suffixIcon: IconButton(
                        tooltip: 'ذخیره شماره',
                        icon: const Icon(Icons.save_outlined),
                        onPressed: _savePersonalPhone,
                      ),
                    ),
                    onSubmitted: (_) => _savePersonalPhone(),
                  ),
                ),
              ],
            ),
          ),
          ListTile(
            title: const Text(ScreenNames.wareHouses),
            onTap: () async {
              Navigator.pop(context);
              await _wareHouseController.loadWarehouseInventory();
              if (_wareHouseController.warehouseInventory.isEmpty) {
                Get.snackbar('انبار', 'انبار فعالی برای نمایش وجود ندارد.');
                return;
              }
              final warehouse = _wareHouseController.warehouseInventory
                  .firstWhere(
                    (item) => item.name.trim() == 'انبار آجر',
                    orElse: () => _wareHouseController.warehouseInventory.first,
                  );
              await _wareHouseController.selectWareHouse(warehouse);
              controller.to(ScreenNames.wareHouse);
            },
          ),
          ListTile(
            title: const Text(ScreenNames.wares),
            onTap: () {
              _wareController.changeSelectMode(false);
              controller.to(ScreenNames.factories);
            },
          ),
          ListTile(
            leading: const Icon(Icons.backup_outlined),
            title: const Text('پشتیبان اطلاعات'),
            onTap: () {
              Navigator.pop(context);
              Future<void>.delayed(Duration.zero, () {
                Get.dialog(const BackupDialog());
              });
            },
          ),
          Obx(() {
            final syncing = _syncController.syncing.value;
            final pending = _syncController.allPendingCount();
            final waitSeconds = _syncController.syncWaitSeconds.value;
            final hasIssues = _syncController.syncingIssues.isNotEmpty;
            final subtitle = syncing.isNotEmpty
                ? syncing
                : waitSeconds > 0
                ? 'تلاش بعدی: ${waitSeconds}s'
                : pending > 0
                ? 'ارسال‌نشده: $pending'
                : hasIssues
                ? 'ارسال ناموفق'
                : 'همه اطلاعات به‌روز است';
            return ListTile(
              leading: Icon(
                hasIssues
                    ? Icons.sync_problem_outlined
                    : syncing.isNotEmpty || pending > 0 || waitSeconds > 0
                    ? Icons.sync_outlined
                    : Icons.cloud_done_outlined,
                color: hasIssues ? Colors.redAccent : null,
              ),
              title: const Text('اطلاعات ارسال به سرور'),
              subtitle: Text(subtitle),
              trailing: IconButton(
                tooltip: 'ارسال به سرور',
                icon: const Icon(Icons.cloud_upload_outlined),
                onPressed: _startManualSync,
              ),
              onTap: () {
                Navigator.pop(context);
                if (!controller.syncBox.value) controller.showSyncBox();
              },
            );
          }),
        ],
      ),
    );
  }
}

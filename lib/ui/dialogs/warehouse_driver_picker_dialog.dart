import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/person_controller.dart';
import 'package:khesht/services/incoming_calls_service.dart';

class WarehouseDriverSelection {
  final String name;
  final String phone;
  final String? uuid;

  const WarehouseDriverSelection({
    required this.name,
    required this.phone,
    this.uuid,
  });
}

class WarehouseDriverPickerDialog {
  static Future<WarehouseDriverSelection?> _showManualEntry(
    BuildContext context,
  ) async {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    var nameMissing = false;
    var phoneMissing = false;
    final selection = await showDialog<WarehouseDriverSelection>(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: StatefulBuilder(
          builder: (context, setState) => AlertDialog(
            title: const Text('ثبت دستی راننده'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                autofocus: true,
                textInputAction: TextInputAction.next,
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.right,
                decoration: InputDecoration(
                  labelText: 'نام راننده',
                  errorText: nameMissing ? 'نام راننده را وارد کنید.' : null,
                ),
                onChanged: (_) {
                  if (nameMissing) setState(() => nameMissing = false);
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                textDirection: TextDirection.ltr,
                decoration: InputDecoration(
                  labelText: 'شماره تماس',
                  errorText: phoneMissing ? 'شماره تماس را وارد کنید.' : null,
                ),
                onChanged: (_) {
                  if (phoneMissing) setState(() => phoneMissing = false);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('انصراف'),
            ),
            FilledButton(
              onPressed: () {
                final name = nameController.text.trim();
                final phone = phoneController.text.trim();
                if (name.isEmpty || phone.isEmpty) {
                  setState(() {
                    nameMissing = name.isEmpty;
                    phoneMissing = phone.isEmpty;
                  });
                  return;
                }
                Navigator.pop(
                  dialogContext,
                  WarehouseDriverSelection(name: name, phone: phone),
                );
              },
              child: const Text('ثبت راننده'),
            ),
          ],
          ),
        ),
      ),
    );
    nameController.dispose();
    phoneController.dispose();
    return selection;
  }

  static Future<WarehouseDriverSelection?> show(BuildContext context) async {
    List<RecentCall> calls;
    try {
      calls = await IncomingCallsService.readRecentCalls();
    } catch (_) {
      if (context.mounted) {
        Get.snackbar(
          'گزارش تماس‌ها',
          'خواندن گزارش تماس‌ها ممکن نشد. دسترسی تاریخچه تماس را بررسی کنید.',
        );
      }
      calls = [];
    }
    if (!context.mounted) return null;

    final uniqueCalls = <String, RecentCall>{};
    for (final call in calls) {
      uniqueCalls.putIfAbsent(call.number, () => call);
    }
    const manualEntry = '__manual_driver_entry__';
    final selectedEntry = await showDialog<Object?>(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('انتخاب راننده'),
        content: SizedBox(
          width: double.maxFinite,
          height: 380,
          child: uniqueCalls.isEmpty
              ? const Center(child: Text('شماره‌ای در گزارش تماس‌ها نیست.'))
              : ListView.separated(
                  itemCount: uniqueCalls.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final call = uniqueCalls.values.elementAt(index);
                    return ListTile(
                      leading: const Icon(Icons.call_outlined),
                      title: Text(call.contactName ?? call.number),
                      subtitle: call.contactName == null
                          ? null
                          : Text(
                              call.number,
                              textDirection: TextDirection.ltr,
                            ),
                      onTap: () => Navigator.pop(dialogContext, call),
                    );
                  },
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, manualEntry),
            child: const Text('ورود دستی'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('انصراف'),
          ),
        ],
        ),
      ),
    );
    if (selectedEntry == null || !context.mounted) return null;
    if (selectedEntry == manualEntry) {
      return _showManualEntry(context);
    }
    final selectedCall = selectedEntry as RecentCall;

    final nameController = TextEditingController();
    var nameMissing = false;
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: StatefulBuilder(
          builder: (context, setState) => AlertDialog(
            title: const Text('ثبت نام راننده'),
          content: TextField(
            controller: nameController,
            autofocus: true,
            textInputAction: TextInputAction.done,
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.right,
            decoration: InputDecoration(
              labelText: 'نام راننده',
              errorText: nameMissing ? 'نام راننده را وارد کنید.' : null,
            ),
            onChanged: (_) {
              if (nameMissing) setState(() => nameMissing = false);
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('انصراف'),
            ),
            FilledButton(
              onPressed: () {
                if (nameController.text.trim().isEmpty) {
                  setState(() => nameMissing = true);
                  return;
                }
                Navigator.pop(dialogContext, nameController.text.trim());
              },
              child: const Text('ادامه'),
            ),
          ],
          ),
        ),
      ),
    );
    nameController.dispose();
    if (name == null || !context.mounted) return null;

    final saveForLater = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('ذخیره راننده'),
        content: Text(
          'راننده «$name» برای دفعات بعد ذخیره شود؟',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('خیر، فقط همین سفارش'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('بله، ذخیره شود'),
          ),
        ],
        ),
      ),
    );
    if (!context.mounted) return null;

    if (saveForLater == true) {
      try {
        final personController = Get.find<PersonController>();
        final savedDriver = await personController.registerDriverForPhone(
          phoneNumber: selectedCall.number,
          name: name,
        );
        return WarehouseDriverSelection(
          name: savedDriver.name.trim().isEmpty ? name : savedDriver.name,
          phone: selectedCall.number,
          uuid: savedDriver.uuid,
        );
      } catch (error) {
        Get.snackbar('ذخیره راننده', error.toString());
      }
    }

    return WarehouseDriverSelection(
      name: name,
      phone: selectedCall.number,
    );
  }
}

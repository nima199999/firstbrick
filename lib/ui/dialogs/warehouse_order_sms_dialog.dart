import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/ware_controller.dart';
import 'package:khesht/controllers/ware_house_controller.dart';
import 'package:khesht/models/pending_warehouse_order_model.dart';
import 'package:khesht/services/sms_helper.dart';

class WarehouseOrderSmsDialog {
  static Future<void> show(
    BuildContext context,
    PendingWarehouseOrder order,
  ) async {
    final supplierPhones = <String>{
      ...order.recipientPhones.map((phone) => phone.trim()),
      order.supplierPhone.trim(),
    }..removeWhere((phone) => phone.isEmpty);
    final driverPhone = order.driverPhone?.trim() ?? '';
    final targets = <_SmsTarget>[
      if (supplierPhones.isNotEmpty)
        _SmsTarget(
          title: 'تأمین‌کننده',
          subtitle: supplierPhones.join('، '),
          phones: supplierPhones.toList(),
          message: _supplierMessage(order),
        ),
      if (driverPhone.isNotEmpty)
        _SmsTarget(
          title: order.driverName?.trim().isNotEmpty == true
              ? 'راننده ${order.driverName!.trim()}'
              : 'راننده',
          subtitle: driverPhone,
          phones: [driverPhone],
          message: _driverMessage(order),
        ),
    ];

    if (targets.isEmpty) {
      Get.snackbar('ارسال پیامک', 'شماره تأمین‌کننده یا راننده ثبت نشده است.');
      return;
    }

    final selectedTargetsResult = await showDialog<List<_SmsTarget>>(
      context: context,
      builder: (dialogContext) {
        final selected = <_SmsTarget>{...targets};
        return StatefulBuilder(
          builder: (context, setState) => AlertDialog(
            title: const Text('انتخاب گیرندگان پیامک'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: targets
                  .map(
                    (item) => CheckboxListTile(
                      value: selected.contains(item),
                      controlAffinity: ListTileControlAffinity.leading,
                      secondary: Icon(
                        item.title.startsWith('راننده')
                            ? Icons.local_shipping_outlined
                            : Icons.storefront_outlined,
                      ),
                      title: Text(item.title),
                      subtitle: Text(item.subtitle),
                      onChanged: (value) => setState(() {
                        if (value == true) {
                          selected.add(item);
                        } else {
                          selected.remove(item);
                        }
                      }),
                    ),
                  )
                  .toList(),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('انصراف'),
              ),
              FilledButton(
                onPressed: selected.isEmpty
                    ? null
                    : () => Navigator.pop(dialogContext, selected.toList()),
                child: const Text('پیش‌نمایش'),
              ),
            ],
          ),
        );
      },
    );
    if (selectedTargetsResult == null ||
        selectedTargetsResult.isEmpty ||
        !context.mounted) {
      return;
    }

    var selectedTargets = selectedTargetsResult;
    var effectiveOrder = order;
    if (selectedTargets.any((target) => target.title.startsWith('راننده'))) {
      final availableAddresses = <String, String>{
        ...effectiveOrder.factoryAddresses,
      };
      if (Get.isRegistered<WareController>()) {
        final wareController = Get.find<WareController>();
        await wareController.loadFactories();
        if (!context.mounted) return;
        for (final factory in wareController.factories) {
          final name = factory.name.trim();
          final address = factory.address?.trim() ?? '';
          if (name.isNotEmpty && address.isNotEmpty) {
            availableAddresses[name] = address;
          }
        }
      }

      final initialAddresses = <String, String>{
        ...effectiveOrder.selectedFactoryAddresses,
      };
      if (initialAddresses.isEmpty) {
        for (final item in effectiveOrder.items) {
          final name = item.factoryName.trim();
          final address = availableAddresses[name];
          if (name.isNotEmpty && address != null && address.isNotEmpty) {
            initialAddresses[name] = address;
          }
        }
      }
      final selectedAddresses = await _selectFactoryAddresses(
        context,
        availableAddresses,
        initialAddresses,
      );
      if (selectedAddresses == null || !context.mounted) return;

      effectiveOrder = effectiveOrder.copyWith(
        factoryAddresses: availableAddresses,
        selectedFactoryAddresses: selectedAddresses,
      );
      if (Get.isRegistered<WareHouseController>()) {
        await Get.find<WareHouseController>().updatePendingWarehouseOrder(
              effectiveOrder,
            );
      }
      if (!context.mounted) return;
      selectedTargets = selectedTargets
          .map(
            (target) => target.title.startsWith('راننده')
                ? _SmsTarget(
                    title: target.title,
                    subtitle: target.subtitle,
                    phones: target.phones,
                    message: _driverMessage(effectiveOrder),
                  )
                : target,
          )
          .toList();
    }

    final shouldSend = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('پیش‌نمایش پیامک‌ها'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final target in selectedTargets) ...[
                Text(
                  target.title,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                SelectableText(
                  target.message,
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,
                ),
                if (target != selectedTargets.last) const Divider(height: 24),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('خیر'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('بلی، ارسال شود'),
          ),
        ],
      ),
    );
    if (shouldSend != true) return;

    final failed = <String>[];
    for (final target in selectedTargets) {
      for (final phone in target.phones) {
        if (!await SmsHelper.sendSms(
          number: phone,
          message: target.message,
        )) {
          failed.add('${target.title}:$phone');
        }
      }
    }
    if (!context.mounted) return;
    Get.snackbar(
      'ارسال پیامک سفارش',
      failed.isEmpty
          ? 'پیامک برای گیرندگان انتخاب‌شده ارسال شد.'
          : 'ارسال بعضی پیامک‌ها انجام نشد.',
    );
  }

  static String _supplierMessage(PendingWarehouseOrder order) {
    return [
      'همکار گرامی لیست اقلام زیر برای بارگیری بحضورتان ارسال میگردد',
      ..._itemLines(order),
    ].join('\n');
  }

  static String _driverMessage(PendingWarehouseOrder order) {
    final addresses = order.selectedFactoryAddresses.isNotEmpty
        ? order.selectedFactoryAddresses
        : order.factoryAddresses;
    final addressLines = addresses.entries
        .map((entry) => '${entry.key}: ${entry.value}')
        .toList();
    return [
      'راننده گرامی اقلام زیر برای بارگیری را با دقت شمارش کرده و تحویل بگیرید.',
      if (addressLines.isNotEmpty) ...[
        'آدرس محل بارگیری:',
        ...addressLines.map((line) => '- $line'),
      ],
      ..._itemLines(order),
    ].join('\n');
  }

  static Iterable<String> _itemLines(PendingWarehouseOrder order) {
    return order.items.asMap().entries.map((entry) {
      final item = entry.value;
      final group = item.categoryName.trim();
      final name = item.displayName.trim();
      final itemName = [
        if (group.isNotEmpty) group,
        if (name.isNotEmpty) name,
      ].join(' - ');
      final quantity = item.qty == item.qty.roundToDouble()
          ? item.qty.toInt().toString()
          : item.qty.toString();
      return '${entry.key + 1}-$itemName $quantity ${item.unit}';
    });
  }

  static Future<Map<String, String>?> _selectFactoryAddresses(
    BuildContext context,
    Map<String, String> availableAddresses,
    Map<String, String> initialAddresses,
  ) {
    if (availableAddresses.isEmpty) {
      Get.snackbar('آدرس محل بارگیری', 'برای شرکت‌ها آدرسی ثبت نشده است.');
      return Future.value(initialAddresses);
    }

    return showDialog<Map<String, String>>(
      context: context,
      builder: (dialogContext) {
        final selectedNames = <String>{
          ...initialAddresses.keys.where(availableAddresses.containsKey),
        };
        final entries = availableAddresses.entries.toList();
        return StatefulBuilder(
          builder: (context, setState) => AlertDialog(
            title: const Text('انتخاب آدرس محل بارگیری'),
            content: SizedBox(
              width: double.maxFinite,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 420),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: entries.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final entry = entries[index];
                    return CheckboxListTile(
                      value: selectedNames.contains(entry.key),
                      controlAffinity: ListTileControlAffinity.leading,
                      title: Text(entry.key),
                      subtitle: Text(entry.value),
                      onChanged: (value) => setState(() {
                        if (value == true) {
                          selectedNames.add(entry.key);
                        } else {
                          selectedNames.remove(entry.key);
                        }
                      }),
                    );
                  },
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('انصراف'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(
                  dialogContext,
                  <String, String>{
                    for (final name in selectedNames)
                      name: availableAddresses[name]!,
                  },
                ),
                child: const Text('تأیید آدرس‌ها'),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SmsTarget {
  final String title;
  final String subtitle;
  final List<String> phones;
  final String message;

  const _SmsTarget({
    required this.title,
    required this.subtitle,
    required this.phones,
    required this.message,
  });
}

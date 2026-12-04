import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/invoice_controller.dart';
import 'package:khesht/controllers/ware_controller.dart';
import 'package:khesht/models/address_model.dart';
import 'package:khesht/models/invoice_model.dart';
import 'package:khesht/models/message_model.dart';
import 'package:khesht/models/person_model.dart';
import 'package:khesht/services/android_service.dart';
import 'package:khesht/services/sms_helper.dart';
import 'package:khesht/ui/dialogs/customer_dialogs.dart';
import 'package:khesht/utils/colors.dart';
import 'package:khesht/utils/dimensions.dart';
import 'package:khesht/utils/getx_id.dart';
import 'package:khesht/utils/fonts.dart';
import 'package:khesht/utils/syncing_progress_status.dart';
import 'package:khesht/utils/theme.dart';

import '../../services/sms_message_generator.dart';
import '../../utils/strings.dart';

typedef SmsContact = ({String label, String phone});

class InvoiceDialogs {
  static final InvoiceController _invoiceController = Get.find();

  static deleteSelectedFactors(BuildContext context, {Function()? then}) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Directionality(
            textDirection: TextDirection.rtl,
            child: Text(
              AppStrings.deleteSelectedInvoice,
              style: AppTheme.titleMedium(context),
            ),
          ),
          content: Directionality(
            textDirection: TextDirection.rtl,
            child: SizedBox(
              height: AppDimensions.dialogHeight,
              width: AppDimensions.dialogWidth,
              child: GetBuilder<WareController>(
                id: AppGetxId.selectWareDialog,
                builder: (cont) {
                  return ListView(
                    children: [
                      //انتخاب رنگ
                      Text(
                        AppStrings.deleteSelectedInvoiceMessage,
                        style: AppTheme.titleSmall(context),
                      ),
                    ],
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
              child: Text(
                AppStrings.cancel,
                style: AppTheme.bodySmall(context),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(true);
              },
              child: Text(
                AppStrings.yesDeleteAll,
                style: AppTheme.error(context),
              ),
            ),
          ],
        );
      },
    ).then((value) => (value == true && then != null) ? then() : null);
  }

  static Future<void> askForSendInvoiceSms(
    BuildContext context,
    Invoice invoice, {
    bool invoiceAmountChanged = false,
    Function()? then,
  }) async {
    final selectedCustomer = _invoiceController.selectedCustomer;
    final customer = selectedCustomer.uuid == invoice.customerUuid
        ? selectedCustomer
        : invoice.customer;
    if (customer == null) {
      Get.snackbar(
        'ارسال پیامک فاکتور',
        'اطلاعات مشتری برای ارسال پیامک موجود نیست.',
      );
      then?.call();
      return;
    }
    showDialog(
      context: context,
      builder: (context) {
        var busy = false;
        var progress = 'در حال آماده‌سازی لینک و دریافت پاسخ از سرور…';
        return StatefulBuilder(
          builder: (context, setState) => AlertDialog(
            backgroundColor: const Color(0xFFFFF8E1),
            title: Directionality(
              textDirection: TextDirection.rtl,
              child: Text(
                invoiceAmountChanged
                    ? 'آیا تغییرات برای مشتری ارسال شود؟'
                    : AppStrings.askForSendSms,
                style: AppTheme.titleSmall(context),
              ),
            ),
            content: Directionality(
              textDirection: TextDirection.rtl,
              child: SizedBox(
                width: AppDimensions.dialogWidth,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      invoiceAmountChanged
                          ? SmsMessageGenerator.invoiceChangedLink(invoice)
                          : 'لینک فاکتور پس از تأیید برای مشتری پیامک می‌شود.',
                      style: AppTheme.titleMedium(context),
                    ),
                    if (busy) ...[
                      const SizedBox(height: 16),
                      const Directionality(
                        textDirection: TextDirection.ltr,
                        child: LinearProgressIndicator(),
                      ),
                      const SizedBox(height: 8),
                      Text(progress),
                    ],
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: busy
                    ? null
                    : () async {
                        if (invoiceAmountChanged) {
                          Navigator.pop(context, false);
                          return;
                        }
                        _invoiceController.changeSmsAllow(allow: false);
                        await _invoiceController.saveInvoice(() {});
                        if (context.mounted) Navigator.pop(context, true);
                      },
                child: Text(
                  invoiceAmountChanged ? 'خیر' : AppStrings.dontSendSms,
                  style: AppTheme.titleSmall(context)
                      .copyWith(color: AppColors.errorLight),
                ),
              ),
              TextButton(
                onPressed: busy
                    ? null
                    : () async {
                        setState(() {
                          busy = true;
                          progress = 'در حال دریافت شماره مشتری…';
                        });
                        final selectedPhone =
                            await CustomerDialogs.selectSmsPhone(
                              context,
                              customer,
                            );
                        if (!context.mounted) return;
                        if (selectedPhone == null || selectedPhone.isEmpty) {
                          setState(() => busy = false);
                          return;
                        }
                        if (invoiceAmountChanged) {
                          Navigator.pop(context, true);
                          unawaited(
                            _sendChangedInvoiceSms(
                              invoice: invoice,
                              phone: selectedPhone,
                            ),
                          );
                          return;
                        }
                        setState(() {
                          busy = true;
                          progress =
                              'در حال آماده‌سازی و بارگذاری لینک فاکتور…';
                        });
                        try {
                          final ready = await _invoiceController
                              .prepareInvoiceForSms();
                          if (!ready) {
                            if (context.mounted) {
                              setState(() => busy = false);
                            }
                            final sendWithoutInternet = await showDialog<bool>(
                              context: context,
                              builder: (confirmContext) => AlertDialog(
                                title: const Text('پاسخ سرور دریافت نشد'),
                                content: const Text(
                                  'هنوز پاسخی از سرور دریافت نشده است. صبر می‌کنید یا بدون پاسخ سرور پیامک را ارسال کنم؟',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.pop(confirmContext, false),
                                    child: const Text('صبر می‌کنم'),
                                  ),
                                  ElevatedButton(
                                    onPressed: () =>
                                        Navigator.pop(confirmContext, true),
                                    child: const Text('ارسال پیامک'),
                                  ),
                                ],
                              ),
                            );
                            if (sendWithoutInternet != true) return;
                            if (context.mounted) {
                              setState(() {
                                busy = true;
                                progress = 'در حال ارسال پیامک…';
                              });
                            }
                          } else if (context.mounted) {
                            setState(() => progress = 'در حال ارسال پیامک…');
                          }

                          final smsSent = await SmsHelper.sendSms(
                            number: selectedPhone,
                            message: invoiceAmountChanged
                                ? SmsMessageGenerator.invoiceChangedLink(
                                    invoice,
                                  )
                                : SmsMessageGenerator.invoiceLink(
                                    customer,
                                    invoice,
                                  ),
                            title: invoiceAmountChanged
                                ? 'مشتری گرامی فاکتور شما تغییر کرد'
                                : 'مشتری',
                          );
                          final reminderResults = smsSent
                              ? await SmsHelper.sendInvoiceProductReminders(
                                  invoice: invoice,
                                  number: selectedPhone,
                                )
                              : const <bool>[];
                          if (smsSent) {
                            if (context.mounted) Navigator.pop(context, true);
                            if (reminderResults.any((sent) => !sent)) {
                              Get.snackbar(
                                'تذکر مهم',
                                'پیامک فاکتور ارسال شد، اما یکی از پیامک‌های تذکر ارسال نشد.',
                              );
                            }
                          } else if (context.mounted) {
                            Get.snackbar(
                              'ارسال پیامک فاکتور',
                              SmsHelper.lastError ?? 'ارسال پیامک انجام نشد.',
                            );
                          }
                        } finally {
                          if (context.mounted) setState(() => busy = false);
                        }
                      },
                child: Text(
                  invoiceAmountChanged ? 'بلی' : AppStrings.sendSms,
                  style: AppTheme.titleSmall(context)
                      .copyWith(color: AppColors.saveLight),
                ),
              ),
            ],
          ),
        );
      },
    ).then((value) => (value == true && then != null) ? then() : null);
  }

  static Future<void> _sendChangedInvoiceSms({
    required Invoice invoice,
    required String phone,
  }) async {
    // لینک جدید باید قبل از ارسال پیامک آماده و روی سرور بارگذاری شده باشد.
    var linkReady = false;
    try {
      linkReady = await _invoiceController.prepareInvoiceForSms(invoice);
    } catch (_) {
      linkReady = false;
    }

    if (!linkReady) {
      Get.snackbar(
        'ارسال تغییرات فاکتور',
        'لینک جدید فاکتور آماده نشد؛ پیامک بدون لینک ارسال نمی‌شود.',
      );
      return;
    }

    try {
      final sent = await SmsHelper.sendSms(
        number: phone,
        message: SmsMessageGenerator.invoiceChangedLink(invoice),
        title: 'مشتری گرامی فاکتور شما تغییر کرد',
      );
      final reminderResults = sent
          ? await SmsHelper.sendInvoiceProductReminders(
              invoice: invoice,
              number: phone,
            )
          : const <bool>[];
      Get.snackbar(
        sent ? 'ارسال شد' : 'ارسال ناموفق',
        !sent
            ? (SmsHelper.lastError ?? 'ارسال پیامک انجام نشد.')
            : reminderResults.any((result) => !result)
            ? 'فاکتور ارسال شد، اما یکی از پیامک‌های تذکر مهم ارسال نشد.'
            : 'تغییرات فاکتور برای مشتری ارسال شد.',
      );
    } catch (error) {
      Get.snackbar('ارسال ناموفق', 'ارسال پیامک انجام نشد: $error');
    }
  }

  static showSendSmsDialog({
    required BuildContext context,
    Map<String, List<SmsContact>> smsContacts = const {},
    String customerName = '',
    String driverName = '',
    String supplierName = '',
    required bool submitHasAddress,
    required bool submitHasDriver,
    Address? selectedAddress,
    required void Function(List<MessageType> selected) onSend,
  }) async {
    final selected = <MessageType>{};
    var activeAddress = selectedAddress;
    var expandAllGroups = false;
    var expansionKey = 0;
    final smsGroups = <String, List<MessageType>>{
      'مشتری': [
        MessageType.listForCustomer,
        MessageType.driverForCustomer,
      ],
      'تأمین‌کننده': [
        MessageType.listForSupplier,
        MessageType.driverForSupplier,
      ],
      'راننده': [
        MessageType.factoryForDriver,
        MessageType.listForDriver,
        MessageType.customerForDriver,
        MessageType.supplierPhoneForDriver,
        MessageType.cancelDriverForSupplier,
      ],
    };
    final displayedSmsGroups = <MapEntry<String, List<MessageType>>>[
      MapEntry('راننده', smsGroups['راننده']!),
      MapEntry('مشتری', smsGroups['مشتری']!),
      MapEntry('تأمین‌کننده', smsGroups['تأمین‌کننده']!),
    ];
    // این پیامک‌ها فقط با انتخاب دستی فعال می‌شوند و نباید همراه
    // «انتخاب همه» ارسال شوند.
    const manualOnlyTypes = <MessageType>{
      MessageType.supplierPhoneForDriver,
      MessageType.customerAlert,
      MessageType.cancelDriverForSupplier,
    };
    final allSmsTypes = smsGroups.values
        .expand((types) => types)
        .where((type) => !manualOnlyTypes.contains(type))
        .toList();
    const driverRequiredTypes = <MessageType>{
      MessageType.factoryForDriver,
      MessageType.listForDriver,
      MessageType.customerForDriver,
      MessageType.supplierPhoneForDriver,
      MessageType.driverForCustomer,
      MessageType.driverForSupplier,
      MessageType.cancelDriverForSupplier,
    };
    final selectableAllSmsTypes = submitHasDriver
        ? allSmsTypes
        : allSmsTypes
              .where((type) => !driverRequiredTypes.contains(type))
              .toList();
    // فرم باید برای همهٔ گیرندگان بدون پیامکِ از پیش انتخاب‌شده باز شود.
    final groupIcons = <String, IconData>{
      'مشتری': Icons.person_outline,
      'تأمین‌کننده': Icons.storefront_outlined,
      'راننده': Icons.local_shipping_outlined,
    };

    await showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setState) {
            final allSelected =
                selectableAllSmsTypes.isNotEmpty &&
                selectableAllSmsTypes.every(selected.contains);
            return Directionality(
              textDirection: TextDirection.rtl,
              child: AlertDialog(
                backgroundColor: const Color(0xFFFFF8E1),
                title: Center(
                  child: Text(
                    AppStrings.sendSms,
                    style: AppTheme.titleMedium(context),
                  ),
                ),
                content: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Checkbox(
                            value: allSelected,
                            onChanged: (value) {
                              setState(() {
                                if (value == true) {
                                  selected.addAll(selectableAllSmsTypes);
                                  expandAllGroups = true;
                                } else {
                                  selected.removeAll(selectableAllSmsTypes);
                                  expandAllGroups = false;
                                }
                                expansionKey++;
                              });
                            },
                          ),
                          Expanded(
                            child: Text(
                              allSelected ? AppStrings.cancelAll : AppStrings.all,
                              style: AppTheme.titleSmall(context),
                            ),
                          ),
                        ],
                      ),
                      AppTheme.horeizentalLine(context),
                      const SizedBox(height: AppDimensions.small),
                      ...displayedSmsGroups.asMap().entries.map((groupEntry) {
                        final groupIndex = groupEntry.key;
                        final entry = groupEntry.value;
                        final contacts =
                            smsContacts[entry.key] ?? const <SmsContact>[];
                        final phoneNumbers = contacts
                            .map((contact) => contact.phone)
                            .toSet()
                            .join('، ');
                        final groupName = entry.key == 'مشتری'
                            ? customerName
                            : entry.key == 'راننده'
                            ? driverName
                            : supplierName;
                        return GestureDetector(
                          onLongPress: () async {
                            final moveUp = await showDialog<bool>(
                              context: context,
                              builder: (dialogContext) => AlertDialog(
                                title: Text('جابجایی ${entry.key}'),
                                content: const Text(
                                  'این بخش را بالا یا پایین ببرید.',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: groupIndex == 0
                                        ? null
                                        : () => Navigator.pop(
                                            dialogContext,
                                            true,
                                          ),
                                    child: const Text('بالا'),
                                  ),
                                  TextButton(
                                    onPressed:
                                        groupIndex ==
                                            displayedSmsGroups.length - 1
                                        ? null
                                        : () => Navigator.pop(
                                            dialogContext,
                                            false,
                                          ),
                                    child: const Text('پایین'),
                                  ),
                                ],
                              ),
                            );
                            if (moveUp == null) return;
                            setState(() {
                              final newIndex = moveUp
                                  ? groupIndex - 1
                                  : groupIndex + 1;
                              final group = displayedSmsGroups.removeAt(
                                groupIndex,
                              );
                              displayedSmsGroups.insert(newIndex, group);
                            });
                          },
                          child: ExpansionTile(
                          key: ValueKey('sms-group-${entry.key}-$expansionKey'),
                          initiallyExpanded: expandAllGroups,
                          tilePadding: EdgeInsets.zero,
                          childrenPadding: const EdgeInsets.only(right: 8),
                          leading: Icon(groupIcons[entry.key]),
                          title: Row(
                            children: [
                              Text(
                                entry.key,
                                style: AppTheme.titleSmall(context),
                              ),
                              if (groupName.trim().isNotEmpty)
                                Flexible(
                                  child: Text(
                                    '  ${groupName.trim()}',
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          subtitle: phoneNumbers.isEmpty
                              ? null
                              : Row(
                                  children: [
                                    const Text(
                                      'شماره تماس: ',
                                      style: TextStyle(fontSize: 11),
                                    ),
                                    Expanded(
                                      child: Text(
                                        phoneNumbers,
                                        textDirection: TextDirection.ltr,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: Colors.blueGrey,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                          children: [
                            if (contacts.isNotEmpty)
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton.icon(
                                  onPressed: () => _openPhoneSms(
                                    context,
                                    entry.key,
                                    contacts,
                                  ),
                                  icon: const Icon(
                                    Icons.sms_outlined,
                                    size: 18,
                                  ),
                                  label: const Text('مشاهده پیامک‌های گوشی'),
                                ),
                              ),
                            ...entry.value.map((type) {
                              String error = '';
                              final requiresDriver = driverRequiredTypes
                                  .contains(type);
                              if (type == MessageType.customerForDriver &&
                                  !(activeAddress?.address?.trim().isNotEmpty ==
                                      true) &&
                                  !submitHasAddress) {
                                error +=
                                    'آدرس مشتری برای ارسال انتخاب نشده است. ';
                              }
                              if ((type == MessageType.customerForDriver ||
                                      type == MessageType.driverForSupplier ||
                                      type ==
                                          MessageType.supplierPhoneForDriver ||
                                      type == MessageType.driverForCustomer ||
                                      type == MessageType.factoryForDriver ||
                                      type ==
                                          MessageType
                                              .cancelDriverForSupplier) &&
                                  !submitHasDriver) {
                                error += 'راننده انتخاب نشده است.';
                              }
                              if (type == MessageType.cancelDriverForSupplier) {
                                return const SizedBox.shrink();
                              }
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 2,
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Checkbox(
                                      value: selected.contains(type),
                                      onChanged:
                                          requiresDriver && !submitHasDriver
                                          ? null
                                          : (value) {
                                              setState(() {
                                                if (value == true) {
                                                  selected.add(type);
                                                } else {
                                                  selected.remove(type);
                                                }
                                              });
                                            },
                                    ),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            type.label,
                                            style: AppTheme.titleSmall(context),
                                          ),
                                          if (error.isNotEmpty)
                                            Text(
                                              error,
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: Colors.redAccent,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                            if (entry.key == 'راننده')
                              Builder(
                                builder: (context) {
                                  final isSelected = selected.contains(
                                    MessageType.cancelDriverForSupplier,
                                  );
                                  return Padding(
                                    padding: const EdgeInsets.only(
                                      top: AppDimensions.small,
                                    ),
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(6),
                                      onTap: !submitHasDriver
                                          ? null
                                          : () {
                                              setState(() {
                                                if (isSelected) {
                                                  selected.remove(
                                                    MessageType
                                                        .cancelDriverForSupplier,
                                                  );
                                                } else {
                                                  selected.add(
                                                    MessageType
                                                        .cancelDriverForSupplier,
                                                  );
                                                }
                                              });
                                            },
                                      child: Opacity(
                                        opacity: submitHasDriver ? 1 : .45,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: AppDimensions.small,
                                            vertical: AppDimensions.verySmall,
                                          ),
                                          decoration: BoxDecoration(
                                            color: isSelected
                                                ? Colors.red.shade700
                                                : Colors.red.shade100,
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                          ),
                                          child: Text(
                                            MessageType
                                                .cancelDriverForSupplier
                                                .label,
                                            style: AppTheme.titleSmall(context)
                                                .copyWith(
                                                  color: isSelected
                                                      ? Colors.white
                                                      : Colors.red.shade900,
                                                  fontWeight: isSelected
                                                      ? FontWeight.bold
                                                      : FontWeight.normal,
                                                ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                          ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
                actionsPadding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.medium,
                  vertical: AppDimensions.small,
                ),
                actions: [
                  SizedBox(
                    width: double.infinity,
                    child: Row(
                      textDirection: TextDirection.rtl,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        ElevatedButton(
                          onPressed: () async {
                            if (selected.isEmpty) {
                              Get.snackbar(
                                'ارسال پیامک',
                                'هیچ پیامکی انتخاب نشده است.',
                              );
                              return;
                            }
                            final selectedTypes = selected.toList();
                            Navigator.pop(context);
                            onSend(selectedTypes);
                          },
                          child: const Text(AppStrings.sendSms),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text(AppStrings.cancel),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  static Future<void> _openPhoneSms(
    BuildContext context,
    String personLabel,
    List<SmsContact> contacts,
  ) async {
    if (contacts.length == 1) {
      await AndroidService.sms(contacts.single.phone, title: personLabel);
      return;
    }
    if (!context.mounted) return;
    final selectedPhone = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('انتخاب شماره $personLabel'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: contacts
              .map(
                (contact) => ListTile(
                  leading: const Icon(Icons.sms_outlined),
                  title: Text(contact.label),
                  subtitle: Text(
                    contact.phone,
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(fontFamily: AppFonts.yekan),
                  ),
                  onTap: () => Navigator.pop(dialogContext, contact.phone),
                ),
              )
              .toList(),
        ),
      ),
    );
    if (selectedPhone?.trim().isNotEmpty == true) {
      await AndroidService.sms(selectedPhone, title: personLabel);
    }
  }
}

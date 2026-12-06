import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/person_controller.dart';
import 'package:khesht/models/address_model.dart';
import 'package:khesht/models/person_model.dart';
import 'package:khesht/models/phone_model.dart';
import 'package:khesht/services/report_drawer.dart';
import 'package:khesht/services/sms_helper.dart';
import 'package:khesht/services/sms_message_generator.dart';
import 'package:khesht/services/statement_bank_settings.dart';
import 'package:khesht/ui/widgets/normal_input.dart';
import 'package:khesht/utils/colors.dart';
import 'package:khesht/utils/dimensions.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:khesht/utils/theme.dart';

import '../../utils/strings.dart';

class CustomerDialogs {
  static final PersonController _personController = Get.find();

  static Future<String?> selectSmsPhone(
    BuildContext context,
    Person person,
  ) async {
    final primary = person.phone?.trim() ?? '';
    final phones = <Phone>[];
    final seen = <String>{};
    final candidates = <String>[];
    if (primary.isNotEmpty) candidates.add(primary);
    candidates.addAll(
      person.phones
          .where((phone) => phone.syncStatus != SyncStatus.deleted)
          .map((phone) => phone.phone?.trim() ?? '')
          .where((number) => number.isNotEmpty),
    );

    // The primary field can contain a landline or an older formatted value
    // while a valid mobile is stored in the secondary-phone table. Do not
    // stop at the first non-empty value; choose only SMS-capable numbers.
    for (final number in candidates) {
      if (SmsHelper.mobileRecipient([number]).isEmpty || !seen.add(number)) {
        continue;
      }
      if (number == primary) return number;
      final match = person.phones.firstWhere(
        (phone) => phone.phone?.trim() == number,
        orElse: () => Phone(phone: number),
      );
      phones.add(match);
    }
    if (phones.isEmpty) {
      Get.snackbar('ارسال پیامک', 'شماره موبایل معتبر مشتری ثبت نشده است.');
      return null;
    }
    if (!context.mounted) return null;

    return showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('انتخاب شماره مشتری'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            shrinkWrap: true,
            children: phones
                .map(
                  (phone) => ListTile(
                    leading: const Icon(Icons.sms_outlined),
                    title: Text(
                      phone.tag?.trim().isNotEmpty == true
                          ? phone.tag!.trim()
                          : 'شماره تماس',
                    ),
                    subtitle: Text(
                      phone.phone!.trim(),
                      textDirection: TextDirection.ltr,
                    ),
                    onTap: () => Navigator.pop(
                      dialogContext,
                      phone.phone!.trim(),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text(AppStrings.cancel),
          ),
        ],
      ),
    );
  }

  static String? firstSmsPhone(Person person) {
    final primary = person.phone?.trim() ?? '';
    if (primary.isNotEmpty) return primary;
    for (final phone in person.phones) {
      if (phone.syncStatus == SyncStatus.deleted) continue;
      final number = phone.phone?.trim() ?? '';
      if (number.isNotEmpty) return number;
    }
    return null;
  }

  static addPhoneNumber(
    BuildContext context, {
    Function(Phone phone)? then,
    String title = AppStrings.addPhone,
    String nameLabel = 'نام مخاطب',
    Phone? initialPhone,
    String? initialTag,
    bool allowDuplicate = false,
    Future<void> Function()? onDelete,
    String? optionLabel,
    List<String> options = const [],
    Function(Phone phone, String? option)? thenWithOption,
  }) {
    // وضعیت خطای شماره از دیالوگ قبلی نباید به دیالوگ جدید منتقل شود؛
    // مخصوصاً هنگام ویرایش، شماره فعلی خودش یک شماره تکراری محسوب نمی‌شود.
    _personController.phoneDuplicate.value = false;
    String? selectedOption;
    showDialog(
      context: context,
      builder: (context) {
        final phoneController = TextEditingController(
          text: initialPhone?.phone ?? '',
        );
        final nameController = TextEditingController(
          text: initialTag ?? initialPhone?.tag ?? '',
        );
        return AlertDialog(
          scrollable: true,
          title: Directionality(
            textDirection: TextDirection.rtl,
            child: Text(title, style: AppTheme.titleMedium(context)),
          ),
          content: Directionality(
            textDirection: TextDirection.rtl,
            child: SizedBox(
              width: 340,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameController,
                    textDirection: TextDirection.rtl,
                    decoration: InputDecoration(
                      labelText: nameLabel,
                      hintText: nameLabel == 'نام حسابدار'
                          ? 'نام حسابدار تأمین‌کننده'
                          : 'مثلاً مدیر خرید یا انبار',
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    textDirection: TextDirection.ltr,
                    textAlign: TextAlign.left,
                    inputFormatters: [_PhoneDigitsFormatter()],
                    decoration: const InputDecoration(
                      labelText: AppStrings.phone,
                    ),
                    maxLength: 16,
                    onChanged: (_) {
                      _personController.phoneDuplicate.value = false;
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "لطفاً شماره را وارد کنید";
                      } else if (!_isValidPhoneNumber(
                        _normalizePhoneDigits(value),
                      )) {
                        return "شماره باید شامل ۷ تا ۱۵ رقم باشد";
                      }
                      return null;
                    },
                  ),
                  if (optionLabel != null && options.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: selectedOption,
                      decoration: InputDecoration(labelText: optionLabel),
                      items: options
                          .map(
                            (option) => DropdownMenuItem(
                              value: option,
                              child: Text(option),
                            ),
                          )
                          .toList(),
                      onChanged: (value) => selectedOption = value,
                    ),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            if (onDelete != null)
              TextButton.icon(
                onPressed: () async {
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (dialogContext) => AlertDialog(
                      title: const Text('حذف شماره'),
                      content: const Text('این شماره حذف شود؟'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(dialogContext, false),
                          child: const Text(AppStrings.cancel),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(dialogContext, true),
                          child: const Text('حذف'),
                        ),
                      ],
                    ),
                  );
                  if (confirmed != true) return;
                  await onDelete();
                  if (context.mounted) Navigator.pop(context);
                },
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                label: const Text('حذف', style: TextStyle(color: Colors.red)),
              ),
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
                final name = nameController.text.trim();
                if (name.isEmpty) {
                  Get.snackbar('نام مخاطب', 'نام این شماره را وارد کنید.');
                  return;
                }
                if (_isValidPhoneNumber(
                  _normalizePhoneDigits(phoneController.text),
                )) {
                  Navigator.of(context).pop(
                    Phone(
                      uuid: initialPhone?.uuid,
                      personUuid: initialPhone?.personUuid,
                      phone: phoneController.text,
                      tag: name,
                    ),
                  );
                }
              },
              child: Text(initialPhone == null ? AppStrings.add : 'ذخیره'),
            ),
          ],
        );
      },
    ).then((value) {
      if (value == null) return;
      if (thenWithOption != null) {
        return thenWithOption(value, selectedOption);
      }
      return then?.call(value);
    });
  }

  static void _setPhoneController(
    TextEditingController controller,
    String phone,
    {String? excludeUuid, String? excludePersonUuid}
  ) {
    final normalized = _normalizePhoneDigits(phone);
    controller.value = TextEditingValue(
      text: normalized,
      selection: TextSelection.collapsed(offset: normalized.length),
    );
    _personController.phoneDuplicate.value = false;
  }

  static String _normalizePhoneDigits(String value) {
    const persian = '۰۱۲۳۴۵۶۷۸۹';
    const arabic = '٠١٢٣٤٥٦٧٨٩';
    final result = StringBuffer();
    for (final rune in value.runes) {
      final character = String.fromCharCode(rune);
      final persianIndex = persian.indexOf(character);
      final arabicIndex = arabic.indexOf(character);
      if (persianIndex >= 0) {
        result.write(persianIndex);
      } else if (arabicIndex >= 0) {
        result.write(arabicIndex);
      } else if (rune >= 48 && rune <= 57) {
        result.write(character);
      }
    }
    final digits = result.toString();
    if (value.trimLeft().startsWith('+')) return '+$digits';
    if (digits.startsWith('00')) return '+${digits.substring(2)}';
    return digits;
  }

  static bool _isPhonePlaceholder(String value, String phone) {
    final title = value.trim().toLowerCase().replaceAll(
      RegExp(r'[\s_\-]+'),
      '',
    );
    final phoneDigits = phone.replaceAll(RegExp(r'\D'), '');
    final titleDigits = value.replaceAll(RegExp(r'\D'), '');
    return title == 'phone' ||
        title == 'phonenumber' ||
        title == 'فون' ||
        (phoneDigits.isNotEmpty && titleDigits == phoneDigits);
  }

  static bool _isValidPhoneNumber(String value) =>
      RegExp(r'^\+?[0-9]{7,15}$').hasMatch(value);

  static addAddress(
    BuildContext context, {
    Address? address,
    Function(Address address)? then,
    Future<void> Function()? onDelete,
  }) {
    showDialog(
      context: context,
      builder: (context) {
        final titleController = TextEditingController(text: address?.tag);
        final addressController = TextEditingController(
          text: address?.address,
        );
        return AlertDialog(
          title: Directionality(
            textDirection: TextDirection.rtl,
            child: Text(
              address == null ? AppStrings.addAddress : AppStrings.editAddress,
              style: AppTheme.titleMedium(context),
            ),
          ),
          content: Directionality(
            textDirection: TextDirection.rtl,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: 'عنوان پروژه'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: addressController,
                  keyboardType: TextInputType.multiline,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: AppStrings.address,
                  ),
                ),
              ],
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
            if (onDelete != null)
              TextButton(
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                onPressed: () async {
                  Navigator.pop(context);
                  await onDelete();
                },
                child: const Text('حذف از فاکتور'),
              ),
            TextButton(
              onPressed: () {
                if (addressController.text.length > 1) {
                  Navigator.of(context).pop(
                    Address(
                      uuid: address?.uuid,
                      personUuid: address?.personUuid,
                      address: addressController.text.trim(),
                      tag: titleController.text.trim().isEmpty
                          ? null
                          : titleController.text.trim(),
                      createdAt: address?.createdAt,
                      updatedAt: DateTime.now(),
                      syncStatus: address?.syncStatus ?? SyncStatus.pending,
                    ),
                  );
                }
              },
              child: Text(address == null ? AppStrings.add : AppStrings.edit),
            ),
          ],
        );
      },
    ).then((value) => value != null && then != null ? then(value) : null);
  }

  static selectAddress(
    BuildContext context, {
    List<Address> addresses = const [],
    Address? selectedAddress,
    Function(Address address)? then,
  }) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Directionality(
            textDirection: TextDirection.rtl,
            child: Text(
              AppStrings.selectAnAddress,
              style: AppTheme.titleMedium(context),
            ),
          ),
          content: Container(
            height: AppDimensions.dialogHeight,
            width: AppDimensions.dialogWidth,
            constraints: const BoxConstraints(
              maxHeight: AppDimensions.dialogLargeHeight,
            ),
            child: ListView.builder(
              itemCount: addresses.length,
              itemBuilder: (context, index) {
                return Directionality(
                  textDirection: TextDirection.rtl,
                  child: ListTile(
                    tileColor: selectedAddress?.uuid == addresses[index].uuid
                        ? AppColors.itemLight
                        : null,
                    onTap: () {
                      if (then != null) {
                        then(addresses[index]);
                      }
                      Navigator.pop(context);
                    },
                    minVerticalPadding: 32,
                    leading: Container(
                      padding: const EdgeInsets.all(AppDimensions.small),
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.itemLight,
                      ),
                      child: Text(
                        (index + 1).toString(),
                        style: AppTheme.titleLarge(context)
                            .copyWith(color: AppColors.textPrimary),
                      ),
                    ),
                    title: Text(
                      addresses[index].tag?.trim().isNotEmpty == true
                          ? addresses[index].tag!.trim()
                          : 'آدرس ${index + 1}',
                      style: AppTheme.titleSmall(context),
                    ),
                    subtitle: Text(
                      addresses[index].address ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.bodySmall(context),
                    ),
                  ),
                );
              },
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
          ],
        );
      },
    ).then((value) => value != null && then != null ? then(value) : null);
  }

  static addInvoiceDesc(
    BuildContext context, {
    String? desc,
    Function(String desc)? then,
  }) {
    showDialog(
      context: context,
      builder: (context) {
        final descController = TextEditingController(text: desc);
        return AlertDialog(
          title: Directionality(
            textDirection: TextDirection.rtl,
            child: Text(
              AppStrings.addDesc,
              style: AppTheme.titleMedium(context),
            ),
          ),
          content: Directionality(
            textDirection: TextDirection.rtl,
            child: AppNormalInput(
              controller: descController,
              label: AppStrings.desc,
              required: true,
              textInputAction: TextInputAction.done,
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
                Navigator.of(context).pop(descController.text);
              },
              child: const Text(AppStrings.confirm),
            ),
          ],
        );
      },
    ).then((value) => value != null && then != null ? then(value) : null);
  }

  static Future<void> confirmRemindSms(
    BuildContext context,
    Person person,
    {int? remainOverride}
  ) async {
    await StatementBankSettings.ensureLoaded();
    if (!context.mounted) return;
    bool sendReport = false;
    String message = SmsMessageGenerator.customerRemainReminder(
      person,
      sendReport: sendReport,
      remainOverride: remainOverride,
    );
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                AppStrings.sendRemainSms,
                style: AppTheme.titleMedium(context),
              ),
              SizedBox(height: AppDimensions.small),
              Text(person.name, style: AppTheme.titleSmall(context)),
            ],
          ),
          content: Directionality(
            textDirection: TextDirection.rtl,
            child: StatefulBuilder(
              builder: (context, setState) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(height: AppDimensions.large),
                    Text(message, style: AppTheme.titleSmall(context)),
                    SizedBox(height: AppDimensions.medium),
                    Row(
                      children: [
                        Checkbox(
                          value: sendReport,
                          onChanged: (v) {
                            sendReport = v == true;
                            setState(() {
                              message =
                                  SmsMessageGenerator.customerRemainReminder(
                                    person,
                                    sendReport: sendReport,
                                    remainOverride: remainOverride,
                                  );
                            });
                          },
                        ),
                        Text(
                          AppStrings.sendReport,
                          style: AppTheme.titleMedium(context),
                        ),
                      ],
                    ),
                    SizedBox(height: AppDimensions.large),
                  ],
                );
              },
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
              onPressed: () async {
                final phone = firstSmsPhone(person);
                if (phone == null || !context.mounted) {
                  if (context.mounted) {
                    Get.snackbar('ارسال پیامک', 'شماره تماس مشتری ثبت نشده است.');
                  }
                  return;
                }
                if (sendReport) {
                  var reports = await _personController.createReport(person);
                  var path = await ReportDrawer.drawReport(reports, person);
                  await _personController.uploadReport(person.uuid ?? '', path);
                }
                final recipient = SmsHelper.mobileRecipient([
                  phone,
                ]);
                final sent = await SmsHelper.sendSms(
                  number: recipient,
                  message: message,
                  title: 'مشتری',
                );
                if (!sent && context.mounted) {
                  Get.snackbar(
                    'ارسال پیامک',
                    SmsHelper.lastError ?? 'ارسال پیامک انجام نشد.',
                  );
                }
                Navigator.of(context).pop();
              },
              child: const Text(AppStrings.confirm),
            ),
          ],
        );
      },
    );
  }
}

class _PhoneDigitsFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String normalize(String input) {
      const persian = '۰۱۲۳۴۵۶۷۸۹';
      const arabic = '٠١٢٣٤٥٦٧٨٩';
      final output = StringBuffer();
      final international = input.trimLeft().startsWith('+');
      for (final rune in input.runes) {
        final character = String.fromCharCode(rune);
        final p = persian.indexOf(character);
        final a = arabic.indexOf(character);
        if (p >= 0) {
          output.write(p);
        } else if (a >= 0) {
          output.write(a);
        } else if (rune >= 48 && rune <= 57) {
          output.write(character);
        }
      }
      final digits = output.toString();
      if (international) return '+$digits';
      if (digits.startsWith('00')) return '+${digits.substring(2)}';
      return digits;
    }

    final text = normalize(newValue.text);
    final cursor = normalize(
      newValue.text.substring(
        0,
        newValue.selection.extentOffset.clamp(0, newValue.text.length),
      ),
    ).length.clamp(0, text.length);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: cursor),
      composing: TextRange.empty,
    );
  }
}

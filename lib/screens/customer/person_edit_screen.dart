import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/invoice_controller.dart';
import 'package:khesht/controllers/main_controller.dart';
import 'package:khesht/controllers/person_controller.dart';
import 'package:khesht/controllers/supplier_controller.dart';
import 'package:khesht/models/person_model.dart';
import 'package:khesht/models/person_role_model.dart';
import 'package:khesht/models/phone_model.dart';
import 'package:khesht/services/incoming_calls_service.dart';
import 'package:khesht/ui/dialogs/customer_dialogs.dart';
import 'package:khesht/ui/dialogs/supplier_dialogs.dart';
import 'package:khesht/ui/widgets/car_plate.dart';
import 'package:khesht/utils/colors.dart';
import 'package:khesht/utils/constants.dart';
import 'package:khesht/utils/dimensions.dart';
import 'package:khesht/utils/getx_id.dart';
import 'package:khesht/utils/fonts.dart';
import 'package:khesht/utils/responsive.dart';
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:khesht/utils/theme.dart';
import 'package:khesht/utils/supplier_contact.dart';

enum _DuplicateCustomerPhoneAction { openProfile, register }

class PersonEditScreen extends StatefulWidget {
  const PersonEditScreen({Key? key}) : super(key: key);

  @override
  _PersonEditScreenState createState() => _PersonEditScreenState();
}

String _normalizePhoneDigits(String value) {
  const persian = '۰۱۲۳۴۵۶۷۸۹';
  const arabic = '٠١٢٣٤٥٦٧٨٩';
  final digits = StringBuffer();
  final international = value.trimLeft().startsWith('+');
  for (final rune in value.runes) {
    final c = String.fromCharCode(rune);
    final p = persian.indexOf(c);
    final a = arabic.indexOf(c);
    if (p >= 0) {
      digits.write(p);
    } else if (a >= 0) {
      digits.write(a);
    } else if (rune >= 48 && rune <= 57) {
      digits.write(c);
    }
  }
  final result = digits.toString();
  if (international) return '+$result';
  if (result.startsWith('00')) return '+${result.substring(2)}';
  return result;
}

bool _isValidPhoneNumber(String value) =>
    RegExp(r'^\+?[0-9]{7,15}$').hasMatch(value);

class _CustomerPhoneDigitsFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = _normalizePhoneDigits(newValue.text);
    final cursorPosition = _normalizePhoneDigits(
      newValue.text.substring(
        0,
        newValue.selection.extentOffset.clamp(0, newValue.text.length),
      ),
    ).length.clamp(0, text.length);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: cursorPosition),
    );
  }
}

class _PersonEditScreenState extends State<PersonEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _supplyTypeController = TextEditingController();
  final _phoneEntryController = TextEditingController();
  final _accountantNameController = TextEditingController();
  final _accountantPhoneController = TextEditingController();
  final MainController _mainController = Get.find();
  final PersonController _personController = Get.find();
  final InvoiceController _invoiceController = Get.find();
  int _supplierSmsRecipientMode = 0;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _nameController.text = _personController.selectedPerson.name;
    _phoneEntryController.text = _personController.selectedPerson.phone ?? '';
    if (_personController.selectedRole.value.role == PersonRole.supplier) {
      _supplyTypeController.text =
          _personController.selectedPerson.desc?.trim() ?? '';
      for (final phone in _personController.selectedPerson.phones) {
        final metadata = supplierAccountantMetadata(phone.tag);
        if (metadata == null) continue;
        _accountantNameController.text = metadata['name']?.toString() ?? '';
        _accountantPhoneController.text = phone.phone ?? '';
        _supplierSmsRecipientMode =
            (metadata['smsRecipientMode'] as num?)?.toInt() ?? 0;
        break;
      }
    }
    // _addressController.text=_personController.selectedPerson.addresses.first?.address??"";
  }

  Future<void> _pickPhoneFromCallLog({String title = 'انتخاب راننده'}) async {
    try {
      final calls = await IncomingCallsService.readRecentCalls();
      if (!mounted) return;
      final selected = await showDialog<RecentCall>(
        context: context,
        builder: (dialogContext) => Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            titlePadding: EdgeInsets.zero,
            title: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
              color: AppColors.primaryColor,
              child: Center(
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: Colors.white),
                ),
              ),
            ),
            content: SizedBox(
              width: 340,
              height: 360,
              child: calls.isEmpty
                  ? const Center(child: Text('شماره‌ای در گزارش تماس‌ها نیست.'))
                  : ListView.builder(
                      itemCount: calls.length,
                      itemBuilder: (_, index) => ListTile(
                        leading: const Icon(Icons.call_outlined),
                        title: Text(
                          calls[index].contactName ?? calls[index].number,
                          textDirection: TextDirection.rtl,
                          style: const TextStyle(fontFamily: AppFonts.yekan),
                        ),
                        subtitle: calls[index].contactName == null
                            ? null
                            : Text(
                                calls[index].number,
                                textDirection: TextDirection.ltr,
                                style: const TextStyle(
                                  fontFamily: AppFonts.yekan,
                                ),
                              ),
                        onTap: () => Navigator.pop(dialogContext, calls[index]),
                      ),
                    ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text(AppStrings.cancel),
              ),
            ],
          ),
        ),
      );
      if (selected != null && mounted) {
        setState(() => _phoneEntryController.text = selected.number);
        _handleCustomerPhoneInput(selected.number);
      }
    } catch (_) {
      Get.snackbar(
        'گزارش تماس‌ها',
        'خواندن گزارش تماس‌ها ممکن نشد؛ دسترسی را بررسی کنید.',
      );
    }
  }

  Future<void> _pickPhoneFromPhonebook() async {
    try {
      final phone = await IncomingCallsService.pickContactPhone();
      if (!mounted || phone == null) return;
      final normalized = _normalizePhoneDigits(phone);
      if (normalized.isEmpty) return;
      setState(() => _phoneEntryController.text = normalized);
      _handleCustomerPhoneInput(normalized);
    } catch (_) {
      Get.snackbar(
        'دفترچه تلفن',
        'باز کردن دفترچه تلفن ممکن نشد؛ دسترسی را بررسی کنید.',
      );
    }
  }

  Future<void> _handleCustomerPhoneInput(String value) async {
    // شماره تکراری هنگام ویرایش در زمان ذخیره بررسی می‌شود؛ شماره‌های فرعی
    // نیز جداگانه هشدار داده می‌شوند تا با شماره اصلی اشتباه نشوند.
    _personController.phoneDuplicate.value = false;
  }

  Future<void> _openExistingCustomerProfile(Person customer) async {
    await _personController.selectPerson(
      person: customer,
      personRole: PersonRole(role: PersonRole.customer),
    );
    if (!mounted) return;
    _invoiceController.selectCustomer(_personController.selectedPerson);
    _mainController.to(
      ScreenNames.customer,
      forgetList: [ScreenNames.personEdit],
    );
  }

  Future<void> _addCustomerSecondaryPhone(Phone phone) async {
    final number = _normalizePhoneDigits(phone.phone ?? '');
    if (number.isEmpty) return;

    final existingCustomer = await _personController.findCustomerByPhone(
      number,
    );
    final currentUuid = _personController.selectedPerson.uuid;
    if (existingCustomer != null && existingCustomer.uuid != currentUuid) {
      final isPrimary =
          _normalizePhoneDigits(existingCustomer.phone ?? '') == number;
      final phoneKind = isPrimary ? 'شماره اصلی' : 'شماره فرعی';
      final action = await showDialog<_DuplicateCustomerPhoneAction>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('شماره تکراری'),
          content: Text(
            'این شماره برای ${existingCustomer.name} به‌عنوان $phoneKind قبلاً ثبت شده است.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(
                dialogContext,
                _DuplicateCustomerPhoneAction.openProfile,
              ),
              child: const Text('مشاهده پروفایل'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(
                dialogContext,
                _DuplicateCustomerPhoneAction.register,
              ),
              child: const Text('ثبت با عنوان مشتری'),
            ),
          ],
        ),
      );
      if (!mounted) return;
      if (action == _DuplicateCustomerPhoneAction.openProfile) {
        await _openExistingCustomerProfile(existingCustomer);
      } else if (action == _DuplicateCustomerPhoneAction.register) {
        _personController.addPhone(number, tag: 'مشتری');
      }
      return;
    }

    _personController.addPhone(
      number,
      tag: phone.tag?.trim().isNotEmpty == true ? phone.tag!.trim() : 'مشتری',
    );
  }

  void _saveCustomer() async {
    if (_formKey.currentState!.validate()) {
      final isCustomer =
          _personController.selectedRole.value.role == PersonRole.customer;
      final isNewCustomer =
          isCustomer && _personController.selectedPerson.uuid == null;
      final isEditingSupplier =
          _personController.selectedRole.value.role == PersonRole.supplier &&
          _personController.selectedPerson.uuid != null;
      final newPhone = _normalizePhoneDigits(_phoneEntryController.text);
      if (isNewCustomer) {
        final existingCustomer = await _personController.findCustomerByPhone(
          newPhone,
        );
        if (existingCustomer != null) {
          Get.snackbar(
            'مشتری تکراری',
            'این شماره قبلاً برای ${existingCustomer.name} ثبت شده است.',
          );
          await _openExistingCustomerProfile(existingCustomer);
          return;
        }
      }

      if (_personController.selectedRole.value.role == PersonRole.supplier) {
        final supplyType = _supplyTypeController.text.trim();
        _personController.selectedPerson.desc = supplyType.isEmpty
            ? null
            : supplyType;
        _personController.selectedPerson.phone = newPhone.isEmpty
            ? null
            : newPhone;
        _saveSupplierAccountantContact();
      } else if (_personController.selectedRole.value.role ==
          PersonRole.customer) {
        await _personController.replaceDuplicateContactPhone(
          newPhone,
          keepPersonUuid: _personController.selectedPerson.uuid,
        );
        // شمارهٔ مشتری فقط شمارهٔ اصلی پروفایل است؛ آن را به لیست
        // شماره‌های فرعی اضافه نکن تا در ویرایش تکراری نشود.
        _personController.selectedPerson.phone = newPhone.isEmpty
            ? null
            : newPhone;
      } else if (newPhone.isNotEmpty &&
          _isValidPhoneNumber(newPhone) &&
          !_personController.selectedPerson.phones.any(
            (p) => p.phone == newPhone,
          )) {
        _personController.addPhone(newPhone);
      }

      //ذخیره در دیتابیس
      var personResult = await _personController.savePerson(
        _nameController.text,
        smsMessage: null,
      );
      if (personResult) {
        _clearForm();

        if (_personController.selectedRole.value.role == PersonRole.customer) {
          _invoiceController.selectCustomer(_personController.selectedPerson);

          _mainController.to(
            ScreenNames.customer,
            forgetList: [ScreenNames.personEdit],
          );
        } else if (_personController.selectedRole.value.role ==
            PersonRole.supplier) {
          final supplierController = Get.find<SupplierController>();
          if (isEditingSupplier) {
            await supplierController.selectSupplier(
              _personController.selectedPerson,
            );
            _mainController.goBack(level: 1);
          } else {
            unawaited(supplierController.loadSuppliers(force: true));
            _mainController.to(
              ScreenNames.suppliers,
              forgetList: [ScreenNames.personEdit],
            );
          }
        } else if (_personController.selectedRole.value.role ==
            PersonRole.driver) {
          await _invoiceController.selectDriver(
            _personController.selectedPerson,
          );
          await _personController.selectPerson(
            person: _invoiceController.selectedCustomer,
          );
          _mainController.goBack(level: 1);
        }
      } else {
        throw Exception(
          "خطا در ثبت ${_personController.selectedRole.value.role}",
        );
      }
    }
  }

  void _saveSupplierAccountantContact() {
    final person = _personController.selectedPerson;
    final accountantPhone = _normalizePhoneDigits(
      _accountantPhoneController.text,
    );
    Phone? existing;
    for (final phone in person.phones) {
      if (supplierAccountantMetadata(phone.tag) != null) {
        existing = phone;
        break;
      }
    }

    if (accountantPhone.isEmpty) {
      if (existing != null) {
        if (existing.uuid == null) {
          person.phones.remove(existing);
        } else {
          existing.syncStatus = SyncStatus.deleted;
        }
      }
      return;
    }

    final contact = existing ?? Phone();
    contact.phone = accountantPhone;
    contact.personUuid = person.uuid;
    contact.tag = supplierAccountantTag(
      name: _accountantNameController.text.trim(),
      smsRecipientMode: _supplierSmsRecipientMode,
    );
    contact.syncStatus = SyncStatus.pending;
    if (existing == null) person.phones.add(contact);
  }

  void _clearForm() {
    _nameController.clear();
    _supplyTypeController.clear();
    _phoneEntryController.clear();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _supplyTypeController.dispose();
    _phoneEntryController.dispose();
    _accountantNameController.dispose();
    _accountantPhoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDriver =
        _personController.selectedRole.value.role == PersonRole.driver;
    return Center(
      child: SizedBox(
        width: AppResponsive.isTablet(context)
            ? 350
            : AppResponsive.screenWidth(context) * 0.8,
        height: AppResponsive.isTablet(context)
            ? 500
            : AppResponsive.screenHeight(context) * 0.8,
        child: Directionality(
          textDirection: isDriver
              ? TextDirection.rtl
              : Directionality.of(context),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
              if (_personController.selectedRole.value.role ==
                  PersonRole.customer)
                DropdownButtonFormField<String>(
                  value:
                      AppStrings.organizations[_personController
                          .selectedPerson
                          .organization],
                  items: AppStrings.organizations
                      .map(
                        (type) =>
                            DropdownMenuItem(value: type, child: Text(type)),
                      )
                      .toList(),
                  onChanged: (v) => _personController.setOrgan(
                    AppStrings.organizations.indexWhere(
                      (element) => element == v,
                    ),
                  ),
                ),
              const SizedBox(height: AppDimensions.extraLarge),
              //نام
              TextFormField(
                controller: _nameController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: AppStrings.name,
                  contentPadding: EdgeInsets.symmetric(
                    vertical: 18,
                    horizontal: 12,
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return AppStrings.enterCustomerName;
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppDimensions.large),

              if (_personController.selectedRole.value.role ==
                  PersonRole.supplier) ...[
                TextFormField(
                  controller: _phoneEntryController,
                  keyboardType: TextInputType.phone,
                  textDirection: TextDirection.ltr,
                  textAlign: TextAlign.left,
                  inputFormatters: [_CustomerPhoneDigitsFormatter()],
                  maxLength: 16,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'شماره تماس تأمین‌کننده',
                    hintText: 'مثال: 09123456789',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                  validator: (value) {
                    final phone = _normalizePhoneDigits(value ?? '');
                    if (!_isValidPhoneNumber(phone)) {
                      return 'شماره تأمین‌کننده را درست وارد کنید';
                    }
                    return null;
                  },
                ),
                Row(
                  children: [
                    Expanded(
                      child: TextButton.icon(
                        onPressed: () => _pickPhoneFromCallLog(
                          title: 'انتخاب شماره تأمین‌کننده',
                        ),
                        icon: const Icon(Icons.call_outlined),
                        label: const Text('گزارش تماس'),
                      ),
                    ),
                    Expanded(
                      child: TextButton.icon(
                        onPressed: _pickPhoneFromPhonebook,
                        icon: const Icon(Icons.contacts_outlined),
                        label: const Text('دفترچه تلفن'),
                      ),
                    ),
                  ],
                ),
                TextFormField(
                  controller: _supplyTypeController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'نوع تأمین',
                    hintText: 'مثلاً آجر نسوز، ملات و چسب',
                    prefixIcon: Icon(Icons.category_outlined),
                  ),
                ),
                TextFormField(
                  controller: _accountantNameController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'نام حسابدار',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  validator: (value) {
                    if (_accountantPhoneController.text.trim().isNotEmpty &&
                        (value == null || value.trim().isEmpty)) {
                      return 'نام حسابدار را وارد کنید';
                    }
                    return null;
                  },
                ),
                TextFormField(
                  controller: _accountantPhoneController,
                  keyboardType: TextInputType.phone,
                  textDirection: TextDirection.ltr,
                  textAlign: TextAlign.left,
                  inputFormatters: [_CustomerPhoneDigitsFormatter()],
                  maxLength: 16,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'شماره تماس حسابدار',
                    prefixIcon: Icon(Icons.phone_in_talk_outlined),
                  ),
                  validator: (value) {
                    final phone = _normalizePhoneDigits(value ?? '');
                    if (phone.isNotEmpty && !_isValidPhoneNumber(phone)) {
                      return 'شماره تماس حسابدار را درست وارد کنید';
                    }
                    if (phone.isEmpty &&
                        _accountantNameController.text.trim().isNotEmpty) {
                      return 'شماره تماس حسابدار را وارد کنید';
                    }
                    return null;
                  },
                ),
                if (_personController.selectedPerson.uuid != null)
                  Align(
                    alignment: Alignment.centerRight,
                    child: FilledButton.icon(
                      onPressed: () =>
                          SupplierDialogs.selectSupplierFactories(context),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFE3F2FD),
                        foregroundColor: const Color(0xFF1565C0),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                      icon: const Icon(Icons.business_outlined, size: 18),
                      label: const Text(
                        'شرکت‌های تأمین کالا',
                      ),
                    ),
                  ),
                const Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    'این تأمین‌کننده با کدام شرکت‌ها کار می‌کند؟',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey,
                    ),
                  ),
                ),
                const SizedBox(height: AppDimensions.small),
                const Align(
                  alignment: Alignment.centerRight,
                  child: Text('دریافت پیامک تأمین برای'),
                ),
                RadioListTile<int>(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('تأمین‌کننده (پیش‌فرض)'),
                  value: 0,
                  groupValue: _supplierSmsRecipientMode,
                  onChanged: (value) =>
                      setState(() => _supplierSmsRecipientMode = value ?? 0),
                ),
                RadioListTile<int>(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('حسابدار'),
                  value: 1,
                  groupValue: _supplierSmsRecipientMode,
                  onChanged: _accountantPhoneController.text.trim().isEmpty
                      ? null
                      : (value) => setState(
                          () => _supplierSmsRecipientMode = value ?? 0,
                        ),
                ),
                RadioListTile<int>(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('هر دو'),
                  value: 2,
                  groupValue: _supplierSmsRecipientMode,
                  onChanged: _accountantPhoneController.text.trim().isEmpty
                      ? null
                      : (value) => setState(
                          () => _supplierSmsRecipientMode = value ?? 0,
                        ),
                ),
              ],

              if (_personController.selectedRole.value.role ==
                  PersonRole.customer) ...[
                // شماره تماس، با امکان ورود دستی و انتخاب از گزارش تماس
                TextFormField(
                  controller: _phoneEntryController,
                  keyboardType: TextInputType.phone,
                  textDirection: TextDirection.ltr,
                  textAlign: TextAlign.left,
                  inputFormatters: [_CustomerPhoneDigitsFormatter()],
                  maxLength: 16,
                  onChanged: _handleCustomerPhoneInput,
                  decoration: const InputDecoration(
                    labelText: 'شماره تماس مشتری',
                    hintText: 'مثال: 09123456789',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                  validator: (value) {
                    final phone = _normalizePhoneDigits(value ?? '');
                    final isNewCustomer =
                        _personController.selectedPerson.uuid == null;
                    if (isNewCustomer && phone.isEmpty) {
                      return 'شماره تماس مشتری را وارد کنید.';
                    }
                    if (phone.isNotEmpty && !_isValidPhoneNumber(phone)) {
                      return 'شماره باید شامل ۷ تا ۱۵ رقم باشد';
                    }
                    return null;
                  },
                ),
                Row(
                  children: [
                    Expanded(
                      child: TextButton.icon(
                        onPressed: _pickPhoneFromCallLog,
                        icon: const Icon(Icons.call_outlined),
                        label: const Text('گزارش تماس'),
                      ),
                    ),
                    Expanded(
                      child: FilledButton.tonalIcon(
                        onPressed: () => CustomerDialogs.addAddress(
                          context,
                          then: _personController.addAddress,
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFE5F0FF),
                          foregroundColor: const Color(0xFF1769AA),
                        ),
                        icon: const Icon(Icons.add_location_alt_outlined),
                        label: const Text('افزودن آدرس'),
                      ),
                    ),
                    Expanded(
                      child: TextButton.icon(
                        onPressed: () => CustomerDialogs.addPhoneNumber(
                          context,
                          initialTag: 'مشتری',
                          then: _addCustomerSecondaryPhone,
                        ),
                        icon: const Icon(Icons.add_call),
                        label: const Text('افزودن تماس'),
                      ),
                    ),
                  ],
                ),
              ],

              if (_personController.selectedRole.value.role !=
                  PersonRole.supplier) ...[
                //شماره تماس ها
                GetBuilder<PersonController>(
                  id: AppGetxId.phoneList,
                  builder: (cont) {
                    final primaryPhone =
                        cont.selectedPerson.phone?.trim() ?? '';
                    final extraPhones = cont.selectedPerson.phones
                        .asMap()
                        .entries
                        .where((entry) {
                          if (entry.value.syncStatus == SyncStatus.deleted) {
                            return false;
                          }
                          final phone = entry.value.phone?.trim() ?? '';
                          return phone.isNotEmpty && phone != primaryPhone;
                        })
                        .toList();
                    if (extraPhones.isEmpty) return const SizedBox.shrink();

                    return Column(
                      children: [
                        Text(
                          AppStrings.phones,
                          style: AppTheme.titleSmall(context),
                        ),
                        ...extraPhones.map((entry) {
                          final index = entry.key;
                          final phone = entry.value;
                          final tag = phone.tag?.trim() ?? '';
                          final number = phone.phone?.trim() ?? '';
                          return ListTile(
                            title: Text(
                              tag.isNotEmpty ? tag : number,
                              style: AppTheme.bodySmall(context),
                            ),
                            subtitle: tag.isNotEmpty
                                ? Text(
                                    number,
                                    textDirection: TextDirection.ltr,
                                    style: const TextStyle(
                                      fontFamily: AppFonts.yekan,
                                    ),
                                  )
                                : null,
                            leading: Icon(
                              Icons.star,
                              color: cont.selectedPerson.phone == number
                                  ? AppColors.primaryColor
                                  : AppColors.itemTagLight,
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete),
                              onPressed: () => cont.removePhone(index),
                            ),
                          );
                        }),
                      ],
                    );
                  },
                ),
                if (_personController.selectedRole.value.role ==
                    PersonRole.driver)
                  TextButton.icon(
                    onPressed: () => CustomerDialogs.addPhoneNumber(
                      context,
                      then: (phone) => _personController.addPhone(
                        phone.phone ?? '',
                        tag: phone.tag,
                      ),
                    ),
                    icon: const Icon(Icons.add),
                    label: const Text(AppStrings.addPhone),
                  ),
                if (_personController.selectedRole.value.role !=
                        PersonRole.customer ||
                    _personController.selectedPerson.uuid != null) ...[
                  const SizedBox(height: AppDimensions.extraLarge),

                  GetBuilder<PersonController>(
                    id: AppGetxId.addressList,
                    builder: (cont) {
                      return Column(
                        children: List.generate(
                          cont.selectedPerson.addresses.length,
                          (index) {
                            var address = cont.selectedPerson.addresses[index];
                            if (address.syncStatus == SyncStatus.deleted) {
                              return Container();
                            }
                            return Card(
                              elevation: 3,
                              margin: const EdgeInsets.symmetric(vertical: 4),
                              child: ListTile(
                                title: Text(
                                  address.tag?.trim().isNotEmpty == true
                                      ? address.tag!
                                      : 'آدرس ${index + 1}',
                                  style: AppTheme.bodySmall(context),
                                ),
                                subtitle: Text(
                                  address.address ?? '',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                trailing: IconButton(
                                  icon: const Icon(Icons.delete),
                                  onPressed: () => cont.removeAddress(index),
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: AppDimensions.extraLarge),
                ],

                if (_personController.selectedRole.value.role ==
                    PersonRole.driver)
                  _car(),
              ],
              const SizedBox(height: AppDimensions.extraLarge),

              //دکمه های ذخیره/انصراف
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _saveCustomer,
                      child: const Text(AppStrings.save),
                    ),
                  ),
                ],
              ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  _car() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(AppStrings.carDetail),
        AppTheme.horeizentalLine(context),
        const SizedBox(height: AppDimensions.large),
        const Text("نوع خودرو:", style: TextStyle(fontWeight: FontWeight.bold)),
        DropdownButtonFormField<String>(
          value: _personController.selectedPerson.car,
          items: AppStrings.carTypes
              .map((type) => DropdownMenuItem(value: type, child: Text(type)))
              .toList(),
          onChanged: _personController.setCar,
        ),
        const SizedBox(height: AppDimensions.large),
        CarPlate(onChange: _personController.setPlate),
        const SizedBox(height: AppDimensions.extraLarge),
      ],
    );
  }
}

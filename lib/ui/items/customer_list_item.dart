import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/invoice_controller.dart';
import 'package:khesht/controllers/main_controller.dart';
import 'package:khesht/controllers/person_controller.dart';
import 'package:khesht/controllers/supplier_controller.dart';
import 'package:khesht/controllers/sync_controller.dart';
import 'package:khesht/models/address_model.dart';
import 'package:khesht/models/invoice_model.dart';
import 'package:khesht/models/message_model.dart';
import 'package:khesht/models/person_model.dart';
import 'package:khesht/models/phone_model.dart';
import 'package:khesht/models/submit_model.dart';
import 'package:khesht/services/android_service.dart';
import 'package:khesht/services/incoming_calls_service.dart';
import 'package:khesht/services/report_drawer.dart';
import 'package:khesht/ui/dialogs/app_dialogs.dart';
import 'package:khesht/ui/dialogs/customer_dialogs.dart';
import 'package:khesht/ui/dialogs/invoice_dialogs.dart';
import 'package:khesht/ui/items/amount_item_horizontal.dart';
import 'package:khesht/utils/colors.dart';
import 'package:khesht/utils/constants.dart';
import 'package:khesht/utils/dimensions.dart';
import 'package:khesht/utils/jalali_date.dart';
import 'package:khesht/utils/fonts.dart';
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:khesht/utils/supplier_contact.dart';
import 'package:khesht/utils/theme.dart';
import 'package:khesht/utils/resolved_pending_loads.dart';

class CustomerListItem extends StatefulWidget {
  Person person;
  Color? color;
  Function()? onTap;
  FutureOr<bool> Function()? onBeforeTap;

  CustomerListItem({
    required this.person,
    this.color,
    this.onTap,
    this.onBeforeTap,
    Key? key,
  }) : super(key: key);

  @override
  State<CustomerListItem> createState() => _CustomerListItemState();
}

class _CustomerListItemState extends State<CustomerListItem>
    with SingleTickerProviderStateMixin {
  static const _freightPhoneTag = 'customer_freight_carrier';
  static const double _loadCardHeight = 91;
  final PersonController _personController = Get.find();
  final SupplierController _supplierController = Get.find();
  final InvoiceController _invoiceController = Get.find();
  final MainController _mainController = Get.find();
  double _callPrioritySwipeOffset = 0;
  final ValueNotifier<double> _callPrioritySwipeOffsetNotifier =
      ValueNotifier<double>(0);
  double _callGestureDx = 0;
  double _callGestureDy = 0;
  Axis? _callGestureAxis;
  Timer? _callPriorityLongPressTimer;
  int? _callPriorityPointer;
  bool _callPriorityLongPressRecognized = false;
  bool _showCallNumbers = false;
  bool _loadingRelatedCallContacts = false;
  Future<DateTime?>? _driverLoadingTime;
  late final AnimationController _incomingCallAnimation;
  bool _incomingCallAnimationRunning = false;
  List<({String label, String phone, Person? accountantSupplier})>
  _relatedCallTargets = [];
  final Map<String, ({Person person, Phone? savedPhone})> _relatedPhoneOwners =
      {};

  @override
  void initState() {
    super.initState();
    _incomingCallAnimation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
  }

  void _syncIncomingCallAnimation(bool isLiveIncomingCall) {
    if (isLiveIncomingCall && !_incomingCallAnimationRunning) {
      _incomingCallAnimationRunning = true;
      _incomingCallAnimation.repeat(reverse: true);
    } else if (!isLiveIncomingCall && _incomingCallAnimationRunning) {
      _incomingCallAnimationRunning = false;
      _incomingCallAnimation.stop();
      _incomingCallAnimation.value = 0;
    }
  }

  bool get _hasUndeliveredLoad {
    return (widget.person.summary.notDeliveredWeight > 0 &&
            !customersWithResolvedLegacyLoads.contains(widget.person.uuid)) ||
        _personController.hasPendingLoadForCustomer(widget.person.uuid) ||
        _personController.hasConfirmablePendingLoadForCustomer(
          widget.person.uuid,
        );
  }

  void _setCallPrioritySwipeOffset(double value) {
    _callPrioritySwipeOffset = value;
    _callPrioritySwipeOffsetNotifier.value = value;
  }

  void _rememberPhoneOwner(Person person, String? rawPhone) {
    final number = rawPhone?.trim() ?? '';
    if (number.isEmpty) return;
    Phone? savedPhone;
    // شمارهٔ اصلی باید همیشه از خود پروفایل مشتری ویرایش شود، نه از
    // رکورد تکراری احتمالی در جدول شماره‌های فرعی.
    if (person.phone?.trim() != number) {
      for (final phone in person.phones) {
        if (phone.syncStatus != SyncStatus.deleted &&
            phone.phone?.trim() == number) {
          savedPhone = phone;
          break;
        }
      }
    }
    _relatedPhoneOwners[number] = (person: person, savedPhone: savedPhone);
  }

  @override
  void didUpdateWidget(covariant CustomerListItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.person.uuid != widget.person.uuid) {
      _relatedCallTargets = [];
      _relatedPhoneOwners.clear();
      _showCallNumbers = false;
      _driverLoadingTime = null;
    } else if (!_personController.hasPendingLoadForCustomer(
      widget.person.uuid,
    )) {
      _relatedCallTargets.removeWhere(
        (target) => target.label != 'تماس با باربری',
      );
    }
  }

  List<({String label, String phone, Person? accountantSupplier})>
  _callTargetsForCustomer() {
    final targets =
        <({String label, String phone, Person? accountantSupplier})>[];
    final seenNumbers = <String>{};
    final profilePhone = widget.person.phone;
    void addTarget(String? label, String? rawPhone, String fallbackLabel) {
      final phone = rawPhone?.trim() ?? '';
      if (phone.isEmpty || !seenNumbers.add(phone)) return;
      _rememberPhoneOwner(widget.person, phone);
      var visibleLabel = label?.trim().isNotEmpty == true
          ? label!.trim()
          : fallbackLabel;
      const oldCustomerAccountantPrefix = 'customer_accountant:';
      if (visibleLabel.startsWith(oldCustomerAccountantPrefix)) {
        final savedName = visibleLabel
            .substring(oldCustomerAccountantPrefix.length)
            .trim();
        visibleLabel =
            savedName.isEmpty || savedName.toLowerCase() == 'accountant'
            ? 'حسابدار'
            : savedName;
      }
      targets.add((
        label: visibleLabel,
        phone: phone,
        accountantSupplier: null,
      ));
    }

    addTarget(widget.person.name, profilePhone, widget.person.name);
    for (final phone in widget.person.phones) {
      if (phone.syncStatus == SyncStatus.deleted) continue;
      final tag = phone.tag?.trim();
      addTarget(
        tag?.isNotEmpty == true ? tag : 'شماره تماس',
        phone.phone,
        'شماره تماس',
      );
    }
    for (final target in _relatedCallTargets) {
      if (target.phone.isEmpty &&
          (target.label == 'تماس با باربری' ||
              target.label == 'انتخاب راننده' ||
              target.accountantSupplier != null ||
              target.label == 'افزودن راننده')) {
        targets.add(target);
      } else if (target.phone.isNotEmpty &&
          (target.label == 'تماس با باربری' ||
              target.label.startsWith('تأمین‌کننده') ||
              target.label.startsWith('حسابدار') ||
              target.label.startsWith('راننده'))) {
        // شماره‌های تأمین‌کننده/راننده برای عملیات بار لازم‌اند؛
        // شماره‌های فرعی خود مشتری عمداً وارد این منو نمی‌شوند.
        addTarget(target.label, target.phone, target.label);
      }
    }
    if (!targets.any((target) => target.label == 'تماس با باربری')) {
      targets.add((
        label: 'تماس با باربری',
        phone: _personController.sharedFreightPhone,
        accountantSupplier: null,
      ));
    }
    targets.add((label: 'افزودن شماره', phone: '', accountantSupplier: null));
    return targets;
  }

  String _shortSupplierName(String name) => name
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .take(2)
      .join(' ');

  String _displayCallLabel(String label) => label;

  void _closeCallNumbers() {
    if (!mounted) return;
    setState(() {
      _showCallNumbers = false;
      widget.person.phones = [];
      _relatedCallTargets = [];
      _relatedPhoneOwners.clear();
    });
  }

  Future<void> _reloadCallNumbers() async {
    if (!mounted || !_showCallNumbers) return;
    _closeCallNumbers();
    await _toggleCallNumbers();
  }

  Future<void> _toggleCallNumbers() async {
    if (_showCallNumbers) {
      // Keep contact numbers scoped to the open side menu. They are loaded
      // again on the next open, so closed cards do not retain extra phone
      // rows or related call targets.
      _closeCallNumbers();
      return;
    }
    if (_loadingRelatedCallContacts) {
      setState(() => _showCallNumbers = true);
      return;
    }
    setState(() {
      _showCallNumbers = true;
      _loadingRelatedCallContacts = true;
    });
    try {
      final customerUuid = widget.person.uuid;
      final (
        sharedFreightPhone,
        customerPhones,
        contacts,
        itemSupplierContacts,
      ) = await (
        _personController.loadSharedFreightPhone(),
        customerUuid?.isNotEmpty == true
            ? _personController.phonesForPerson(customerUuid!)
            : Future.value(<Phone>[]),
        _invoiceController.pendingLoadCallContactsForCustomer(
          customerUuid ?? '',
        ),
        _invoiceController.invoiceItemSupplierCallContactsForCustomer(
          customerUuid ?? '',
        ),
      ).wait;
      if (!mounted || widget.person.uuid != customerUuid || !_showCallNumbers) {
        return;
      }
      widget.person.phones = customerPhones;
      const legacyAccountantPrefix = 'customer_accountant:';
      _relatedPhoneOwners.clear();
      _rememberPhoneOwner(widget.person, widget.person.phone);
      for (final phone in widget.person.phones) {
        _rememberPhoneOwner(widget.person, phone.phone);
      }
      final relatedSuppliers = contacts
          .where((contact) => contact.role == 'تأمین‌کننده')
          .map((contact) => contact.person)
          .toList();
      final legacyAccountantPhones = widget.person.phones
          .where(
            (phone) =>
                phone.syncStatus != SyncStatus.deleted &&
                phone.tag?.startsWith(legacyAccountantPrefix) == true,
          )
          .toList();
      if (relatedSuppliers.length == 1 && legacyAccountantPhones.isNotEmpty) {
        final supplier = relatedSuppliers.single;
        final supplierAlreadyHasAccountant = supplier.phones.any(
          (phone) =>
              phone.syncStatus != SyncStatus.deleted &&
              supplierAccountantMetadata(phone.tag) != null,
        );
        if (!supplierAlreadyHasAccountant) {
          for (final legacyPhone in legacyAccountantPhones) {
            final accountantName = legacyPhone.tag!
                .substring(legacyAccountantPrefix.length)
                .trim();
            final moved = await _personController.movePhoneToPerson(
              phone: legacyPhone,
              from: widget.person,
              to: supplier,
              tag: supplierAccountantTag(
                name: accountantName,
                smsRecipientMode: 0,
              ),
            );
            if (moved != null) {
              supplier.phones.removeWhere((phone) => phone.uuid == moved.uuid);
              supplier.phones.add(moved);
            }
          }
        }
      }
      final targets =
          <({String label, String phone, Person? accountantSupplier})>[];
      final accountantTargets =
          <({String label, String phone, Person? accountantSupplier})>[];
      final driverTargets =
          <({String label, String phone, Person? accountantSupplier})>[];
      final freightTargets =
          <({String label, String phone, Person? accountantSupplier})>[];
      final seenNumbers = <String>{};
      final seenAccountantNumbers = <String>{};
      for (final contact in [...contacts, ...itemSupplierContacts]) {
        final person = contact.person;
        _rememberPhoneOwner(person, person.phone);
        for (final phone in person.phones) {
          _rememberPhoneOwner(person, phone.phone);
        }
        if (contact.role == 'تأمین‌کننده') {
          final activePhones = person.phones
              .where((phone) => phone.syncStatus != SyncStatus.deleted)
              .toList();
          final accountantNamesByPhone = <String, String>{};
          for (final phone in activePhones) {
            final metadata = supplierAccountantMetadata(phone.tag);
            final number = phone.phone?.trim() ?? '';
            if (metadata == null || number.isEmpty) continue;
            accountantNamesByPhone.putIfAbsent(
              number,
              () => metadata['name']?.toString().trim() ?? '',
            );
          }
          final accountantPhones = accountantNamesByPhone.keys.toSet();
          var supplierPhone = person.phone?.trim() ?? '';
          if (supplierPhone.isEmpty ||
              accountantPhones.contains(supplierPhone)) {
            final supplierPhoneCandidates = activePhones
                .where(
                  (phone) =>
                      supplierAccountantMetadata(phone.tag) == null &&
                      phone.phone?.trim().isNotEmpty == true,
                )
                .map((phone) => phone.phone!.trim())
                .toList();
            supplierPhone = supplierPhoneCandidates.isEmpty
                ? ''
                : supplierPhoneCandidates.first;
          }
          if (supplierPhone.isNotEmpty && seenNumbers.add(supplierPhone)) {
            targets.add((
              label: 'تأمین‌کننده ${_shortSupplierName(person.name)}',
              phone: supplierPhone,
              accountantSupplier: null,
            ));
          }
          for (final entry in accountantNamesByPhone.entries) {
            final phone = entry.key;
            if (seenNumbers.add(phone) && seenAccountantNumbers.add(phone)) {
              accountantTargets.add((
                label: entry.value.isEmpty
                    ? 'حسابدار'
                    : 'حسابدار ${_shortSupplierName(entry.value)}',
                phone: phone,
                accountantSupplier: null,
              ));
            }
          }
          if (accountantPhones.isEmpty) {
            accountantTargets.add((
              label: 'ثبت حسابدار',
              phone: '',
              accountantSupplier: person,
            ));
          }
          continue;
        }
        final contactNumbers = <String>[];
        void addNumber(String? rawPhone) {
          final phone = rawPhone?.trim() ?? '';
          if (phone.isEmpty || contactNumbers.contains(phone)) return;
          contactNumbers.add(phone);
        }

        addNumber(person.phone);
        for (final savedPhone in person.phones) {
          if (savedPhone.syncStatus == SyncStatus.deleted) continue;
          addNumber(savedPhone.phone);
        }
        if (contact.role == 'راننده') {
          final driverPhone = contactNumbers.isNotEmpty
              ? contactNumbers.first
              : '';
          if (driverPhone.isEmpty) {
            driverTargets.add((
              label:
                  'افزودن شماره به راننده ${_shortSupplierName(person.name)}',
              phone: '',
              accountantSupplier: person,
            ));
          } else if (seenNumbers.add(driverPhone)) {
            targets.add((
              label: person.name.trim().isEmpty
                  ? 'راننده'
                  : 'راننده ${_shortSupplierName(person.name)}',
              phone: driverPhone,
              accountantSupplier: null,
            ));
          }
          continue;
        }
        for (var index = 0; index < contactNumbers.length; index++) {
          final phone = contactNumbers[index];
          if (!seenNumbers.add(phone)) continue;
          targets.add((
            label: contact.role == 'راننده' && person.name.trim().isNotEmpty
                ? 'راننده ${_shortSupplierName(person.name)}'
                : contact.role,
            phone: phone,
            accountantSupplier: null,
          ));
        }
      }
      if (contacts.any((contact) => contact.role == 'نیاز به راننده')) {
        driverTargets.add((
          label: 'افزودن راننده',
          phone: '',
          accountantSupplier: null,
        ));
      }
      var freightPhone = sharedFreightPhone;
      if (freightPhone.isEmpty) {
        freightPhone =
            widget.person.phones
                .where(
                  (phone) =>
                      phone.syncStatus != SyncStatus.deleted &&
                      phone.tag == _freightPhoneTag &&
                      phone.phone?.trim().isNotEmpty == true,
                )
                .map((phone) => phone.phone!.trim())
                .firstOrNull ??
            '';
        if (freightPhone.isNotEmpty) {
          await _personController.saveSharedFreightPhone(freightPhone);
        }
      }
      freightTargets.add((
        label: 'تماس با باربری',
        phone: freightPhone,
        accountantSupplier: null,
      ));
      if (contacts.any((contact) => contact.role == 'تماس با باربری')) {
        driverTargets.insert(0, (
          label: 'انتخاب راننده',
          phone: '',
          accountantSupplier: null,
        ));
      }
      targets.addAll(freightTargets);
      targets.addAll(driverTargets);
      targets.addAll(accountantTargets);
      setState(() => _relatedCallTargets = targets);
    } catch (_) {
      if (mounted) {
        Get.snackbar(
          'تماس',
          'شماره‌های راننده و تأمین‌کننده بار بارگذاری نشد.',
        );
      }
    } finally {
      if (mounted) setState(() => _loadingRelatedCallContacts = false);
    }
  }

  Future<void> _openCustomerSms() async {
    final phone = widget.person.selectedPhone;
    if (phone == null || phone.isEmpty) {
      Get.snackbar('پیامک‌های مشتری', 'شماره تماس مشتری ثبت نشده است.');
      return;
    }
    try {
      await AndroidService.openSmsConversation(phone);
    } catch (_) {
      if (mounted) {
        Get.snackbar('پیامک‌های مشتری', 'برنامه پیامک تلفن باز نشد.');
      }
    }
  }

  Widget _callNumberActions() {
    final targets = _callTargetsForCustomer();
    if (targets.isEmpty && _loadingRelatedCallContacts) {
      return const SizedBox(
        width: 176,
        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }
    if (targets.isEmpty) {
      return const SizedBox(
        width: 176,
        child: Text('شماره‌ای ثبت نشده', textAlign: TextAlign.center),
      );
    }
    final itemCount = targets.length + (_loadingRelatedCallContacts ? 1 : 0);
    return SizedBox(
      width: 176,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final rowHeight = constraints.maxHeight.isFinite
              ? (constraints.maxHeight / itemCount).clamp(44.0, 1000.0)
              : 52.0;
          return ListView.builder(
            padding: EdgeInsets.zero,
            itemExtent: rowHeight,
            itemCount: itemCount,
            itemBuilder: (context, index) {
              if (index == targets.length) {
                return const Padding(
                  padding: EdgeInsets.all(8),
                  child: Center(
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                );
              }
              final target = targets[index];
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
                decoration: BoxDecoration(
                  color: target.label == 'تماس با باربری'
                      ? const Color(0xFFE6F0FF)
                      : const Color(0xFFFFF6D7),
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x26000000),
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onLongPress: target.label == 'تماس با باربری'
                        ? () => _editFreightPhone()
                        : target.phone.isNotEmpty
                        ? () => _editRelatedPhone(target)
                        : null,
                    onTap: () async {
                      if (target.label == 'انتخاب راننده') {
                        await _openPendingLoadForDriverSelection();
                        return;
                      }
                      if (target.label == 'افزودن شماره' &&
                          target.phone.isEmpty) {
                        CustomerDialogs.addPhoneNumber(
                          context,
                          title:
                              'افزودن شماره به مشتری ${widget.person.name.trim()}',
                          nameLabel: 'عنوان شماره',
                          initialTag: 'شماره تماس',
                          allowDuplicate: true,
                          then: (phone) async {
                            try {
                              final number = phone.phone?.trim() ?? '';
                              if (number.isEmpty) {
                                Get.snackbar(
                                  'ثبت شماره',
                                  'شماره تماس را وارد کنید.',
                                );
                                return;
                              }
                              phone.phone = number;
                              phone.tag = phone.tag?.trim().isNotEmpty == true
                                  ? phone.tag!.trim()
                                  : 'شماره تماس';
                              if (_personController.selectedPerson.uuid !=
                                  widget.person.uuid) {
                                await _personController.selectPerson(
                                  person: widget.person,
                                );
                              }
                              final saved = await _personController
                                  .replaceDuplicatePhoneAndAdd(
                                    _personController.selectedPerson,
                                    phone,
                                  );
                              if (!mounted) return;
                              if (saved == null) {
                                if (_personController.selectedPerson.phone
                                        ?.trim() ==
                                    number) {
                                  widget.person.phone = number;
                                  setState(() {});
                                  return;
                                }
                                Get.snackbar(
                                  'ثبت شماره',
                                  'ثبت شماره برای این مشتری انجام نشد.',
                                );
                                return;
                              }
                              widget.person.phones = [
                                ..._personController.selectedPerson.phones,
                              ];
                              setState(() {});
                            } catch (error) {
                              if (mounted) {
                                Get.snackbar(
                                  'ثبت شماره',
                                  'ثبت شماره انجام نشد: $error',
                                );
                              }
                            }
                          },
                        );
                        return;
                      }
                      if (target.label == 'تماس با باربری' &&
                          target.phone.isEmpty) {
                        Get.snackbar(
                          'تماس با باربری',
                          'برای ثبت شماره، روی این دکمه نگه دارید.',
                        );
                        return;
                      }
                      if (target.label.startsWith('افزودن شماره به راننده') &&
                          target.accountantSupplier != null) {
                        final driver = target.accountantSupplier!;
                        CustomerDialogs.addPhoneNumber(
                          context,
                          title: 'افزودن شماره به راننده ${driver.name.trim()}',
                          nameLabel: 'نام راننده',
                          allowDuplicate: true,
                          then: (phone) async {
                            final saved = await _personController
                                .replaceDuplicatePhoneAndAdd(driver, phone);
                            if (saved != null && mounted) {
                              setState(() {
                                _relatedCallTargets = [
                                  ..._relatedCallTargets.where(
                                    (item) => !identical(
                                      item.accountantSupplier,
                                      driver,
                                    ),
                                  ),
                                  (
                                    label:
                                        'راننده ${_shortSupplierName(driver.name)}',
                                    phone: saved.phone ?? '',
                                    accountantSupplier: null,
                                  ),
                                ];
                              });
                            }
                          },
                        );
                        return;
                      }
                      if (target.label == 'افزودن راننده') {
                        CustomerDialogs.addPhoneNumber(
                          context,
                          title:
                              'افزودن راننده برای مشتری ${widget.person.name.trim()}',
                          nameLabel: 'نام راننده',
                          allowDuplicate: true,
                          then: (phone) async {
                            try {
                              await _personController
                                  .removeDuplicatePhoneRecords(phone.phone);
                              final driver = await _personController
                                  .registerDriverForPhone(
                                    phoneNumber: phone.phone ?? '',
                                    name: phone.tag ?? '',
                                  );
                              if (mounted) {
                                setState(() {
                                  _relatedCallTargets = [
                                    ..._relatedCallTargets.where(
                                      (item) => item.label != 'افزودن راننده',
                                    ),
                                    (
                                      label:
                                          'راننده ${_shortSupplierName(driver.name)}',
                                      phone: phone.phone ?? '',
                                      accountantSupplier: null,
                                    ),
                                  ];
                                });
                              }
                            } catch (_) {
                              Get.snackbar('راننده', 'ثبت راننده انجام نشد.');
                            }
                          },
                        );
                        return;
                      }
                      if (target.label == 'ثبت حسابدار' &&
                          target.accountantSupplier != null) {
                        CustomerDialogs.addPhoneNumber(
                          context,
                          title:
                              'ثبت حسابدار برای تأمین‌کنندهٔ ${target.accountantSupplier!.name.trim()}',
                          nameLabel: 'نام حسابدار',
                          allowDuplicate: true,
                          then: (phone) async {
                            phone.tag = supplierAccountantTag(
                              name: phone.tag ?? '',
                              smsRecipientMode: 0,
                            );
                            final saved = await _personController
                                .replaceDuplicatePhoneAndAdd(
                                  target.accountantSupplier!,
                                  phone,
                                );
                            if (saved != null && mounted) {
                              setState(() {
                                _relatedCallTargets = [
                                  ..._relatedCallTargets.where(
                                    (item) => !identical(
                                      item.accountantSupplier,
                                      target.accountantSupplier,
                                    ),
                                  ),
                                  (
                                    label:
                                        supplierAccountantMetadata(
                                                  saved.tag,
                                                )?['name']
                                                ?.toString()
                                                .trim()
                                                .isNotEmpty ==
                                            true
                                        ? 'حسابدار ${_shortSupplierName(supplierAccountantMetadata(saved.tag)!['name'].toString())}'
                                        : 'حسابدار',
                                    phone: saved.phone ?? '',
                                    accountantSupplier: null,
                                  ),
                                ];
                              });
                            }
                          },
                        );
                        return;
                      }
                      try {
                        await AndroidService.call(target.phone);
                      } catch (_) {
                        Get.snackbar(
                          'تماس',
                          'شماره تماس قابل شماره‌گیری نیست.',
                        );
                      }
                    },
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical:
                            target.label == 'تماس با باربری' ||
                                target.label == 'انتخاب راننده'
                            ? 11
                            : 9,
                      ),
                      child: Row(
                        textDirection: TextDirection.rtl,
                        children: [
                          Icon(
                            target.label == 'انتخاب راننده'
                                ? Icons.local_shipping_outlined
                                : Icons.call,
                            size:
                                target.label == 'تماس با باربری' ||
                                    target.label == 'انتخاب راننده'
                                ? 20
                                : 18,
                            color: target.label == 'تماس با باربری'
                                ? const Color(0xFF315E9B)
                                : target.label == 'انتخاب راننده'
                                ? const Color(0xFF287A52)
                                : const Color(0xFF287A52),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              _displayCallLabel(target.label),
                              textDirection: TextDirection.rtl,
                              textAlign: TextAlign.right,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: AppFonts.yekan,
                                fontSize:
                                    target.label == 'تماس با باربری' ||
                                        target.label == 'انتخاب راننده'
                                    ? 13
                                    : 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _editUnnamedContact(String phoneNumber) async {
    Phone? contact;
    for (final savedPhone in widget.person.phones) {
      if (savedPhone.syncStatus != SyncStatus.deleted &&
          savedPhone.phone?.trim() == phoneNumber.trim()) {
        contact = savedPhone;
        break;
      }
    }
    if (contact == null) return;
    final nameController = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('نام‌گذاری مخاطب'),
          content: TextField(
            controller: nameController,
            autofocus: true,
            textDirection: TextDirection.rtl,
            decoration: const InputDecoration(labelText: 'نام مخاطب'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('انصراف'),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, nameController.text.trim()),
              child: const Text('ذخیره'),
            ),
          ],
        ),
      ),
    );
    nameController.dispose();
    if (name?.trim().isEmpty != false || !mounted) return;
    final saved = await _personController.updatePhoneLabel(
      widget.person,
      contact,
      name!.trim(),
    );
    if (saved && mounted) setState(() {});
  }

  Future<void> _editRelatedPhone(
    ({String label, String phone, Person? accountantSupplier}) target,
  ) async {
    final owner = _relatedPhoneOwners[target.phone];
    if (owner == null) {
      Get.snackbar('ویرایش شماره', 'اطلاعات این شماره پیدا نشد.');
      return;
    }
    final original = owner.savedPhone;
    final editable = Phone(
      uuid: original?.uuid,
      personUuid: owner.person.uuid,
      phone: target.phone,
      tag: original?.tag ?? target.label,
    );
    CustomerDialogs.addPhoneNumber(
      context,
      title: 'ویرایش شمارهٔ ${target.label}',
      nameLabel: 'عنوان شماره',
      initialPhone: editable,
      onDelete: () async {
        final deleted = await _personController.deletePhoneFromPerson(
          owner.person,
          original,
        );
        if (!deleted || !mounted) return;
        _closeCallNumbers();
        await _toggleCallNumbers();
      },
      then: (replacement) async {
        final saved = await _personController.updatePhoneNumber(
          owner.person,
          original,
          replacement,
        );
        if (!saved || !mounted) return;
        _closeCallNumbers();
        await _toggleCallNumbers();
      },
    );
  }

  void _editFreightPhone() {
    final current = _personController.sharedFreightPhone;
    CustomerDialogs.addPhoneNumber(
      context,
      title: 'ویرایش شماره عمومی باربری',
      nameLabel: 'عنوان',
      initialPhone: Phone(phone: current, tag: 'باربری'),
      allowDuplicate: true,
      onDelete: current.isEmpty
          ? null
          : () async {
              await _personController.saveSharedFreightPhone('');
              if (mounted) {
                _closeCallNumbers();
              }
            },
      then: (phone) async {
        await _personController.saveSharedFreightPhone(phone.phone ?? '');
        if (!mounted) return;
        _closeCallNumbers();
        await _toggleCallNumbers();
      },
    );
  }

  @override
  void dispose() {
    _callPriorityLongPressTimer?.cancel();
    _incomingCallAnimation.dispose();
    _callPrioritySwipeOffsetNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final customerRemain =
        _personController.unifiedRemainForCustomer(widget.person);
    final isCallPriority = _personController.isCallPriorityCustomer(
      widget.person,
    );
    final isActivityPriority = _personController.isActivityPriorityCustomer(
      widget.person,
    );
    final isLiveIncomingCall = _personController.isLiveIncomingCallCustomer(
      widget.person,
    );
    _syncIncomingCallAnimation(isLiveIncomingCall);
    final incomingActivityAt = isActivityPriority
        ? _personController.incomingActivityTimeFor(widget.person)
        : null;
    final incomingActivityIsSms =
        isActivityPriority &&
        _personController.isSmsActivityLatestFor(widget.person);
    final latestIncomingSms = isActivityPriority
        ? _personController.latestIncomingSmsFor(widget.person)
        : null;
    final hasPendingLoad = _personController.hasPendingLoadForCustomer(
      widget.person.uuid,
    );
    final canConfirmPendingLoad = _personController
        .hasConfirmablePendingLoadForCustomer(widget.person.uuid);
    final hasAssignedPendingLoad = _personController
        .hasAssignedPendingLoadForCustomer(widget.person.uuid);
    final hasUndeliveredLoad =
        (widget.person.summary.notDeliveredWeight > 0 &&
            !customersWithResolvedLegacyLoads.contains(widget.person.uuid)) ||
        hasPendingLoad ||
        canConfirmPendingLoad;
    final hasProformaBalance = customerRemain == 0 && _latestInvoiceIsTemp;
    final canOpenCallList =
        customerRemain != 0 || hasUndeliveredLoad || hasProformaBalance;
    final customerCard = InkWell(
      onTap: () async {
        if (widget.onBeforeTap != null) {
          final consumed = await widget.onBeforeTap!();
          if (!mounted || consumed) return;
        }
        _personController.selectPerson(person: widget.person);
        _invoiceController.selectCustomer(widget.person);
        if (widget.onTap != null) {
          widget.onTap!();
        }
        _mainController.to(ScreenNames.customer);
      },
      child: Container(
        decoration: BoxDecoration(
          color: isLiveIncomingCall
              ? const Color(0xFFFFF5E7)
              : widget.color ?? Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isLiveIncomingCall
                ? const Color(0xFFFF8A00)
                : hasPendingLoad || canConfirmPendingLoad
                ? const Color(0xFFF0A22E)
                : Colors.transparent,
            width: isLiveIncomingCall || hasPendingLoad || canConfirmPendingLoad
                ? 1.4
                : 0,
          ),
          boxShadow: [
            BoxShadow(
              color: isLiveIncomingCall
                  ? const Color(0x33FF8A00)
                  : const Color(0x1A0A2342),
              blurRadius: isLiveIncomingCall ? 10 : 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        margin: const EdgeInsets.symmetric(vertical: 7, horizontal: 14),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        child: _modernCustomerContent(
          context,
          customerRemain: customerRemain,
          hasPendingLoad: hasPendingLoad,
          canConfirmPendingLoad: canConfirmPendingLoad,
          hasAssignedPendingLoad: hasAssignedPendingLoad,
          incomingActivityAt: incomingActivityAt,
          incomingActivityIsSms: incomingActivityIsSms,
          latestIncomingSms: latestIncomingSms,
          isLiveIncomingCall: isLiveIncomingCall,
        ),
      ),
    );
    if (!canOpenCallList && !isActivityPriority) return customerCard;

    return Listener(
      onPointerDown: (event) {
        _callPriorityLongPressTimer?.cancel();
        _callPriorityPointer = event.pointer;
        _callPriorityLongPressRecognized = false;
        _setCallPrioritySwipeOffset(0);
        _callGestureDx = 0;
        _callGestureDy = 0;
        _callGestureAxis = null;
        _callPriorityLongPressTimer = Timer(
          const Duration(milliseconds: 500),
          () {
            _callPriorityLongPressRecognized = true;
          },
        );
      },
      onPointerMove: (event) {
        if (event.pointer != _callPriorityPointer) return;
        _callGestureDx += event.delta.dx;
        _callGestureDy += event.delta.dy;
        if (_callGestureAxis == null) {
          if (_callGestureDx.abs() + _callGestureDy.abs() < 12) return;
          _callGestureAxis = _callGestureDx.abs() > _callGestureDy.abs()
              ? Axis.horizontal
              : Axis.vertical;
        }
        if (_callGestureAxis != Axis.horizontal) return;
        if (_showCallNumbers && event.delta.dx < 0) {
          _setCallPrioritySwipeOffset(
            (_callPrioritySwipeOffset + event.delta.dx)
                .clamp(-176, 0)
                .toDouble(),
          );
          return;
        }
        if (!_showCallNumbers && event.delta.dx < 0) {
          _callPriorityLongPressTimer?.cancel();
          _setCallPrioritySwipeOffset(
            (_callPrioritySwipeOffset + event.delta.dx)
                .clamp(-176, 0)
                .toDouble(),
          );
          return;
        }
        if (isCallPriority &&
            _callPriorityLongPressRecognized &&
            event.delta.dx > 0) {
          _setCallPrioritySwipeOffset(
            (_callPrioritySwipeOffset + event.delta.dx)
                .clamp(0, 120)
                .toDouble(),
          );
          return;
        }
        if (!_showCallNumbers &&
            canOpenCallList &&
            !_callPriorityLongPressRecognized &&
            event.delta.dx > 0) {
          _callPriorityLongPressTimer?.cancel();
          _setCallPrioritySwipeOffset(
            (_callPrioritySwipeOffset + event.delta.dx)
                .clamp(0, 176)
                .toDouble(),
          );
          return;
        }
      },
      onPointerUp: (event) {
        if (event.pointer != _callPriorityPointer) return;
        _callPriorityLongPressTimer?.cancel();
        final permanentlyDismiss =
            isCallPriority &&
            _callPriorityLongPressRecognized &&
            _callPrioritySwipeOffset >= 64;
        final permanentlyDismissFromLeft =
            isCallPriority &&
            !_showCallNumbers &&
            _callPrioritySwipeOffset <= -64;
        final temporarilyDismiss =
            isActivityPriority &&
            !isCallPriority &&
            !_callPriorityLongPressRecognized &&
            !_showCallNumbers &&
            _callPrioritySwipeOffset <= -64;
        final openCallList =
            !_showCallNumbers &&
            canOpenCallList &&
            !_callPriorityLongPressRecognized &&
            _callPrioritySwipeOffset >= 64;
        final closeCallList =
            _showCallNumbers && _callPrioritySwipeOffset <= -64;
        _callPriorityPointer = null;
        _callPriorityLongPressRecognized = false;
        _callGestureAxis = null;
        _setCallPrioritySwipeOffset(0);
        if (permanentlyDismiss || permanentlyDismissFromLeft) {
          _personController.confirmDismissCallPriorityCustomer(widget.person);
        } else if (closeCallList) {
          _closeCallNumbers();
        } else if (openCallList) {
          _toggleCallNumbers();
        } else if (temporarilyDismiss) {
          if (isCallPriority) {
            _personController.temporarilyDismissCallPriorityCustomer(
              widget.person,
            );
          } else {
            _personController.temporarilyDismissSmsPriorityCustomer(
              widget.person,
            );
          }
        }
      },
      onPointerCancel: (event) {
        if (event.pointer != _callPriorityPointer) return;
        _callPriorityLongPressTimer?.cancel();
        _callPriorityPointer = null;
        _callPriorityLongPressRecognized = false;
        _callGestureAxis = null;
        _setCallPrioritySwipeOffset(0);
      },
      child: Builder(
        builder: (context) {
          final callMenu = _showCallNumbers && canOpenCallList
              ? _callNumberActions()
              : null;
          return ValueListenableBuilder<double>(
            valueListenable: _callPrioritySwipeOffsetNotifier,
            builder: (context, swipeOffset, _) => Stack(
              children: [
                if (_showCallNumbers || swipeOffset != 0)
                  Positioned.fill(
                    child: Container(
                      margin: const EdgeInsets.symmetric(
                        vertical: AppDimensions.medium,
                        horizontal: AppDimensions.large,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.itemLight,
                        borderRadius: BorderRadius.circular(
                          AppDimensions.medium,
                        ),
                      ),
                      alignment: swipeOffset < 0
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      padding: _showCallNumbers
                          ? EdgeInsets.zero
                          : EdgeInsets.symmetric(
                              horizontal: AppDimensions.large,
                            ),
                      child:
                          callMenu ??
                          Row(
                            mainAxisSize: MainAxisSize.max,
                            children: [
                              Flexible(
                                child: Text(
                                  swipeOffset < 0
                                      ? isCallPriority
                                          ? 'نادیده‌گرفتن دائمی تماس‌ها'
                                          : 'پنهان‌سازی موقت'
                                      : isCallPriority
                                      ? 'نادیده‌گرفتن دائمی شماره'
                                      : 'برای حذف موقت به چپ بکشید',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: AppDimensions.small),
                              const Icon(Icons.remove_circle_outline),
                            ],
                          ),
                    ),
                  ),
                Transform.translate(
                  offset: Offset(swipeOffset + (_showCallNumbers ? 176 : 0), 0),
                  child: customerCard,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  bool _hasContactPhone(Person person) {
    if (person.phone?.trim().isNotEmpty == true) return true;
    return person.phones.any(
      (phone) =>
          phone.syncStatus != SyncStatus.deleted &&
          phone.phone?.trim().isNotEmpty == true,
    );
  }

  Widget _modernCustomerContent(
    BuildContext context, {
    required int customerRemain,
    required bool hasPendingLoad,
    required bool canConfirmPendingLoad,
    required bool hasAssignedPendingLoad,
    required DateTime? incomingActivityAt,
    required bool incomingActivityIsSms,
    required String? latestIncomingSms,
    required bool isLiveIncomingCall,
  }) {
    final summary = widget.person.summary;
    final pendingWeight = _personController.pendingLoadWeightForCustomer(
      widget.person.uuid,
    );
    final canConfirmAssignedLoad =
        canConfirmPendingLoad || hasAssignedPendingLoad;
    final confirmWithoutDriver =
        canConfirmPendingLoad && !hasAssignedPendingLoad;
    final driverLoadingTime = hasAssignedPendingLoad
        ? (_driverLoadingTime ??= _firstDriverCallToday())
        : null;
    final weight = pendingWeight > 0
        ? pendingWeight
        : summary.notDeliveredWeight;
    final isDebtor = customerRemain > 0;
    final balanceColor = isDebtor
        ? const Color(0xFFD5262D)
        : const Color(0xFF18A84A);
    final balanceBackground = isDebtor
        ? const Color(0xFFFFD9D9)
        : const Color(0xFFDFFFCA);
    final hasContactPhone = _hasContactPhone(widget.person);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            textDirection: TextDirection.rtl,
            children: [
              Icon(
                widget.person.organization != 0
                    ? Icons.business_outlined
                    : Icons.person_outline,
                color: const Color(0xFF111B2E),
                size: 31,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Align(
                        alignment: Alignment.centerRight,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          textDirection: TextDirection.rtl,
                          children: [
                            Flexible(
                              child: Text(
                                widget.person.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.right,
                                style: const TextStyle(
                                  color: Color(0xFF0C1B35),
                                  fontSize: 20,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                            if (widget.person.isSelected) ...[
                              const SizedBox(width: 6),
                              IconButton(
                                onPressed: () =>
                                    _personController.toggleCustomerStar(
                                      widget.person,
                                    ),
                                tooltip: 'حذف از اولویت',
                                visualDensity: VisualDensity.compact,
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(
                                  minWidth: 28,
                                  minHeight: 28,
                                ),
                                icon: const Icon(
                                  Icons.star,
                                  color: Color(0xFFFFB300),
                                  size: 22,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (!hasContactPhone)
                        const Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            'فاقد شماره تماس',
                            style: TextStyle(
                              color: Color(0xFFD32F2F),
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              if (isLiveIncomingCall) ...[
                const SizedBox(width: 7),
                _animatedIncomingCallIndicator(),
              ] else if (incomingActivityAt != null) ...[
                const SizedBox(width: 7),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  textDirection: TextDirection.ltr,
                  children: [
                    Icon(
                      incomingActivityIsSms
                          ? Icons.sms_outlined
                          : Icons.call_outlined,
                      size: 16,
                      color: const Color(0x66111B2E),
                    ),
                    const SizedBox(width: 3),
                    Text(
                      '${incomingActivityAt.hour.toString().padLeft(2, '0')}:${incomingActivityAt.minute.toString().padLeft(2, '0')}',
                      style: AppTheme.bodySmall(context)
                          .copyWith(color: const Color(0xFF667085)),
                    ),
                  ],
                ),
              ],
            ],
          ),
          const SizedBox(height: 9),
          const Divider(height: 1, thickness: 1, color: Color(0xFFE7EBF2)),
          const SizedBox(height: 9),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            textDirection: TextDirection.rtl,
            children: [
              Expanded(
                child: Column(
                  children: [
                    _customerMetricRow('خرید', summary.totalSell),
                    _customerMetricRow('دریافتی', summary.totalReceive),
                    if (_hasUndeliveredLoad) ...[
                      const SizedBox(height: 7),
                      _loadWeightCard(
                        weight,
                        isInTransit: hasAssignedPendingLoad,
                        driverLoadingTime: driverLoadingTime,
                        onTap: canConfirmAssignedLoad
                            ? _confirmPendingCustomerLoad
                            : null,
                      ),
                      if ((hasPendingLoad || canConfirmAssignedLoad) &&
                          !confirmWithoutDriver) ...[
                        const SizedBox(height: 7),
                        _loadActionButton(
                          canConfirmAssignedLoad,
                          hasAssignedPendingLoad: hasAssignedPendingLoad,
                        ),
                      ],
                    ] else ...[
                      const SizedBox(height: 7),
                      _disabledLoadCard(),
                    ],
                  ],
                ),
              ),
              Container(
                width: 2,
                margin: const EdgeInsets.symmetric(horizontal: 10),
                color: const Color(0xFF344A88),
              ),
              SizedBox(
                width: 158,
                child: Column(
                  children: [
                    Container(
                      height: 59,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE3E9FF),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        textDirection: TextDirection.rtl,
                        children: [
                          const Icon(
                            Icons.calendar_month_outlined,
                            color: Color(0xFF111B2E),
                            size: 27,
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                const Text(
                                  'آخرین خرید',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  AppDate.shortDate(summary.lastSell),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 7),
                    InkWell(
                      onTap: () async {
                        await _supplierController.loadSuppliers();
                        if (!mounted) return;
                        final smsRemain = _personController
                            .unifiedRemainForCustomer(widget.person);
                        if (smsRemain == 0) {
                          Get.snackbar(
                            'ارسال پیامک',
                            'مانده حساب مشتری 0 است و پیامک مانده ارسال نمی‌شود.',
                          );
                          return;
                        }
                        CustomerDialogs.confirmRemindSms(
                          context,
                          widget.person,
                          remainOverride: smsRemain,
                        );
                      },
                      onDoubleTap: _openCustomerSms,
                      borderRadius: BorderRadius.circular(15),
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 110),
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: customerRemain == 0
                              ? (_latestInvoiceIsTemp
                                    ? const Color(0xFFFFF3CD)
                                    : const Color(0xFFE5EAFE))
                              : balanceBackground,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: customerRemain == 0
                            ? Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.check_circle_outline,
                                    size: 31,
                                    color: Color(0xFF142B4A),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    _latestInvoiceIsTemp
                                        ? AppStrings.isTempInvoice
                                        : 'تسویه کامل',
                                    style: TextStyle(
                                      color: _latestInvoiceIsTemp
                                          ? Colors.orange.shade800
                                          : null,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  if (_latestInvoiceIsTemp &&
                                      _latestInvoiceAmount != null) ...[
                                    const SizedBox(height: 5),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFFE082),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        '${_latestInvoiceMoney(_latestInvoiceAmount!)} میلیون تومان',
                                        style: TextStyle(
                                          color: Colors.orange.shade900,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              )
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    isDebtor ? 'بدهکار' : 'بستانکار',
                                    style: TextStyle(
                                      color: balanceColor,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  Text(
                                    '${isDebtor ? '' : '−'}${_customerMoney(customerRemain.abs())}',
                                    style: TextStyle(
                                      color: balanceColor,
                                      fontSize: 27,
                                      fontWeight: FontWeight.w900,
                                      height: 1.05,
                                    ),
                                  ),
                                  Text(
                                    'میلیون تومان',
                                    style: TextStyle(
                                      color: balanceColor,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                    if (hasAssignedPendingLoad) ...[
                      const SizedBox(height: 7),
                      _pendingSmsActions(),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (confirmWithoutDriver) ...[
            const SizedBox(height: 7),
            _loadActionButton(true, hasAssignedPendingLoad: false),
          ],
          Container(
            height: 1,
            margin: const EdgeInsets.only(top: 9, left: 4, right: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFD4D7DE),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 8),
          if (latestIncomingSms != null) ...[
            Row(
              textDirection: TextDirection.rtl,
              children: [
                const Icon(
                  Icons.sms_outlined,
                  size: 16,
                  color: Color(0xFF667085),
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    latestIncomingSms,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    softWrap: false,
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      color: Color(0xFF667085),
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _animatedIncomingCallIndicator() {
    return AnimatedBuilder(
      animation: _incomingCallAnimation,
      builder: (context, child) {
        final progress = _incomingCallAnimation.value;
        return Transform.translate(
          offset: Offset(3 - (progress * 6), 0),
          child: Transform.rotate(angle: (progress - 0.5) * 0.35, child: child),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
        decoration: BoxDecoration(
          color: const Color(0xFFFF8A00),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          textDirection: TextDirection.rtl,
          children: [
            Icon(Icons.call_rounded, color: Colors.white, size: 17),
            SizedBox(width: 4),
            Text(
              'در حال تماس',
              style: TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _customerMetricRow(String title, int amount) {
    return Container(
      height: 39,
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFD4D7DE))),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerRight,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          textDirection: TextDirection.rtl,
          children: [
            Text(
              title,
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
            ),
            const SizedBox(width: 8),
            Text(
              _customerMoney(amount),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
            ),
            const SizedBox(width: 5),
            const Text(
              'میلیون تومان',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }

  Widget _loadWeightCard(
    num weight, {
    bool isInTransit = false,
    Future<DateTime?>? driverLoadingTime,
    VoidCallback? onTap,
  }) {
    final card = Container(
      width: double.infinity,
      height: _loadCardHeight,
      padding: const EdgeInsets.symmetric(horizontal: 9),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F3F7),
        borderRadius: BorderRadius.circular(15),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              textDirection: TextDirection.rtl,
              children: [
                const Icon(Icons.local_shipping_outlined, size: 24),
                const SizedBox(width: 5),
                Text(
                  isInTransit ? 'در حال ارسال' : 'مانده بار',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              '${_customerDigits(weight.toStringAsFixed(0))} KG',
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              style: const TextStyle(
                color: Colors.red,
                fontSize: 13,
                fontWeight: FontWeight.w900,
              ),
            ),
            if (driverLoadingTime != null)
              FutureBuilder<DateTime?>(
                future: driverLoadingTime,
                builder: (context, snapshot) {
                  final loadingTime = snapshot.data;
                  if (loadingTime == null) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      'زمان بارگیری: ${_customerDigits('${loadingTime.hour.toString().padLeft(2, '0')}:${loadingTime.minute.toString().padLeft(2, '0')}')}',
                      textDirection: TextDirection.rtl,
                      style: const TextStyle(
                        color: Color(0xFF475467),
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );

    if (onTap == null) return card;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: card,
      ),
    );
  }

  Future<DateTime?> _firstDriverCallToday() async {
    final customerUuid = widget.person.uuid?.trim() ?? '';
    if (customerUuid.isEmpty) return null;

    try {
      final contacts = await _invoiceController
          .pendingLoadCallContactsForCustomer(customerUuid);
      final driverNumbers = <String>{
        for (final contact in contacts)
          if (contact.role == 'راننده') ...[
            _normalizedPhone(contact.person.phone),
            ...contact.person.phones.map(
              (phone) => _normalizedPhone(phone.phone),
            ),
          ],
      }..remove('');
      if (driverNumbers.isEmpty) return null;

      final now = DateTime.now();
      final todayStart = DateTime(now.year, now.month, now.day);
      final tomorrowStart = todayStart.add(const Duration(days: 1));
      final calls = await IncomingCallsService.readRecentCalls();
      int? firstTimestamp;
      for (final call in calls) {
        // Android uses 1 for incoming and 3 for missed calls. Both mean the
        // driver called the office and are valid loading-time markers.
        if (call.type != 1 && call.type != 3) continue;
        if (!driverNumbers.contains(_normalizedPhone(call.number))) continue;
        final timestamp = DateTime.fromMillisecondsSinceEpoch(call.timestamp);
        if (timestamp.isBefore(todayStart) ||
            !timestamp.isBefore(tomorrowStart)) {
          continue;
        }
        if (firstTimestamp == null || call.timestamp < firstTimestamp) {
          firstTimestamp = call.timestamp;
        }
      }
      return firstTimestamp == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(firstTimestamp);
    } catch (_) {
      // Call-history access is optional; omit the loading time when it is
      // unavailable rather than blocking the customer list.
      return null;
    }
  }

  String _normalizedPhone(String? phone) {
    if (phone == null || phone.isEmpty) return '';
    final digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.startsWith('0098')) return digits.substring(4);
    if (digits.startsWith('98') && digits.length == 12) {
      return digits.substring(2);
    }
    if (digits.startsWith('0') && digits.length == 11) {
      return digits.substring(1);
    }
    return digits;
  }

  Widget _disabledLoadCard() {
    return Container(
      width: double.infinity,
      height: _loadCardHeight,
      padding: const EdgeInsets.symmetric(horizontal: 9),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFD5D9E1)),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Row(
              mainAxisSize: MainAxisSize.min,
              textDirection: TextDirection.rtl,
              children: [
                Icon(
                  Icons.local_shipping_outlined,
                  size: 22,
                  color: Color(0xFF98A2B3),
                ),
                SizedBox(width: 5),
                Text(
                  'مانده بار',
                  style: TextStyle(
                    color: Color(0xFF98A2B3),
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              'KG 0',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF98A2B3),
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _loadActionButton(
    bool canConfirmPendingLoad, {
    bool hasAssignedPendingLoad = false,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 45,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: canConfirmPendingLoad
              ? const Color(0xFFDFFFCB)
              : const Color(0xFFE3F0FF),
          foregroundColor: canConfirmPendingLoad
              ? const Color(0xFF149B44)
              : const Color(0xFF1546C2),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        onPressed: canConfirmPendingLoad
            ? _confirmPendingCustomerLoad
            : _openPendingLoadForDriverSelection,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                canConfirmPendingLoad
                    ? Icons.check_circle_outline
                    : Icons.local_shipping_outlined,
              ),
              const SizedBox(width: 5),
              Text(
                canConfirmPendingLoad
                    ? hasAssignedPendingLoad
                          ? 'تأیید ارسال بار'
                          : 'تأیید ارسال بار بدون راننده'
                    : 'تماس با باربری',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _customerDigits(String value) {
    const latin = '0123456789';
    const persian = '۰۱۲۳۴۵۶۷۸۹';
    return value.split('').map((char) {
      final index = latin.indexOf(char);
      return index < 0 ? char : persian[index];
    }).join();
  }

  bool get _latestInvoiceIsTemp {
    final invoices = _activeCustomerInvoices;
    if (invoices.isEmpty) return widget.person.latestInvoiceIsTemp == true;

    _sortCustomerInvoices(invoices);
    return invoices.last.isTemp;
  }

  int? get _latestInvoiceAmount {
    final invoices = _activeCustomerInvoices;
    if (invoices.isEmpty) return widget.person.latestInvoiceAmount;

    _sortCustomerInvoices(invoices);
    return invoices.last.total.toInt();
  }

  List<Invoice> get _activeCustomerInvoices => widget.person.invoices
      .where((invoice) => invoice.syncStatus != SyncStatus.deleted)
      .toList();

  void _sortCustomerInvoices(List<Invoice> invoices) {
    invoices.sort((left, right) {
      final dateOrder = left.date.compareTo(right.date);
      if (dateOrder != 0) return dateOrder;
      final idOrder = (left.id ?? 0).compareTo(right.id ?? 0);
      return idOrder != 0
          ? idOrder
          : (left.uuid ?? '').compareTo(right.uuid ?? '');
    });
  }

  String _customerMoney(int rial) {
    final value = rial.abs() < 10000000
        ? (rial / 10000000).toStringAsFixed(3)
        : (rial / 10000000).round().toString();
    return _customerDigits(
      value
          .replaceAll('.', '٫')
          .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => '٬'),
    );
  }

  String _latestInvoiceMoney(int rial) {
    final millions = rial / 10000000;
    if (millions.abs() < 1) {
      return _customerDigits(millions.toStringAsFixed(1).replaceAll('.', '٫'));
    }
    return _customerMoney(rial);
  }

  Widget _pendingSmsActions() => SizedBox(
    width: double.infinity,
    height: 45,
    child: ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        foregroundColor: const Color(0xFF1E2A44),
        backgroundColor: const Color(0xFFE9D9FF),
        visualDensity: VisualDensity.compact,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      ),
      onPressed: _openPendingLoadSmsForm,
      icon: const Icon(Icons.sms_outlined),
      label: const FittedBox(
        fit: BoxFit.scaleDown,
        child: Text('ارسال پیام‌ها'),
      ),
    ),
  );

  Future<void> _openPendingLoadSmsForm() async {
    await _invoiceController.selectCustomer(widget.person);
    await _personController.loadCustomerInvoicesWithSubmits(widget.person);
    final loadsByDriver = <String, List<({Invoice invoice, Submit submit})>>{};
    final driverNames = <String, String>{};
    final contacts = await _invoiceController
        .pendingLoadCallContactsForCustomer(widget.person.uuid ?? '');
    if (widget.person.uuid?.isNotEmpty == true) {
      widget.person.phones = await _personController.phonesForPerson(
        widget.person.uuid!,
      );
    }
    final driverNamesByUuid = <String, String>{
      for (final contact in contacts)
        if (contact.role == 'راننده' && contact.person.uuid != null)
          contact.person.uuid!: contact.person.name,
    };
    for (final invoice in widget.person.invoices) {
      if (!invoice.voidInvoice) continue;
      for (final submit in invoice.submits) {
        if (submit.isTemp &&
            (submit.driver != null ||
                submit.driverUuid?.trim().isNotEmpty == true ||
                submit.driverPhone?.trim().isNotEmpty == true) &&
            submit.syncStatus != SyncStatus.deleted &&
            submit.details.any(
              (detail) => detail.syncStatus != SyncStatus.deleted,
            )) {
          final driver = submit.driver;
          final driverKey =
              (submit.driverUuid ??
                      driver?.uuid ??
                      submit.driverPhone ??
                      driver?.phone ??
                      driver?.name ??
                      '')
                  .trim();
          final key = driverKey.isEmpty
              ? 'driver-${driverNames.length}'
              : driverKey;
          loadsByDriver
              .putIfAbsent(key, () => <({Invoice invoice, Submit submit})>[])
              .add((invoice: invoice, submit: submit));
          final driverName = submit.driver?.name.trim();
          driverNames[key] = driverName?.isNotEmpty == true
              ? driverName!
              : driverNamesByUuid[submit.driverUuid]?.trim().isNotEmpty == true
              ? driverNamesByUuid[submit.driverUuid]!.trim()
              : 'راننده';
        }
      }
    }
    if (loadsByDriver.isEmpty) {
      Get.snackbar('ارسال پیامک', 'بار ارسال‌نشده‌ای با راننده پیدا نشد.');
      return;
    }

    final driverKeys = loadsByDriver.keys.toList();
    final selectedDriverKey = driverKeys.length == 1
        ? driverKeys.single
        : await showDialog<String>(
            context: context,
            builder: (dialogContext) => AlertDialog(
              title: const Text('انتخاب راننده برای ارسال پیامک'),
              content: SizedBox(
                width: double.maxFinite,
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: driverKeys.length,
                  itemBuilder: (context, index) {
                    final key = driverKeys[index];
                    return ListTile(
                      leading: const Icon(Icons.local_shipping_outlined),
                      title: Text(driverNames[key] ?? 'راننده'),
                      subtitle: Text(
                        '${loadsByDriver[key]!.length} بار ارسال‌نشده',
                      ),
                      onTap: () => Navigator.pop(dialogContext, key),
                    );
                  },
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('انصراف'),
                ),
              ],
            ),
          );
    if (selectedDriverKey == null || !mounted) return;

    final selectedLoads = loadsByDriver[selectedDriverKey]!;
    await _invoiceController.goToInvoice(selectedLoads.first.invoice);
    final firstSubmit =
        _invoiceController.selectedInvoice.submits.firstWhereOrNull(
          (submit) => submit.uuid == selectedLoads.first.submit.uuid,
        ) ??
        selectedLoads.first.submit;
    await _invoiceController.ensureSubmitCustomerAddress(firstSubmit);
    _invoiceController.selectSubmit(firstSubmit);
    if (!mounted) return;
    var selectedDriverAddress =
        firstSubmit.address ?? _invoiceController.selectedInvoice.address;
    final supplierNames = contacts
        .where((contact) => contact.role == 'تأمین‌کننده')
        .map((contact) => contact.person.name.trim())
        .where((name) => name.isNotEmpty)
        .toSet()
        .join('، ');

    await InvoiceDialogs.showSendSmsDialog(
      context: context,
      customerName: widget.person.name,
      driverName: driverNames[selectedDriverKey] ?? 'راننده',
      supplierName: supplierNames.isEmpty ? 'تأمین‌کننده' : supplierNames,
      smsContacts: {
        'مشتری': _smsContactsForPerson(widget.person, 'مشتری'),
        'راننده': contacts
            .where((contact) => contact.role == 'راننده')
            .expand(
              (contact) => _smsContactsForPerson(contact.person, contact.role),
            )
            .toSet()
            .toList(),
        'تأمین‌کننده': contacts
            .where((contact) => contact.role == 'تأمین‌کننده')
            .expand(
              (contact) => _smsContactsForPerson(contact.person, contact.role),
            )
            .toSet()
            .toList(),
      },
      submitHasAddress: firstSubmit.address?.address?.trim().isNotEmpty == true,
      submitHasDriver:
          firstSubmit.driver != null ||
          firstSubmit.driverUuid?.trim().isNotEmpty == true ||
          firstSubmit.driverPhone?.trim().isNotEmpty == true,
      selectedAddress: selectedDriverAddress,
      onSend: (selectedTypes) async {
        for (final load in selectedLoads) {
          await _invoiceController.goToInvoice(load.invoice);
          final refreshedSubmit = _invoiceController.selectedInvoice.submits
              .firstWhereOrNull((submit) => submit.uuid == load.submit.uuid);
          final submit = refreshedSubmit ?? load.submit;
          final addressForDriver = selectedDriverAddress;
          if (selectedTypes.contains(MessageType.customerForDriver) &&
              addressForDriver != null) {
            _invoiceController.changeInvoiceAddress(addressForDriver);
            _invoiceController.changeSubmitAddress(submit, addressForDriver);
          } else {
            await _invoiceController.ensureSubmitCustomerAddress(submit);
          }
          _invoiceController.selectSubmit(submit);
          await _invoiceController.sendSms(submit, selectedTypes);
        }
      },
    );
  }

  List<SmsContact> _smsContactsForPerson(Person? person, String fallbackLabel) {
    if (person == null) return const [];
    final label = person.name.trim().isEmpty
        ? fallbackLabel
        : person.name.trim();
    return [person.phone, ...person.phones.map((phone) => phone.phone)]
        .whereType<String>()
        .map((phone) => phone.trim())
        .where((phone) {
          return phone.isNotEmpty;
        })
        .map((phone) => (label: label, phone: phone))
        .toSet()
        .toList();
  }

  Future<void> _confirmPendingCustomerLoad({bool asCustomer = false}) async {
    List<Submit> findPendingLoads() =>
        widget.person.invoices
            .where((invoice) => invoice.voidInvoice)
            .expand((invoice) => invoice.submits)
            .where(
              (submit) =>
                  submit.isTemp &&
                  submit.syncStatus != SyncStatus.deleted &&
                  (asCustomer
                      ? submit.driver == null &&
                            submit.driverUuid?.trim().isEmpty != false &&
                            submit.driverPhone?.trim().isEmpty != false &&
                            !submit.isByCustomer
                      : submit.driver != null ||
                            submit.driverUuid?.trim().isNotEmpty == true ||
                            submit.driverPhone?.trim().isNotEmpty == true ||
                            submit.isByCustomer ||
                            submit.details.any(
                              (detail) =>
                                  (detail.supplierUuid?.isNotEmpty == true ||
                                      detail.wareHouseType < 0) &&
                                  detail.syncStatus != SyncStatus.deleted,
                            )) &&
                  submit.details.any(
                    (detail) => detail.syncStatus != SyncStatus.deleted,
                  ),
            )
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));

    final hasCachedInvoices = widget.person.invoices.isNotEmpty;
    if (hasCachedInvoices) {
      _invoiceController.selectedCustomer = widget.person;
    } else {
      await _invoiceController.selectCustomer(widget.person);
    }
    var pendingLoads = findPendingLoads();
    if (pendingLoads.isEmpty && hasCachedInvoices) {
      await _invoiceController.selectCustomer(widget.person);
      pendingLoads = findPendingLoads();
    }

    if (pendingLoads.isEmpty) {
      Get.snackbar(
        'تأیید تحویل بار',
        'بارِ آمادهٔ تأیید برای این مشتری پیدا نشد.',
      );
      return;
    }

    Submit? selectedLoad;
    if (pendingLoads.length == 1) {
      selectedLoad = pendingLoads.single;
    } else {
      selectedLoad = await showDialog<Submit>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('انتخاب بار برای تأیید'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: pendingLoads.length,
              itemBuilder: (context, index) {
                final load = pendingLoads[index];
                final driverName = asCustomer
                    ? 'بدون راننده؛ حمل توسط مشتری'
                    : load.isByCustomer
                    ? 'توسط مشتری'
                    : load.driver?.name ?? 'راننده';
                return ListTile(
                  title: Text(driverName),
                  subtitle: Text(AppDate.shortDate(load.date)),
                  onTap: () => Navigator.pop(dialogContext, load),
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('انصراف'),
            ),
          ],
        ),
      );
    }
    if (selectedLoad == null || !mounted) return;

    if (asCustomer) {
      selectedLoad.isByCustomer = true;
      selectedLoad.syncStatus = SyncStatus.pending;
    } else {
      final confirmed = await AppDialogs.confirmAlert(
        context,
        'ارسال بار تأیید شود؟',
        _invoiceController.submitDeliveryConfirmationMessage(selectedLoad),
        color: AppColors.saveLight,
      );
      if (confirmed != true || !mounted) return;
    }
    await _invoiceController.changeSubmitDelivery(selectedLoad);
    final customerUuid = widget.person.uuid;
    if (customerUuid != null && customerUuid.isNotEmpty) {
      await Get.find<SyncController>().calculateSummary(customerUuid);
      await _personController.selectPerson(person: widget.person);
      _personController.updateGetPerson(customerUuid);
      _personController.refreshCustomerList();
      await _personController.refreshPendingLoadCustomers();
    }
    if (!mounted || !_showCallNumbers) return;
    if (widget.person.summary.remain == 0) {
      // A settled customer no longer needs any supplier/driver suggestions
      // from the card's side menu.
      _closeCallNumbers();
    } else {
      // Re-read the links so a final supplier replaces the item's default
      // supplier immediately after the load is confirmed.
      await _reloadCallNumbers();
    }
  }

  Future<void> _openPendingLoadForDriverSelection() async {
    await _invoiceController.selectCustomer(widget.person);
    final invoices =
        widget.person.invoices.where((invoice) => invoice.voidInvoice).toList()
          ..sort((a, b) => b.date.compareTo(a.date));
    final pendingLoads = <({Invoice invoice, Submit submit})>[];

    for (final invoice in invoices) {
      await _invoiceController.goToInvoice(invoice);
      for (final submit in _invoiceController.submits) {
        if (!submit.isTemp ||
            submit.syncStatus == SyncStatus.deleted ||
            submit.driver != null ||
            submit.driverUuid?.trim().isNotEmpty == true ||
            submit.driverPhone?.trim().isNotEmpty == true ||
            submit.isByCustomer ||
            !submit.details.any(
              (detail) => detail.syncStatus != SyncStatus.deleted,
            )) {
          continue;
        }
        pendingLoads.add((invoice: invoice, submit: submit));
      }
    }

    if (pendingLoads.isEmpty) {
      Get.snackbar(
        'انتخاب راننده',
        'بارِ در انتظار انتخاب راننده برای این مشتری پیدا نشد.',
      );
      return;
    }

    CustomerDialogs.addPhoneNumber(
      context,
      title: 'ثبت راننده برای مشتری ${widget.person.name.trim()}',
      nameLabel: 'نام راننده',
      allowDuplicate: true,
      optionLabel: 'نوع خودرو',
      options: AppStrings.carTypes.where((type) => type != '-').toList(),
      thenWithOption: (phone, car) async {
        try {
          if (!mounted) return;
          final shouldSend = await showDialog<bool>(
            context: context,
            builder: (dialogContext) => Directionality(
              textDirection: TextDirection.rtl,
              child: AlertDialog(
                title: const Text('ثبت راننده'),
                content: Text(
                  'بار ${pendingLoads.length == 1 ? '' : 'های آماده'} '
                  'برای راننده ${phone.tag?.trim() ?? ''} ثبت شود؟',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext, false),
                    child: const Text('انصراف'),
                  ),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(dialogContext, true),
                    child: const Text('ثبت راننده'),
                  ),
                ],
              ),
            ),
            barrierDismissible: false,
          );
          if (shouldSend != true) return;

          await _personController.removeDuplicatePhoneRecords(phone.phone);
          final driver = await _personController.registerDriverForPhone(
            phoneNumber: phone.phone ?? '',
            name: phone.tag ?? '',
            car: car,
          );
          for (final load in pendingLoads) {
            await _invoiceController.goToInvoice(load.invoice);
            _invoiceController.selectSubmit(load.submit);
            await _invoiceController.selectDriver(
              driver,
              driverPhone: phone.phone,
            );
          }
          await _personController.refreshPendingLoadCustomers();
          if (mounted) {
            _closeCallNumbers();
          }
        } catch (error) {
          Get.snackbar('ثبت راننده', 'ثبت راننده انجام نشد: $error');
        }
      },
    );
  }
}

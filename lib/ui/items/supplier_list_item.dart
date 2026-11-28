import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/invoice_controller.dart';
import 'package:khesht/controllers/main_controller.dart';
import 'package:khesht/controllers/person_controller.dart';
import 'package:khesht/controllers/supplier_controller.dart';
import 'package:khesht/models/phone_model.dart';
import 'package:khesht/services/android_service.dart';
import 'package:khesht/ui/dialogs/customer_dialogs.dart';
import 'package:khesht/models/person_model.dart';
import 'package:khesht/utils/colors.dart';
import 'package:khesht/utils/constants.dart';
import 'package:khesht/utils/dimensions.dart';
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/supplier_contact.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:khesht/utils/theme.dart';

class SupplierListItem extends StatefulWidget {
  final Person supplier;
  final bool simple;
  final bool showActiveToggle;
  final VoidCallback? onToggleActive;
  final Color? color;
  final Function()? onTap;

  SupplierListItem({
    required this.supplier,
    this.simple = true,
    this.showActiveToggle = false,
    this.onToggleActive,
    this.color,
    this.onTap,
    Key? key,
  }) : super(key: key);

  @override
  State<SupplierListItem> createState() => _SupplierListItemState();
}

class _SupplierListItemState extends State<SupplierListItem> {
  final SupplierController _supplierController = Get.find();
  final InvoiceController _invoiceController = Get.find();
  final MainController _mainController = Get.find();
  final PersonController _personController = Get.find();
  bool _showContacts = false;
  bool _loadingContacts = false;
  List<Phone> _supplierPhones = [];
  double _contactSwipeOffset = 0;

  @override
  void didUpdateWidget(covariant SupplierListItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.supplier.uuid != widget.supplier.uuid) {
      _showContacts = false;
      _loadingContacts = false;
      _supplierPhones = [];
      _contactSwipeOffset = 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    return widget.simple ? _simpleItem() : _swipeableCompleteItem();
  }

  Widget _simpleItem() {
    final isPrevious = _supplierController.isPreviousCustomerSupplier(
      widget.supplier.uuid,
    );
    final isPreferred = _supplierController.isPreferredSupplier(
      widget.supplier.uuid,
    );
    final isHighlighted = isPrevious || isPreferred;
    final hasContactPhone = _hasContactPhone(widget.supplier);
    return Container(
      margin: const EdgeInsets.symmetric(
        vertical: AppDimensions.medium,
        horizontal: AppDimensions.large,
      ),
      decoration: BoxDecoration(
        color: isPrevious
            ? const Color(0xFFE3F2FD)
            : isPreferred
            ? AppColors.saveLight.withOpacity(0.18)
            : const Color(0xFFFFF5E5),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isPrevious
              ? const Color(0xFF1976D2)
              : isPreferred
              ? AppColors.saveLight
              : Colors.transparent,
          width: 1.5,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x22000000),
            blurRadius: 5,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () async {
            await _invoiceController.selectSupplier(widget.supplier);
            if (!mounted) return;
            widget.onTap?.call();
            _mainController.to(ScreenNames.submitDetailSelect);
          },
          child: SizedBox(
            height: 88,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.medium,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    widget.supplier.name,
                    textAlign: TextAlign.center,
                    style: AppTheme.titleMedium(context),
                  ),
                  if (!hasContactPhone)
                    const Text(
                      'فاقد شماره تماس',
                      style: TextStyle(
                        color: Color(0xFFD32F2F),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  if (isHighlighted)
                    Text(
                      isPrevious
                          ? 'تأمین‌کننده قبلی این مشتری'
                          : 'پیشنهادی برای این کالا',
                      style: AppTheme.bodySmall(context)
                          .copyWith(
                            color: isPrevious
                                ? const Color(0xFF1565C0)
                                : AppColors.saveLight,
                          ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _completeItem() {
    final hasContactPhone = _hasContactPhone(widget.supplier);
    return GestureDetector(
      onTap: () {
        _supplierController.selectSupplier(widget.supplier);
        if (widget.onTap != null) {
          widget.onTap!();
        }
        _mainController.to(ScreenNames.supplier);
      },
      child: Container(
        constraints: const BoxConstraints(minHeight: 150),
        decoration: BoxDecoration(
          color: !widget.supplier.isActive
              ? const Color(0xFFF0F0F0)
              : widget.color ?? const Color(0xFFFFF5E5),
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [
            BoxShadow(
              color: Color(0x22000000),
              blurRadius: 5,
              offset: Offset(0, 2),
            ),
          ],
        ),
        margin: const EdgeInsets.symmetric(
          vertical: AppDimensions.medium,
          horizontal: AppDimensions.large,
        ),
        padding: const EdgeInsets.symmetric(
          vertical: AppDimensions.medium,
          horizontal: AppDimensions.small,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            //نام تامین‌کننده
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.supplier.name,
                        style: AppTheme.titleMedium(context).copyWith(
                          fontSize: 11,
                          color: widget.supplier.isActive
                              ? null
                              : const Color(0xFF777777),
                        ),
                      ),
                      if (!hasContactPhone)
                        const Text(
                          'فاقد شماره تماس',
                          style: TextStyle(
                            color: Color(0xFFD32F2F),
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                    ],
                  ),
                ),
                if (widget.showActiveToggle)
                  IconButton(
                    tooltip: widget.supplier.isActive
                        ? 'غیرفعال کردن تأمین‌کننده'
                        : 'فعال کردن تأمین‌کننده',
                    onPressed: widget.onToggleActive,
                    icon: Icon(
                      widget.supplier.isActive
                          ? Icons.toggle_on
                          : Icons.toggle_off,
                      size: 34,
                      color: widget.supplier.isActive
                          ? const Color(0xFF388E3C)
                          : const Color(0xFF888888),
                    ),
                  ),
                _supplierRemainStatus(widget.supplier.summary.remain),
              ],
            ),
          ],
        ),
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

  String _supplierMoneyText(int amount) {
    return (amount / 10000000).round().toFormattedString();
  }

  Widget _supplierRemainStatus(int remain) {
    final isPositive = remain < 0;
    final amountColor = remain == 0
        ? null
        : isPositive
        ? AppColors.errorLight
        : AppColors.saveLight;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              remain == 0 ? '' : _supplierMoneyText(remain.abs()),
              style: AppTheme.bodySmall(context).copyWith(
                color: amountColor,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _swipeableCompleteItem() {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragUpdate: (details) {
        if (_showContacts && details.delta.dx < 0) {
          setState(() {
            _contactSwipeOffset = (_contactSwipeOffset + details.delta.dx)
                .clamp(0, 230)
                .toDouble();
          });
        } else if (!_showContacts && details.delta.dx > 0) {
          setState(() {
            _contactSwipeOffset = (_contactSwipeOffset + details.delta.dx)
                .clamp(0, 230)
                .toDouble();
          });
        }
      },
      onHorizontalDragEnd: (details) async {
        final open = !_showContacts && _contactSwipeOffset >= 70;
        final close = _showContacts && _contactSwipeOffset < 160;
        if (open) {
          setState(() => _contactSwipeOffset = 230);
          await _toggleContacts();
        } else if (close) {
          setState(() {
            _contactSwipeOffset = 0;
            _showContacts = false;
          });
        } else {
          setState(() {
            _contactSwipeOffset = _showContacts ? 230 : 0;
          });
        }
      },
      onHorizontalDragCancel: () {
        setState(() => _contactSwipeOffset = _showContacts ? 230 : 0);
      },
      child: Stack(
        children: [
          Positioned.fill(
            child: Container(
              margin: const EdgeInsets.symmetric(
                vertical: AppDimensions.medium,
                horizontal: AppDimensions.large,
              ),
              decoration: BoxDecoration(
                color: AppColors.itemLight,
                borderRadius: BorderRadius.circular(AppDimensions.medium),
              ),
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.only(left: 8),
              child: _showContacts
                  ? SizedBox(width: 220, child: _contactActions())
                  : const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.phone_in_talk_outlined),
                        SizedBox(width: AppDimensions.small),
                        Text('برای تماس به راست بکشید'),
                      ],
                    ),
            ),
          ),
          Transform.translate(
            offset: Offset(_contactSwipeOffset, 0),
            child: _completeItem(),
          ),
        ],
      ),
    );
  }

  String _shortName(String value) => value
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .take(2)
      .join(' ');

  String _phoneLabel(Phone phone) {
    final metadata = supplierAccountantMetadata(phone.tag);
    if (metadata != null) {
      final name = metadata['name']?.toString().trim() ?? '';
      return name.isEmpty ? 'حسابدار' : 'حسابدار ${_shortName(name)}';
    }

    final tag = phone.tag?.trim() ?? '';
    if (tag.isEmpty) return 'مخاطب';
    if (tag.toLowerCase() == 'manager') return 'مدیر';
    return tag;
  }

  List<({String label, String phone})> _contactTargets() {
    final targets = <({String label, String phone})>[];
    final seen = <String>{};
    final primaryPhone = widget.supplier.phone?.trim() ?? '';
    if (primaryPhone.isNotEmpty) {
      seen.add(primaryPhone);
      targets.add((
        label: 'تأمین‌کننده ${_shortName(widget.supplier.name)}',
        phone: primaryPhone,
      ));
    }
    for (final phone in _supplierPhones) {
      if (phone.syncStatus == SyncStatus.deleted) continue;
      final number = phone.phone?.trim() ?? '';
      if (number.isEmpty || !seen.add(number)) continue;
      targets.add((label: _phoneLabel(phone), phone: number));
    }
    return targets;
  }

  Future<void> _toggleContacts() async {
    if (_showContacts) {
      setState(() {
        _showContacts = false;
        _contactSwipeOffset = 0;
      });
      return;
    }
    setState(() {
      _showContacts = true;
      _loadingContacts = true;
    });
    try {
      final uuid = widget.supplier.uuid;
      final phones = uuid == null || uuid.isEmpty
          ? <Phone>[]
          : await _personController.phonesForPerson(uuid);
      if (!mounted || widget.supplier.uuid != uuid) return;
      widget.supplier.phones = phones;
      setState(() => _supplierPhones = phones);
    } finally {
      if (mounted) setState(() => _loadingContacts = false);
    }
  }

  Future<void> _addContact() async {
    CustomerDialogs.addPhoneNumber(
      context,
      title: 'افزودن مخاطب تأمین‌کننده',
      nameLabel: 'عنوان مخاطب',
      then: (phone) async {
        final saved = await _personController.addPhoneToPerson(
          widget.supplier,
          phone,
        );
        if (!mounted || saved == null) return;
        setState(() => _supplierPhones = [..._supplierPhones, saved]);
      },
    );
  }

  Future<void> _editContact(({String label, String phone}) target) async {
    final primaryPhone = widget.supplier.phone?.trim() ?? '';
    Phone? original;
    if (target.phone != primaryPhone) {
      original = _supplierPhones.firstWhereOrNull(
        (phone) => phone.phone?.trim() == target.phone,
      );
    }

    final editable = Phone(
      uuid: original?.uuid,
      personUuid: widget.supplier.uuid,
      phone: target.phone,
      tag: original?.tag ?? target.label,
    );
    CustomerDialogs.addPhoneNumber(
      context,
      title: 'ویرایش ${target.label}',
      nameLabel: 'عنوان مخاطب',
      initialPhone: editable,
      onDelete: () async {
        final deleted = await _personController.deletePhoneFromPerson(
          widget.supplier,
          original,
        );
        if (!deleted || !mounted) return;
        setState(() {
          _showContacts = false;
          _contactSwipeOffset = 0;
          _supplierPhones = _supplierPhones
              .where((phone) => phone.uuid != original?.uuid)
              .toList();
        });
        await _toggleContacts();
      },
      then: (replacement) async {
        final saved = await _personController.updatePhoneNumber(
          widget.supplier,
          original,
          replacement,
        );
        if (!saved || !mounted) return;
        setState(() {
          _showContacts = false;
          _contactSwipeOffset = 0;
        });
        await _toggleContacts();
      },
    );
  }

  Widget _contactActions() {
    final targets = _contactTargets();
    if (_loadingContacts) {
      return const Center(
        child: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }
    final itemCount = targets.length + 1;
    return LayoutBuilder(
      builder: (context, constraints) {
        final rowHeight = constraints.maxHeight.isFinite
            ? (constraints.maxHeight / itemCount).clamp(44.0, 72.0)
            : 52.0;
        return ListView.builder(
          padding: EdgeInsets.zero,
          itemExtent: rowHeight,
          itemCount: itemCount,
          itemBuilder: (context, index) {
            final isAddButton = index == targets.length;
            final target = isAddButton ? null : targets[index];
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
              decoration: BoxDecoration(
                color: isAddButton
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
                  onLongPress: isAddButton ? null : () => _editContact(target!),
                  onTap: isAddButton
                      ? _addContact
                      : () async {
                          try {
                            await AndroidService.call(target!.phone);
                          } catch (_) {
                            Get.snackbar(
                              'تماس',
                              'شماره تماس قابل شماره‌گیری نیست.',
                            );
                          }
                        },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Row(
                      textDirection: TextDirection.ltr,
                      children: [
                        Icon(
                          isAddButton ? Icons.person_add_alt_1 : Icons.call,
                          size: 18,
                          color: isAddButton
                              ? const Color(0xFF315E9B)
                              : const Color(0xFF287A52),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            isAddButton
                                ? 'افزودن مدیر یا مخاطب'
                                : target!.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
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
    );
  }
}

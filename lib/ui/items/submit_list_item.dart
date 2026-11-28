import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/invoice_controller.dart';
import 'package:khesht/controllers/main_controller.dart';
import 'package:khesht/controllers/supplier_controller.dart';
import 'package:khesht/controllers/ware_controller.dart';
import 'package:khesht/controllers/ware_house_controller.dart';
import 'package:khesht/models/address_model.dart';
import 'package:khesht/models/message_model.dart';
import 'package:khesht/models/submit_detail_model.dart';
import 'package:khesht/models/submit_model.dart';
import 'package:khesht/models/person_model.dart';
import 'package:khesht/models/returned_model.dart';
import 'package:khesht/models/ware_model.dart';
import 'package:khesht/ui/dialogs/app_dialogs.dart';
import 'package:khesht/ui/dialogs/date_picker.dart';
import 'package:khesht/ui/dialogs/invoice_dialogs.dart';
import 'package:khesht/ui/dialogs/supplier_dialogs.dart';
import 'package:khesht/ui/items/ware_name.dart';
import 'package:khesht/utils/colors.dart';
import 'package:khesht/utils/constants.dart';
import 'package:khesht/utils/dimensions.dart';
import 'package:khesht/utils/fonts.dart';
import 'package:khesht/utils/jalali_date.dart';
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:khesht/utils/theme.dart';
import 'package:shamsi_date/shamsi_date.dart';

class SubmitListItem extends StatefulWidget {
  int index;
  Submit submit;
  bool showCategory;
  bool deleteAble;
  bool allowAddItems;
  bool detailsExpanded;
  Function()? onDriverTap;
  Function()? onToggleDetails;
  Function()? onClick;
  Function(bool? v)? onSelect;

  SubmitListItem({
    required this.index,
    required this.submit,
    this.onClick,
    this.showCategory = false,
    this.deleteAble = false,
    this.allowAddItems = false,
    this.detailsExpanded = false,
    this.onDriverTap,
    this.onToggleDetails,
    this.onSelect,
    Key? key,
  }) : super(key: key);

  @override
  State<SubmitListItem> createState() => _SubmitListItemState();
}

class _SubmitListItemState extends State<SubmitListItem> {
  final MainController _mainController = Get.find();
  final InvoiceController _invoiceController = Get.find();
  final SupplierController _supplierController = Get.find();
  final WareController _wareController = Get.find();

  bool get _hasAssignedDriver =>
      widget.submit.driver != null ||
      widget.submit.driverUuid?.trim().isNotEmpty == true ||
      widget.submit.driverPhone?.trim().isNotEmpty == true;

  @override
  Widget build(BuildContext context) {
    return GetBuilder<InvoiceController>(
      id: widget.submit.uuid,
      builder: (_) {
        return GestureDetector(
          onLongPress: () {},
          onTap: widget.onClick ?? widget.onToggleDetails,
          child: Column(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    decoration: AppTheme.invoiceCardDecoration,
                    margin: const EdgeInsets.only(
                      right: AppDimensions.medium,
                      left: AppDimensions.medium,
                      top: AppDimensions.large,
                      bottom: AppDimensions.verySmall,
                    ),
                    padding: const EdgeInsets.symmetric(
                      vertical: AppDimensions.medium,
                      horizontal: AppDimensions.small,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Row(
                      children: [
                        if (widget.submit.isTemp)
                          Text(
                            AppDate.shortDate(widget.submit.date),
                            style: AppTheme.titleSmall(context),
                          )
                        else
                          TextButton.icon(
                            onPressed: _editConfirmationDate,
                            icon: const Icon(Icons.edit_calendar_outlined),
                            label: Text(
                              'تاریخ تأیید ارسال: ${AppDate.shortDate(widget.submit.date)}',
                            ),
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                          ),
                        Expanded(
                          child:
                              widget.allowAddItems &&
                                  widget.submit.isTemp &&
                                  _invoiceController
                                      .needSubmitDetails()
                                      .isNotEmpty
                              ? Center(
                                  child: IconButton(
                                    tooltip: 'افزودن بار به این راننده',
                                    constraints: const BoxConstraints(
                                      minWidth: 48,
                                      minHeight: 48,
                                    ),
                                    onPressed: _addItemsToLoad,
                                    icon: const Icon(Icons.add_circle_outline),
                                  ),
                                )
                              : const SizedBox.shrink(),
                        ),
                        PopupMenuButton<String>(
                          tooltip: 'گزینه‌های بار',
                          onSelected: _handleCardAction,
                          itemBuilder: (context) => [
                            if (widget.submit.isTemp && _hasAssignedDriver)
                              const PopupMenuItem(
                                value: 'driver',
                                child: Row(
                                  children: [
                                    Icon(Icons.local_shipping_outlined),
                                    SizedBox(width: AppDimensions.small),
                                    Text('تغییر راننده'),
                                  ],
                                ),
                              ),
                            if (widget.submit.isTemp && _hasAssignedDriver)
                              const PopupMenuItem(
                                value: 'remove_driver',
                                child: Row(
                                  children: [
                                    Icon(Icons.person_remove_outlined),
                                    SizedBox(width: AppDimensions.small),
                                    Text('حذف راننده'),
                                  ],
                                ),
                              ),
                            if (widget.allowAddItems &&
                                widget.submit.isTemp &&
                                _invoiceController
                                    .needSubmitDetails()
                                    .isNotEmpty)
                              const PopupMenuItem(
                                value: 'add_items',
                                child: Row(
                                  children: [
                                    Icon(Icons.add),
                                    SizedBox(width: AppDimensions.small),
                                    Text('افزودن بار'),
                                  ],
                                ),
                              ),
                            if (!widget.submit.isTemp)
                              const PopupMenuItem(
                                value: 'delivery',
                                child: Text(AppStrings.notDelivered),
                              ),
                            PopupMenuItem(
                              value: 'sms',
                              enabled: widget.submit.isTemp,
                              child: Text(AppStrings.sendSms),
                            ),
                            if (widget.deleteAble)
                              const PopupMenuItem(
                                value: 'delete',
                                child: Text('حذف ارسال'),
                              ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: AppDimensions.small),
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Row(
                          children: [
                        Expanded(
                          child: InkWell(
                            onTap:
                                widget.submit.isTemp &&
                                    widget.submit.driver == null
                                ? (widget.onDriverTap ?? _openDriverList)
                                : null,
                            borderRadius: BorderRadius.circular(
                              AppDimensions.small,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: AppDimensions.small,
                                horizontal: AppDimensions.verySmall,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    widget.submit.isByCustomer
                                        ? AppStrings.submitByCustomer
                                        : widget.submit.driver == null
                                        ? 'راننده انتخاب نشده'
                                        : widget.submit.driver?.name ??
                                              AppStrings.selectDriver,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTheme.titleSmall(context),
                                  ),
                                  if (!widget.submit.isByCustomer &&
                                      (widget.submit.driver?.phone
                                                  ?.trim()
                                                  .isNotEmpty ==
                                              true ||
                                          widget
                                                  .submit
                                                  .driver
                                                  ?.phones
                                                  .firstOrNull
                                                  ?.phone
                                                  ?.trim()
                                                  .isNotEmpty ==
                                              true))
                                    Text(
                                      widget.submit.driver?.phone
                                                  ?.trim()
                                                  .isNotEmpty ==
                                              true
                                          ? widget.submit.driver!.phone!.trim()
                                          : widget
                                                .submit
                                                .driver!
                                                .phones
                                                .firstOrNull!
                                                .phone!
                                                .trim(),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTheme.bodySmall(context)
                                          .copyWith(
                                            color: AppColors.textSecondary,
                                            fontSize: 10,
                                            fontFamily: AppFonts.yekan,
                                          ),
                                      textDirection: TextDirection.ltr,
                                    ),
                                ],
                              ),
                            ),
                          ),
                            ),
                          ],
                        ),
                        if (!widget.submit.isTemp)
                          Positioned.fill(
                            child: IgnorePointer(
                              child: Center(child: _sentStamp()),
                            ),
                          ),
                      ],
                    ),
                    if (widget.submit.isTemp)
                      Padding(
                        padding: const EdgeInsets.only(
                          top: AppDimensions.small,
                        ),
                        child: Directionality(
                          textDirection: TextDirection.rtl,
                          child: Row(
                            children: [
                              if (widget.submit.driver == null &&
                                  !widget.submit.isByCustomer)
                                Expanded(
                                  child: TextButton.icon(
                                    onPressed:
                                        widget.onDriverTap ?? _openDriverList,
                                    icon: const Icon(
                                      Icons.person_add_alt_1_outlined,
                                    ),
                                    label: const Text('انتخاب راننده'),
                                  ),
                                )
                              else
                                const Spacer(),
                              IconButton(
                                tooltip: AppStrings.sendSms,
                                padding: const EdgeInsets.all(
                                  AppDimensions.small,
                                ),
                                constraints: const BoxConstraints(
                                  minWidth: 52,
                                  minHeight: 52,
                                ),
                                onPressed: _showSmsDialog,
                                icon: const Icon(Icons.sms_outlined),
                              ),
                              const SizedBox(width: AppDimensions.large),
                              ElevatedButton.icon(
                                onPressed: _confirmDelivery,
                                icon: const Icon(Icons.local_shipping_outlined),
                                label: const Text('تأیید ارسال بار'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    _submitWeight(context),
                    const SizedBox(height: AppDimensions.verySmall),
                    Center(
                      child: TextButton.icon(
                        onPressed: widget.onToggleDetails,
                        icon: Icon(
                          widget.detailsExpanded
                              ? Icons.expand_less
                              : Icons.expand_more,
                          color: AppColors.textSecondary,
                        ),
                        label: const Text('جزئیات بار'),
                      ),
                    ),
                      ],
                    ),
                  ),
                ],
              ),
              if (widget.detailsExpanded && widget.submit.details.isNotEmpty)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(
                    right: AppDimensions.medium,
                    left: AppDimensions.medium,
                    bottom: AppDimensions.small,
                  ),
                  padding: const EdgeInsets.symmetric(
                    vertical: AppDimensions.small,
                    horizontal: AppDimensions.medium,
                  ),
                  decoration: AppTheme.itemDecoration,
                  child: Column(
                    children: [
                      AppTheme.horeizentalLine(
                        context,
                        color: AppColors.textPrimary,
                      ),
                      ...List.generate(
                        _visibleDetailGroups.length,
                        (index) => _detailItem(_visibleDetailGroups[index]),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _sentStamp() {
    return Transform.rotate(
      angle: -0.3,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.82),
          border: Border.all(color: Colors.green.shade700, width: 2.2),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          'ارسال شد',
          style: TextStyle(
            color: Colors.green.shade700,
            fontSize: 16,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }

  void _openDriverList() {
    _invoiceController.selectSubmit(widget.submit);
    _mainController.to(ScreenNames.drivers);
  }

  Future<void> _removeDriver() async {
    if (!widget.submit.isTemp || !_hasAssignedDriver) return;

    _invoiceController.selectSubmit(widget.submit);
    await _invoiceController.sendSms(widget.submit, [
      MessageType.cancelDriverForSupplier,
    ]);
  }

  Future<void> _handleCardAction(String action) async {
    if (action == 'driver') {
      (widget.onDriverTap ?? _openDriverList)();
    } else if (action == 'remove_driver') {
      await _removeDriver();
    } else if (action == 'add_items') {
      await _addItemsToLoad();
    } else if (action == 'delivery') {
      final confirmed = await AppDialogs.confirmAlert(
        context,
        AppStrings.deliveryChangeStatusTitle,
        AppStrings.notDeliveredMessage,
        color: AppColors.errorLight,
      );
      if (confirmed == true)
        await _invoiceController.changeSubmitToPending(widget.submit);
    } else if (action == 'sms') {
      _showSmsDialog();
    } else if (action == 'delete') {
      await _deleteLoad();
    }
  }

  void _showSmsDialog() {
    var addressForDriver =
        _invoiceController.selectedInvoice.address ?? widget.submit.address;
    final supplierNames = widget.submit.details
        .map((detail) => detail.supplier?.name.trim() ?? '')
        .where((name) => name.isNotEmpty)
        .toSet()
        .join('، ');
    InvoiceDialogs.showSendSmsDialog(
      context: context,
      customerName: _invoiceController.selectedCustomer.name,
      driverName: widget.submit.driver?.name ?? 'راننده',
      supplierName: supplierNames.isEmpty ? 'تأمین‌کننده' : supplierNames,
      smsContacts: {
        'مشتری': _smsContactsForPerson(
          _invoiceController.selectedCustomer,
          'مشتری',
        ),
        'راننده': [
          if (widget.submit.driverPhone?.trim().isNotEmpty == true)
            (
              label: widget.submit.driver?.name.trim().isNotEmpty == true
                  ? widget.submit.driver!.name.trim()
                  : 'راننده',
              phone: widget.submit.driverPhone!.trim(),
            ),
          ..._smsContactsForPerson(widget.submit.driver, 'راننده'),
        ].toSet().toList(),
        'تأمین‌کننده': widget.submit.details
            .expand(
              (detail) => _smsContactsForPerson(detail.supplier, 'تأمین‌کننده'),
            )
            .toSet()
            .toList(),
      },
      submitHasAddress: addressForDriver?.address?.trim().isNotEmpty == true,
      submitHasDriver: _hasAssignedDriver,
      selectedAddress: addressForDriver,
      onSend: (selectedTypes) async {
        final selectedAddress = addressForDriver;
        if (selectedTypes.contains(MessageType.customerForDriver) &&
            selectedAddress != null) {
          _invoiceController.changeSubmitAddress(
            widget.submit,
            selectedAddress,
          );
        }
        await _invoiceController.sendSms(widget.submit, selectedTypes);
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

  Future<void> _confirmDelivery() async {
    if (!_hasAssignedDriver) {
      // ارسال بدون راننده یعنی تحویل توسط خود مشتری/تأمین‌کننده؛ برای این
      // حالت دیالوگ مالی و کسر موجودی نمایش داده نمی‌شود.
      if (!widget.submit.isByCustomer) {
        widget.submit.isByCustomer = true;
        widget.submit.syncStatus = SyncStatus.pending;
      }
      await _invoiceController.changeSubmitDelivery(widget.submit);
      return;
    }

    final confirmed = await AppDialogs.confirmAlert(
      context,
      'ارسال بار تأیید شود؟',
      _invoiceController.submitDeliveryConfirmationMessage(widget.submit),
      color: AppColors.saveLight,
    );
    if (confirmed == true) {
      await _invoiceController.changeSubmitDelivery(widget.submit);
    }
  }

  Future<void> _editConfirmationDate() async {
    if (widget.submit.isTemp) return;
    final selected = await showJalaliDatePickerDialog(
      context: context,
      selectedDate: Jalali.fromDateTime(widget.submit.date),
    );
    if (!mounted || selected == null) return;
    await _invoiceController.changeSubmitConfirmationDate(
      widget.submit,
      selected,
    );
  }

  Future<void> _addItemsToLoad() async {
    final invoice = _invoiceController.selectedInvoice;
    if (!widget.submit.isTemp ||
        widget.submit.invoiceUuid != invoice.uuid ||
        _invoiceController.needSubmitDetails().isEmpty) {
      return;
    }

    final factoryUuids = invoice.details
        .map(
          (detail) =>
              detail.ware?.category?.factory?.uuid ??
              detail.ware?.category?.factoryUuid ??
              '',
        )
        .where((uuid) => uuid.isNotEmpty)
        .toSet();
    final preferredSupplierUuids = await _wareController
        .preferredSuppliersForFactories(factoryUuids);

    _invoiceController.removeSelectedSupplier();
    _invoiceController.selectSubmit(widget.submit);
    _supplierController.setPreferredSupplierUuids(preferredSupplierUuids);
    _supplierController.changeSelectMode(true);
    _mainController.to(ScreenNames.suppliers);
  }

  Future<void> _deleteLoad() async {
    final confirmed = await AppDialogs.deleteConfirm(
      context,
      AppStrings.submit,
    );
    if (confirmed == true) {
      await _invoiceController.deleteSubmitLoad(widget.submit);
    }
  }

  Widget _submitWeight(BuildContext context) {
    final detailsWeight = widget.submit.details.fold<double>(
      0,
      (total, detail) =>
          total +
          (detail.weight > 0
              ? detail.weight
              : detail.qty * (detail.ware?.unitWeight ?? 0)),
    );
    final weight = detailsWeight > 0 ? detailsWeight : widget.submit.weight;

    return Padding(
      padding: const EdgeInsets.only(top: AppDimensions.small),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            '${weight.toFormattedString()} KG',
            style: AppTheme.bodySmall(context),
          ),
        ],
      ),
    );
  }

  List<_SubmitDetailGroup> get _visibleDetailGroups {
    final groups = <String, _SubmitDetailGroup>{};
    for (final detail in widget.submit.details) {
      if (detail.syncStatus == SyncStatus.deleted) continue;

      // Delivered rows retain their individual return controls. Pending rows
      // can be grouped because removing one displayed row removes the whole
      // matching group from this load.
      final canGroup = widget.submit.isTemp && detail.returnedQty == 0;
      final key = canGroup
          ? [
              detail.ware?.uuid ?? detail.wareUuid,
              detail.color?.uuid ?? detail.colorUuid ?? '',
              detail.supplier?.uuid ?? detail.supplierUuid ?? '',
              detail.wareHouse?.uuid ?? detail.wareHouseUuid ?? '',
              detail.wareHouseType.toString(),
              detail.fromLending.toString(),
            ].join('|')
          : 'detail:${detail.uuid ?? identityHashCode(detail)}';

      final group = groups.putIfAbsent(key, () => _SubmitDetailGroup(detail));
      group.details.add(detail);
      group.qty += detail.qty;
      group.weight += detail.weight > 0
          ? detail.weight
          : detail.qty * (detail.ware?.unitWeight ?? 0);
      group.returnedQty += detail.returnedQty;
    }
    return groups.values.toList();
  }

  _detailItem(_SubmitDetailGroup group) {
    final submitDetail = group.detail;
    //تعداد اصلی کالا
    double q = group.qty;

    String supplierName = submitDetail.fromLending
        ? AppStrings.fromLending
        : submitDetail.supplier?.name ?? submitDetail.wareHouse?.name ?? '';
    final hasSupplier =
        (submitDetail.supplier?.uuid ?? submitDetail.supplierUuid)
                ?.trim()
                .isNotEmpty ==
            true;

    return GestureDetector(
      onLongPress: () => _showDetailActions(group),
      child: Container(
        color: submitDetail.uuid == null ? AppColors.primaryColor : null,
        margin: const EdgeInsets.all(AppDimensions.small),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            //اطلاعات کالا
            Expanded(
              child: InkWell(
                onTap: hasSupplier
                    ? () => _openSupplierPurchase(submitDetail)
                    : null,
                borderRadius: BorderRadius.circular(AppDimensions.small),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                        WareName(
                          ware: submitDetail.ware ?? Ware(),
                          color: submitDetail.color,
                          compact: true,
                        ),
                        Container(
                          width: double.infinity,
                          height: 1,
                          margin: const EdgeInsets.symmetric(
                            vertical: AppDimensions.verySmall,
                          ),
                          color: AppColors.textSecondary.withOpacity(0.6),
                        ),
                        Row(
                          children: [
                            if ((submitDetail.ware?.category?.factory?.name ?? '')
                                .trim()
                                .isNotEmpty)
                              Flexible(
                                child: Text(
                                  submitDetail.ware?.category?.factory?.name ??
                                      '',
                                  style: AppTheme.bodySmall(context),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            if ((submitDetail.ware?.category?.factory?.name ?? '')
                                    .trim()
                                    .isNotEmpty &&
                                supplierName.trim().isNotEmpty)
                              Text(
                                ' - ',
                                style: AppTheme.bodySmall(context),
                              ),
                            if (hasSupplier)
                              Flexible(
                                child: Text(
                                  supplierName,
                                  style: AppTheme.link(context),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              )
                            else if (supplierName.trim().isNotEmpty)
                              Flexible(
                                child: Text(
                                  supplierName,
                                  style: AppTheme.bodySmall(context),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                          ],
                        ),

                        if (group.details.any(
                          (detail) =>
                              detail.wareHouseUuid?.trim().isNotEmpty == true &&
                              detail.wareHouseType < 0 &&
                              detail.qty > 0 &&
                              detail.syncStatus != SyncStatus.deleted,
                        ))
                          Text(
                            'تأمین از انبار',
                            style: AppTheme.bodySmall(context).copyWith(
                              color: Colors.blue,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                        //لیست مرجوعی ها
                        ...group.details
                            .expand((detail) => detail.returneds)
                            .where(
                              (returned) =>
                                  returned.syncStatus != SyncStatus.deleted,
                            )
                            .map(
                              (e) => InkWell(
                                onTap: () => _openReturnDestination(e),
                                child: Text(
                                  'تعداد ${e.qty.toFormattedString()} ${submitDetail.ware?.unit ?? AppStrings.qty} '
                                  '${e.type == 1
                                      ? 'به انبار'
                                      : e.type == 0
                                      ? 'به تأمین‌کننده'
                                      : 'به مشتری'} '
                                  'مرجوع شد؛ ${AppDate.shortDate(e.date)}',
                                  style: AppTheme.bodySmall(context).copyWith(
                                    color: AppColors.errorLight,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            //با لمس تعداد، فرم ویرایش/حذف همین کالا از ارسال باز می‌شود.
            InkWell(
              onTap: widget.submit.isTemp
                  ? () => _editDetailQuantity(group)
                  : () => _showDetailActions(group),
              borderRadius: BorderRadius.circular(AppDimensions.small),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 72, minHeight: 48),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppDimensions.small,
                    horizontal: AppDimensions.medium,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (group.returnedQty > 0)
                        Text(
                          'مرجوعی: ${group.returnedQty.toFormattedString()}',
                          style: AppTheme.titleSmall(context).copyWith(
                            color: AppColors.errorLight,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      if (group.returnedQty > 0 && group.remainQty > 0)
                        Text(
                          'باقی‌مانده: ${group.remainQty.toFormattedString()}',
                          style: AppTheme.bodySmall(context),
                        ),
                      if (group.returnedQty == 0)
                        Text(
                          q.toFormattedString(),
                          style: AppTheme.titleSmall(context).copyWith(
                            color: widget.submit.isTemp ? AppColors.link : null,
                            decoration: widget.submit.isTemp
                                ? TextDecoration.underline
                                : null,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openSupplierPurchase(SubmitDetail detail) async {
    final supplierUuid = detail.supplier?.uuid ?? detail.supplierUuid;
    if (supplierUuid?.trim().isNotEmpty != true) return;

    Person? supplier = detail.supplier;
    if (supplier?.uuid != supplierUuid) {
      supplier = _supplierController.person.firstWhereOrNull(
        (person) => person.uuid == supplierUuid,
      );
    }
    if (supplier == null) {
      await _supplierController.loadSuppliers();
      supplier = _supplierController.person.firstWhereOrNull(
        (person) => person.uuid == supplierUuid,
      );
    }
    if (supplier == null) {
      Get.snackbar('تأمین‌کننده', 'تأمین‌کننده این بار پیدا نشد.');
      return;
    }

    _supplierController.focusedSubmitUuid = widget.submit.uuid;
    final selection = _supplierController.selectSupplier(supplier);
    _mainController.to(ScreenNames.supplier);
    await selection;
  }

  Future<void> _openReturnDestination(Returned returned) async {
    if (returned.type == 0 && returned.supplierUuid?.isNotEmpty == true) {
      await _supplierController.loadSuppliers();
      final supplier = _supplierController.person.firstWhereOrNull(
        (person) => person.uuid == returned.supplierUuid,
      );
      if (supplier == null) {
        Get.snackbar('مرجوعی', 'تأمین‌کننده این مرجوعی پیدا نشد.');
        return;
      }
      await _supplierController.selectSupplier(supplier);
      _mainController.to(ScreenNames.supplier);
      return;
    }

    if (returned.type == 1) {
      final warehouse = await _invoiceController.warehouseForInvoiceReturn(
        returned,
      );
      if (warehouse == null) {
        Get.snackbar('مرجوعی', 'انبار مقصد این مرجوعی پیدا نشد.');
        return;
      }
      final warehouseController = Get.find<WareHouseController>();
      await warehouseController.selectWareHouse(warehouse);
      _mainController.to(ScreenNames.wareHouse);
      return;
    }

    Get.snackbar('مرجوعی', 'برای این نوع مرجوعی حساب مقصدی ثبت نشده است.');
  }

  Future<void> _showDetailActions(_SubmitDetailGroup group) async {
    final canEdit = widget.submit.isTemp && group.returnedQty == 0;
    final canDelete = widget.submit.isTemp && group.remainQty > 0;
    final canReturn = !widget.submit.isTemp && group.remainQty > 0;
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (canEdit)
              ListTile(
                leading: const Icon(Icons.edit_outlined),
                title: const Text('ویرایش تعداد'),
                onTap: () => Navigator.pop(context, 'edit'),
              ),
            if (canDelete)
              ListTile(
                leading: const Icon(Icons.delete_outline),
                title: const Text('حذف کالا'),
                onTap: () => Navigator.pop(context, 'delete'),
              ),
            if (canReturn)
              ListTile(
                leading: const Icon(Icons.assignment_return_outlined),
                title: const Text('مرجوعی کالا'),
                onTap: () => Navigator.pop(context, 'return'),
              ),
          ],
        ),
      ),
    );
    if (!mounted || action == null) return;
    if (action == 'edit') {
      await _editDetailQuantity(group);
    } else if (action == 'delete') {
      await _deleteDetailGroup(group);
    } else if (action == 'return') {
      await SupplierDialogs.returnWare(context, group.detail);
    }
  }

  Future<void> _editDetailQuantity(_SubmitDetailGroup group) async {
    if (!widget.submit.isTemp || group.returnedQty > 0) return;

    final qtyController = TextEditingController(text: group.qty.toString());
    final result = await showDialog<Object?>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('ویرایش تعداد کالا'),
        content: TextField(
          controller: qtyController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: 'تعداد'),
        ),
        actions: [
          TextButton.icon(
            onPressed: () => Navigator.pop(context, 'delete'),
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            label: const Text('حذف', style: TextStyle(color: Colors.red)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('انصراف'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(
              context,
              double.tryParse(qtyController.text.replaceAll(',', '.')),
            ),
            child: const Text('ذخیره'),
          ),
        ],
      ),
    );
    qtyController.dispose();
    if (!mounted || result == null) return;
    if (result == 'delete') {
      await _deleteDetailGroup(group);
      return;
    }
    if (result is! double || result <= 0) return;
    final qty = result;
    await _invoiceController.updateSubmitDetailQuantity(group.details, qty);
  }

  Future<void> _deleteDetailGroup(_SubmitDetailGroup group) async {
    if (widget.submit.isTemp) {
      if (group.remainQty <= 0) return;
      final confirmed = await AppDialogs.deleteConfirm(
        context,
        AppStrings.submit,
      );
      if (confirmed == true) {
        await _invoiceController.deleteSubmitDetails(group.details);
      }
      return;
    }

    if (group.remainQty > 0) {
      await SupplierDialogs.returnWare(context, group.detail);
    }
  }
}

class _SubmitDetailGroup {
  final SubmitDetail detail;
  final List<SubmitDetail> details = [];
  double qty = 0;
  double weight = 0;
  double returnedQty = 0;

  _SubmitDetailGroup(this.detail);

  double get remainQty => qty - returnedQty;
}

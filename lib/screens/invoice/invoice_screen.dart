import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/invoice_controller.dart';
import 'package:khesht/controllers/main_controller.dart';
import 'package:khesht/controllers/person_controller.dart';
import 'package:khesht/controllers/supplier_controller.dart';
import 'package:khesht/controllers/ware_controller.dart';
import 'package:khesht/models/invoice_model.dart';
import 'package:khesht/models/address_model.dart';
import 'package:khesht/models/person_model.dart';
import 'package:khesht/models/marketer_document_policy.dart';
import 'package:khesht/repositories/marketer_repository.dart';
import 'package:khesht/models/submit_model.dart';
import 'package:khesht/services/incoming_calls_service.dart';
import 'package:khesht/ui/dialogs/customer_dialogs.dart';
import 'package:khesht/ui/dialogs/date_picker.dart';
import 'package:khesht/ui/items/amount_item.dart';
import 'package:khesht/ui/items/invoice_detail_list_item.dart';
import 'package:khesht/ui/items/invoice_detail_values.dart';
import 'package:khesht/ui/items/submit_list_item.dart';
import 'package:khesht/ui/widgets/address.dart';
import 'package:khesht/ui/widgets/money_input.dart';
import 'package:khesht/ui/widgets/invoice_action_buttons.dart';
import 'package:khesht/utils/colors.dart';
import 'package:khesht/utils/constants.dart';
import 'package:khesht/utils/dimensions.dart';
import 'package:khesht/utils/getx_id.dart';
import 'package:khesht/utils/invoice_purchase_cost.dart';
import 'package:khesht/utils/jalali_date.dart';
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:khesht/utils/theme.dart';
import 'package:shamsi_date/shamsi_date.dart';

class _DriverActivity {
  final String number;
  final int timestamp;
  final bool isSms;
  final String body;

  const _DriverActivity({
    required this.number,
    required this.timestamp,
    required this.isSms,
    this.body = '',
  });

  factory _DriverActivity.fromCall(RecentCall call) => _DriverActivity(
    number: call.number,
    timestamp: call.timestamp,
    isSms: false,
  );

  factory _DriverActivity.fromSms(RecentSms message) => _DriverActivity(
    number: message.number,
    timestamp: message.timestamp,
    isSms: true,
    body: message.body,
  );
}

class _DriverSelection {
  final Person driver;
  final String? phone;
  final int? fare;

  const _DriverSelection({required this.driver, this.phone, this.fare});
}

bool _isDonyayeAjrSupplier(String? name) {
  final normalized = (name ?? '')
      .trim()
      .replaceAll('ي', 'ی')
      .replaceAll('ك', 'ک')
      .replaceAll('آ', 'ا')
      .replaceAll(RegExp(r'[\s‌_-]+'), '');
  return normalized.contains('دنیایاجر');
}

class InvoiceScreen extends StatefulWidget {
  final bool marketerMode;

  const InvoiceScreen({Key? key, this.marketerMode = false}) : super(key: key);

  @override
  _InvoiceScreenState createState() => _InvoiceScreenState();
}

class _InvoiceScreenState extends State<InvoiceScreen> {
  bool _invoiceDetailsExpanded = false;
  bool _shipmentDetailsExpanded = false;
  bool _showAddItemAfterAllSent = false;
  final InvoiceController _invoiceController = Get.find();
  final SupplierController _supplierController = Get.find();
  final WareController _wareController = Get.find();
  final PersonController _customerController = Get.find();
  final MainController _mainController = Get.find();
  final TextEditingController _driverPhoneController = TextEditingController();

  List<Address> _customerAddresses(Person person) =>
      person.addresses.where(isCustomerOwnedAddress).toList();

  Future<void> _copyAddress(Address? address) async {
    final value = address?.address?.trim() ?? '';
    if (value.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: value));
    if (mounted) Get.snackbar('آدرس فاکتور', 'آدرس کپی شد.');
  }

  @override
  void dispose() {
    _driverPhoneController.dispose();
    super.dispose();
  }

  bool _isPhonePlaceholder(String value, String phone) {
    final name = value.trim().toLowerCase().replaceAll(RegExp(r'[\s_\-]+'), '');
    final phoneDigits = phone.replaceAll(RegExp(r'\D'), '');
    final nameDigits = value.replaceAll(RegExp(r'\D'), '');
    return name.isEmpty ||
        name == 'phone' ||
        name == 'phonenumber' ||
        name == 'فون' ||
        (phoneDigits.isNotEmpty && nameDigits == phoneDigits);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.marketerMode) return _marketerComposer();
    return ColoredBox(
      color: Colors.white,
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.only(bottom: AppDimensions.bottomList),
          child: Column(
            children: [
              _iconBox(),
              _detailsList(),
              _addDriverLoadButton(),
              _warehouseSupplyCard(),
              _submitsList(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _marketerComposer() {
    return GetBuilder<InvoiceController>(
      id: AppGetxId.invoiceIconBox,
      builder: (controller) => ListView(
        padding: const EdgeInsets.only(
          top: AppDimensions.medium,
          bottom: AppDimensions.bottomList,
        ),
        children: [
          Card(
            margin: const EdgeInsets.symmetric(
              horizontal: AppDimensions.medium,
            ),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.person_outline),
                  title: Text(controller.selectedCustomer.name),
                  subtitle: Text(
                    AppDate.shortDate(controller.selectedInvoice.date),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Wrap(
                        spacing: 8,
                        children: [
                          TextButton.icon(
                            onPressed: () => _editMarketerAddress(
                              address: controller.selectedInvoice.address,
                            ),
                            icon: const Icon(Icons.title_outlined),
                            label: const Text('عنوان فاکتور / پروژه'),
                          ),
                          TextButton.icon(
                            onPressed: () => _editMarketerAddress(),
                            icon: const Icon(Icons.add_location_alt_outlined),
                            label: const Text('افزودن آدرس'),
                          ),
                          if (_customerAddresses(controller.selectedCustomer)
                              .isNotEmpty)
                            TextButton.icon(
                              onPressed: () => CustomerDialogs.selectAddress(
                                context,
                                addresses: _customerAddresses(
                                  controller.selectedCustomer,
                                ),
                                selectedAddress:
                                    controller.selectedInvoice.address,
                                then: controller.changeInvoiceAddress,
                              ),
                              icon: const Icon(Icons.location_on_outlined),
                              label: const Text('آدرس‌های مشتری'),
                            ),
                          if (controller.selectedInvoice.address != null)
                            IconButton(
                              tooltip: 'کپی آدرس',
                              onPressed: () => _copyAddress(
                                controller.selectedInvoice.address,
                              ),
                              icon: const Icon(Icons.copy_outlined),
                            ),
                          if (controller.selectedInvoice.address != null)
                            IconButton(
                              tooltip: 'ویرایش آدرس',
                              onPressed: () => _editMarketerAddress(
                                address: controller.selectedInvoice.address,
                              ),
                              icon: const Icon(
                                Icons.edit_location_alt_outlined,
                              ),
                            ),
                        ],
                      ),
                      if (controller.selectedInvoice.address?.address
                              ?.trim()
                              .isNotEmpty ==
                          true)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (controller.selectedInvoice.address!.tag
                                      ?.trim()
                                      .isNotEmpty ==
                                  true)
                                Text(
                                  controller.selectedInvoice.address!.tag!,
                                  style: AppTheme.titleSmall(context),
                                ),
                              Text(
                                controller.selectedInvoice.address!.address!,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.medium,
            ),
            child:
                Get.find<MarketerRepository>().policy ==
                    MarketerDocumentPolicy.both
                ? SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(value: false, label: Text('فاکتور')),
                      ButtonSegment(value: true, label: Text('پیش‌فاکتور')),
                    ],
                    selected: {controller.selectedInvoice.isTemp},
                    onSelectionChanged: (selection) {
                      if (selection.single != controller.selectedInvoice.isTemp)
                        controller.changeFactorTemp();
                    },
                  )
                : Text(
                    controller.selectedInvoice.isTemp ? 'پیش‌فاکتور' : 'فاکتور',
                  ),
          ),
          _detailsList(),
          GetBuilder<InvoiceController>(
            id: AppGetxId.invoiceDetailList,
            builder: (cont) => Card(
              margin: const EdgeInsets.symmetric(
                horizontal: AppDimensions.medium,
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppDimensions.medium),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    AmountItem(
                      title: AppStrings.totalPrice,
                      amount: cont.selectedInvoice.total,
                    ),
                    AmountItem(
                      title: AppStrings.totalWeight,
                      amount: cont.selectedInvoice.totalWeight,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _editMarketerAddress({Address? address}) {
    if (!Get.find<MarketerRepository>().isActive) return;
    CustomerDialogs.addAddress(
      context,
      address: address,
      onDelete: address == null
          ? null
          : () async => _invoiceController.clearInvoiceAddress(),
      then: (edited) async {
        if (!Get.find<MarketerRepository>().isActive) return;
        try {
          final saved = await _customerController.saveAnAddressForPerson(
            _invoiceController.selectedCustomer,
            edited,
          );
          if (saved == null) throw StateError('Address not saved');
          final addresses = _invoiceController.selectedCustomer.addresses;
          final index = addresses.indexWhere(
            (entry) => entry.uuid == saved.uuid,
          );
          if (index >= 0) addresses[index] = saved;
          _invoiceController.changeInvoiceAddress(saved);
        } catch (_) {
          Get.snackbar('آدرس مشتری', 'ذخیرهٔ آدرس انجام نشد.');
        }
      },
    );
  }

  void _openWareSelection() {
    _wareController.changeSelectMode(true);
    _customerController.buyHistoryIsChecked(false);
    _mainController.to(ScreenNames.buyHistory);
  }

  _iconBox() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimensions.medium),
      child: GetBuilder<InvoiceController>(
        id: AppGetxId.invoiceIconBox,
        builder: (cont) {
          Invoice invoice = cont.selectedInvoice;
          final canChangeInvoiceType = cont.submits.isEmpty;
          return Container(
            decoration: AppTheme.invoiceIconBoxDecoration,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  alignment: WrapAlignment.center,
                  runAlignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 2,
                  children: [
                    TextButton.icon(
                      style: invoice.isTemp && canChangeInvoiceType
                          ? AppTheme.activeTextButton
                          : AppTheme.deActiveTextButton,
                      onPressed: canChangeInvoiceType
                          ? cont.changeFactorTemp
                          : null,
                      icon: const Icon(Icons.receipt_long_rounded),
                      label: const Text(AppStrings.isTempInvoice),
                    ),
                    TextButton.icon(
                      onPressed: () async {
                        final selected = await showJalaliDatePickerDialog(
                          context: context,
                          selectedDate: Jalali.fromDateTime(
                            invoice.date,
                          ), // یا یه Jalali مشخص بده
                        );
                        if (selected != null) {
                          _invoiceController.changeInvoiceDate(selected);
                        }
                      },
                      icon: const Icon(Icons.date_range_rounded),
                      label: Text(AppDate.shortDate(invoice.date)),
                    ),
                  ],
                ),

                //توضیحات
                TextButton.icon(
                  onPressed: () => CustomerDialogs.addInvoiceDesc(
                    context,
                    desc: invoice.desc,
                    then: _invoiceController.changeDesc,
                  ),
                  icon: Icon(
                    Icons.description,
                    color: invoice.desc == null
                        ? AppColors.textSecondary
                        : AppColors.textPrimary,
                  ),
                  label: Text(
                    invoice.desc ?? AppStrings.nullDesc,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.bodySmall(context).copyWith(
                      color: invoice.desc == null
                          ? AppColors.textSecondary
                          : AppColors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: AppDimensions.medium),

                AddressWidget(
                  address: cont.selectedInvoice.address,
                  onChangeAddress: cont.changeInvoiceAddress,
                ),
                const SizedBox(height: AppDimensions.medium),

                AppTheme.horeizentalLine(context),
                const SizedBox(height: AppDimensions.small),
                InvoiceActionButtons(invoice: invoice),
                const SizedBox(height: AppDimensions.small),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _detailsList() {
    return GetBuilder<InvoiceController>(
      id: AppGetxId.invoiceDetailList,
      builder: (cont) {
        final canSelectMoreInvoiceItems =
            cont.details.isEmpty ||
            cont.details.any((detail) => detail.qtyRemain > 0.000001);
        final showSelectionButton =
            canSelectMoreInvoiceItems || _showAddItemAfterAllSent;
        final wareSelectionColor = showSelectionButton
            ? AppColors.primaryColor
            : Colors.grey;
        final wareSelectionButton = SizedBox(
          height: 60,
          child: Row(
            children: [
              const Expanded(child: SizedBox()),
              Expanded(
                child: Center(
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: showSelectionButton ? _openWareSelection : null,
                      child: Container(
                        padding: const EdgeInsets.all(AppDimensions.verySmall),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: wareSelectionColor,
                            width: 1.5,
                          ),
                        ),
                        child: Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: wareSelectionColor,
                            shape: BoxShape.circle,
                          ),
                          child: Tooltip(
                            message: showSelectionButton
                                ? 'انتخاب کالا'
                                : 'همه اقلام فاکتور ارسال شده‌اند',
                            child: const Icon(
                              Icons.add_shopping_cart_outlined,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const Expanded(child: SizedBox()),
            ],
          ),
        );
        if (cont.details.isEmpty) {
          return widget.marketerMode ? const SizedBox() : wareSelectionButton;
        }
        final header = GestureDetector(
          behavior: HitTestBehavior.opaque,
          onDoubleTap: !widget.marketerMode && !canSelectMoreInvoiceItems
              ? () => setState(() => _showAddItemAfterAllSent = true)
              : null,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppDimensions.medium * 2,
              vertical: AppDimensions.small,
            ),
            child: InvoiceDetailHeader(
              expanded: _invoiceDetailsExpanded,
              onTap: () => setState(
                () => _invoiceDetailsExpanded = !_invoiceDetailsExpanded,
              ),
            ),
          ),
        );
        final invoiceProfit = cont.selectedInvoice.payAble -
            cont.details.fold<double>(
              0,
              (sum, detail) =>
                  sum + InvoicePurchaseCost.forSubmittedDetails(
                    detail,
                    detail.submits,
                  ),
            ).toInt();
        final invoiceTotals = Card(
          margin: const EdgeInsets.symmetric(
            horizontal: AppDimensions.medium,
            vertical: AppDimensions.small,
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppDimensions.medium),
            child: Row(
              textDirection: TextDirection.rtl,
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                AmountStringItem(
                  title: AppStrings.benefit,
                  amount: invoiceProfit.toFormattedString(),
                  amountColor: AppColors.saveLight,
                ),
                AmountItem(
                  title: AppStrings.totalWeight,
                  amount: cont.selectedInvoice.totalWeight,
                ),
                AmountItem(
                  title: AppStrings.totalPrice,
                  amount: cont.selectedInvoice.total,
                ),
              ],
            ),
          ),
        );
        return Column(
          children: [
            if (!widget.marketerMode && showSelectionButton) ...[
              const SizedBox(height: 26),
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 34),
                    child: header,
                  ),
                  Positioned(
                    top: -26,
                    left: 0,
                    right: 0,
                    child: wareSelectionButton,
                  ),
                ],
              ),
            ] else
              header,
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: cont.details.length,
              itemBuilder: (context, index) {
                return InvoiceDetailListItem(
                  index: index,
                  detail: cont.details[index],
                  deleteAble: true,
                  compact: true,
                  isExpanded: _invoiceDetailsExpanded,
                  onExpandedChanged: (expanded) =>
                      setState(() => _invoiceDetailsExpanded = expanded),
                );
              },
            ),
            invoiceTotals,
          ],
        );
      },
    );
  }

  Future<void> _startSupplyFlow() async {
    if (!_invoiceController.canSupplyInvoice) return;
    final invoice = _invoiceController.selectedInvoice;
    final factoryUuids = invoice.details
        .map(
          (detail) =>
              detail.ware?.category?.factory?.uuid ??
              detail.ware?.category?.factoryUuid ??
              '',
        )
        .where((uuid) => uuid.isNotEmpty)
        .toSet();
    final supplierDataFuture = Future.wait<Object>([
      _wareController.preferredSuppliersForFactories(factoryUuids),
      _invoiceController.previousSupplierUuidsForCustomer(),
    ]);
    _invoiceController.removeSelectedSupplier();
    _invoiceController.saveInvoice(() {
      unawaited(_finishSupplyFlow(supplierDataFuture));
    });
  }

  Future<void> _finishSupplyFlow(
    Future<List<Object>> supplierDataFuture,
  ) async {
    try {
      final supplierData = await supplierDataFuture;
      _supplierController.setPreferredSupplierUuids(
        supplierData[0] as Set<String>,
      );
      _supplierController.setCustomerPreviousSupplierUuids(
        supplierData[1] as Set<String>,
      );
      _invoiceController.selectSubmit(Submit());
      _supplierController.changeSelectMode(true);
      _mainController.to(ScreenNames.suppliers);
    } catch (error) {
      Get.snackbar('تأمین و ارسال', 'آماده‌سازی تأمین انجام نشد: $error');
    }
  }

  Future<void> _showDriverPicker({
    Submit? targetSubmit,
    ValueChanged<Person>? onDriverSelected,
  }) async {
    _driverPhoneController.clear();
    final previousDriversFuture = _invoiceController
        .previousDriversForCustomer();
    final recentCallsFuture = _loadRecentCallsForDriverPicker();
    final recentSmsFuture = _loadRecentSmsForDriverPicker();
    final previousDrivers = await previousDriversFuture;
    final recentCalls = await recentCallsFuture;
    final recentSms = await recentSmsFuture;
    final savedDriversByPhone = await _customerController.findDriversByPhones([
      ...recentCalls.map((call) => call.number),
      ...recentSms.map((sms) => sms.number),
    ]);
    if (!mounted) return;

    final selection = await showModalBottomSheet<_DriverSelection>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => DefaultTabController(
        length: 3,
        initialIndex: 1,
        child: SafeArea(
          child: SizedBox(
            height: MediaQuery.of(sheetContext).size.height * 0.72,
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  color: AppColors.primaryColor,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.medium,
                    vertical: AppDimensions.small,
                  ),
                  child: Center(
                    child: Text(
                      'انتخاب راننده',
                      textAlign: TextAlign.center,
                      style: AppTheme.titleLarge(sheetContext)
                          .copyWith(color: Colors.white),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.medium,
                  ),
                  child: TextField(
                    controller: _driverPhoneController,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (phone) async {
                      final selection = await _selectDriverByPhone(
                        sheetContext,
                        phone,
                      );
                      if (selection != null && sheetContext.mounted) {
                        Navigator.pop(sheetContext, selection);
                      }
                    },
                    decoration: InputDecoration(
                      labelText: 'شماره تماس راننده',
                      prefixIcon: const Icon(Icons.phone_outlined),
                      suffixIcon: IconButton(
                        tooltip: 'جست‌وجوی راننده',
                        icon: const Icon(Icons.search),
                        onPressed: () async {
                          final selection = await _selectDriverByPhone(
                            sheetContext,
                            _driverPhoneController.text,
                          );
                          if (selection != null && sheetContext.mounted) {
                            Navigator.pop(sheetContext, selection);
                          }
                        },
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.medium,
                    vertical: AppDimensions.small,
                  ),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final manualSelection = await _showManualDriverDialog(
                          sheetContext,
                        );
                        if (manualSelection != null && sheetContext.mounted) {
                          Navigator.pop(sheetContext, manualSelection);
                        }
                      },
                      icon: const Icon(Icons.edit_note_outlined),
                      label: const Text('ورود دستی اطلاعات راننده'),
                    ),
                  ),
                ),
                const TabBar(
                  isScrollable: true,
                  labelPadding: EdgeInsets.symmetric(horizontal: 10),
                  tabs: [
                    Tab(text: 'رانندگان قبلی'),
                    Tab(icon: Icon(Icons.call_outlined), text: 'گزارش تماس'),
                    Tab(icon: Icon(Icons.sms_outlined), text: 'گزارش پیامک'),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _previousDriversList(sheetContext, previousDrivers),
                      _recentCallsList(
                        sheetContext,
                        recentCalls: recentCalls,
                        savedDriversByPhone: savedDriversByPhone,
                      ),
                      _recentSmsList(
                        sheetContext,
                        recentSms: recentSms,
                        savedDriversByPhone: savedDriversByPhone,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (!mounted || selection == null) return;
    await _assignDriver(
      selection.driver,
      driverPhone: selection.phone,
      fare: selection.fare,
      targetSubmit: targetSubmit,
      onDriverSelected: onDriverSelected,
    );
  }

  Future<List<RecentCall>> _loadRecentCallsForDriverPicker() async {
    try {
      return await IncomingCallsService.readRecentCalls();
    } catch (_) {
      if (mounted) {
        Get.snackbar(
          'گزارش تماس‌ها',
          'خواندن گزارش تماس‌ها ممکن نشد. دسترسی تاریخچه تماس را بررسی کنید.',
        );
      }
      return const [];
    }
  }

  Future<List<RecentSms>> _loadRecentSmsForDriverPicker() async {
    try {
      return await IncomingCallsService.readRecentSms();
    } catch (_) {
      if (mounted) {
        Get.snackbar(
          'گزارش پیامک‌ها',
          'خواندن پیامک‌های دریافتی ممکن نشد؛ مجوز پیامک را بررسی کنید.',
        );
      }
      return const [];
    }
  }

  Widget _previousDriversList(BuildContext sheetContext, List<Person> drivers) {
    if (drivers.isEmpty) {
      return const Center(
        child: Text('راننده‌ی قبلی برای این مشتری ثبت نشده است.'),
      );
    }
    return ListView.builder(
      itemCount: drivers.length,
      itemBuilder: (context, index) {
        final driver = drivers[index];
        return ListTile(
          title: Text(driver.name),
          subtitle: Text(
            driver.phone ?? driver.phones.firstOrNull?.phone ?? '',
          ),
          onTap: () {
            Navigator.pop(
              sheetContext,
              _DriverSelection(
                driver: driver,
                phone: driver.phone?.trim().isNotEmpty == true
                    ? driver.phone!.trim()
                    : driver.phones
                          .firstWhereOrNull(
                            (phone) => phone.phone?.trim().isNotEmpty == true,
                          )
                          ?.phone
                          ?.trim(),
              ),
            );
          },
        );
      },
    );
  }

  Widget _recentActivityList(
    BuildContext sheetContext, {
    List<RecentCall> recentCalls = const <RecentCall>[],
    List<RecentSms> recentSms = const <RecentSms>[],
    Map<String, Person> savedDriversByPhone = const <String, Person>{},
    String emptyText = 'تماس یا پیامک دریافتی پیدا نشد.',
  }) {
    final uniqueCalls = <String, RecentCall>{};
    for (final call in recentCalls) {
      uniqueCalls.putIfAbsent(call.number, () => call);
    }
    final uniqueMessages = <String, RecentSms>{};
    for (final message in recentSms) {
      uniqueMessages.putIfAbsent(message.number, () => message);
    }
    final activities = <_DriverActivity>[
      ...uniqueCalls.values.map(_DriverActivity.fromCall),
      ...uniqueMessages.values.map(_DriverActivity.fromSms),
    ]..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    if (activities.isEmpty) {
      return Center(child: Text(emptyText));
    }
    return ListView.separated(
      itemCount: activities.length,
      separatorBuilder: (_, __) => const Divider(height: 1, indent: 72),
      itemBuilder: (context, index) {
        final activity = activities[index];
        final savedDriver = savedDriversByPhone[activity.number];
        final driverName = savedDriver?.name.trim();
        final displayName =
            driverName?.isNotEmpty == true && driverName != activity.number
            ? driverName
            : null;
        final date = DateTime.fromMillisecondsSinceEpoch(activity.timestamp);
        final body = activity.body.replaceAll(RegExp(r'\s+'), ' ').trim();
        return ListTile(
          dense: true,
          visualDensity: VisualDensity.compact,
          leading: CircleAvatar(
            radius: 18,
            backgroundColor: activity.isSms
                ? Colors.blue.shade100
                : Colors.green.shade100,
            child: Icon(
              activity.isSms ? Icons.sms_outlined : Icons.call_outlined,
              color: activity.isSms
                  ? Colors.blue.shade800
                  : Colors.green.shade800,
            ),
          ),
          title: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (displayName != null)
                Text(
                  displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12),
                ),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.center,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      activity.number,
                      textDirection: TextDirection.ltr,
                      style: const TextStyle(fontSize: 12),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      AppDate.timeOnly(date),
                      style: const TextStyle(fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (activity.isSms && body.isNotEmpty)
                Text(
                  body,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11),
                ),
            ],
          ),
          trailing: Text(
            activity.isSms ? 'پیامک' : 'تماس',
            style: TextStyle(
              color: activity.isSms
                  ? Colors.blue.shade800
                  : Colors.green.shade800,
              fontSize: 11,
            ),
          ),
          onTap: () async {
            final selection = await _selectDriverByPhone(
              sheetContext,
              activity.number,
              editDetails: !activity.isSms,
            );
            if (selection != null && sheetContext.mounted) {
              Navigator.pop(sheetContext, selection);
            }
          },
        );
      },
    );
  }

  Widget _recentCallsList(
    BuildContext sheetContext, {
    required List<RecentCall> recentCalls,
    required Map<String, Person> savedDriversByPhone,
  }) {
    return _recentActivityList(
      sheetContext,
      recentCalls: recentCalls,
      savedDriversByPhone: savedDriversByPhone,
      emptyText: 'تماس دریافتی پیدا نشد.',
    );
  }

  Widget _recentSmsList(
    BuildContext sheetContext, {
    required List<RecentSms> recentSms,
    required Map<String, Person> savedDriversByPhone,
  }) {
    return _recentActivityList(
      sheetContext,
      recentSms: recentSms,
      savedDriversByPhone: savedDriversByPhone,
      emptyText: 'پیامک دریافتی پیدا نشد.',
    );
  }

  Future<_DriverSelection?> _selectDriverByPhone(
    BuildContext sheetContext,
    String phone, {
    bool editDetails = false,
  }) async {
    final normalizedPhone = phone.trim();
    if (normalizedPhone.isEmpty) {
      Get.snackbar('شماره راننده', 'شماره تماس را وارد کنید.');
      return null;
    }

    try {
      final existingDriver = await _customerController.findDriverByPhone(
        normalizedPhone,
      );
      final hasName =
          existingDriver?.name.trim().isNotEmpty == true &&
          !_isPhonePlaceholder(existingDriver!.name, normalizedPhone);
      final hasCar =
          existingDriver?.car?.isNotEmpty == true && existingDriver!.car != '-';
      if (editDetails || existingDriver == null || !hasName || !hasCar) {
        return await _showDriverDetailsDialog(
          normalizedPhone,
          sheetContext: sheetContext,
          existingDriver: existingDriver,
        );
      }
      return _DriverSelection(driver: existingDriver, phone: normalizedPhone);
    } catch (error) {
      Get.snackbar('ثبت راننده', error.toString());
      return null;
    }
  }

  Future<_DriverSelection?> _showManualDriverDialog(
    BuildContext sheetContext,
  ) async {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final fareController = TextEditingController();
    final carController = TextEditingController();
    var nameMissing = false;
    var phoneMissing = false;

    final route = DialogRoute<_DriverSelection>(
      context: sheetContext,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('ورود دستی راننده'),
          content: SingleChildScrollView(
            child: Column(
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
                    if (nameMissing) setDialogState(() => nameMissing = false);
                  },
                ),
                const SizedBox(height: AppDimensions.small),
                TextField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: 'شماره تماس راننده',
                    errorText: phoneMissing ? 'شماره تماس را وارد کنید.' : null,
                    prefixIcon: const Icon(Icons.phone_outlined),
                  ),
                  onChanged: (_) {
                    if (phoneMissing)
                      setDialogState(() => phoneMissing = false);
                  },
                ),
                const SizedBox(height: AppDimensions.medium),
                AppMoneyInput(
                  controller: fareController,
                  label: 'کرایه حمل (ریال، اختیاری)',
                  showSuffix: false,
                ),
                const SizedBox(height: AppDimensions.medium),
                TextField(
                  controller: carController,
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,
                  decoration: const InputDecoration(
                    labelText: 'نوع ماشین حمل بار',
                    hintText: 'مثلاً نیسان یا کامیون',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('انصراف'),
            ),
            FilledButton.icon(
              onPressed: () async {
                final name = nameController.text.trim();
                final phone = phoneController.text.trim();
                if (name.isEmpty || phone.isEmpty) {
                  setDialogState(() {
                    nameMissing = name.isEmpty;
                    phoneMissing = phone.isEmpty;
                  });
                  return;
                }
                try {
                  final savedDriver = await _customerController
                      .registerDriverForPhone(
                        phoneNumber: phone,
                        name: name,
                        car: carController.text.trim().isEmpty
                            ? null
                            : carController.text.trim(),
                      );
                  if (dialogContext.mounted) {
                    Navigator.pop(
                      dialogContext,
                      _DriverSelection(
                        driver: savedDriver,
                        phone: phone,
                        fare: fareController.text.trim().isEmpty
                            ? null
                            : fareController.text.toIntFromFormatted(),
                      ),
                    );
                  }
                } catch (error) {
                  Get.snackbar('ثبت راننده', error.toString());
                }
              },
              icon: const Icon(Icons.save_outlined),
              label: const Text('ثبت و انتخاب'),
            ),
          ],
        ),
      ),
    );
    final selection = await Navigator.of(
      sheetContext,
      rootNavigator: false,
    ).push(route);
    // Keep text controllers alive until the dialog's reverse transition ends.
    await route.completed;
    nameController.dispose();
    fareController.dispose();
    carController.dispose();
    phoneController.dispose();
    return selection;
  }

  Future<_DriverSelection?> _showDriverDetailsDialog(
    String phone, {
    required BuildContext sheetContext,
    Person? existingDriver,
  }) async {
    final existingName = existingDriver?.name.trim() ?? '';
    final nameController = TextEditingController(
      text: _isPhonePlaceholder(existingName, phone) ? '' : existingName,
    );
    final fareController = TextEditingController();
    final carController = TextEditingController(
      text: existingDriver?.car?.trim() ?? '',
    );
    var nameMissing = false;

    final route = DialogRoute<_DriverSelection>(
      context: sheetContext,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          titlePadding: EdgeInsets.zero,
          title: Container(
            width: double.infinity,
            color: AppColors.primaryColor,
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.medium,
              vertical: AppDimensions.small,
            ),
            child: Center(
              child: Text(
                existingDriver == null ? 'ثبت راننده' : 'ویرایش مشخصات راننده',
                textAlign: TextAlign.center,
                style: AppTheme.titleMedium(context)
                    .copyWith(color: Colors.white),
              ),
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  initialValue: phone,
                  readOnly: true,
                  decoration: const InputDecoration(labelText: 'شماره تماس'),
                ),
                TextField(
                  controller: nameController,
                  autofocus: true,
                  textInputAction: TextInputAction.next,
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,
                  decoration: InputDecoration(
                    labelText: 'عنوان نام راننده',
                    errorText: nameMissing ? 'نام راننده را وارد کنید.' : null,
                  ),
                  onChanged: (_) {
                    if (nameMissing) setDialogState(() => nameMissing = false);
                  },
                ),
                const SizedBox(height: AppDimensions.medium),
                AppMoneyInput(
                  controller: fareController,
                  label: 'کرایه حمل (ریال، اختیاری)',
                  showSuffix: false,
                ),
                const SizedBox(height: AppDimensions.medium),
                TextField(
                  controller: carController,
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,
                  decoration: const InputDecoration(
                    labelText: 'نوع ماشین حمل بار',
                    hintText: 'مثلاً نیسان یا کامیون',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('انصراف'),
            ),
            FilledButton.icon(
              onPressed: () async {
                if (nameController.text.trim().isEmpty) {
                  setDialogState(() => nameMissing = true);
                  return;
                }
                try {
                  final savedDriver = await _customerController
                      .registerDriverForPhone(
                        phoneNumber: phone,
                        name: nameController.text,
                        car: carController.text.trim().isEmpty
                            ? null
                            : carController.text.trim(),
                      );
                  if (dialogContext.mounted) {
                    Navigator.pop(
                      dialogContext,
                      _DriverSelection(
                        driver: savedDriver,
                        phone: phone,
                        fare: fareController.text.trim().isEmpty
                            ? null
                            : fareController.text.toIntFromFormatted(),
                      ),
                    );
                  }
                } catch (error) {
                  Get.snackbar('ثبت راننده', error.toString());
                }
              },
              icon: const Icon(Icons.save_outlined),
              label: const Text('ثبت'),
            ),
          ],
        ),
      ),
    );
    final driver = await Navigator.of(
      sheetContext,
      rootNavigator: false,
    ).push(route);
    // Keep text controllers alive until the dialog's reverse transition ends.
    await route.completed;
    nameController.dispose();
    fareController.dispose();
    carController.dispose();
    return driver;
  }

  Future<void> _assignDriver(
    Person driver, {
    String? driverPhone,
    int? fare,
    Submit? targetSubmit,
    ValueChanged<Person>? onDriverSelected,
  }) async {
    if (onDriverSelected != null) {
      if (fare != null) _invoiceController.selectedSubmit.fare = fare;
      onDriverSelected(driver);
      return;
    }
    if (targetSubmit == null) {
      await _invoiceController.assignDriverToInvoice(driver, fare: fare);
      return;
    }
    _invoiceController.selectSubmit(targetSubmit);
    await _invoiceController.selectDriver(
      driver,
      driverPhone: driverPhone,
      fare: fare,
    );
  }

  Widget _addDriverLoadButton() {
    return GetBuilder<InvoiceController>(
      id: AppGetxId.invoiceDetailList,
      builder: (controller) {
        if (_invoiceController.selectedInvoice.details.isEmpty) {
          return const SizedBox();
        }
        final canAddLoad = controller.canSupplyInvoice;
        return Padding(
          padding: const EdgeInsets.fromLTRB(
            AppDimensions.medium,
            AppDimensions.small,
            AppDimensions.medium,
            AppDimensions.large,
          ),
          child: OutlinedButton.icon(
            onPressed: canAddLoad ? _startSupplyFlow : null,
            icon: const Icon(Icons.add_circle_outline),
            label: const Text('تأمین و ارسال'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
          ),
        );
      },
    );
  }

  Widget _submitsList() {
    return GetBuilder<InvoiceController>(
      id: AppGetxId.invoiceSubmitList,
      builder: (cont) {
        if (cont.submits.isEmpty) return const SizedBox();
        return Padding(
          padding: const EdgeInsets.only(top: AppDimensions.bottomList),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const SizedBox(width: AppDimensions.extraLarge),
                  Text(
                    AppStrings.submitedList,
                    style: AppTheme.titleMedium(context)
                        .copyWith(color: AppColors.textSecondary),
                  ),
                  Expanded(
                    child: AppTheme.horeizentalLine(
                      context,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: AppDimensions.large),
                ],
              ),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: cont.submits.length,
                itemBuilder: (context, index) {
                  return SubmitListItem(
                    index: index,
                    submit: cont.submits[index],
                    deleteAble: true,
                    allowAddItems: true,
                    detailsExpanded: _shipmentDetailsExpanded,
                    onToggleDetails: () => setState(
                      () =>
                          _shipmentDetailsExpanded = !_shipmentDetailsExpanded,
                    ),
                    onDriverTap: () =>
                        _showDriverPicker(targetSubmit: cont.submits[index]),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _warehouseSupplyCard() {
    return GetBuilder<InvoiceController>(
      id: AppGetxId.invoiceDetailList,
      builder: (controller) {
        final rows = controller.selectedInvoice.details
            .expand(
              (invoiceDetail) => invoiceDetail.submits
                  .where(
                    (detail) =>
                        detail.submitUuid == null &&
                        detail.wareHouseUuid != null &&
                        detail.wareHouseType < 0 &&
                        detail.syncStatus != SyncStatus.deleted &&
                        detail.syncStatus != SyncStatus.deletedSynced,
                  )
                  .map((detail) => (invoiceDetail, detail)),
            )
            .toList();
        if (rows.isEmpty) return const SizedBox.shrink();
        return Card(
          color: const Color(0xFFFFF5E5),
          margin: const EdgeInsets.all(AppDimensions.medium),
          child: Padding(
            padding: const EdgeInsets.all(AppDimensions.medium),
            child: Column(
              children: [
                Row(
                  children: [
                    const Expanded(child: Text('اقلام تأمین‌شده از انبار')),
                    IconButton(
                      tooltip: 'افزودن اقلام انبار',
                      onPressed: _startSupplyFlow,
                      icon: const Icon(Icons.add_circle_outline),
                    ),
                  ],
                ),
                ...rows.map(
                  (row) => ListTile(
                    dense: true,
                    title: Text(row.$2.ware?.name ?? ''),
                    subtitle: Text('${row.$2.qty} ${row.$2.ware?.unit ?? ''}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () =>
                          controller.removeWarehouseStockFromSubmit(row.$1),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

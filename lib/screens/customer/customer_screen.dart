import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/invoice_controller.dart';
import 'package:khesht/controllers/main_controller.dart';
import 'package:khesht/controllers/person_controller.dart';
import 'package:khesht/controllers/sync_controller.dart';
import 'package:khesht/controllers/supplier_controller.dart';
import 'package:khesht/models/cheque_model.dart';
import 'package:khesht/models/address_model.dart';
import 'package:khesht/models/invoice_model.dart';
import 'package:khesht/models/pay_model.dart';
import 'package:khesht/models/person_model.dart';
import 'package:khesht/services/report_drawer.dart';
import 'package:khesht/services/android_service.dart';
import 'package:khesht/services/sms_message_generator.dart';
import 'package:khesht/ui/dialogs/customer_dialogs.dart';
import 'package:khesht/ui/dialogs/statement_sms_dialog.dart';
import 'package:khesht/ui/dialogs/date_picker.dart';
import 'package:khesht/ui/items/invoice_list_item.dart';
import 'package:khesht/ui/items/pay_list_item.dart';
import 'package:khesht/ui/widgets/statement_preview_page.dart';
import 'package:khesht/utils/colors.dart';
import 'package:khesht/utils/constants.dart';
import 'package:khesht/utils/dimensions.dart';
import 'package:khesht/utils/getx_id.dart';
import 'package:khesht/utils/jalali_date.dart';
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:khesht/utils/theme.dart';
import 'package:shamsi_date/shamsi_date.dart';

class CustomerScreen extends StatefulWidget {
  const CustomerScreen({Key? key}) : super(key: key);

  @override
  State<CustomerScreen> createState() => _CustomerScreenState();
}

class _CustomerScreenState extends State<CustomerScreen> {
  String _flattenAddress(String value) => value
      .replaceAll(RegExp(r'[\r\n]+'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  Future<void> _previewAndShareCustomerStatement(
    List<String> previewPaths,
    String sharePath,
  ) async {
    if (!mounted) return;
    final shouldShare = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black54,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: EdgeInsets.zero,
        child: SizedBox(
          width: MediaQuery.sizeOf(context).width,
          height: MediaQuery.sizeOf(context).height,
          child: Stack(
            children: [
              Positioned.fill(
                child: ListView.separated(
                  padding: EdgeInsets.zero,
                  itemCount: previewPaths.length,
                  itemBuilder: (context, index) {
                    // PdfPageFormat.a4: 595.28 x 841.89 points.
                    const pageAspect = 595.28 / 841.89;
                    final pageWidth = MediaQuery.sizeOf(context).width;
                    final pageHeight = pageWidth / pageAspect;
                    return StatementPreviewPage(
                      path: previewPaths[index],
                      width: pageWidth,
                      height: pageHeight,
                    );
                  },
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 20),
                ),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: IconButton(
                  tooltip: 'بستن',
                  onPressed: () => Navigator.pop(dialogContext),
                  icon: const Icon(Icons.close),
                ),
              ),
              Positioned(
                top: 12,
                left: 12,
                child: IconButton(
                  tooltip: 'باز کردن با نمایشگر اندروید',
                  onPressed: () async {
                    Navigator.pop(dialogContext);
                    try {
                      await AndroidService.openInvoicePreview(sharePath);
                    } catch (error) {
                      if (mounted) {
                        Get.snackbar(
                          'خطا',
                          'باز کردن پیش‌نمایش انجام نشد: $error',
                        );
                      }
                    }
                  },
                  icon: const Icon(Icons.open_in_new),
                ),
              ),
              Positioned(
                right: 16,
                bottom: 18,
                child: FloatingActionButton(
                  heroTag: 'share-customer-statement-preview',
                  tooltip: 'اشتراک‌گذاری',
                  onPressed: () => Navigator.pop(dialogContext, true),
                  child: const Icon(Icons.share_outlined),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (shouldShare == true) {
      await AndroidService.shareInvoice(sharePath);
    }
  }

  bool _showPayments = false;
  bool _showPreviousCheques = false;
  final PersonController _personController = Get.find();
  final InvoiceController _invoiceController = Get.find();
  final MainController _mainController = Get.find();
  final SyncController _syncController = Get.find();
  final SupplierController _supplierController = Get.find();
  int _customerDiscount = 0;
  int _customerInvoiceCost = 0;
  bool _customerInvoiceCostReady = false;
  int _customerProfitLoadRevision = 0;
  String? _customerProfitUuid;
  bool _statementBusy = false;
  bool _showCustomerAddresses = false;
  static const double _profileCardHeaderHeight = 72;
  Jalali? _statementFromDate;
  Jalali? _statementToDate;
  String? _statementStartReportKey;
  String? _statementStartReportTitle;
  Worker? _customerDiscountWorker;
  Person? _linkedSupplier;
  String? _settlementPayKey;
  String? _settlementPersonUuid;
  bool _settlementLoading = false;
  int _settlementLoadRevision = 0;

  @override
  void initState() {
    super.initState();
    _loadCustomerDiscount();
    _loadLinkedSupplier();
    _customerDiscountWorker = ever<int>(
      _syncController.customerDiscountVersion,
      (_) => _loadCustomerDiscount(),
    );
  }

  Future<void> _loadCustomerDiscount() async {
    final customer = _personController.selectedPerson;
    final uuid = customer.uuid;
    if (uuid == null || uuid.isEmpty) return;
    final revision = ++_customerProfitLoadRevision;
    if (_customerProfitUuid != uuid && mounted) {
      setState(() {
        _customerProfitUuid = uuid;
        _customerInvoiceCostReady = false;
      });
    }
    await _personController.loadCustomerAddress(customer);
    await _invoiceController.ensureCustomerInvoicesLoaded(customer);
    // A cached invoice list may have arrived without its delivery rows.
    // Ensure those rows are available before calculating the customer's cost;
    // otherwise the displayed profit can incorrectly be almost equal to sales.
    await Future.wait(
      customer.invoices
          .where(
            (invoice) =>
                invoice.voidInvoice && invoice.submits.isEmpty,
          )
          .map(_invoiceController.ensureInvoiceSubmitsLoaded),
    );
    final discount = await _syncController.customerDiscountFor(uuid);
    final invoiceCost = _syncController.customerInvoiceCostForInvoices(
      customer.invoices,
    );
    if (mounted &&
        revision == _customerProfitLoadRevision &&
        uuid == _personController.selectedPerson.uuid) {
      setState(() {
        _customerDiscount = discount;
        _customerInvoiceCost = invoiceCost;
        _customerInvoiceCostReady = true;
      });
    }
  }

  Future<void> _loadLinkedSupplier() async {
    final customer = _personController.selectedPerson;
    await _supplierController.loadSuppliers();
    final supplier = _supplierController.supplierWithSharedPhone(customer);
    if (!mounted || customer.uuid != _personController.selectedPerson.uuid) {
      return;
    }
    setState(() => _linkedSupplier = supplier);
  }

  String _payReportGroupKey(Pay pay) =>
      'pay:${pay.uuid ?? '${pay.date.millisecondsSinceEpoch}:${pay.amount}:${pay.payMethod}'}';

  Future<void> _loadSettlementPay() async {
    if (_settlementLoading) return;
    final person = _personController.selectedPerson;
    final uuid = person.uuid;
    if (uuid == null || uuid.isEmpty) return;
    _settlementLoading = true;
    final revision = ++_settlementLoadRevision;
    try {
      final through = Jalali.now();
      final reports = await _statementReports(person, toDate: through);
      final settlement = ReportDrawer.lastSettlement(
        reports,
        through: through,
      );
      if (mounted &&
          revision == _settlementLoadRevision &&
          uuid == _personController.selectedPerson.uuid) {
        setState(() {
          _settlementPersonUuid = uuid;
          _settlementPayKey = settlement?.groupKey;
        });
      }
    } catch (_) {
      if (mounted && revision == _settlementLoadRevision) {
        setState(() {
          _settlementPersonUuid = uuid;
          _settlementPayKey = null;
        });
      }
    } finally {
      _settlementLoading = false;
    }
  }

  Address? _profileAddress(Person person) {
    final currentText = person.address?.trim();
    final activeAddresses = person.addresses
        .where(isCustomerOwnedAddress)
        .toList();

    if (currentText?.isNotEmpty == true) {
      for (final address in activeAddresses) {
        if (address.address?.trim() == currentText) return address;
      }
      return Address(
        personUuid: person.uuid,
        address: currentText,
        syncStatus: SyncStatus.pending,
      );
    }

    activeAddresses.sort((a, b) {
      final aDate = a.updatedAt ?? a.createdAt ?? DateTime(0);
      final bDate = b.updatedAt ?? b.createdAt ?? DateTime(0);
      return bDate.compareTo(aDate);
    });
    return activeAddresses.isEmpty ? null : activeAddresses.first;
  }

  void _editCustomerAddress(Person person, [Address? selectedAddress]) {
    final originalAddress = selectedAddress ?? _profileAddress(person);
    CustomerDialogs.addAddress(
      context,
      address: originalAddress,
      then: (editedAddress) async {
        final saved = await _personController.updateAddressForPerson(
          person,
          originalAddress,
          editedAddress,
        );
        if (!mounted || saved) return;
        Get.snackbar('ویرایش آدرس', 'ذخیره آدرس انجام نشد.');
      },
    );
  }

  Future<void> _deleteCustomerAddress(Person person, Address address) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('حذف آدرس'),
        content: const Text('این آدرس از فهرست مشتری حذف شود؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('انصراف'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (shouldDelete != true) return;

    final deleted = await _personController.deleteAddressFromPerson(
      person,
      address,
    );
    if (!deleted && mounted) {
      Get.snackbar('حذف آدرس', 'حذف آدرس انجام نشد.');
    }
  }

  @override
  void dispose() {
    _customerDiscountWorker?.dispose();
    // The widget may be disposed while Flutter is finalizing the tree.
    // Defer the shared tab update until the frame is unlocked.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _personController.selectTab(0);
    });
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: NestedScrollView(
        headerSliverBuilder: (BuildContext context, bool innerBoxIsScrolled) {
          return [
            SliverToBoxAdapter(
              child: GetBuilder<PersonController>(
                id: _personController.selectedPerson.uuid,
                builder: (cont) =>
                    _customerInfo(_personController.selectedPerson),
              ),
            ),
          ];
        },
        body: _showPayments ? _paymentsList() : _invoicesList(),
      ),
    );
  }

  Widget _invoicesList() => GetBuilder<InvoiceController>(
    id: AppGetxId.invoiceList,
    builder: (cont) {
      var list = cont.selectedCustomer.invoices
          .where((element) => element.syncStatus != SyncStatus.deleted)
          .toList();
      final oldestFirstIndexes =
          List<int>.generate(list.length, (index) => index)..sort((
            left,
            right,
          ) {
            final dateOrder = list[left].date.compareTo(list[right].date);
            if (dateOrder != 0) return dateOrder;
            final idOrder = (list[left].id ?? 0).compareTo(list[right].id ?? 0);
            return idOrder != 0 ? idOrder : left.compareTo(right);
          });
      final internalNumbers = List<int>.filled(list.length, 0);
      for (var rank = 0; rank < oldestFirstIndexes.length; rank++) {
        internalNumbers[oldestFirstIndexes[rank]] = rank + 1;
      }
      return ListView.builder(
        key: PageStorageKey('customer-invoices-${cont.selectedCustomer.uuid}'),
        itemCount: list.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return GetBuilder<PersonController>(
              id: _personController.selectedPerson.uuid,
              builder: (personController) => Column(
                children: [
                  _customerBalanceCard(personController.selectedPerson),
                  _customerTabSwitcher(),
                ],
              ),
            );
          }
          final invoiceIndex = index - 1;
          return Container(
            margin: invoiceIndex == list.length - 1
                ? const EdgeInsets.only(bottom: AppDimensions.bottomList)
                : null,
            child: InvoiceListItem(
              invoice: list[invoiceIndex],
              internalNumber: internalNumbers[invoiceIndex],
            ),
          );
        },
      );
    },
  );

  Widget _customerBalanceCard(Person person) {
    final balance = person.summary.remain;
    final isSettled = balance == 0;
    final isDebtor = balance > 0;
    final statusColor = isSettled
        ? AppColors.textSecondary
        : isDebtor
        ? AppColors.errorLight
        : AppColors.saveLight;

    return Card(
      elevation: 4,
      margin: const EdgeInsets.fromLTRB(
        AppDimensions.large,
        AppDimensions.small,
        AppDimensions.large,
        AppDimensions.small,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 96),
        child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.medium,
          vertical: AppDimensions.medium,
        ),
        child: Row(
          children: [
            Icon(Icons.account_balance_wallet_outlined, color: statusColor),
            const SizedBox(width: AppDimensions.small),
            Expanded(
              child: Text(
                'مانده',
                style: AppTheme.titleSmall(context).copyWith(
                  color: Colors.black,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Text(
              '${balance.abs().toFormattedString()} ${AppStrings.rial}',
              style: AppTheme.titleMedium(context)
                  .copyWith(color: statusColor, fontWeight: FontWeight.w900),
            ),
          ],
        ),
        ),
      ),
    );
  }

  Widget _paymentsList() => GetBuilder<PersonController>(
    id: AppGetxId.payList,
    builder: (cont) {
      final today = DateTime.now();
      bool isPreviousCheque(Pay pay) {
        final cheque = pay.cheque;
        return cheque != null &&
            cheque.date.isBefore(today) &&
            cheque.status != Cheque.wait &&
            cheque.status != Cheque.emptyAccount;
      }

      final list = cont.selectedPerson.pays
          .where(
            (element) =>
                element.syncStatus != SyncStatus.deleted &&
                !isPreviousCheque(element),
          )
          .toList();
      final previousChequePays =
          cont.selectedPerson.pays
              .where(
                (element) =>
                    element.syncStatus != SyncStatus.deleted &&
                    isPreviousCheque(element),
              )
              .toList()
            ..sort((a, b) => b.cheque!.date.compareTo(a.cheque!.date));
      final displayedPays = [
        ...list,
        if (_showPreviousCheques) ...previousChequePays,
      ];
      return ListView.builder(
        key: PageStorageKey('customer-pays-${cont.selectedPerson.uuid}'),
        itemCount: displayedPays.length +
            (previousChequePays.isNotEmpty ? 2 : 1),
        itemBuilder: (context, index) {
          if (index == 0) {
            return Column(
              children: [
                _statementActionButton(cont.selectedPerson),
                _customerBalanceCard(cont.selectedPerson),
                _customerTabSwitcher(),
              ],
            );
          }
          if (previousChequePays.isNotEmpty &&
              index == displayedPays.length + 1) {
            return Center(
              child: TextButton.icon(
                onPressed: () => setState(
                  () => _showPreviousCheques = !_showPreviousCheques,
                ),
                icon: Icon(
                  _showPreviousCheques ? Icons.expand_less : Icons.history,
                ),
                label: const Text('سوابق چک‌ها'),
              ),
            );
          }
          return ListTile(
            title: PayListItem(
              pay: displayedPays[index - 1],
              person: cont.selectedPerson,
              isSettlement:
                  _settlementPersonUuid == cont.selectedPerson.uuid &&
                  _settlementPayKey ==
                      _payReportGroupKey(displayedPays[index - 1]),
              onDelete: () {
                _personController.reloadPerson();
                unawaited(_loadSettlementPay());
              },
            ),
          );
        },
      );
    },
  );

  Widget _customerTabSwitcher() => Padding(
    padding: const EdgeInsets.symmetric(
      vertical: AppDimensions.small,
      horizontal: AppDimensions.large,
    ),
    child: Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppDimensions.normal),
        border: Border.all(color: AppColors.itemLight.withOpacity(0.25)),
      ),
      child: Row(
        children: [
          _customerTabButton(
            title: AppStrings.invoices,
            selected: !_showPayments,
            onTap: () {
              setState(() => _showPayments = false);
              _personController.selectTab(0);
            },
          ),
          _customerTabButton(
            title: 'مالی',
            selected: _showPayments,
            onTap: () {
              setState(() => _showPayments = true);
              _personController.selectTab(1);
              unawaited(_loadSettlementPay());
            },
          ),
        ],
      ),
    ),
  );

  Widget _statementActionButton(Person person) => Card(
    margin: const EdgeInsets.symmetric(
      vertical: AppDimensions.small,
      horizontal: AppDimensions.large,
    ),
    elevation: 3,
    child: SizedBox(
      height: _profileCardHeaderHeight,
      child: _statementActionTile(person),
    ),
  );

  Widget _statementActionTile(Person person) => ListTile(
    leading: _statementBusy
        ? const SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          )
        : const Icon(Icons.receipt_long_outlined),
    title: Text(
      _statementBusy
          ? 'در حال آماده‌سازی صورتحساب مشتری…'
          : 'صورت‌حساب معین',
    ),
    trailing: _statementBusy
        ? const SizedBox.shrink()
        : const Icon(Icons.chevron_left),
    onTap: _statementBusy ? null : () => _showStatementActions(person),
    contentPadding: const EdgeInsets.symmetric(
      horizontal: AppDimensions.medium,
    ),
  );

  Widget _customerTabButton({
    required String title,
    required bool selected,
    required VoidCallback onTap,
  }) => Expanded(
    child: InkWell(
      borderRadius: BorderRadius.circular(AppDimensions.normal - 2),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: AppDimensions.small),
        decoration: BoxDecoration(
          color: selected ? AppColors.link.withOpacity(0.14) : Colors.transparent,
          borderRadius: BorderRadius.circular(AppDimensions.normal - 2),
        ),
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: AppTheme.bodySmall(context).copyWith(
            color: selected ? AppColors.link : AppColors.textPrimary,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    ),
  );

  String? _displayCustomerAddress(Person person) {
    final directAddress = person.address?.trim();
    if (directAddress?.isNotEmpty == true) {
      return _flattenAddress(directAddress!);
    }

    Address? newestAddress;
    for (final address in person.addresses.where(isCustomerOwnedAddress)) {
      if (newestAddress == null) {
        newestAddress = address;
        continue;
      }
      final currentDate = newestAddress.updatedAt ?? newestAddress.createdAt;
      final candidateDate = address.updatedAt ?? address.createdAt;
      if (currentDate == null ||
          (candidateDate != null && candidateDate.isAfter(currentDate))) {
        newestAddress = address;
      }
    }
    final address =
        newestAddress?.address?.trim() ?? person.latestInvoiceAddress?.trim();
    return address == null ? null : _flattenAddress(address);
  }

  _customerInfo(Person person) {
    print('_customerInfo ${person.name}');
    print('_customerInvoiceCostReady $_customerInvoiceCostReady');
    print('person.summary.totalSell ${person.summary.totalSell}');
    print('_customerInvoiceCost ${_customerInvoiceCost}');
    print('person.summary.totalDiscount ${person.summary.totalDiscount}');
    print('_customerDiscount ${_customerDiscount}');
    final netProfit = _customerInvoiceCostReady
        ? person.summary.totalSell -
              _customerInvoiceCost -
              person.summary.totalDiscount -
              _customerDiscount
        : null;
    return Column(
      children: [
        Card(
          margin: const EdgeInsets.symmetric(
            vertical: AppDimensions.small,
            horizontal: AppDimensions.large,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.medium,
              vertical: 20,
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _summaryMetric(
                        context,
                        AppStrings.totalSell,
                        person.summary.totalSell.toFormattedString(),
                      ),
                    ),
                    Expanded(
                      child: _summaryMetric(
                        context,
                        AppStrings.totalPay,
                        person.summary.totalReceive.toFormattedString(),
                      ),
                    ),
                  ],
                ),
                if (_linkedSupplier != null) ...[
                  const Divider(height: AppDimensions.medium),
                  _linkedProfileRow(
                    title: 'خرید',
                    amount: _linkedSupplier!.summary.totalBuy
                        .toFormattedString(),
                    onTap: _openLinkedSupplier,
                  ),
                ],
                const Divider(height: AppDimensions.medium),
                Row(
                  children: [
                    Expanded(
                      child: _summaryMetric(
                        context,
                        'سود کل',
                        netProfit == null
                            ? 'در حال محاسبه'
                            : netProfit.toFormattedString(),
                        valueColor: netProfit != null && netProfit < 0
                            ? Colors.red.shade700
                            : Colors.green.shade700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppDimensions.small),
              ],
            ),
          ),
        ),
        if (!_showPayments) _customerAddressesCard(person),
      ],
    );
  }

  Widget _customerAddressesCard(Person person) {
    final addresses = person.addresses
        .where(isCustomerOwnedAddress)
        .toList(growable: false);
    final displayAddress = _displayCustomerAddress(person);
    Widget addressTile(int index) {
      final address = addresses[index];
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onDoubleTap: () => _editCustomerAddress(person, address),
        child: ListTile(
          title: Text(
            address.tag?.trim().isNotEmpty == true
                ? address.tag!.trim()
                : addresses.length == 1
                ? 'آدرس'
                : 'آدرس ${index + 1}',
          ),
          subtitle: Text(
            _flattenAddress(address.address!.trim()),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      );
    }

    if (addresses.length <= 1) {
      return Card(
        margin: const EdgeInsets.symmetric(
          vertical: AppDimensions.small,
          horizontal: AppDimensions.large,
        ),
        child: Column(
          children: [
            if (addresses.length == 1)
              SizedBox(
                height: _profileCardHeaderHeight,
                child: addressTile(0),
              )
            else
              SizedBox(
                height: _profileCardHeaderHeight,
                child: ListTile(
                  title: const Text('آدرس‌های مشتری'),
                  subtitle: Text(
                    displayAddress?.isNotEmpty == true
                        ? displayAddress!
                        : 'هنوز آدرسی ثبت نشده است',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
          ],
        ),
      );
    }

    return Card(
      margin: const EdgeInsets.symmetric(
        vertical: AppDimensions.small,
        horizontal: AppDimensions.large,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: _profileCardHeaderHeight,
        ),
        child: ExpansionTile(
          initiallyExpanded: _showCustomerAddresses,
          onExpansionChanged: (expanded) {
            if (mounted) setState(() => _showCustomerAddresses = expanded);
          },
          leading: const Icon(Icons.location_on_outlined),
          title: const Text('آدرس‌های مشتری'),
          subtitle: Text(
            displayAddress?.isNotEmpty == true
                ? '${displayAddress!}\n${addresses.length} آدرس ثبت شده'
                : 'هنوز آدرسی ثبت نشده است',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          children: [
            for (var index = 0; index < addresses.length; index++)
              addressTile(index),
          ],
        ),
      ),
    );
  }

  Widget _summaryMetric(
    BuildContext context,
    String title,
    String amount, {
    Color? valueColor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTheme.bodySmall(context),
        ),
        const SizedBox(height: 3),
        Text(
          amount,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTheme.titleSmall(context)
              .copyWith(color: valueColor, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _linkedProfileRow({
    required String title,
    required String amount,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              Expanded(child: _summaryMetric(context, title, amount)),
              const Icon(Icons.chevron_left, size: 20, color: AppColors.link),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openLinkedSupplier() async {
    final supplier = _linkedSupplier;
    if (supplier == null) return;
    await _supplierController.selectSupplier(supplier);
    if (!mounted) return;
    _mainController.to(ScreenNames.supplier);
  }

  Future<void> _showStatementActions(Person person) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text('صورت‌حساب معین'),
              ),
              TextButton.icon(
                onPressed: () => Navigator.pop(sheetContext, 'range'),
                icon: const Icon(Icons.date_range_outlined),
                label: Text(
                  _statementFromDate == null
                      ? 'انتخاب بازه تاریخ'
                      : 'از ${_statementFromDate!.day}/${_statementFromDate!.month}/${_statementFromDate!.year} '
                            'تا ${(_statementToDate ?? Jalali.now()).day}/${(_statementToDate ?? Jalali.now()).month}/${(_statementToDate ?? Jalali.now()).year}',
                ),
              ),
              if (_statementStartReportTitle != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    'شروع از تراکنش: $_statementStartReportTitle',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, color: Colors.indigo),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                child: Row(
                  children: [
                    Expanded(
                      child: TextButton.icon(
                        onPressed: () => Navigator.pop(sheetContext, 'link'),
                        icon: const Icon(Icons.link, size: 18),
                        label: const Text('لینک'),
                      ),
                    ),
                    Expanded(
                      child: TextButton.icon(
                        onPressed: () => Navigator.pop(sheetContext, 'share'),
                        icon: const Icon(Icons.share_outlined, size: 18),
                        label: const Text('اشتراک'),
                      ),
                    ),
                    Expanded(
                      child: TextButton.icon(
                        onPressed: () => Navigator.pop(sheetContext, 'print'),
                        icon: const Icon(Icons.print_outlined, size: 18),
                        label: const Text('چاپ'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (action == 'range') {
      await _chooseStatementRange(person);
      if (mounted) await _showStatementActions(person);
      return;
    }
    if (action == null || !mounted) return;
    await _runStatementAction(person, action);
  }

  Future<void> _chooseStatementRange(Person person) async {
    final selected = await showStatementRangePickerDialog(
      context: context,
      initialStartDate: _statementFromDate,
      initialEndDate: _statementToDate ?? Jalali.now(),
      initialStartReportKey: _statementStartReportKey,
      highlightPreviousSettlement: true,
      loadReports: (start, end, startReportKey) => _statementReports(
        person,
        fromDate: start,
        toDate: end,
        startReportKey: startReportKey,
      ),
    );
    if (!mounted || selected == null) return;
    setState(() {
      _statementFromDate = selected.startDate;
      _statementToDate = selected.endDate;
      _statementStartReportKey = selected.startReportKey;
      _statementStartReportTitle = selected.startReportTitle;
    });
  }

  Future<List<Report>> _statementReports(
    Person person, {
    Jalali? fromDate,
    required Jalali toDate,
    String? startReportKey,
  }) async {
    // گزارش را از دادهٔ محلی بساز تا همگام‌سازی اولیه یا شبکهٔ کند، نمایش
    // صورتحساب را متوقف نکند. همگام‌سازی برای دفعات بعد در پس‌زمینه انجام
    // می‌شود.
    if (_linkedSupplier == null) await _loadLinkedSupplier();
    final allReports = await _personController.createReport(person);
    final linkedSupplier = _linkedSupplier;
    if (linkedSupplier != null) {
      // مشتری و تأمین‌کننده‌ی هم‌شماره یک حساب واحد هستند. فقط دادهٔ لازم
      // برای ردیف‌های تأمین‌کننده را بخوان؛ انتخاب کامل تأمین‌کننده، بارهای
      // مشتری، محاسبهٔ تخفیف و بازسازی پروفایل برای این گزارش لازم نیست.
      await _supplierController.prepareStatementData(linkedSupplier);
      allReports.addAll(
        _supplierController.createSupplierStatement(
          linkedSupplier,
          includeLinkedCustomer: false,
          fullHistory: true,
        ),
      );
    }
    if (fromDate == null && startReportKey == null) return allReports;
    return ReportDrawer.forDateRange(
      allReports,
      // When a transaction is selected without an explicit start date, this
      // broad lower bound lets the report drawer calculate the balance before
      // that exact transaction.
      fromDate: fromDate ?? Jalali(1300, 1, 1),
      toDate: toDate,
      startReportKey: startReportKey,
    );
  }

  Future<({
    List<Report> reports,
    Jalali? fromDate,
    Jalali toDate,
    String? startReportKey,
  })> _automaticStatementRange(
    Person person, {
    required Jalali toDate,
    Jalali? fallbackFromDate,
    String? fallbackStartReportKey,
  }) async {
    final allReports = await _statementReports(person, toDate: toDate);
    final settlement = ReportDrawer.lastSettlement(
      allReports,
      through: toDate,
    );
    if (settlement == null) {
      final reports = fallbackFromDate == null && fallbackStartReportKey == null
          ? allReports
          : ReportDrawer.forDateRange(
              allReports,
              fromDate: fallbackFromDate ?? Jalali(1300, 1, 1),
              toDate: toDate,
              startReportKey: fallbackStartReportKey,
            );
      return (
        reports: reports,
        fromDate: fallbackFromDate,
        toDate: toDate,
        startReportKey: fallbackStartReportKey,
      );
    }
    final fromDate = Jalali.fromDateTime(settlement.date);
    final startReportKey = ReportDrawer.reportSelectionKey(settlement);
    return (
      reports: ReportDrawer.forDateRange(
        allReports,
        fromDate: fromDate,
        toDate: toDate,
        startReportKey: startReportKey,
      ),
      fromDate: fromDate,
      toDate: toDate,
      startReportKey: startReportKey,
    );
  }

  Future<void> _runStatementAction(Person person, String action) async {
    if (_statementBusy) return;
    setState(() => _statementBusy = true);
    final requestedFromDate = _statementFromDate;
    final requestedToDate = _statementToDate ?? Jalali.now();
    final requestedStartReportKey = _statementStartReportKey;
    try {
      final automaticRange = await _automaticStatementRange(
        person,
        toDate: requestedToDate,
        fallbackFromDate: requestedFromDate,
        fallbackStartReportKey: requestedStartReportKey,
      );
      final fromDate = automaticRange.fromDate;
      final toDate = automaticRange.toDate;
      final startReportKey = automaticRange.startReportKey;
      if (action == 'link') {
        await _sendStatementLink(
          person,
          fromDate: fromDate,
          toDate: toDate,
          startReportKey: startReportKey,
          preparedReports: automaticRange.reports,
        );
        return;
      }
      final reports = automaticRange.reports;
      if (reports.isEmpty) {
        if (mounted) {
          Get.snackbar(
            'صورت‌حساب معین',
            'برای بازه انتخاب‌شده تراکنشی وجود ندارد.',
          );
        }
        return;
      }
      final usePdf = ReportDrawer.requiresPdf(reports);
      final shareResult = action == 'share' && usePdf
          ? await ReportDrawer.drawReportForShare(
              reports,
              person,
              fromDate: fromDate,
              toDate: fromDate == null ? null : toDate,
            )
          : null;
      final path = shareResult?.pdfPath ??
          (usePdf
              ? await ReportDrawer.drawReport(
                  reports,
                  person,
                  openFile: false,
                  fromDate: fromDate,
                  toDate: fromDate == null ? null : toDate,
                )
              : await ReportDrawer.drawReportPng(
                  reports,
                  person,
                  fromDate: fromDate,
                  toDate: fromDate == null ? null : toDate,
                ));
      if (action == 'share') {
        final previewPaths = shareResult?.previewPaths ?? [path];
        await _previewAndShareCustomerStatement(previewPaths, path);
      } else if (action == 'print') {
        await AndroidService.printInvoice(
          path,
          'صورت‌حساب ${person.name}',
          a4Portrait: true,
        );
      }
    } catch (error) {
      if (mounted) {
        Get.snackbar('خطا', 'ساخت یا ارسال صورت‌حساب انجام نشد: $error');
      }
    } finally {
      if (mounted) setState(() => _statementBusy = false);
      unawaited(
        _syncController.startSyncing(
          force: false,
          showError: false,
          manual: true,
        ),
      );
    }
  }

  Future<void> _sendStatementLink(
    Person person, {
    Jalali? fromDate,
    Jalali? toDate,
    String? startReportKey,
    List<Report>? preparedReports,
  }) async {
    final uuid = person.uuid;
    if (uuid == null || uuid.isEmpty) {
      throw StateError('شناسه مشتری برای ساخت لینک موجود نیست.');
    }
    final phone = await CustomerDialogs.selectSmsPhone(context, person);
    if (phone == null || !mounted) return;
    final message = SmsMessageGenerator.statementLink(
      person,
      extension: 'pdf',
      fromDate: fromDate?.toDateTime(),
      toDate: toDate?.toDateTime(),
    );
    if (!mounted) return;
    Future<List<Report>>? preparedReportsFuture;
    Future<List<Report>> prepareReports() {
      return preparedReportsFuture ??= preparedReports != null
          ? Future<List<Report>>.value(preparedReports)
          : _statementReports(
              person,
              fromDate: fromDate,
              toDate: toDate ?? Jalali.now(),
              startReportKey: startReportKey,
            );
    }

    final sent = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => StatementSmsDialog(
        phone: phone,
        message: message,
        loadPageCount: () async {
          final reports = await prepareReports();
          if (reports.isEmpty) {
            throw StateError('برای بازهٔ انتخاب‌شده تراکنشی وجود ندارد.');
          }
          return ReportDrawer.pageCountForReports(reports);
        },
        uploadReport: () async {
          final reports = await prepareReports();
          if (reports.isEmpty) {
            throw StateError('برای بازهٔ انتخاب‌شده تراکنشی وجود ندارد.');
          }
          final path = await ReportDrawer.drawReport(
            reports,
            person,
            openFile: false,
            fromDate: fromDate,
            toDate: fromDate == null ? null : toDate,
          );
          return _personController.uploadReport(uuid, path);
        },
      ),
    );
    if (mounted && sent == true) {
      Get.snackbar('ارسال شد', 'لینک صورت‌حساب ارسال شد.');
    }
  }

  Future<void> _openInvoiceWithUndeliveredLoad(Person person) async {
    await _invoiceController.selectCustomer(person);

    Invoice? latestInvoiceWithUnsentItems;
    final invoices =
        _invoiceController.selectedCustomer.invoices
            .where((invoice) => invoice.voidInvoice)
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));

    for (final invoice in invoices) {
      await _invoiceController.goToInvoice(invoice);
      final hasLoadInTransit = _invoiceController.submits.any(
        (submit) =>
            submit.isTemp &&
            submit.details.any(
              (detail) => detail.syncStatus != SyncStatus.deleted,
            ),
      );
      if (hasLoadInTransit) {
        _mainController.to(ScreenNames.invoice);
        return;
      }
      var hasUnsentItems = false;
      for (final detail in _invoiceController.details) {
        if (detail.syncStatus == SyncStatus.deleted) continue;
        final returnedQty = await _invoiceController
            .returnedQtyForInvoiceDetail(detail);
        final remainingQty = detail.qty - detail.totalSubmit() - returnedQty;
        if (remainingQty > 0.0001) {
          hasUnsentItems = true;
          break;
        }
      }
      if (latestInvoiceWithUnsentItems == null && hasUnsentItems) {
        latestInvoiceWithUnsentItems = invoice;
      }
    }

    if (latestInvoiceWithUnsentItems != null) {
      await _invoiceController.goToInvoice(latestInvoiceWithUnsentItems);
      _mainController.to(ScreenNames.invoice);
      return;
    }

    Get.snackbar('مانده بار', 'فاکتور دارای مانده بار پیدا نشد.');
  }

  Widget _summaryTag(
    IconData icon,
    String text, {
    Color? textColor,
    VoidCallback? onTap,
    VoidCallback? onDoubleTap,
  }) {
    return InkWell(
      onTap: onTap,
      onDoubleTap: onDoubleTap,
      borderRadius: BorderRadius.circular(AppDimensions.small),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth:
              MediaQuery.sizeOf(context).width -
              (AppDimensions.large * 2) -
              (AppDimensions.medium * 2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: textColor ?? AppColors.textSecondary),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                text,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.bodySmall(context).copyWith(color: textColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

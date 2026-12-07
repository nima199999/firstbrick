import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show debugPrint;

import 'package:khesht/utils/platform_io.dart';

import 'package:get/get.dart';
import 'package:khesht/controllers/sync_controller.dart';
import 'package:khesht/controllers/ware_controller.dart';
import 'package:khesht/controllers/ware_house_controller.dart';
import 'package:khesht/models/pay_model.dart';
import 'package:khesht/models/summary_model.dart';
import 'package:khesht/models/cheque_model.dart';
import 'package:khesht/models/invoice_model.dart';
import 'package:khesht/models/invoice_detail_model.dart';
import 'package:khesht/models/person_role_model.dart';
import 'package:khesht/models/returned_model.dart';
import 'package:khesht/models/submit_detail_model.dart';
import 'package:khesht/services/report_drawer.dart';
import 'package:khesht/repositories/pay_repository.dart';
import 'package:khesht/repositories/submit_repository.dart';
import 'package:khesht/utils/getx_id.dart';
import 'package:khesht/utils/search_utils.dart';
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:khesht/utils/invoice_purchase_cost.dart';
import 'package:khesht/utils/jalali_date.dart';
import 'package:khesht/utils/platform_io.dart';
import 'package:shamsi_date/shamsi_date.dart';

import '../models/person_model.dart';
import '../repositories/person_repository.dart';
import '../repositories/invoice_repository.dart';

class SupplierController extends GetxController {
  Jalali _safeJalali(DateTime date) => AppDate.tryJalali(date) ?? Jalali.now();

  String? focusedSubmitUuid;
  final PersonRepository _personRepository;
  final PayRepository _payRepository;
  final SubmitRepository _submitRepository;
  final InvoiceRepository _invoiceRepository;
  final RxList<Person> _allSuppliers = <Person>[].obs;
  final RxBool activeOnly = true.obs;
  final RxMap<Jalali, List<Object>> submits = RxMap();
  final RxMap<Jalali, int> monthRemains = RxMap();
  int supplierTabIndex = 0;
  List<Person> filteredSuppliers = [];
  final Rx<Person> _selectedSupplier = Person().obs;
  final _supplierDetailsReady = true.obs;
  bool get supplierDetailsReady => _supplierDetailsReady.value;

  void setSupplierTabIndex(int index) {
    supplierTabIndex = index <= 0 ? 0 : 1;
  }
  Future<void>? _supplierSelection;
  Future<void>? _supplierSelectionInFlight;
  String? _supplierSelectionUuid;
  Person? _supplierSelectionTarget;
  Future<void>? get supplierSelection => _supplierSelection;
  final Set<String> _customerPhoneKeys = <String>{};
  final Map<String, Person> _customersByPhone = <String, Person>{};
  final Set<String> _ambiguousCustomerPhones = <String>{};
  final Map<String, List<Person>> _suppliersByPhone = <String, List<Person>>{};
  final RxList<({Invoice invoice, InvoiceDetail detail})>
  linkedCustomerPurchases = <({Invoice invoice, InvoiceDetail detail})>[].obs;
  final RxList<({Invoice invoice, InvoiceDetail detail, Returned returned})>
  linkedCustomerReturns =
      <({Invoice invoice, InvoiceDetail detail, Returned returned})>[].obs;
  Person? linkedCustomer;

  bool _selectMode = false;
  Set<String> _preferredSupplierUuids = {};
  Set<String> _customerPreviousSupplierUuids = {};
  List<String> _supplierOrder = [];
  String _supplierSearchQuery = '';
  final Set<String> _independentAccountPairs = <String>{};
  Future<void>? _independentAccountPairsLoad;

  double suppliersScrollOffset = 0;
  Future<bool>? _supplierSummaryMigration;
  DateTime? _suppliersLoadedAt;
  Future<void>? _suppliersLoad;
  int _linkedCustomerLoadRevision = 0;
  Future<void>? _linkedCustomerLoadFuture;
  String? _linkedCustomerLoadUuid;
  int? _annualAmountsYear;
  final Map<String, Map<String, double>> _annualAmountsCache = {};

  SupplierController(
    this._personRepository,
    this._payRepository,
    this._submitRepository,
    this._invoiceRepository,
  );

  @override
  void onInit() {
    super.onInit();
    loadActiveSupplierFilter();
    unawaited(_loadIndependentAccountPairs());
  }

  Future<void> _loadIndependentAccountPairs() async {
    final currentLoad = _independentAccountPairsLoad;
    if (currentLoad != null) return currentLoad;
    final load = () async {
      try {
        final directory = await getApplicationDocumentsDirectory();
        final file = File(
          '${directory.path}/independent_supplier_customer_accounts.json',
        );
        if (!await file.exists()) return;
        final decoded = jsonDecode(await file.readAsString());
        if (decoded is List) {
          _independentAccountPairs
            ..clear()
            ..addAll(decoded.whereType<String>());
        }
      } catch (_) {}
    }();
    _independentAccountPairsLoad = load;
    await load;
  }

  String _accountPairKey(Person supplier, Person customer) {
    final supplierKey = supplier.uuid?.trim().isNotEmpty == true
        ? supplier.uuid!.trim()
        : _normalizePhone(supplier.phone);
    final customerKey = customer.uuid?.trim().isNotEmpty == true
        ? customer.uuid!.trim()
        : _normalizePhone(customer.phone);
    return 'supplier:$supplierKey|customer:$customerKey';
  }

  Future<void> loadActiveSupplierFilter() async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/supplier_active_filter.json');
    if (!await file.exists()) return;
    try {
      activeOnly.value = jsonDecode(await file.readAsString()) as bool;
    } catch (_) {
      activeOnly.value = true;
    }
  }

  Future<void> setActiveSupplierFilter(bool value) async {
    activeOnly.value = value;
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/supplier_active_filter.json');
    await file.writeAsString(jsonEncode(value), flush: true);
    update([AppGetxId.suppliersList]);
  }

  Future<void> toggleSupplierActive(Person supplier) async {
    final uuid = supplier.uuid;
    if (uuid == null || uuid.isEmpty) return;
    final previous = supplier.isActive;
    supplier.isActive = !previous;
    supplier.syncStatus = SyncStatus.pending;
    try {
      final saved = await _personRepository.insertPersons([supplier]);
      if (saved.isEmpty) throw StateError('Supplier update failed');
      final index = _allSuppliers.indexWhere((item) => item.uuid == uuid);
      if (index >= 0) _allSuppliers[index] = saved.first;
      _sortSuppliers();
      filterSuppliers('');
      // Persist locally first, then immediately push the changed supplier.
      unawaited(
        Get.find<SyncController>().startSyncing(force: true, manual: true),
      );
    } catch (_) {
      supplier.isActive = previous;
      update([AppGetxId.suppliersList]);
      Get.snackbar('خطا', 'وضعیت تأمین‌کننده ذخیره نشد');
    }
  }

  List<Person> get person => _allSuppliers;

  Future<List<Person>> warehousePurchaseSuppliers() async {
    await loadSuppliers();
    final suppliers = _allSuppliers
        .where((supplier) => supplier.uuid?.trim().isNotEmpty == true)
        .toList();
    final details = await Future.wait(
      suppliers.map(
        (supplier) =>
            _submitRepository.allSupplierSubmitDetails(supplier.uuid!),
      ),
    );

    final usedSupplierUuids = <String>{};
    for (var index = 0; index < suppliers.length; index++) {
      final usedForWarehouse = details[index].any(
        (detail) =>
            detail.syncStatus != SyncStatus.deleted &&
            detail.submit?.isTemp == false &&
            detail.submit?.syncStatus != SyncStatus.deleted &&
            detail.wareHouseType >= 0 &&
            detail.wareHouseUuid?.trim().isNotEmpty == true,
      );
      if (usedForWarehouse) {
        usedSupplierUuids.add(suppliers[index].uuid!);
      }
    }

    return suppliers
        .where((supplier) => usedSupplierUuids.contains(supplier.uuid))
        .toList();
  }

  Future<Map<String, Map<String, double>>> annualSupplierAmounts(
    List<Person> suppliers,
  ) async {
    final year = Jalali.now().year;
    if (_annualAmountsYear != year) {
      _annualAmountsYear = year;
      _annualAmountsCache.clear();
    }
    final requested = suppliers
        .where((supplier) => supplier.uuid?.isNotEmpty == true)
        .toList();
    final missing = requested
        .where((supplier) => !_annualAmountsCache.containsKey(supplier.uuid))
        .toList();
    if (missing.isNotEmpty) {
      final yearStart = Jalali(year, 1, 1).toDateTime();
      final now = DateTime.now();
      final detailsByUuid = await _submitRepository
          .supplierSubmitDetailsBySupplier(
            missing.map((supplier) => supplier.uuid!).toList(),
          );
      final detailsBySupplier = [
        for (final supplier in missing)
          detailsByUuid[supplier.uuid] ?? <SubmitDetail>[],
      ];
      final invoiceUuids = <String>{};
      for (final details in detailsBySupplier) {
        for (final detail in details) {
          final invoiceUuid =
              detail.submit?.invoiceUuid ?? detail.submit?.invoice?.uuid;
          if (invoiceUuid?.isNotEmpty == true) invoiceUuids.add(invoiceUuid!);
        }
      }
      final invoices = invoiceUuids.isEmpty
          ? const <Invoice>[]
          : await _invoiceRepository.allCompleteInvoices(
              uuidFilter: invoiceUuids.toList(),
              includeDeliveryQuantities: false,
            );
      final invoicesByUuid = <String, Invoice>{
        for (final invoice in invoices)
          if (invoice.uuid?.isNotEmpty == true) invoice.uuid!: invoice,
      };
      final calculated = await Future.wait([
        for (var index = 0; index < missing.length; index++)
          _calculateAnnualSupplierAmount(
            detailsBySupplier[index],
            invoicesByUuid,
            yearStart,
            now,
          ),
      ]);
      for (var index = 0; index < missing.length; index++) {
        _annualAmountsCache[missing[index].uuid!] = calculated[index];
      }
    }

    return {
      for (final supplier in requested)
        supplier.uuid!:
            _annualAmountsCache[supplier.uuid!] ??
            const {'buy': 0, 'sales': 0, 'profit': 0},
    };
  }

  Future<Map<String, double>> annualCustomerTotals() async {
    final year = Jalali.now().year;
    final yearStart = Jalali(year, 1, 1).toDateTime();
    final until = DateTime.now();
    final invoices = await _invoiceRepository.allCompleteInvoices(
      startDate: yearStart,
      endDate: until.add(const Duration(days: 1)),
      includeDeliveryQuantities: false,
    );
    var sales = 0.0;
    var purchase = 0.0;
    var discounts = 0.0;
    var provisionalProfit = false;

    for (final invoice in invoices) {
      if (!invoice.voidInvoice ||
          invoice.date.isBefore(yearStart) ||
          invoice.date.isAfter(until)) {
        continue;
      }
      sales += invoice.total;
      discounts += invoice.discount;
      final submits = await _submitRepository.invoiceSubmits(
        invoice.uuid ?? '',
      );
      for (final invoiceDetail in invoice.details) {
        final ware = invoiceDetail.ware;
        if (ware == null) {
          provisionalProfit = true;
          continue;
        }
        final submitted = InvoicePurchaseCost.submittedDetailsFor(
          invoiceDetail,
          submits,
          invoiceDetails: invoice.details,
        );
        final deliveredQty = submitted.fold<double>(
          0,
          (total, sent) => total + sent.qty,
        );
        for (final sent in submitted) {
          if ((sent.wareHouseType < 0 && sent.warehouseCostFinal != true) ||
              sent.price <= 0) {
            provisionalProfit = true;
          }
        }
        if (deliveredQty < invoiceDetail.qty) provisionalProfit = true;
        purchase += InvoicePurchaseCost.forSubmittedDetails(
          invoiceDetail,
          submitted,
        );
      }
    }

    return {
      'sales': sales - discounts,
      'purchase': purchase,
      'profit': sales - discounts - purchase,
      'profit_is_provisional': provisionalProfit ? 1 : 0,
    };
  }

  Future<Map<String, double>> _calculateAnnualSupplierAmount(
    List<SubmitDetail> details,
    Map<String, Invoice> invoicesByUuid,
    DateTime yearStart,
    DateTime until,
  ) async {
    var buy = 0.0;
    var sales = 0.0;
    final attributedQuantities = <String, double>{};
    for (final detail in details) {
      final date = detail.submit?.date;
      if (date == null ||
          date.isBefore(yearStart) ||
          date.isAfter(until) ||
          detail.submit?.isTemp == true ||
          detail.submit?.syncStatus == SyncStatus.deleted ||
          detail.syncStatus == SyncStatus.deleted ||
          detail.wareHouseType < 0) {
        continue;
      }
      buy += detail.qty * detail.price;
      for (final returned in detail.returneds) {
        if (returned.type != 0 ||
            returned.isTemp ||
            returned.syncStatus == SyncStatus.deleted ||
            returned.date.isBefore(yearStart) ||
            returned.date.isAfter(until)) {
          continue;
        }
        buy -= returned.qty * returned.price;
      }
      final invoiceUuid =
          detail.submit?.invoiceUuid ?? detail.submit?.invoice?.uuid;
      final invoice = invoiceUuid == null ? null : invoicesByUuid[invoiceUuid];
      if (invoice == null || !invoice.voidInvoice) {
        continue;
      }

      final invoiceDetail = _invoiceDetailForSupplierSource(invoice, detail);
      if (invoiceDetail == null || invoiceDetail.qty <= 0) continue;
      final lineKey =
          '${invoice.uuid}|${invoiceDetail.uuid ?? invoiceDetail.row}';
      final alreadyAttributed = attributedQuantities[lineKey] ?? 0;
      final returnQty = detail.returneds
          .where(
            (returned) =>
                !returned.isTemp &&
                returned.syncStatus != SyncStatus.deleted &&
                !returned.date.isBefore(yearStart) &&
                !returned.date.isAfter(until),
          )
          .fold<double>(0, (sum, returned) => sum + returned.qty);
      final attributedQty = math
          .min(
            math.max(0.0, detail.qty - returnQty),
            math.max(0.0, invoiceDetail.qty - alreadyAttributed),
          )
          .toDouble();
      if (attributedQty <= 0) continue;
      attributedQuantities[lineKey] = alreadyAttributed + attributedQty;

      final invoiceSubtotal = invoice.details
          .where((item) => item.syncStatus != SyncStatus.deleted)
          .fold<double>(0, (sum, item) => sum + item.totalPrice);
      final lineAmount = invoiceSubtotal <= 0
          ? (invoiceDetail.price * attributedQty).toDouble()
          : (invoice.payAble *
                    invoiceDetail.totalPrice /
                    invoiceSubtotal *
                    attributedQty /
                    invoiceDetail.qty)
                .toDouble();
      sales += lineAmount;
    }
    return {'buy': buy, 'sales': sales, 'profit': sales - buy};
  }

  InvoiceDetail? _invoiceDetailForSupplierSource(
    Invoice invoice,
    SubmitDetail source,
  ) {
    final matching = invoice.details
        .where(
          (detail) =>
              detail.wareUuid == source.wareUuid &&
              (detail.colorUuid ?? '') == (source.colorUuid ?? ''),
        )
        .toList();
    if (matching.length == 1) return matching.single;

    final sameWareDetails = invoice.details
        .where((detail) => detail.wareUuid == source.wareUuid)
        .toList();
    return source.colorUuid?.trim().isEmpty == true &&
            sameWareDetails.length == 1
        ? sameWareDetails.single
        : null;
  }

  bool isPreferredSupplier(String? uuid) =>
      uuid != null && _preferredSupplierUuids.contains(uuid);

  bool isPreviousCustomerSupplier(String? uuid) =>
      uuid != null && _customerPreviousSupplierUuids.contains(uuid);

  bool get selectMode => _selectMode;

  String get selectedSupplierName => _selectedSupplier.value.name;

  Person get selectedSupplier => _selectedSupplier.value;

  Future<void> loadSuppliers({bool force = false}) async {
    final loadedAt = _suppliersLoadedAt;
    if (!force &&
        _allSuppliers.isNotEmpty &&
        loadedAt != null &&
        DateTime.now().difference(loadedAt) < const Duration(seconds: 30)) {
      return;
    }
    final currentLoad = _suppliersLoad;
    if (currentLoad != null) return currentLoad;

    final load = _loadSuppliers();
    _suppliersLoad = load;
    try {
      await load;
    } finally {
      _suppliersLoad = null;
    }
  }

  Future<void> _loadSuppliers() async {
    try {
      await _loadIndependentAccountPairs();
      await _loadSupplierOrder();
      final person = await _personRepository.getAllPeopleByRole(
        PersonRole.supplier,
      );
      final customers = await _personRepository.getAllPeopleByRole(
        PersonRole.customer,
        includeAddresses: false,
        includeLatestAddresses: false,
      );
      _customerPhoneKeys
        ..clear()
        ..addAll(
          customers
              .map((customer) => _normalizePhone(customer.phone))
              .where((phone) => phone.isNotEmpty),
        );
      _customersByPhone.clear();
      _ambiguousCustomerPhones.clear();
      for (final customer in customers) {
        final phone = _normalizePhone(customer.phone);
        if (phone.isNotEmpty) {
          _indexCustomerPhone(phone, customer);
        }
      }
      _allSuppliers.assignAll(person);
      _rebuildSupplierPhoneIndex();
      _sortSuppliers();

      filteredSuppliers = List.from(_allSuppliers.value);
      _suppliersLoadedAt = DateTime.now();
      update([AppGetxId.suppliersList]);
      _refreshSupplierSummariesOnce(person)
          .then((didRecalculate) async {
            if (!didRecalculate) return;
            final refreshed = await _personRepository.getAllPeopleByRole(
              PersonRole.supplier,
            );
            _allSuppliers.assignAll(refreshed);
            _rebuildSupplierPhoneIndex();
            _sortSuppliers();
            filterSuppliers('');
          })
          .catchError((Object error) {
            // Summary repair is best effort and must not block supplier list.
          });
    } catch (e) {
      Get.snackbar('Error', 'Failed to load person: $e');
    }
  }

  bool hasCustomerWithSharedPhone(Person supplier) {
    return customerWithSharedPhone(supplier) != null;
  }

  Person? matchedCustomerForSupplier(Person supplier) {
    final phone = _normalizePhone(supplier.phone);
    return phone.isEmpty ? null : _customersByPhone[phone];
  }

  void _indexCustomerPhone(String phone, Person customer) {
    if (_ambiguousCustomerPhones.contains(phone)) return;
    final existing = _customersByPhone[phone];
    if (existing != null && existing.uuid != customer.uuid) {
      _customersByPhone.remove(phone);
      _ambiguousCustomerPhones.add(phone);
    } else {
      _customersByPhone[phone] = customer;
    }
  }

  bool isSupplierCustomerIndependent(Person supplier) {
    final customer = matchedCustomerForSupplier(supplier);
    return customer != null &&
        _independentAccountPairs.contains(_accountPairKey(supplier, customer));
  }

  Person? customerWithSharedPhone(Person supplier) {
    final customer = matchedCustomerForSupplier(supplier);
    if (customer == null || isSupplierCustomerIndependent(supplier))
      return null;
    return customer;
  }

  Person? supplierWithSharedPhone(Person customer) {
    final customerPhone = _normalizePhone(customer.phone);
    if (customerPhone.isEmpty) return null;
    final suppliers = _suppliersByPhone[customerPhone];
    if (suppliers == null) return null;
    for (final supplier in suppliers) {
      if (!isSupplierCustomerIndependent(supplier)) return supplier;
    }
    return null;
  }

  void _rebuildSupplierPhoneIndex() {
    _suppliersByPhone.clear();
    for (final supplier in _allSuppliers) {
      final phone = _normalizePhone(supplier.phone);
      if (phone.isNotEmpty) {
        _suppliersByPhone.putIfAbsent(phone, () => <Person>[]).add(supplier);
      }
    }
  }

  Future<void> setSupplierCustomerIndependent(
    Person supplier,
    bool independent,
  ) async {
    await _loadIndependentAccountPairs();
    final customer = matchedCustomerForSupplier(supplier);
    if (customer == null) return;
    final key = _accountPairKey(supplier, customer);
    if (independent) {
      _independentAccountPairs.add(key);
    } else {
      _independentAccountPairs.remove(key);
    }

    final directory = await getApplicationDocumentsDirectory();
    final file = File(
      '${directory.path}/independent_supplier_customer_accounts.json',
    );
    await file.writeAsString(
      jsonEncode(_independentAccountPairs.toList()),
      flush: true,
    );

    if (_selectedSupplier.value.uuid == supplier.uuid) {
      _linkedCustomerLoadFuture = null;
      _linkedCustomerLoadUuid = null;
      await _loadLinkedCustomerData(supplier);
    }
    _sortSuppliers();
    _rebuildFilteredSuppliers();
    update([
      AppGetxId.suppliersList,
      AppGetxId.payList,
      if (supplier.uuid != null) supplier.uuid!,
    ]);
  }

  int unifiedRemainForSupplier(Person supplier) {
    return supplier.summary.remain +
        (customerWithSharedPhone(supplier)?.summary.remain ?? 0);
  }

  int unifiedRemainForCustomer(Person customer) {
    return customer.summary.remain +
        (supplierWithSharedPhone(customer)?.summary.remain ?? 0);
  }

  /// Publish a persisted calculation immediately, without another database
  /// read or calculation. List and profile can hold different Person objects.
  void applyCalculatedSummary(Summary summary) {
    if (isClosed) return;
    var changed = false;
    for (final person in <Person>[
      ..._allSuppliers,
      ...filteredSuppliers,
      _selectedSupplier.value,
      ..._customersByPhone.values,
      if (linkedCustomer != null) linkedCustomer!,
    ]) {
      if (person.uuid == summary.personUuid) {
        person.summary = summary;
        changed = true;
      }
    }
    if (!changed) return;
    _sortSuppliers();
    _rebuildFilteredSuppliers();
    update([
      AppGetxId.suppliersList,
      AppGetxId.payList,
      summary.personUuid,
      if (_selectedSupplier.value.uuid != null) _selectedSupplier.value.uuid!,
    ]);
  }

  /// Refreshes the cached balance used by both the supplier list and profile.
  ///
  /// Payment saving recalculates the database summary, but the list keeps its
  /// in-memory Person objects. Keeping this update in one place prevents the
  /// list card from showing the balance from before the latest payment.
  Future<void> refreshPersonBalance(String personUuid) async {
    if (personUuid.isEmpty) return;

    await Get.find<SyncController>().calculateSummary(personUuid);
    final refreshed = await _personRepository.personProfile(personUuid);
    if (refreshed == null) return;

    final supplierIndex = _allSuppliers.indexWhere(
      (item) => item.uuid == personUuid,
    );
    if (supplierIndex >= 0) {
      _allSuppliers[supplierIndex].summary = refreshed.summary;
      if (_selectedSupplier.value.uuid == personUuid) {
        _selectedSupplier.value.summary = refreshed.summary;
      }
    } else {
      final customerPhone = _normalizePhone(refreshed.phone);
      if (customerPhone.isNotEmpty) {
        _indexCustomerPhone(customerPhone, refreshed);
      }
    }

    _sortSuppliers();
    _rebuildFilteredSuppliers();
    update([AppGetxId.suppliersList, AppGetxId.payList, personUuid]);
  }

  Future<Person?> refreshCustomerMatch(Person supplier) async {
    final customers = await _personRepository.getAllPeopleByRole(
      PersonRole.customer,
    );
    _customersByPhone.clear();
    _ambiguousCustomerPhones.clear();
    _customerPhoneKeys.clear();
    for (final customer in customers) {
      final phone = _normalizePhone(customer.phone);
      if (phone.isNotEmpty) {
        _customerPhoneKeys.add(phone);
        _indexCustomerPhone(phone, customer);
      }
    }
    update([AppGetxId.suppliersList, AppGetxId.payList]);
    return customerWithSharedPhone(supplier);
  }

  Future<bool> _refreshSupplierSummariesOnce(List<Person> suppliers) async {
    final currentMigration = _supplierSummaryMigration;
    if (currentMigration != null) {
      await currentMigration;
      return false;
    }

    final migration = () async {
      final directory = await getApplicationDocumentsDirectory();
      // Bump the reconciliation marker whenever the account source query
      // changes. This makes existing installations recalculate all supplier
      // summaries once, instead of keeping balances built with the old query.
      final marker = File(
        '${directory.path}/supplier_summary_reconciliation_v2',
      );
      if (await marker.exists()) return false;

      final syncController = Get.find<SyncController>();
      for (final supplier in suppliers) {
        final uuid = supplier.uuid;
        if (uuid != null && uuid.isNotEmpty) {
          await syncController.calculateSummary(uuid);
        }
      }
      await marker.writeAsString('done', flush: true);
      return true;
    }();

    _supplierSummaryMigration = migration;
    try {
      return await migration;
    } catch (_) {
      _supplierSummaryMigration = null;
      rethrow;
    }
  }

  void setPreferredSupplierUuids(Set<String> supplierUuids) {
    _preferredSupplierUuids = Set<String>.from(supplierUuids);
    _sortSuppliers();
    filteredSuppliers = List<Person>.from(_allSuppliers);
    update([AppGetxId.suppliersList]);
  }

  void setCustomerPreviousSupplierUuids(Set<String> supplierUuids) {
    _customerPreviousSupplierUuids = Set<String>.from(supplierUuids);
    _sortSuppliers();
    _rebuildFilteredSuppliers();
    update([AppGetxId.suppliersList]);
  }

  bool get hasManualSupplierOrder => _supplierOrder.isNotEmpty;

  Future<void> _loadSupplierOrder() async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/supplier_order.json');
    if (!await file.exists()) return;
    try {
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is List) {
        _supplierOrder = decoded.map((value) => value.toString()).toList();
      }
    } catch (_) {
      _supplierOrder = [];
    }
  }

  Future<void> reorderSuppliers(
    List<Person> visibleSuppliers,
    int oldIndex,
    int newIndex,
  ) async {
    if (oldIndex < 0 || oldIndex >= visibleSuppliers.length) return;
    if (newIndex > oldIndex) newIndex--;
    if (newIndex < 0 || newIndex >= visibleSuppliers.length) return;

    final visibleIds = visibleSuppliers
        .map((supplier) => supplier.uuid)
        .whereType<String>()
        .toSet();
    final reorderedVisible = visibleSuppliers.toList();
    final moved = reorderedVisible.removeAt(oldIndex);
    reorderedVisible.insert(newIndex, moved);
    var visibleIndex = 0;
    final reorderedAll = _allSuppliers.map((supplier) {
      if (!visibleIds.contains(supplier.uuid)) return supplier;
      return reorderedVisible[visibleIndex++];
    }).toList();

    _supplierOrder = reorderedAll
        .map((supplier) => supplier.uuid)
        .whereType<String>()
        .toList();
    _allSuppliers.assignAll(reorderedAll);
    _rebuildFilteredSuppliers();
    update([AppGetxId.suppliersList]);

    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/supplier_order.json');
    await file.writeAsString(jsonEncode(_supplierOrder), flush: true);
  }

  void _sortSuppliers() {
    final orderIndex = <String, int>{
      for (var index = 0; index < _supplierOrder.length; index++)
        _supplierOrder[index]: index,
    };

    _allSuppliers.sort((a, b) {
      final aPrevious = _customerPreviousSupplierUuids.contains(a.uuid);
      final bPrevious = _customerPreviousSupplierUuids.contains(b.uuid);
      if (aPrevious != bPrevious) return aPrevious ? -1 : 1;

      final aRemain = a.summary.remain;
      final bRemain = b.summary.remain;

      // Creditors (negative balances) come first, then debtors, then settled
      // suppliers.
      final aGroup = aRemain < 0 ? 0 : aRemain > 0 ? 1 : 2;
      final bGroup = bRemain < 0 ? 0 : bRemain > 0 ? 1 : 2;
      final groupOrder = aGroup.compareTo(bGroup);
      if (groupOrder != 0) return groupOrder;

      final amountOrder = aGroup == 2
          ? (b.summary.lastPayDate ?? b.summary.lastBuy ??
                    DateTime.fromMillisecondsSinceEpoch(0))
                .compareTo(
                  a.summary.lastPayDate ?? a.summary.lastBuy ??
                      DateTime.fromMillisecondsSinceEpoch(0),
                )
          : aGroup == 0
          ? bRemain.abs().compareTo(aRemain.abs())
          : bRemain.compareTo(aRemain);
      if (amountOrder != 0) return amountOrder;

      // A saved manual order is retained inside each balance group.
      final aIndex = orderIndex[a.uuid];
      final bIndex = orderIndex[b.uuid];
      if (aIndex != null && bIndex != null) {
        final manualOrder = aIndex.compareTo(bIndex);
        if (manualOrder != 0) return manualOrder;
      } else if (aIndex != null) {
        return -1;
      } else if (bIndex != null) {
        return 1;
      }

      // Keep preferred suppliers ahead when their balances are equal.
      final aPreferred = _preferredSupplierUuids.contains(a.uuid);
      final bPreferred = _preferredSupplierUuids.contains(b.uuid);
      if (aPreferred != bPreferred) return aPreferred ? -1 : 1;
      return a.name.compareTo(b.name);
    });
  }

  void filterSuppliers(String query) {
    _supplierSearchQuery = query;
    _rebuildFilteredSuppliers();
    update([AppGetxId.suppliersList]);
  }

  void _rebuildFilteredSuppliers() {
    if (AppSearch.normalize(_supplierSearchQuery).isEmpty) {
      filteredSuppliers = List.from(person);
    } else {
      filteredSuppliers = person
          .where(
            (person) => AppSearch.matches(person.name, _supplierSearchQuery),
          )
          .toList();
    }
  }

  Future<void> selectSupplier(Person supplier) {
    final previous = _supplierSelectionInFlight;
    if (previous != null &&
        ((_supplierSelectionUuid != null &&
                _supplierSelectionUuid == supplier.uuid) ||
            identical(_supplierSelectionTarget, supplier))) {
      return previous;
    }
    _linkedCustomerLoadFuture = null;
    _linkedCustomerLoadUuid = null;
    _supplierDetailsReady.value = false;
    _supplierSelectionUuid = supplier.uuid;
    _supplierSelectionTarget = supplier;
    late final Future<void> selection;
    selection =
        (() async {
              if (previous != null) {
                try {
                  await previous;
                } catch (_) {}
              }
              if (isClosed) return;
              await _loadSupplierSelection(supplier);
            })()
            .then((_) {
              if (identical(_supplierSelectionInFlight, selection) &&
                  !isClosed) {
                _supplierDetailsReady.value = true;
              }
            })
            .whenComplete(() {
              if (identical(_supplierSelectionInFlight, selection)) {
                _supplierSelectionInFlight = null;
              }
            });
    _supplierSelection = selection;
    _supplierSelectionInFlight = selection;
    // The page shows failures and offers retry; awaited callers still receive
    // the original error, including callers outside the supplier list.
    unawaited(
      selection.catchError((Object error, StackTrace stack) {
        debugPrint('Supplier selection failed: $error');
      }),
    );
    return selection;
  }

  Future<void> _loadSupplierSelection(Person supplier) async {
    _selectedSupplier.value = supplier;
    submits.clear();
    final supplierUuid = supplier.uuid;
    final submitsFuture = _submitRepository.allSupplierSubmitDetails(
      supplierUuid ?? '',
    );
    final paysFuture = _payRepository.allPersonPays(supplierUuid ?? '');
    final linkedCustomerFuture = _loadLinkedCustomerData(supplier);
    final prepared = await Future.wait<dynamic>([
      submitsFuture,
      paysFuture,
    ]);
    _selectedSupplier.value.submits = prepared[0] as List<SubmitDetail>;
    _selectedSupplier.value.pays = prepared[1] as List<Pay>;
    final repairedDetails = _fillMissingPurchasePrices(
      _selectedSupplier.value.submits,
    );
    if (repairedDetails.isNotEmpty) {
      await _submitRepository.insertSubmitDetails(repairedDetails);
    }

    // Reconciliation can wait until the profile is visible. It may be queued
    // behind the initial all-suppliers summary migration and must not block
    // opening the selected supplier account.
    if (supplierUuid != null && supplierUuid.isNotEmpty) {
      unawaited(_refreshSupplierSummaryInBackground(supplier, supplierUuid));
    }

    // The supplier's own statement does not need linked customer invoices.
    // Finish opening the supplier first and append linked rows in the
    // background when they are ready.
    unawaited(
      linkedCustomerFuture
          .then((_) {
            if (isClosed || _selectedSupplier.value.uuid != supplierUuid) {
              return;
            }
            update([supplierUuid ?? '', AppGetxId.payList]);
          })
          .catchError((Object error, StackTrace stack) {
            debugPrint('Linked customer invoices load failed: $error');
          }),
    );

    monthRemains.clear();
    _selectedSupplier.value.submits.forEach((element) {
      if (element.submit != null && element.syncStatus != SyncStatus.deleted) {
        var jalaliDate = _safeJalali(element.submit!.date);
        var jalai = Jalali(jalaliDate.year, jalaliDate.month);
        submits[jalai] ??= [];
        submits[jalai]!.add(element);
      }
    });
    _selectedSupplier.value.pays.forEach((element) {
      if (element.syncStatus != SyncStatus.deleted) {
        var jalaliDate = _safeJalali(element.date);
        var jalai = Jalali(jalaliDate.year, jalaliDate.month);
        submits[jalai] ??= [];
        submits[jalai]!.add(element);
      }
    });

    submits.value = Map.fromEntries(
      submits.entries.toList()
        ..sort((a, b) => a.key.toDateTime().compareTo(b.key.toDateTime())),
    );

    submits.forEach((key, list) {
      list.sort((a, b) {
        // فرض می‌کنیم هر مدل فیلدی به نام date داره از نوع Jalali
        final aDate = a is Pay
            ? (a).date
            : (a as SubmitDetail).submit?.date ?? DateTime.now();
        final bDate = b is Pay
            ? (b).date
            : (b as SubmitDetail).submit?.date ?? DateTime.now();
        return bDate.compareTo(aDate);
      });
    });

    int totalRemain = 0;
    submits.forEach((key, list) {
      int remain = 0;
      for (var value in list) {
        remain += value is Pay
            ? value.amount * (value.isReceive ? -1 : 1)
            : (((value as SubmitDetail).price * value.qty) *
                      (value.submit?.isTemp == true ? 0 : -1))
                  .toInt();
        if (value is SubmitDetail) {
          for (final r in value.returneds) {
            if (r.syncStatus == SyncStatus.deleted) continue;
            remain += (r.qty * r.price).toInt();
          }
        }
      }
      monthRemains[key] = remain + totalRemain;
      totalRemain += remain;
    });

    var sortedEntries = submits.entries.toList()
      ..sort((a, b) => b.key.toDateTime().compareTo(a.key.toDateTime()));

    submits.value = Map.fromEntries(sortedEntries);

    update([
      if (supplierUuid != null) supplierUuid,
      AppGetxId.payList,
      AppGetxId.suppliersList,
    ]);
  }

  Future<void> _refreshSupplierSummaryInBackground(
    Person supplier,
    String supplierUuid,
  ) async {
    try {
      // Repair only legacy discount rows whose direction conflicts with the
      // current supplier balance. New discounts already store their direction
      // correctly; rewriting every discount as PAY makes a positive supplier
      // balance double instead of settling to zero.
      final currentRemain = supplier.summary.remain;
      if (currentRemain != 0) {
        await _payRepository.correctSupplierDiscounts(
          supplierUuid,
          targetType: currentRemain < 0 ? Pay.pay : Pay.discount,
        );
      }
      await Get.find<SyncController>().calculateSummary(supplierUuid);
      final refreshedSupplier = await _personRepository.personProfile(
        supplierUuid,
      );
      if (refreshedSupplier == null ||
          isClosed ||
          !identical(_selectedSupplier.value, supplier)) {
        return;
      }

      final refreshedPays = await _payRepository.allPersonPays(supplierUuid);
      if (isClosed || !identical(_selectedSupplier.value, supplier)) return;

      _selectedSupplier.value.summary = refreshedSupplier.summary;
      _selectedSupplier.value.pays = refreshedPays;
      final supplierIndex = _allSuppliers.indexWhere(
        (item) => item.uuid == supplierUuid,
      );
      if (supplierIndex >= 0) {
        _allSuppliers[supplierIndex].summary = refreshedSupplier.summary;
        _sortSuppliers();
        _rebuildFilteredSuppliers();
      }
      update([supplierUuid, AppGetxId.payList, AppGetxId.suppliersList]);
    } catch (error) {
      debugPrint('Background supplier summary refresh failed: $error');
    }
  }

  Future<bool> updateWarehousePurchase(
    SubmitDetail detail, {
    required double quantity,
    required int price,
  }) async {
    if (quantity <= 0 || price < 0 || detail.uuid == null) return false;

    final previousQty = detail.qty;
    final previousPrice = detail.price;
    final previousWeight = detail.weight;
    final previousUpdatedAt = detail.updatedAt;
    final previousSyncStatus = detail.syncStatus;
    final previousWarePrice = detail.ware?.buyPrice;
    detail.qty = quantity;
    detail.price = price;
    detail.weight = quantity * (detail.ware?.unitWeight ?? 0);
    detail.updatedAt = DateTime.now();
    detail.syncStatus = SyncStatus.pending;
    try {
      if (detail.ware != null) {
        await Get.find<WareController>().updateWareBuyPrice(
          detail.ware!,
          price,
        );
      }
      await _submitRepository.insertSubmitDetails([detail]);
    } catch (error) {
      detail.qty = previousQty;
      detail.price = previousPrice;
      detail.weight = previousWeight;
      detail.updatedAt = previousUpdatedAt;
      detail.syncStatus = previousSyncStatus;
      if (detail.ware != null &&
          previousWarePrice != null &&
          detail.ware!.buyPrice != previousWarePrice) {
        try {
          await Get.find<WareController>().updateWareBuyPrice(
            detail.ware!,
            previousWarePrice,
          );
        } catch (_) {
          // Keep the original save error for the user-facing failure below.
        }
      }
      debugPrint('Warehouse purchase price update failed: $error');
      return false;
    }

    final supplierUuid = detail.supplierUuid;
    if (supplierUuid?.isNotEmpty == true) {
      await Get.find<SyncController>().calculateSummary(supplierUuid!);
    }
    await _refreshWarehouseViews();
    update([AppGetxId.payList]);
    return true;
  }

  Future<bool> deleteWarehousePurchase(SubmitDetail detail) async {
    if (detail.uuid == null) return false;

    detail.syncStatus = SyncStatus.deleted;
    detail.updatedAt = DateTime.now();
    await _submitRepository.insertSubmitDetails([detail]);
    _selectedSupplier.value.submits.removeWhere(
      (item) => item.uuid == detail.uuid,
    );
    for (final monthItems in submits.values) {
      monthItems.removeWhere(
        (item) => item is SubmitDetail && item.uuid == detail.uuid,
      );
    }
    submits.removeWhere((_, items) => items.isEmpty);

    final supplierUuid = detail.supplierUuid;
    if (supplierUuid?.isNotEmpty == true) {
      await Get.find<SyncController>().calculateSummary(supplierUuid!);
    }
    await _refreshWarehouseViews();
    update([AppGetxId.payList]);
    return true;
  }

  Future<void> _refreshWarehouseViews() async {
    if (!Get.isRegistered<WareHouseController>()) return;
    final warehouseController = Get.find<WareHouseController>();
    await warehouseController.refreshAfterWareEdit();
    await warehouseController.loadWarehouseInventory();
  }

  /// Loads only the data needed to append this supplier's rows to a combined
  /// customer statement. The full supplier profile flow also loads linked
  /// customer purchases, recalculates discounts, and refreshes the profile;
  /// none of those operations are needed when the customer report explicitly
  /// excludes linked-customer rows.
  Future<void> prepareStatementData(
    Person supplier, {
    bool includeLinkedCustomer = false,
  }) async {
    final uuid = supplier.uuid;
    if (uuid == null || uuid.isEmpty) return;

    // The supplier profile already loaded these rows in the normal opening
    // flow. Reuse them for statement generation instead of querying the same
    // large account again; linked-customer data is still loaded separately
    // when the combined statement needs it.
    final useSelectedSupplierCache =
        identical(_selectedSupplier.value, supplier) &&
        _supplierDetailsReady.value;
    final submitsFuture = useSelectedSupplierCache
        ? Future<List<SubmitDetail>>.value(supplier.submits)
        : _submitRepository.allSupplierSubmitDetails(uuid);
    final paysFuture = useSelectedSupplierCache
        ? Future<List<Pay>>.value(supplier.pays)
        : _payRepository.allPersonPays(uuid);
    final linkedCustomerFuture = includeLinkedCustomer
        ? _loadLinkedCustomerData(supplier)
        : null;
    final prepared = await Future.wait<dynamic>([submitsFuture, paysFuture]);

    supplier.submits = prepared[0] as List<SubmitDetail>;
    supplier.pays = prepared[1] as List<Pay>;
    final repairedDetails = _fillMissingPurchasePrices(supplier.submits);
    if (repairedDetails.isNotEmpty) {
      // The repaired prices are already applied to the in-memory rows used by
      // the statement. Persist them in the background instead of delaying the
      // report preparation on a local write.
      unawaited(_submitRepository.insertSubmitDetails(repairedDetails));
    }
    if (linkedCustomerFuture != null) await linkedCustomerFuture;
  }

  String _normalizePhone(String? value) {
    final normalizedDigits = (value ?? '')
        .replaceAll('۰', '0')
        .replaceAll('۱', '1')
        .replaceAll('۲', '2')
        .replaceAll('۳', '3')
        .replaceAll('۴', '4')
        .replaceAll('۵', '5')
        .replaceAll('۶', '6')
        .replaceAll('۷', '7')
        .replaceAll('۸', '8')
        .replaceAll('۹', '9')
        .replaceAll('٠', '0')
        .replaceAll('١', '1')
        .replaceAll('٢', '2')
        .replaceAll('٣', '3')
        .replaceAll('٤', '4')
        .replaceAll('٥', '5')
        .replaceAll('٦', '6')
        .replaceAll('٧', '7')
        .replaceAll('٨', '8')
        .replaceAll('٩', '9');
    var digits = normalizedDigits.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('98') && digits.length >= 12) {
      digits = '0${digits.substring(2)}';
    }
    return digits;
  }

  Future<void> _loadLinkedCustomerPurchases(Person supplier) async {
    final loadRevision = ++_linkedCustomerLoadRevision;
    bool isCurrentLoad() =>
        !isClosed &&
        loadRevision == _linkedCustomerLoadRevision &&
        _selectedSupplier.value.uuid == supplier.uuid;

    linkedCustomerPurchases.clear();
    linkedCustomerReturns.clear();
    linkedCustomer = null;
    final supplierPhone = _normalizePhone(supplier.phone);
    if (supplierPhone.isEmpty) return;

    final indexedCustomer = _customersByPhone[supplierPhone];
    late final List<Person> matchingCustomers;
    if (indexedCustomer != null) {
      matchingCustomers = [indexedCustomer];
    } else if (_ambiguousCustomerPhones.contains(supplierPhone)) {
      matchingCustomers = const <Person>[];
    } else if (_customerPhoneKeys.isNotEmpty &&
        !_customerPhoneKeys.contains(supplierPhone)) {
      // The customer phone index is already loaded and confirms that this
      // supplier has no linked customer. Avoid a full customer-table read.
      matchingCustomers = const <Person>[];
    } else {
      // Keep the fallback for calls made before the supplier/customer index is
      // initialized.
      final customers = await _personRepository.getAllPeopleByRole(
        PersonRole.customer,
        includePhones: false,
        includeAddresses: false,
        includeLatestAddresses: false,
      );
      matchingCustomers = customers.where((customer) {
        return _normalizePhone(customer.phone) == supplierPhone;
      }).toList();
    }
    if (matchingCustomers.isEmpty) return;
    if (matchingCustomers.length > 1) {
      _customersByPhone.remove(supplierPhone);
      _ambiguousCustomerPhones.add(supplierPhone);
      return; // A shared phone alone cannot identify the correct account.
    }
    if (matchingCustomers.isNotEmpty) {
      final matchedCustomer = matchingCustomers.first;
      if (_independentAccountPairs.contains(
        _accountPairKey(supplier, matchedCustomer),
      )) {
        return;
      }
      final customerUuid = matchedCustomer.uuid;
      linkedCustomer = customerUuid == null || customerUuid.isEmpty
          ? matchedCustomer
          : await _personRepository.personProfile(customerUuid) ??
                matchedCustomer;
      if (!isCurrentLoad()) return;
      if (customerUuid != null && customerUuid.isNotEmpty) {
        final customerPays = await _payRepository.allPersonPays(customerUuid);
        if (!isCurrentLoad()) return;
        linkedCustomer!.pays = customerPays;
      }
      // خلاصه‌ی تازه‌ی مشتری باید در کش فهرست هم قرار بگیرد تا کارت فهرست
      // با کارت پروفایل همان مانده‌ی ترکیبی را نمایش دهد.
      _customersByPhone[supplierPhone] = linkedCustomer!;
    }
    final allReturns = await _submitRepository.allReturneds();
    if (!isCurrentLoad()) return;
    for (final customer in matchingCustomers) {
      final uuid = customer.uuid;
      if (uuid == null || uuid.isEmpty) continue;
      final invoices = await _invoiceRepository.allCustomerInvoices(uuid);
      if (!isCurrentLoad()) return;
      for (final invoice in invoices) {
        if (invoice.isTemp || invoice.syncStatus == SyncStatus.deleted) {
          continue;
        }
        for (final detail in invoice.details) {
          if (detail.syncStatus != SyncStatus.deleted && detail.qty > 0) {
            linkedCustomerPurchases.add((invoice: invoice, detail: detail));

            // مرجوعی‌هایی که از فاکتور مشتری مستقیماً به تأمین‌کننده برگشته‌اند
            // ممکن است submitDetailsUuid نداشته باشند؛ آن‌ها باید در حساب
            // تأمین‌کننده‌ای که با شماره مشترک شناسایی شده هم دیده شوند.
            for (final returned in allReturns.where(
              (returned) =>
                  returned.syncStatus != SyncStatus.deleted &&
                  returned.type == 0 &&
                  returned.customerUuid == customer.uuid &&
                  returned.invoiceUuid == invoice.uuid &&
                  returned.wareUuid == detail.wareUuid &&
                  returned.colorUuid == detail.colorUuid &&
                  (returned.supplierUuid == null ||
                      returned.supplierUuid == supplier.uuid) &&
                  returned.submitDetailsUuid == null,
            )) {
              linkedCustomerReturns.add((
                invoice: invoice,
                detail: detail,
                returned: returned,
              ));
            }
          }
        }
      }
    }
  }

  Future<void> _loadLinkedCustomerData(Person supplier) {
    final uuid = supplier.uuid;
    if (uuid == null || uuid.isEmpty) return Future<void>.value();
    final cached = _linkedCustomerLoadFuture;
    if (cached != null && _linkedCustomerLoadUuid == uuid) return cached;

    final future = _loadLinkedCustomerPurchases(supplier);
    _linkedCustomerLoadUuid = uuid;
    _linkedCustomerLoadFuture = future;
    unawaited(
      future.catchError((Object error, StackTrace stack) {
        if (identical(_linkedCustomerLoadFuture, future)) {
          _linkedCustomerLoadFuture = null;
          _linkedCustomerLoadUuid = null;
        }
      }),
    );
    return future;
  }

  Future<void> updateLinkedCustomerPurchase(
    InvoiceDetail detail,
    double qty,
    int price,
  ) async {
    detail.qty = qty;
    detail.price = price;
    detail.syncStatus = SyncStatus.pending;
    await _invoiceRepository.insertInvoiceDetails([detail]);
    linkedCustomerPurchases.refresh();
  }

  List<SubmitDetail> _fillMissingPurchasePrices(List<SubmitDetail> details) {
    final repaired = <SubmitDetail>[];
    for (final detail in details) {
      if (detail.price > 0 ||
          detail.syncStatus == SyncStatus.deleted ||
          detail.submit?.syncStatus == SyncStatus.deleted) {
        continue;
      }
      final itemPrice = detail.ware?.buyPrice ?? 0;
      if (itemPrice <= 0) continue;

      detail.price = itemPrice;
      detail.syncStatus = SyncStatus.pending;
      repaired.add(detail);
    }
    return repaired;
  }

  List<Report> createSupplierStatement(
    Person supplier, {
    Jalali? fromDate,
    bool includeLinkedCustomer = true,
    bool fullHistory = false,
  }) {
    final details = supplier.submits
        .where(
          (detail) =>
              detail.syncStatus != SyncStatus.deleted &&
              detail.submit?.syncStatus != SyncStatus.deleted &&
              detail.submit?.isTemp == false &&
              detail.wareHouseType >= 0,
        )
        .toList();
    final pays = supplier.pays
        .where(
          (pay) =>
              pay.syncStatus != SyncStatus.deleted &&
              (pay.voidPay ||
                  pay.cheque?.status == Cheque.returned ||
                  pay.cheque?.status == Cheque.emptyAccount),
        )
        .toList();
    final report = <Report>[];

    for (final detail in details) {
      final submit = detail.submit!;
      final orderKey =
          'purchase:${submit.uuid ?? '${submit.date.millisecondsSinceEpoch}:${submit.invoice?.id ?? ''}'}';
      final itemName =
          detail.ware?.nameWithCategoryWithColor(detail.color) ?? '';
      report.add(
        Report(
          date: submit.date,
          number: submit.invoice?.id?.toString() ?? '',
          subject: itemName,
          qty: detail.qty,
          unitPrice: detail.price,
          groupKey: orderKey,
          credit: detail.totalPrice,
        ),
      );
      for (final returned in detail.returneds) {
        if (returned.syncStatus == SyncStatus.deleted) {
          continue;
        }
        report.add(
          Report(
            date: returned.date,
            number: '',
            subject:
                'مرجوعی $itemName${returned.desc?.isNotEmpty == true ? ' - ${returned.desc}' : ''}',
            qty: returned.qty,
            unitPrice: returned.price,
            groupKey: orderKey,
            debt: (returned.qty * returned.price).toInt(),
            isReturn: true,
          ),
        );
      }
    }

    // حساب مشتری و تأمین‌کننده‌ای که شماره مشترک دارند، در گزارش یک حساب
    // واحد هستند. خرید/مرجوعی مشتری با جهت حساب مشتری وارد می‌شود تا مانده
    // نهایی دقیقاً برابر جمع مانده‌ی دو پروفایل باشد.
    if (includeLinkedCustomer) {
      for (final entry in linkedCustomerPurchases) {
        if (!entry.invoice.voidInvoice ||
            entry.detail.syncStatus == SyncStatus.deleted)
          continue;
        final date = entry.invoice.date;
        final orderKey =
            'customer:${entry.invoice.uuid ?? '${date.millisecondsSinceEpoch}:${entry.invoice.id ?? ''}'}';
        final itemName =
            entry.detail.ware?.nameWithCategoryWithColor(entry.detail.color) ??
            'کالا';
        report.add(
          Report(
            date: date,
            number: entry.invoice.id?.toString() ?? '',
            subject: 'خرید مشتری - $itemName',
            qty: entry.detail.qty,
            unitPrice: entry.detail.price,
            groupKey: orderKey,
            debt: entry.detail.totalPrice,
          ),
        );
      }

      final linkedInvoiceKeys = <String>{};
      for (final entry in linkedCustomerPurchases) {
        if (!entry.invoice.voidInvoice ||
            entry.detail.syncStatus == SyncStatus.deleted)
          continue;
        final invoiceKey =
            entry.invoice.uuid ??
            '${entry.invoice.date.millisecondsSinceEpoch}:${entry.invoice.id ?? ''}';
        if (!linkedInvoiceKeys.add(invoiceKey) || entry.invoice.discount == 0) {
          continue;
        }
        report.add(
          Report(
            date: entry.invoice.date,
            number: entry.invoice.id?.toString() ?? '',
            subject: AppStrings.discount,
            groupKey: 'customer:$invoiceKey',
            credit: entry.invoice.discount.toInt(),
          ),
        );
      }

      for (final entry in linkedCustomerReturns) {
        if (!entry.invoice.voidInvoice ||
            entry.detail.syncStatus == SyncStatus.deleted ||
            entry.returned.syncStatus == SyncStatus.deleted)
          continue;
        final date = entry.returned.date;
        final orderKey =
            'customer:${entry.invoice.uuid ?? '${date.millisecondsSinceEpoch}:${entry.invoice.id ?? ''}'}';
        final itemName =
            entry.detail.ware?.nameWithCategoryWithColor(entry.detail.color) ??
            'کالا';
        report.add(
          Report(
            date: date,
            number: entry.invoice.id?.toString() ?? '',
            subject:
                'مرجوعی مشتری - $itemName${entry.returned.desc?.isNotEmpty == true ? ' - ${entry.returned.desc}' : ''}',
            qty: entry.returned.qty,
            unitPrice: entry.detail.price,
            groupKey: orderKey,
            credit: (entry.returned.qty * entry.detail.price).toInt(),
            isReturn: true,
          ),
        );
      }

      for (final pay in linkedCustomer?.pays ?? <Pay>[]) {
        if (pay.syncStatus == SyncStatus.deleted) continue;
        final returnedCheque =
            pay.cheque?.status == Cheque.returned ||
            pay.cheque?.status == Cheque.emptyAccount;
        if (!pay.voidPay && !returnedCheque) continue;
        final credit = pay.isDiscount ? pay.type != Pay.pay : pay.isReceive;
        final key =
            'customer-pay:${pay.uuid ?? '${pay.date.millisecondsSinceEpoch}:${pay.amount}'}';
        report.add(
          Report(
            date: pay.date,
            number: '',
            subject: pay.isDiscount
                ? AppStrings.discount
                : 'مشتری - ${pay.payMethod}',
            groupKey: key,
            credit: credit ? pay.amount : 0,
            debt: credit ? 0 : pay.amount,
          ),
        );
        if (returnedCheque && !pay.isDiscount) {
          report.add(
            Report(
              date: pay.date,
              number: '',
              subject: 'عودت چک مشتری - ${pay.payMethod}',
              groupKey: key,
              credit: credit ? 0 : pay.amount,
              debt: credit ? pay.amount : 0,
            ),
          );
        }
      }
    }

    for (final pay in pays) {
      final returnedCheque =
          pay.cheque?.status == Cheque.returned ||
          pay.cheque?.status == Cheque.emptyAccount;
      final receive = pay.isDiscount ? pay.type != Pay.pay : pay.isReceive;
      final payKey =
          'pay:${pay.uuid ?? '${pay.date.millisecondsSinceEpoch}:${pay.amount}:${pay.payMethod}'}';
      report.add(
        Report(
          date: pay.date,
          number: '',
          subject: pay.isDiscount
              ? AppStrings.discount
              : '${receive ? AppStrings.receive : AppStrings.pay} - ${pay.payMethod}',
          groupKey: payKey,
          debt: !receive ? pay.amount : 0,
          credit: receive ? pay.amount : 0,
        ),
      );
      if (returnedCheque && !pay.isDiscount) {
        report.add(
          Report(
            date: pay.date,
            number: '',
            subject: 'عودت چک - ${pay.payMethod}',
            groupKey: payKey,
            debt: receive ? pay.amount : 0,
            credit: receive ? 0 : pay.amount,
          ),
        );
      }
    }

    report.sort((a, b) {
      return a.date.compareTo(b.date);
    });

    var openingBalanceBeforeFromDate = 0;
    if (fromDate != null) {
      final groupDates = <String, DateTime>{};
      final groupBalances = <String, int>{};
      for (final item in report) {
        final key = item.groupKey;
        final previous = groupDates[key];
        if (previous == null || item.date.isBefore(previous)) {
          groupDates[key] = item.date;
        }
        groupBalances[key] =
            (groupBalances[key] ?? 0) + item.credit - item.debt;
      }
      final start = Jalali(
        fromDate.year,
        fromDate.month,
        fromDate.day,
      ).toDateTime();
      for (final entry in groupDates.entries) {
        final groupJalali = _safeJalali(entry.value);
        final groupDay = Jalali(
          groupJalali.year,
          groupJalali.month,
          groupJalali.day,
        ).toDateTime();
        if (groupDay.isBefore(start)) {
          openingBalanceBeforeFromDate += groupBalances[entry.key] ?? 0;
        }
      }
      report.removeWhere((item) {
        final groupDate = groupDates[item.groupKey] ?? item.date;
        final itemJalali = _safeJalali(groupDate);
        final itemDay = Jalali(
          itemJalali.year,
          itemJalali.month,
          itemJalali.day,
        ).toDateTime();
        return itemDay.isBefore(start);
      });
    }

    if (report.isEmpty) return <Report>[];

    // مسیر تاریخ‌دار عمداً از منطق صورتحساب عادی جداست. در این حالت نباید
    // انتخاب بر اساس مانده حساب، پرداخت آخر یا محدودیت گروه‌های عادی دوباره
    // گزارش را کوچک کند یا باعث خطای ساخت شود.
    if (fromDate != null) {
      final selected = List<Report>.from(report)
        ..sort((a, b) => a.date.compareTo(b.date));
      final openingDate = selected.first.date.subtract(
        const Duration(microseconds: 1),
      );
      final opening = Report(
        date: openingDate,
        number: '',
        subject: 'مانده از قبل',
        groupKey: 'opening-balance',
        debt: openingBalanceBeforeFromDate < 0
            ? -openingBalanceBeforeFromDate
            : 0,
        credit: openingBalanceBeforeFromDate > 0
            ? openingBalanceBeforeFromDate
            : 0,
      );
      return [opening, ...selected];
    }

    if (fullHistory) return report;

    // صورتحساب فقط به اندازه مانده حساب ساخته می‌شود، اما سفارش‌ها قابل
    // نصف‌شدن نیستند؛ اگر بخشی از یک سفارش لازم باشد، کل سفارش و همه اقلامش
    // در گزارش باقی می‌ماند.
    final accountBalance = report.fold<int>(
      0,
      (balance, item) => balance + item.debt - item.credit,
    );
    if (report.isEmpty) return <Report>[];

    final grouped = <String, List<Report>>{};
    for (var index = 0; index < report.length; index++) {
      final item = report[index];
      final key = item.groupKey.isEmpty ? 'row:$index' : item.groupKey;
      grouped.putIfAbsent(key, () => <Report>[]).add(item);
    }

    final groups = grouped.entries.toList()
      ..sort((left, right) {
        final leftDate = left.value
            .map((item) => item.date)
            .reduce((a, b) => a.isAfter(b) ? a : b);
        final rightDate = right.value
            .map((item) => item.date)
            .reduce((a, b) => a.isAfter(b) ? a : b);
        return rightDate.compareTo(leftDate);
      });

    var selectedBalance = 0;
    final selectedKeys = <String>{};

    // همیشه یک پرداخت خروجی ما در ابتدای صورتحساب دیده شود تا پرداختی که
    // مبنای تسویه با تامین‌کننده بوده از گزارش حذف نشود.
    final openingPayment = groups.firstWhereOrNull(
      (group) =>
          group.key.startsWith('pay:') &&
          group.value.any((item) => item.debt > 0),
    );
    if (openingPayment != null) {
      selectedKeys.add(openingPayment.key);
      selectedBalance = openingPayment.value.fold<int>(
        0,
        (balance, item) => balance + item.debt - item.credit,
      );
    }

    List<Report> addOpeningBalance(List<Report> selected) {
      if (selected.isEmpty) return selected;
      selected.sort((a, b) => a.date.compareTo(b.date));
      final allInDateOrder = List<Report>.from(report)
        ..sort((a, b) => a.date.compareTo(b.date));
      final firstSelectedIndex = allInDateOrder.indexWhere(
        (item) => selectedKeys.contains(item.groupKey),
      );
      final priorReports = firstSelectedIndex <= 0
          ? const <Report>[]
          : allInDateOrder.take(firstSelectedIndex);
      final openingBalance =
          openingBalanceBeforeFromDate +
          priorReports.fold<int>(
            0,
            (balance, item) => balance + item.credit - item.debt,
          );
      final openingDate = selected.first.date.subtract(
        const Duration(microseconds: 1),
      );
      final opening = Report(
        date: openingDate,
        number: '',
        subject: 'مانده از قبل',
        groupKey: 'opening-balance',
        debt: openingBalance < 0 ? -openingBalance : 0,
        credit: openingBalance > 0 ? openingBalance : 0,
      );
      return [opening, ...selected];
    }

    // وقتی کاربر تاریخ دستی تعیین کرده، کل بازه از همان تاریخ تا امروز
    // باید دیده شود؛ محدود کردن دوباره به چند گروه آخر باعث می‌شد مثلاً با
    // انتخاب فروردین، اولین ماه نمایش‌داده‌شده شهریور باشد.
    if (accountBalance == 0) {
      return addOpeningBalance(
        report.where((item) => selectedKeys.contains(item.groupKey)).toList(),
      );
    }

    for (final group in groups) {
      if (selectedKeys.contains(group.key)) continue;
      selectedKeys.add(group.key);
      selectedBalance += group.value.fold<int>(
        0,
        (balance, item) => balance + item.debt - item.credit,
      );
      final covered = accountBalance > 0
          ? selectedBalance >= accountBalance
          : selectedBalance <= accountBalance;
      if (covered) break;
    }

    final selected = report
        .where((item) => selectedKeys.contains(item.groupKey))
        .toList();
    return addOpeningBalance(selected);
  }

  reloadSupplier() {
    selectSupplier(selectedSupplier);
  }

  Future<void> refreshSupplierAfterSubmit(String supplierUuid) async {
    await loadSuppliers(force: true);
    if (_selectedSupplier.value.uuid != supplierUuid) return;

    for (final supplier in _allSuppliers) {
      if (supplier.uuid == supplierUuid) {
        await selectSupplier(supplier);
        break;
      }
    }
  }

  void changeSelectMode(bool value) {
    _selectMode = value;
    if (!value && _customerPreviousSupplierUuids.isNotEmpty) {
      _customerPreviousSupplierUuids = {};
      _sortSuppliers();
      _rebuildFilteredSuppliers();
      update([AppGetxId.suppliersList]);
    }
  }

  setSuppliersScrollOffset(double offset) {
    suppliersScrollOffset = offset;
  }
}

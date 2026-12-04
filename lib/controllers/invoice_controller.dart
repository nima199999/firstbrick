import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/person_controller.dart';
import 'package:khesht/controllers/report_controller.dart';
import 'package:khesht/controllers/sync_controller.dart';
import 'package:khesht/controllers/supplier_controller.dart';
import 'package:khesht/controllers/ware_controller.dart';
import 'package:khesht/controllers/ware_house_controller.dart';
import 'package:khesht/models/address_model.dart';
import 'package:khesht/models/color_model.dart';
import 'package:khesht/models/factory_model.dart';
import 'package:khesht/models/invoice_detail_model.dart';
import 'package:khesht/models/invoice_model.dart';
import 'package:khesht/models/message_model.dart';
import 'package:khesht/models/person_model.dart';
import 'package:khesht/models/returned_model.dart';
import 'package:khesht/models/submit_detail_model.dart';
import 'package:khesht/models/submit_model.dart';
import 'package:khesht/models/ware_house_model.dart';
import 'package:khesht/models/ware_model.dart';
import 'package:khesht/repositories/submit_repository.dart';
import 'package:khesht/services/sms_message_generator.dart';
import 'package:khesht/utils/getx_id.dart';
import 'package:khesht/utils/jalali_date.dart';
import 'package:khesht/services/sms_helper.dart';
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:khesht/utils/invoice_purchase_cost.dart';
import 'package:khesht/utils/theme.dart';
import 'package:khesht/utils/supplier_contact.dart';

import '../repositories/invoice_repository.dart';

class WarehouseAlternative {
  final Ware ware;
  final Color? color;
  final double availableQty;
  final double score;
  final List<WarehouseStockAvailability> warehouseStocks;

  const WarehouseAlternative({
    required this.ware,
    required this.color,
    required this.availableQty,
    required this.score,
    required this.warehouseStocks,
  });
}

class WarehouseStockAvailability {
  final String warehouseName;
  final double availableQty;

  const WarehouseStockAvailability({
    required this.warehouseName,
    required this.availableQty,
  });
}

class InvoiceController extends GetxController {
  final InvoiceRepository _invoiceRepository;
  final SubmitRepository _submitRepository;
  Person selectedCustomer = Person();
  Person selectedSupplier = Person();
  WareHouse selectedWareHouse = WareHouse();
  Invoice selectedInvoice = Invoice();
  Invoice exInvoice = Invoice();
  InvoiceDetail selectedInvoiceDetail = InvoiceDetail();
  Submit selectedSubmit = Submit();
  RxInt selectedInvoiceCount = 0.obs;
  Ware selectedWare = Ware();
  RxString selectedUnit = "".obs;
  Rx<Color> selectedColor = Color().obs;
  RxString qtyHint = "".obs;
  RxString wareDialogError = "".obs;
  RxDouble submitOverFlow = 0.0.obs;

  //مبلغ و تعداد برای ارسال بار در دیالوگ انتخاب تعداد برای ارسال بار
  //بصورت موقت در این متغیر ذخیره می شود و در هنگام بستن دیالوگ
  //در متغیر اصلی ذخیره می شود
  double tempQty = 0;
  int tempPrice = 0;
  final List<SubmitDetail> _warehouseMovementDrafts = [];
  final Map<SubmitDetail, String> _movementInvoiceDetailUuids = {};
  final Map<String, double> _warehouseAvailabilityCache = {};
  final Map<String, List<WarehouseAlternative>> _warehouseAlternativesCache =
      {};
  final Map<String, double> _pendingWarehouseQtyCache = {};
  final Map<String, Future<List<Invoice>>> _customerInvoicesInFlight = {};
  final Map<String, Future<void>> _invoiceDetailsInFlight = {};
  final Map<String, Future<void>> _invoiceSubmitsInFlight = {};
  final Set<String> _customerInvoicesLoaded = {};
  final Set<String> _returnOperationsInFlight = {};
  int _warehouseSelectionRevision = 0;
  Future<int>? _newInvoiceIdReservation;
  bool _isSavingInvoice = false;
  bool lastSavedInvoiceAmountChanged = false;
  bool lastSavedInvoiceWasCreated = false;
  bool get isSavingInvoice => _isSavingInvoice;

  void invalidateWarehouseSelectionCache() {
    _warehouseSelectionRevision++;
    _warehouseAvailabilityCache.clear();
    _warehouseAlternativesCache.clear();
    _pendingWarehouseQtyCache.clear();
  }

  InvoiceController(this._invoiceRepository, this._submitRepository);

  bool get allInvoicesIsSelected =>
      !selectedCustomer.invoices.any((element) => !element.selected);

  List<InvoiceDetail> get details => selectedInvoice.details
      .where(
        (element) =>
            element.syncStatus != SyncStatus.deleted &&
            element.syncStatus != SyncStatus.deletedSynced,
      )
      .toList();

  bool get canSupplyInvoice {
    if (selectedInvoice.isTemp) return false;
    return selectedInvoice.details.any(
      (detail) =>
          detail.syncStatus != SyncStatus.deleted &&
          detail.qty - _submittedQtyForSupply(detail) > 0.000001,
    );
  }

  double _submittedQtyForSupply(InvoiceDetail detail) {
    final confirmedQty = selectedInvoice.deliveredQtyFor(detail);
    final pendingQty = selectedInvoice.submits
        .where(
          (submit) =>
              submit.isTemp &&
              submit.syncStatus != SyncStatus.deleted &&
              submit.syncStatus != SyncStatus.deletedSynced,
        )
        .expand((submit) => submit.details)
        .where(
          (submitDetail) =>
              submitDetail.syncStatus != SyncStatus.deleted &&
              submitDetail.syncStatus != SyncStatus.deletedSynced &&
              submitDetail.qty > 0 &&
              submitDetail.matchesInvoiceLine(
                detail.uuid,
                detail.wareUuid,
                detail.colorUuid,
              ),
        )
        .fold<double>(0, (total, submitDetail) => total + submitDetail.qty);

    return math.min(detail.qty, confirmedQty + pendingQty).toDouble();
  }

  /// Returns whether this exact invoice line has an active delivery or an
  /// unsaved supply draft. The UI must not use a stale display total here,
  /// especially for legacy supplies that were saved without a line UUID.
  bool hasRegisteredSupplyFor(InvoiceDetail detail) {
    final persistedQty = selectedInvoice.deliveredQtyFor(detail);
    final pendingQty = selectedInvoice.submits
        .where(
          (submit) =>
              submit.isTemp &&
              submit.syncStatus != SyncStatus.deleted &&
              submit.syncStatus != SyncStatus.deletedSynced,
        )
        .expand((submit) => submit.details)
        .where(
          (submitDetail) =>
              submitDetail.syncStatus != SyncStatus.deleted &&
              submitDetail.syncStatus != SyncStatus.deletedSynced &&
              submitDetail.qty > 0 &&
              submitDetail.matchesInvoiceLine(
                detail.uuid,
                detail.wareUuid,
                detail.colorUuid,
              ),
        )
        .fold<double>(0, (total, submitDetail) => total + submitDetail.qty);
    final draftQty = detail.submits
        .where(
          (submitDetail) =>
              submitDetail.submitUuid == null &&
              submitDetail.syncStatus != SyncStatus.deleted &&
              submitDetail.syncStatus != SyncStatus.deletedSynced &&
              submitDetail.qty > 0,
        )
        .fold<double>(0, (total, submitDetail) => total + submitDetail.qty);
    return persistedQty > 0.000001 ||
        pendingQty > 0.000001 ||
        draftQty > 0.000001;
  }

  List<Submit> get submits => selectedInvoice.submits
      .where((element) => element.syncStatus != SyncStatus.deleted)
      .toList();

  Person? get invoiceDriver {
    for (final submit in submits.reversed) {
      if (submit.driver != null) return submit.driver;
    }
    return null;
  }

  Future<List<Person>> previousDriversForCustomer() async {
    final invoices = <Invoice>[
      ...selectedCustomer.invoices,
      if (!selectedCustomer.invoices.any(
        (invoice) => invoice.uuid == selectedInvoice.uuid,
      ))
        selectedInvoice,
    ];
    final driverByUuid = <String, ({Person driver, DateTime date})>{};
    for (final invoice in invoices) {
      final invoiceSubmits = invoice.uuid == selectedInvoice.uuid
          ? submits
          : await _submitRepository.invoiceSubmits(invoice.uuid ?? '');
      for (final submit in invoiceSubmits) {
        final driver = submit.driver;
        final uuid = driver?.uuid;
        if (!submit.isTemp && driver != null && uuid != null) {
          final existing = driverByUuid[uuid];
          if (existing == null || submit.date.isAfter(existing.date)) {
            driverByUuid[uuid] = (driver: driver, date: submit.date);
          }
        }
      }
    }
    final result = driverByUuid.values.toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return result.map((entry) => entry.driver).toList();
  }

  Future<Set<String>> previousSupplierUuidsForCustomer() async {
    final invoices = <Invoice>[
      ...selectedCustomer.invoices,
      if (!selectedCustomer.invoices.any(
        (invoice) => invoice.uuid == selectedInvoice.uuid,
      ))
        selectedInvoice,
    ];
    final supplierDates = <String, DateTime>{};

    for (final invoice in invoices) {
      final invoiceSubmits = invoice.uuid == selectedInvoice.uuid
          ? submits
          : invoice.submits.isNotEmpty
          ? invoice.submits
          : await _submitRepository.invoiceSubmits(invoice.uuid ?? '');
      for (final submit in invoiceSubmits) {
        if (submit.isTemp ||
            submit.syncStatus == SyncStatus.deleted ||
            submit.syncStatus == SyncStatus.deletedSynced) {
          continue;
        }
        for (final detail in submit.details) {
          final supplierUuid = detail.supplierUuid?.trim();
          if (supplierUuid == null ||
              supplierUuid.isEmpty ||
              detail.syncStatus == SyncStatus.deleted ||
              detail.syncStatus == SyncStatus.deletedSynced ||
              detail.wareHouseUuid != null ||
              detail.wareHouseType < 0) {
            continue;
          }
          final previousDate = supplierDates[supplierUuid];
          if (previousDate == null || submit.date.isAfter(previousDate)) {
            supplierDates[supplierUuid] = submit.date;
          }
        }
      }
    }

    return supplierDates.keys.toSet();
  }

  Future<void> assignDriverToInvoice(Person driver, {int? fare}) async {
    final invoiceSubmits = submits
        .where((submit) => submit.driver == null)
        .toList();
    if (invoiceSubmits.isEmpty) return;
    for (final submit in invoiceSubmits) {
      submit.driver = driver;
      if (fare != null) submit.fare = fare;
      submit.driverUuid = driver.uuid;
      submit.isByCustomer = false;
      submit.syncStatus = SyncStatus.pending;
    }
    await _submitRepository.insertSubmits(invoiceSubmits);
    await goToInvoice(selectedInvoice);
    update([AppGetxId.invoiceDriverSupplyPanel]);
  }

  List<WareHouse> _warehousesForCurrentSupply(WareHouseController controller) {
    final selectedUuid = selectedWareHouse.uuid;
    if (selectedUuid == null) return const [];
    return controller.warehouseInventory
        .where((warehouse) => warehouse.uuid == selectedUuid)
        .toList();
  }

  List<InvoiceDetail> needSubmitDetails() {
    List<InvoiceDetail> result = [];
    if (selectedWareHouse.uuid != null) {
      result.addAll(
        selectedInvoice.details.where((detail) {
          final hasPendingWarehouseSelection = detail.submits.any(
            (submit) => submit.submitUuid == null && submit.wareHouseType < 0,
          );
          // در صفحه انتخاب از انبار، همه ردیف‌های باقی‌مانده فاکتور باید
          // دیده شوند؛ حتی اگر برای یک ردیف هنوز موجودی یا جایگزین پیدا
          // نشده باشد تا کاربر بتواند همان کارت را بررسی و ویرایش کند.
          // `totalSubmit` is line-local and cannot distinguish old supply
          // rows that were saved without invoice_detail_uuid when an invoice
          // has duplicate product/color lines. Use the same deterministic
          // allocation as the invoice summary so a delivered 20-unit line is
          // not shown again during warehouse supply.
          return detail.qty - _submittedQtyForSupply(detail) > 0.000001 ||
              hasPendingWarehouseSelection;
        }),
      );
    } else {
      result.addAll(
        selectedInvoice.details.where(
          (detail) =>
              detail.qty - _submittedQtyForSupply(detail) > 0.000001,
        ),
      );
    }

    return result;
  }

  double availableWarehouseQtyForSubmit(InvoiceDetail detail) {
    final cacheKey = _warehouseDetailCacheKey(detail);
    final cached = _warehouseAvailabilityCache[cacheKey];
    if (cached != null) return cached;
    final warehouseController = Get.find<WareHouseController>();
    final remainingInvoiceQty = math.max(
      0.0,
      detail.qty - _submittedQtyForSupply(detail),
    );
    var totalAvailable = 0.0;
    for (final warehouse in _warehousesForCurrentSupply(warehouseController)) {
      for (final stock in warehouse.stocks) {
        if (!warehouseController.isWarehouseStockVisible(stock)) continue;
        if (!_sameWarehouseItem(
          stock.ware,
          detail.ware,
          firstColor: stock.color,
          secondColor: detail.color,
        )) {
          continue;
        }
        totalAvailable += math.max(
          0.0,
          stock.qty -
              _pendingWarehouseQtyForWare(
                warehouse.uuid,
                detail.ware,
                detail.color,
              ),
        );
      }
    }
    final result = math.min(remainingInvoiceQty, totalAvailable).toDouble();
    _warehouseAvailabilityCache[cacheKey] = result;
    return result;
  }

  double maxWarehouseQtyForSubmit(InvoiceDetail detail) {
    return math.max(
      0.0,
      detail.qty - _submittedQtyForSupply(detail),
    ).toDouble();
  }

  double warehouseInventoryQtyForProduct(Ware? ware, {Color? color}) {
    final warehouseController = Get.find<WareHouseController>();
    var total = 0.0;
    for (final warehouse in _warehousesForCurrentSupply(warehouseController)) {
      for (final stock in warehouse.stocks) {
        if (!warehouseController.isWarehouseStockVisible(stock)) continue;
        if (_sameWarehouseItem(
          stock.ware,
          ware,
          firstColor: stock.color,
          secondColor: color,
        )) {
          total += math.max(0.0, stock.qty);
        }
      }
    }
    return total;
  }

  double brickWarehouseQtyForProduct(Ware? ware, {Color? color}) {
    final warehouseController = Get.find<WareHouseController>();
    var total = 0.0;
    for (final warehouse in warehouseController.warehouseInventory) {
      if (!WareHouseController.isActiveWarehouse(warehouse)) continue;
      for (final stock in warehouse.stocks) {
        if (!warehouseController.isWarehouseStockVisible(stock)) continue;
        if (_sameWarehouseItem(
          stock.ware,
          ware,
          firstColor: stock.color,
          secondColor: color,
        )) {
          total += math.max(0.0, stock.qty);
        }
      }
    }
    return total;
  }

  List<WarehouseAlternative> warehouseAlternativesForInvoiceDetail(
    InvoiceDetail detail, {
    int limit = 3,
  }) {
    final cacheKey = '${_warehouseDetailCacheKey(detail)}|$limit';
    final cached = _warehouseAlternativesCache[cacheKey];
    if (cached != null) return cached;
    if (detail.qty <= _submittedQtyForSupply(detail) ||
        availableWarehouseQtyForSubmit(detail) > 0) {
      return [];
    }
    final warehouseController = Get.find<WareHouseController>();
    final candidates =
        <
          String,
          ({
            Ware ware,
            Color? color,
            double qty,
            Map<String, WarehouseStockAvailability> warehouseStocks,
          })
        >{};
    for (final warehouse in _warehousesForCurrentSupply(warehouseController)) {
      for (final stock in warehouse.stocks) {
        final ware = stock.ware;
        if (!warehouseController.isWarehouseStockVisible(stock) ||
            ware == null ||
            ware.uuid == null ||
            stock.qty <= 0) {
          continue;
        }
        if (_sameWarehouseItem(
          ware,
          detail.ware,
          firstColor: stock.color,
          secondColor: detail.color,
        )) {
          continue;
        }
        final availableQty = math.max(
          0.0,
          stock.qty -
              _pendingWarehouseQtyForWare(warehouse.uuid, ware, stock.color),
        );
        if (availableQty <= 0) continue;
        final key = _warehouseVariantKey(ware, stock.color);
        final previous = candidates[key];
        final warehouseKey = warehouse.uuid ?? '';
        final previousWarehouseStock = previous?.warehouseStocks[warehouseKey];
        final warehouseStocks = Map<String, WarehouseStockAvailability>.from(
          previous?.warehouseStocks ?? const {},
        );
        warehouseStocks[warehouseKey] = WarehouseStockAvailability(
          warehouseName: warehouse.name,
          availableQty:
              (previousWarehouseStock?.availableQty ?? 0) + availableQty,
        );
        candidates[key] = (
          ware: ware,
          color: stock.color,
          qty: (previous?.qty ?? 0) + availableQty,
          warehouseStocks: warehouseStocks,
        );
      }
    }

    final requestedName = _warehouseMatchName(detail.ware, detail.color);
    final scored =
        candidates.values
            .map(
              (candidate) => WarehouseAlternative(
                ware: candidate.ware,
                color: candidate.color,
                availableQty: candidate.qty,
                warehouseStocks: candidate.warehouseStocks.values.toList()
                  ..sort((a, b) => b.availableQty.compareTo(a.availableQty)),
                score:
                    _warehouseNameSimilarity(
                      requestedName,
                      _warehouseMatchName(candidate.ware, candidate.color),
                    ) +
                    (candidate.ware.categoryUuid ==
                            (detail.ware?.categoryUuid ?? '')
                        ? 0.12
                        : 0),
              ),
            )
            .where((candidate) => candidate.score >= 0.28)
            .toList()
          ..sort((a, b) => b.score.compareTo(a.score));
    final result = scored.take(limit).toList();
    _warehouseAlternativesCache[cacheKey] = result;
    return result;
  }

  String _warehouseDetailCacheKey(InvoiceDetail detail) =>
      '${selectedInvoice.uuid}|${selectedWareHouse.uuid}|${detail.uuid}|$_warehouseSelectionRevision|${_submittedQtyForSupply(detail)}';

  void addWarehouseAlternativeToSubmit(
    InvoiceDetail invoiceDetail,
    WarehouseAlternative alternative, {
    double? invoiceQty,
  }) {
    invalidateWarehouseSelectionCache();
    final sourceWareUuid = alternative.ware.uuid;
    final sourceColorUuid = alternative.color?.uuid;
    if (sourceWareUuid == null) return;

    final sourceUnitWeight = alternative.ware.unitWeight ?? 0;
    final requestedUnitWeight = invoiceDetail.ware?.unitWeight ?? 0;
    final maxInvoiceQty = maxWarehouseAlternativeInvoiceQty(
      invoiceDetail,
      alternative,
    );
    final selectedInvoiceQty = math
        .min(maxInvoiceQty, invoiceQty ?? maxInvoiceQty)
        .toDouble();
    if (selectedInvoiceQty <= 0) {
      Get.snackbar('تأمین از انبار', 'موجودی کالای جایگزین تمام شده است.');
      return;
    }

    final sourceQtyNeeded = sourceUnitWeight > 0 && requestedUnitWeight > 0
        ? selectedInvoiceQty * requestedUnitWeight / sourceUnitWeight
        : selectedInvoiceQty;
    final warehouseController = Get.find<WareHouseController>();
    var qtyToAllocate = sourceQtyNeeded;
    for (final warehouse in _warehousesForCurrentSupply(warehouseController)) {
      if (qtyToAllocate <= 0) break;
      final warehouseQty = warehouse.stocks
          .where(
            (stock) =>
                warehouseController.isWarehouseStockVisible(stock) &&
                _sameWarehouseItem(
                  stock.ware,
                  alternative.ware,
                  firstColor: stock.color,
                  secondColor: alternative.color,
                ) &&
                stock.qty > 0,
          )
          .fold<double>(0, (total, stock) => total + stock.qty);
      final availableQty = math.max(
        0.0,
        warehouseQty -
            _pendingWarehouseQtyForWare(
              warehouse.uuid,
              alternative.ware,
              alternative.color,
            ),
      );
      final allocation = math.min(qtyToAllocate, availableQty).toDouble();
      if (allocation <= 0) continue;

      final movement = SubmitDetail(
        supplierUuid: null,
        wareHouseUuid: warehouse.uuid,
        wareHouseType: -1,
        wareUuid: sourceWareUuid,
        colorUuid: sourceColorUuid,
        ware: alternative.ware,
        color: alternative.color,
        qty: allocation,
        price: alternative.ware.buyPrice ?? 0,
        weight: allocation * sourceUnitWeight,
      );
      _warehouseMovementDrafts.add(movement);
      _movementInvoiceDetailUuids[movement] = invoiceDetail.uuid ?? '';
      invalidateWarehouseSelectionCache();
      qtyToAllocate -= allocation;
    }

    final allocatedSourceQty = sourceQtyNeeded - qtyToAllocate;
    final actualInvoiceQty = sourceUnitWeight > 0 && requestedUnitWeight > 0
        ? allocatedSourceQty * sourceUnitWeight / requestedUnitWeight
        : allocatedSourceQty;
    if (actualInvoiceQty <= 0) return;
    final invoiceFulfillment = SubmitDetail(
      invoiceDetailUuid: invoiceDetail.uuid,
      supplierUuid: null,
      wareHouseUuid: null,
      wareHouseType: -1,
      ware: invoiceDetail.ware,
      color: invoiceDetail.color,
      wareUuid: invoiceDetail.wareUuid,
      colorUuid: invoiceDetail.colorUuid,
      qty: actualInvoiceQty,
      price: suggestedPurchasePrice(invoiceDetail.ware ?? Ware()),
    );
    invoiceDetail.submits.add(invoiceFulfillment);
    update([
      invoiceDetail.uuid ?? '',
      AppGetxId.invoiceDetailList,
      AppGetxId.invoiceSubmitTotalBox,
      AppGetxId.invoiceDriverSupplyPanel,
    ]);
  }

  double maxWarehouseAlternativeInvoiceQty(
    InvoiceDetail invoiceDetail,
    WarehouseAlternative alternative,
  ) {
    final sourceWareUuid = alternative.ware.uuid;
    if (sourceWareUuid == null) return 0;
    final remainingInvoiceQty = math.max(
      0.0,
      invoiceDetail.qty - invoiceDetail.totalSubmit(),
    );
    final sourceUnitWeight = alternative.ware.unitWeight ?? 0;
    final requestedUnitWeight = invoiceDetail.ware?.unitWeight ?? 0;
    final sourceAvailableQty = _availableWarehouseQtyForProduct(
      alternative.ware,
      alternative.color,
    );
    final fulfillableInvoiceQty =
        sourceUnitWeight > 0 && requestedUnitWeight > 0
        ? sourceAvailableQty * sourceUnitWeight / requestedUnitWeight
        : sourceAvailableQty;
    return math.min(remainingInvoiceQty, fulfillableInvoiceQty).toDouble();
  }

  double _availableWarehouseQtyForProduct(Ware? ware, [Color? color]) {
    final warehouseController = Get.find<WareHouseController>();
    var total = 0.0;
    for (final warehouse in _warehousesForCurrentSupply(warehouseController)) {
      for (final stock in warehouse.stocks) {
        if (!warehouseController.isWarehouseStockVisible(stock)) continue;
        if (_sameWarehouseItem(
          stock.ware,
          ware,
          firstColor: stock.color,
          secondColor: color,
        )) {
          total += math.max(
            0.0,
            stock.qty -
                _pendingWarehouseQtyForWare(warehouse.uuid, ware, color),
          );
        }
      }
    }
    return total;
  }

  String _warehouseMatchName(Ware? ware, Color? color) {
    final categoryName = ware?.category?.name ?? '';
    return _normalizeWarehouseName(
      '${ware?.name ?? ''} $categoryName ${color?.displayName ?? color?.name ?? ''}',
    );
  }

  String _warehouseItemKey(Ware? ware) => _normalizeWarehouseName(
    '${ware?.category?.name ?? ware?.categoryUuid ?? ''}|${ware?.name ?? ''}',
  );

  String _warehouseVariantKey(Ware? ware, Color? color) =>
      '${_warehouseItemKey(ware)}|${_normalizeWarehouseName('${color?.name ?? ''}|${color?.uuid ?? ''}')}';

  bool _sameWarehouseColor(Color? first, Color? second) {
    final firstName = _normalizeWarehouseName(first?.displayName ?? '');
    final secondName = _normalizeWarehouseName(second?.displayName ?? '');
    if (firstName.isEmpty && secondName.isEmpty) return true;
    if (firstName.isEmpty || secondName.isEmpty) return false;
    return firstName == secondName;
  }

  bool _sameWarehouseItem(
    Ware? first,
    Ware? second, {
    Color? firstColor,
    Color? secondColor,
  }) =>
      _warehouseItemKey(first).isNotEmpty &&
      _warehouseItemKey(first) == _warehouseItemKey(second) &&
      _sameWarehouseColor(firstColor, secondColor);

  bool _sameWarehouseItemOrUuid(
    Ware? first,
    String firstUuid,
    Ware? second,
    String secondUuid,
  ) {
    if (_sameWarehouseItem(first, second)) return true;
    return firstUuid.isNotEmpty && firstUuid == secondUuid;
  }

  String _normalizeWarehouseName(String value) => value
      .toLowerCase()
      .replaceAll('ي', 'ی')
      .replaceAll('ك', 'ک')
      .replaceAll(RegExp(r'[\u064B-\u065F\u0670]'), '')
      .replaceAll(RegExp(r'[^a-z0-9\u0600-\u06FF\s]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  double _warehouseNameSimilarity(String first, String second) {
    if (first.isEmpty || second.isEmpty) return 0;
    final firstTokens = first
        .split(' ')
        .where((token) => token.isNotEmpty)
        .toSet();
    final secondTokens = second
        .split(' ')
        .where((token) => token.isNotEmpty)
        .toSet();
    final intersection = firstTokens.intersection(secondTokens).length;
    final union = firstTokens.union(secondTokens).length;
    final tokenScore = union == 0 ? 0.0 : intersection / union;
    final firstRunes = first.replaceAll(' ', '').runes.toList();
    final secondRunes = second.replaceAll(' ', '').runes.toList();
    final distance = _warehouseEditDistance(firstRunes, secondRunes);
    final editScore =
        1 - distance / math.max(firstRunes.length, secondRunes.length);
    return (tokenScore * 0.55 + editScore * 0.45).clamp(0.0, 1.0).toDouble();
  }

  int _warehouseEditDistance(List<int> first, List<int> second) {
    var previous = List<int>.generate(second.length + 1, (index) => index);
    for (var firstIndex = 0; firstIndex < first.length; firstIndex++) {
      final current = List<int>.filled(second.length + 1, 0);
      current[0] = firstIndex + 1;
      for (var secondIndex = 0; secondIndex < second.length; secondIndex++) {
        final substitutionCost = first[firstIndex] == second[secondIndex]
            ? 0
            : 1;
        current[secondIndex + 1] = math.min(
          math.min(current[secondIndex] + 1, previous[secondIndex + 1] + 1),
          previous[secondIndex] + substitutionCost,
        );
      }
      previous = current;
    }
    return previous.last;
  }

  void addWarehouseStockToSubmit(InvoiceDetail detail, {double? qty}) {
    final maxQty = maxWarehouseQtyForSubmit(detail);
    var qtyToAdd = math.min(maxQty, qty ?? maxQty).toDouble();
    if (qtyToAdd <= 0) {
      Get.snackbar(
        'تأمین از انبار',
        'مقدار قابل ثبت برای این کالا وجود ندارد.',
      );
      return;
    }

    invalidateWarehouseSelectionCache();

    final warehouseController = Get.find<WareHouseController>();
    final warehouses = _warehousesForCurrentSupply(warehouseController);
    final warehouse = warehouses.isNotEmpty
        ? warehouses.first
        : selectedWareHouse;
    if (warehouse.uuid == null || warehouse.uuid!.isEmpty) {
      Get.snackbar('تأمین از انبار', 'انبار انتخاب نشده است.');
      return;
    }

    detail.submits.removeWhere(
      (submit) => submit.submitUuid == null && submit.wareHouseType < 0,
    );
    _warehouseMovementDrafts.removeWhere(
      (movement) => _movementInvoiceDetailUuids[movement] == detail.uuid,
    );
    _movementInvoiceDetailUuids.removeWhere(
      (movement, invoiceDetailUuid) => invoiceDetailUuid == detail.uuid,
    );
    detail.submits.add(
      SubmitDetail(
        invoiceDetailUuid: detail.uuid,
        ware: detail.ware,
        wareHouse: warehouse,
        color: detail.color,
        wareUuid: detail.wareUuid,
        colorUuid: detail.colorUuid,
        wareHouseType: -1,
        supplierUuid: null,
        wareHouseUuid: warehouse.uuid,
        qty: qtyToAdd,
        price: suggestedPurchasePrice(detail.ware ?? Ware()),
        weight: qtyToAdd * (detail.ware?.unitWeight ?? 0),
      ),
    );
    invalidateWarehouseSelectionCache();
    update([
      detail.uuid ?? '',
      AppGetxId.invoiceDetailList,
      AppGetxId.invoiceSubmitTotalBox,
      AppGetxId.invoiceDriverSupplyPanel,
    ]);
  }

  void removeWarehouseStockFromSubmit(InvoiceDetail detail) {
    detail.submits.removeWhere(
      (submitDetail) =>
          submitDetail.submitUuid == null && submitDetail.wareHouseType < 0,
    );
    _warehouseMovementDrafts.removeWhere(
      (movement) => _movementInvoiceDetailUuids[movement] == detail.uuid,
    );
    _movementInvoiceDetailUuids.removeWhere(
      (movement, invoiceDetailUuid) => invoiceDetailUuid == detail.uuid,
    );
    invalidateWarehouseSelectionCache();
    update([
      detail.uuid ?? '',
      AppGetxId.invoiceDetailList,
      AppGetxId.invoiceSubmitTotalBox,
      AppGetxId.invoiceDriverSupplyPanel,
    ]);
  }

  double _pendingWarehouseQtyForWare(
    String? warehouseUuid,
    Ware? ware, [
    Color? color,
  ]) {
    if (warehouseUuid == null) return 0;
    final cacheKey =
        '$warehouseUuid|${_warehouseVariantKey(ware, color)}|$_warehouseSelectionRevision';
    final cached = _pendingWarehouseQtyCache[cacheKey];
    if (cached != null) return cached;
    var total = 0.0;
    for (final invoiceDetail in selectedInvoice.details) {
      for (final submitDetail in invoiceDetail.submits) {
        if (submitDetail.submitUuid == null &&
            submitDetail.syncStatus != SyncStatus.deleted &&
            submitDetail.wareHouseUuid == warehouseUuid &&
            _sameWarehouseItem(
              submitDetail.ware ?? invoiceDetail.ware,
              ware,
              firstColor: submitDetail.color ?? invoiceDetail.color,
              secondColor: color,
            )) {
          total += submitDetail.qty;
        }
      }
    }
    for (final movement in _warehouseMovementDrafts) {
      if (movement.submitUuid == null &&
          movement.syncStatus != SyncStatus.deleted &&
          movement.wareHouseUuid == warehouseUuid &&
          _sameWarehouseItem(
            movement.ware,
            ware,
            firstColor: movement.color,
            secondColor: color,
          )) {
        total += movement.qty;
      }
    }
    _pendingWarehouseQtyCache[cacheKey] = total;
    return total;
  }

  Future<void> selectCustomer(Person customer) async {
    selectedCustomer = customer;
    final customerUuid = customer.uuid ?? '';
    final invoices = await _customerInvoicesInFlight.putIfAbsent(
      customerUuid,
      () => _loadCustomerInvoices(customerUuid),
    );
    customer.invoices = invoices;
    _customerInvoicesLoaded.add(customerUuid);
    if (selectedCustomer.uuid != customer.uuid) return;
    selectedInvoice.customer = customer;

    for (var element in invoices) {
      if (element.addressUuid != null) {
        var t = selectedCustomer.addresses.where(
          (a) => a.uuid == element.addressUuid,
        );
        if (t.isNotEmpty) {
          element.address = t.first;
        }
      }
    }
    update([AppGetxId.invoiceList, AppGetxId.invoiceIconBox]);
  }

  Future<void> ensureCustomerInvoicesLoaded(Person customer) async {
    final uuid = customer.uuid;
    if (uuid == null || uuid.isEmpty) return;
    if (_customerInvoicesLoaded.contains(uuid) &&
        identical(selectedCustomer, customer) &&
        !_customerInvoicesNeedRefresh(customer)) {
      return;
    }
    await selectCustomer(customer);
  }

  /// A customer can be opened while invoice rows have already arrived from
  /// sync but their invoice_detail rows have not arrived yet. Do not keep that
  /// incomplete in-memory snapshot as a successful load.
  bool _customerInvoicesNeedRefresh(Person customer) {
    if (customer.invoices.isEmpty) return false;

    return customer.invoices.any(_invoiceDetailsNeedRefresh);
  }

  bool _invoiceDetailsNeedRefresh(Invoice invoice) {
    if (invoice.syncStatus == SyncStatus.deleted || invoice.isTemp) {
      return false;
    }

    final activeDetails = invoice.details
        .where(
          (detail) =>
              detail.syncStatus != SyncStatus.deleted &&
              detail.syncStatus != SyncStatus.deletedSynced,
        )
        .toList();
    if (activeDetails.isEmpty) {
      // A persisted invoice without active details is incomplete even when
      // its stored totals are zero. Drafts are excluded above, so this is
      // safe for new invoices that are still being edited.
      return invoice.uuid?.isNotEmpty == true;
    }

    final detailsTotal = activeDetails.fold<double>(
      0,
      (sum, detail) => sum + detail.totalPrice,
    );
    final detailsWeight = activeDetails.fold<double>(
      0,
      (sum, detail) => sum + detail.totalWeight,
    );
    return (invoice.total - detailsTotal).abs() >= 1 ||
        (invoice.totalWeight > 0 &&
            detailsWeight > 0 &&
            (invoice.totalWeight - detailsWeight).abs() >= 0.01);
  }

  Future<void> ensureInvoiceDetailsLoaded(
    Invoice invoice, {
    bool forceRefresh = false,
  }) async {
    final uuid = invoice.uuid;
    if (uuid == null ||
        uuid.isEmpty ||
        (!forceRefresh && !_invoiceDetailsNeedRefresh(invoice))) {
      return;
    }

    final existing = _invoiceDetailsInFlight[uuid];
    if (existing != null) {
      await existing;
      return;
    }

    final load = _reloadInvoiceDetails(invoice, uuid);
    _invoiceDetailsInFlight[uuid] = load;
    try {
      await load;
    } finally {
      if (identical(_invoiceDetailsInFlight[uuid], load)) {
        _invoiceDetailsInFlight.remove(uuid);
      }
    }
  }

  /// Loads the supplier-page prices used by invoice profit calculations.
  ///
  /// Invoice list rows normally contain only invoice details, so their profit
  /// must not fall back to the current catalog purchase price after delivery.
  Future<void> ensureInvoiceSubmitsLoaded(Invoice invoice) async {
    final uuid = invoice.uuid;
    if (uuid == null || uuid.isEmpty) return;

    final existing = _invoiceSubmitsInFlight[uuid];
    if (existing != null) {
      await existing;
      return;
    }

    final load = () async {
      final submits = await _submitRepository.invoiceSubmits(uuid);
      invoice.submits = submits;
      for (final detail in invoice.details) {
        detail.submits.clear();
        final submitted = InvoicePurchaseCost.submittedDetailsFor(
          detail,
          submits,
          invoiceDetails: invoice.details,
        );
        for (final line in submitted) {
          line.ware = detail.ware;
          line.color = detail.color;
          detail.submits.add(line);
        }
      }
      update([uuid]);
    }();
    _invoiceSubmitsInFlight[uuid] = load;
    try {
      await load;
    } finally {
      if (identical(_invoiceSubmitsInFlight[uuid], load)) {
        _invoiceSubmitsInFlight.remove(uuid);
      }
    }
  }

  Future<void> _reloadInvoiceDetails(Invoice invoice, String uuid) async {
    var complete = await _invoiceRepository.allCompleteInvoices(
      uuidFilter: [uuid],
    );
    if (complete.isEmpty) {
      // The incremental sync can receive the invoice header before its detail
      // row. A one-time full detail fetch repairs that local gap without
      // requiring the user to recreate the invoice.
      try {
        await _invoiceRepository.fetchInvoiceDetailObjects(null);
      } catch (_) {
        // Keep the locally cached invoice usable when the server is offline.
      }
      complete = await _invoiceRepository.allCompleteInvoices(
        uuidFilter: [uuid],
      );
    }
    if (complete.isEmpty) {
      // A persisted invoice with no active detail rows is an orphan. Keep the
      // delete pending so the server removes the header as well.
      final persistedDetails = await _invoiceRepository.getInvoiceDetails(uuid);
      final hasActivePersistedDetails = persistedDetails.any(
        (detail) => detail.syncStatus != SyncStatus.deleted && detail.qty > 0,
      );
      if (!hasActivePersistedDetails) {
        invoice.details = persistedDetails;
        await _markInvoiceDeletedWhenEmpty(invoice);
      }
      return;
    }

    final fresh = complete.first;
    invoice.details = fresh.details;
    await _recalculateLoadedInvoiceTotals(invoice);
    final cachedIndex = selectedCustomer.invoices.indexWhere(
      (item) => item.uuid == uuid,
    );
    if (cachedIndex >= 0 &&
        !identical(selectedCustomer.invoices[cachedIndex], invoice)) {
      final cachedInvoice = selectedCustomer.invoices[cachedIndex];
      cachedInvoice.details = fresh.details;
      cachedInvoice.total = invoice.total;
      cachedInvoice.totalWeight = invoice.totalWeight;
      cachedInvoice.syncStatus = invoice.syncStatus;
    }
    if (selectedInvoice.uuid == uuid) {
      selectedInvoice.details = fresh.details;
      selectedInvoice.total = invoice.total;
      selectedInvoice.totalWeight = invoice.totalWeight;
      selectedInvoice.syncStatus = invoice.syncStatus;
      update([AppGetxId.invoiceDetailList]);
    }
    update([uuid, AppGetxId.invoiceList]);
  }

  Future<void> _recalculateLoadedInvoiceTotals(Invoice invoice) async {
    final activeDetails = invoice.details
        .where(
          (detail) =>
              detail.syncStatus != SyncStatus.deleted &&
              detail.syncStatus != SyncStatus.deletedSynced,
        )
        .toList();
    final seenDetailUuids = <String>{};
    var total = 0.0;
    var totalWeight = 0.0;
    for (final detail in activeDetails) {
      final detailUuid = detail.uuid;
      if (detailUuid != null && !seenDetailUuids.add(detailUuid)) continue;
      total += detail.totalPrice;
      totalWeight += detail.totalWeight;
    }

    final invoiceUuid = invoice.uuid;
    if (invoiceUuid != null && invoiceUuid.isNotEmpty) {
      final returns = await _submitRepository.allReturneds();
      for (final returned in returns) {
        if (returned.syncStatus == SyncStatus.deleted ||
            returned.invoiceUuid != invoiceUuid) {
          continue;
        }
        final detail = activeDetails.firstWhereOrNull(
          (item) =>
              item.wareUuid == returned.wareUuid &&
              item.colorUuid == returned.colorUuid,
        );
        if (detail == null) continue;
        total -= returned.qty * detail.price;
        totalWeight -= returned.weight > 0
            ? returned.weight
            : returned.qty * (detail.ware?.unitWeight ?? 0);
      }
    }

    total = math.max(0.0, total);
    totalWeight = math.max(0.0, totalWeight);
    final totalsDiffer =
        (invoice.total - total).abs() >= 1 ||
        (invoice.totalWeight - totalWeight).abs() >= 0.01;
    if (!totalsDiffer) return;

    invoice.total = total;
    invoice.totalWeight = totalWeight;
    if (invoiceUuid?.isNotEmpty == true) {
      invoice.syncStatus = SyncStatus.pending;
      await _invoiceRepository.insertInvoices([invoice]);
    }
  }

  /// Refreshes the selected customer's invoice snapshots after local data
  /// changes, especially after invoice details are received by sync.
  Future<void> refreshSelectedCustomerInvoices() async {
    final uuid = selectedCustomer.uuid;
    if (uuid == null || uuid.isEmpty) return;

    _customerInvoicesLoaded.remove(uuid);
    await selectCustomer(selectedCustomer);
  }

  Future<List<({Person person, String role})>>
  pendingLoadCallContactsForCustomer(String customerUuid) async {
    return _submitRepository.pendingLoadCallContacts(customerUuid);
  }

  Future<List<({Person person, String role})>>
  invoiceItemSupplierCallContactsForCustomer(String customerUuid) async {
    return _submitRepository.invoiceItemSupplierCallContacts(customerUuid);
  }

  Future<List<Invoice>> _loadCustomerInvoices(String customerUuid) async {
    try {
      final invoices = await _invoiceRepository.allCustomerInvoices(
        customerUuid,
      );
      await Future.wait(
        invoices.where((invoice) => invoice.voidInvoice).map((invoice) async {
          invoice.submits = await _submitRepository.invoiceSubmits(
            invoice.uuid ?? '',
          );
          for (final detail in invoice.details) {
            detail.submittedQty = invoice.deliveredQtyFor(detail);
          }
        }),
      );
      return invoices;
    } finally {
      _customerInvoicesInFlight.remove(customerUuid);
    }
  }

  selectInvoice(Invoice invoice) {
    for (var element in selectedCustomer.invoices) {
      if (element.uuid == invoice.uuid) {
        element.selected = !element.selected;
      }
    }
    selectedInvoiceCount.value = selectedCustomer.invoices
        .where((element) => element.selected)
        .length;
    update([invoice.uuid ?? ""]);
  }

  selectInvoiceDetail(InvoiceDetail invoiceDetail) {
    selectedInvoiceDetail = invoiceDetail;
  }

  selectInvoiceDetailFromData(
    String invoiceUuid,
    SubmitDetail? submitDetail,
  ) async {
    var details = await _invoiceRepository.getInvoiceDetails(invoiceUuid);

    final matchingDetails = details
        .where(
          (element) =>
              element.wareUuid == submitDetail?.wareUuid &&
              (element.colorUuid ?? '') == (submitDetail?.colorUuid ?? ''),
        )
        .toList();
    final sameWareDetails = details
        .where((element) => element.wareUuid == submitDetail?.wareUuid)
        .toList();
    if (matchingDetails.length == 1) {
      selectedInvoiceDetail = matchingDetails.single;
    } else if ((submitDetail?.colorUuid ?? '').trim().isEmpty &&
        sameWareDetails.length == 1) {
      selectedInvoiceDetail = sameWareDetails.single;
    } else {
      Get.snackbar(
        'ردیف فاکتور',
        'ردیف کالا و رنگ این تأمین در فاکتور به‌صورت یکتا پیدا نشد.',
      );
      return;
    }

    //پر کردن فیلدهای کالا و رنگ جزئیات فاکتور
    selectedInvoiceDetail.ware = submitDetail?.ware;
    selectedInvoiceDetail.color = submitDetail?.color;

    var submits = await _submitRepository.invoiceSubmits(invoiceUuid);
    for (var s in submits) {
      for (var sd in s.details) {
        if (sd.matchesInvoiceLine(
          selectedInvoiceDetail.uuid,
          selectedInvoiceDetail.wareUuid,
          selectedInvoiceDetail.colorUuid,
        )) {
          sd.ware = selectedInvoiceDetail.ware;
          sd.color = selectedInvoiceDetail.color;
          selectedInvoiceDetail.submittedQty += sd.qty;

          //جزئیات ارسال هایی به جزئیات مورد انتخاب شده باید به لیست ارسال های ردیف فاکتور اضافه شود
          if (sd.uuid != submitDetail?.uuid) {
            selectedInvoiceDetail.submits.add(sd);
          }
        }
      }
    }
  }

  goToInvoice(Invoice invoice) async {
    // Warehouse cardex rows carry the invoice's customer, while the invoice
    // screen may still have the customer from the previously opened invoice.
    // Switch the context before building the screen so every history row opens
    // under its own customer.
    final invoiceCustomer = invoice.customer;
    if (invoiceCustomer?.uuid?.isNotEmpty == true &&
        invoiceCustomer!.uuid != selectedCustomer.uuid) {
      await selectCustomer(invoiceCustomer);
    }

    // Never enter the invoice screen with a stale header-only snapshot.
    // This also covers taps that happen before the list-card background
    // hydration has completed.
    await ensureInvoiceDetailsLoaded(invoice, forceRefresh: true);
    _newInvoiceIdReservation = invoice.id == null
        ? _invoiceRepository.reserveNextInvoiceId()
        : null;
    selectedSubmit = Submit();
    selectedInvoice = invoice.copyWith()..customer = selectedCustomer;
    if (selectedCustomer.uuid?.isNotEmpty == true &&
        Get.isRegistered<PersonController>()) {
      await Get.find<PersonController>().loadCustomerAddress(selectedCustomer);
    }
    if (selectedInvoice.address == null &&
        selectedInvoice.addressUuid?.trim().isNotEmpty == true) {
      selectedInvoice.address = selectedCustomer.addresses.firstWhereOrNull(
        (item) => item.uuid == selectedInvoice.addressUuid,
      );
    }
    if (invoice.id == null && invoice.uuid == null) {
      _applySingleCustomerAddress();
    }
    var submits = await _submitRepository.invoiceSubmits(invoice.uuid ?? "");
    selectedInvoice.submits = submits;
    for (var d in selectedInvoice.details) {
      d.submits.clear();
      d.submittedQty = 0;
      for (var s in submits) {
        if (s.syncStatus != SyncStatus.deleted) {
          for (var sd in s.details) {
            if (sd.matchesInvoiceLine(d.uuid, d.wareUuid, d.colorUuid) &&
                sd.syncStatus != SyncStatus.deleted) {
              sd.ware = d.ware;
              sd.color = d.color;
              d.submits.add(sd);
            }
          }
        }
        d.submittedQty = selectedInvoice.deliveredQtyFor(d);
      }
    }

    final storedTotal = selectedInvoice.total;
    final storedWeight = selectedInvoice.totalWeight;
    calculateTotals();
    await _applyReturnedTotals();
    final totalsDiffer =
        (storedTotal - selectedInvoice.total).abs() >= 1 ||
        (storedWeight - selectedInvoice.totalWeight).abs() >= 0.01;
    if (totalsDiffer && selectedInvoice.uuid?.isNotEmpty == true) {
      selectedInvoice.syncStatus = SyncStatus.pending;
      await _invoiceRepository.insertInvoices([selectedInvoice]);
      if (!selectedInvoice.isTemp &&
          selectedInvoice.customerUuid.isNotEmpty &&
          Get.isRegistered<SyncController>()) {
        await Get.find<SyncController>().calculateSummary(
          selectedInvoice.customerUuid,
        );
      }
    }

    exInvoice = selectedInvoice.copyWith();
    exInvoice.submits = submits;
    checkChanges();
    update([
      AppGetxId.invoiceDetailList,
      AppGetxId.invoiceSubmitList,
      AppGetxId.invoiceDriverSupplyPanel,
    ]);

    final customerInvoiceIndex = selectedCustomer.invoices.indexWhere(
      (item) => item.uuid == selectedInvoice.uuid,
    );
    if (customerInvoiceIndex >= 0) {
      selectedCustomer.invoices[customerInvoiceIndex] = selectedInvoice
          .copyWith(
            details: selectedInvoice.details,
            submits: selectedInvoice.submits,
          );
      update([AppGetxId.invoiceList]);
    }
  }

  changeSmsAllow({bool? allow, bool? sent}) {
    selectedInvoice.smsAllow = allow ?? !selectedInvoice.smsAllow;
    if (sent != null) {
      selectedInvoice.smsSent = sent;
    }
    checkChanges();
    update([AppGetxId.invoiceIconBox]);
  }

  /// Makes the invoice URL usable before a customer SMS is sent.
  ///
  /// The image endpoint requires the invoice to exist on the server first;
  /// therefore this method waits for both the invoice sync and image upload.
  Future<bool> prepareInvoiceForSms([Invoice? source]) async {
    final target = source ?? selectedInvoice;
    final invoice = target.copyWith(smsAllow: true, smsSent: true)
      ..syncStatus = SyncStatus.pending;
    // The link image must be rendered from the exact invoice and customer
    // currently visible in the share preview, not from a second DB snapshot.
    invoice.customer = selectedCustomer;
    final ready = await _invoiceRepository.prepareInvoiceImageForSms(invoice);
    if (!ready) return false;

    target.id = invoice.id;
    target.uuid = invoice.uuid;
    target.smsAllow = true;
    target.smsSent = true;
    target.syncStatus = SyncStatus.synced;
    if (target.uuid == selectedInvoice.uuid) {
      exInvoice = selectedInvoice.copyWith(
        details: selectedInvoice.details,
        submits: selectedInvoice.submits,
      );
      update([AppGetxId.invoiceIconBox, AppGetxId.invoiceSave]);
    }
    return true;
  }

  changeFactorTemp() {
    selectedInvoice.isTemp = !selectedInvoice.isTemp;
    checkChanges();
    update([AppGetxId.invoiceIconBox]);
  }

  changeInvoiceAddress(Address address) {
    if (!isCustomerOwnedAddress(address)) return;
    selectedInvoice.address = address;
    selectedInvoice.addressUuid = address.uuid;

    final index = selectedCustomer.addresses.indexWhere(
      (element) => element.uuid == address.uuid,
    );
    if (index >= 0) {
      selectedCustomer.addresses[index] = address;
    } else {
      selectedCustomer.addresses.add(address);
    }
    checkChanges();
    update([AppGetxId.invoiceIconBox]);

    /*
    saveInvoice(() {
      if(!selectedCustomer.addresses.any((element) => element.uuid==address.uuid)){
        selectedCustomer.addresses.add(address);
      }
    },);

     */
  }

  void clearInvoiceAddress() {
    selectedInvoice.address = null;
    selectedInvoice.addressUuid = null;
    checkChanges();
    update([AppGetxId.invoiceIconBox]);
  }

  changeSubmitAddress(Submit submit, Address address) {
    if (submit.uuid != null) {
      selectedInvoice.submits.forEach((s) {
        if (s.uuid == submit.uuid) {
          s.address = address;
          s.addressUuid = address.uuid;
          s.syncStatus = SyncStatus.pending;
          _submitRepository.insertSubmits([s]);
        }
      });
    } else {
      selectedSubmit.address = address;
      selectedSubmit.addressUuid = address.uuid;
    }

    if (isCustomerOwnedAddress(address)) {
      final index = selectedCustomer.addresses.indexWhere(
        (element) => element.uuid == address.uuid,
      );
      if (index >= 0) {
        selectedCustomer.addresses[index] = address;
      } else {
        selectedCustomer.addresses.add(address);
      }
    }
    update([submit.uuid ?? "", AppGetxId.invoiceSubmitTotalBox]);
  }

  changeDesc(String desc) {
    selectedInvoice.desc = desc.isNotEmpty ? desc : null;
    checkChanges();
    update([AppGetxId.invoiceIconBox]);
  }

  calculateTotals() {
    selectedInvoice.total = 0;
    selectedInvoice.totalWeight = 0;
    final seenDetailUuids = <String>{};
    for (var element in selectedInvoice.details) {
      if (element.syncStatus == SyncStatus.deleted ||
          element.syncStatus == SyncStatus.deletedSynced) {
        continue;
      }
      final detailUuid = element.uuid;
      if (detailUuid != null && !seenDetailUuids.add(detailUuid)) continue;
      selectedInvoice.total += element.totalPrice;
      selectedInvoice.totalWeight += element.totalWeight;
    }
    update([AppGetxId.invoiceIconBox]);
  }

  /// مرجوعی‌ها در جدول جداگانه ذخیره می‌شوند و باید از مبلغ پایه فاکتور کم
  /// شوند؛ وگرنه با هر بار بازخوانی، مبلغ فاکتور به مبلغ قبل از مرجوعی برمی‌گردد.
  Future<void> _applyReturnedTotals() async {
    final invoiceUuid = selectedInvoice.uuid;
    if (invoiceUuid == null || invoiceUuid.isEmpty) return;

    final returns = await _submitRepository.allReturneds();
    var returnedAmount = 0.0;
    var returnedWeight = 0.0;
    for (final returned in returns) {
      if (returned.syncStatus == SyncStatus.deleted ||
          returned.invoiceUuid != invoiceUuid) {
        continue;
      }
      final detail = selectedInvoice.details.firstWhereOrNull(
        (item) =>
            item.syncStatus != SyncStatus.deleted &&
            item.wareUuid == returned.wareUuid &&
            item.colorUuid == returned.colorUuid,
      );
      if (detail == null) continue;
      returnedAmount += returned.qty * detail.price;
      returnedWeight += returned.weight > 0
          ? returned.weight
          : returned.qty * (detail.ware?.unitWeight ?? 0);
    }

    selectedInvoice.total = math.max(
      0.0,
      selectedInvoice.total - returnedAmount,
    );
    selectedInvoice.totalWeight = math.max(
      0.0,
      selectedInvoice.totalWeight - returnedWeight,
    );
    update([AppGetxId.invoiceIconBox]);
  }

  List<Address> _activeCustomerAddresses() {
    return selectedCustomer.addresses.where(isCustomerOwnedAddress).toList();
  }

  void _applySingleCustomerAddress() {
    if (selectedInvoice.addressUuid?.trim().isNotEmpty == true) return;
    final addresses = _activeCustomerAddresses();
    if (addresses.isNotEmpty) {
      final newestAddress = addresses.reduce((current, candidate) {
        final currentDate = current.updatedAt ?? current.createdAt;
        final candidateDate = candidate.updatedAt ?? candidate.createdAt;
        if (currentDate == null) return current;
        if (candidateDate == null) return current;
        return candidateDate.isAfter(currentDate) ? candidate : current;
      });
      selectedInvoice.address = newestAddress;
      selectedInvoice.addressUuid = newestAddress.uuid;
    }
  }

  String _customerContactText() {
    final name = selectedCustomer.name.trim();
    var phone = selectedCustomer.phone?.trim() ?? '';
    if (phone.isEmpty) {
      for (final item in selectedCustomer.phones) {
        final value = item.phone?.trim() ?? '';
        if (value.isNotEmpty) {
          phone = value;
          break;
        }
      }
    }
    return [name, phone].where((value) => value.isNotEmpty).join(' - ');
  }

  Future<Address?> _contactOnlyAddressForInvoice() async {
    final text = _customerContactText();
    if (text.isEmpty || selectedCustomer.uuid?.isNotEmpty != true) {
      return null;
    }

    final existing = selectedCustomer.addresses.firstWhereOrNull(
      (address) =>
          address.syncStatus != SyncStatus.deleted &&
          address.tag == contactOnlyAddressTag,
    );
    if (existing != null) {
      if (existing.address != text) {
        existing
          ..address = text
          ..syncStatus = SyncStatus.pending;
        final saved = await Get.find<PersonController>().saveAnAddressForPerson(
          selectedCustomer,
          existing,
        );
        return saved ?? existing;
      }
      return existing;
    }

    final contactAddress = Address(
      personUuid: selectedCustomer.uuid,
      address: text,
      tag: contactOnlyAddressTag,
    );
    final saved = await Get.find<PersonController>().saveAnAddressForPerson(
      selectedCustomer,
      contactAddress,
    );
    if (saved == null) return null;
    selectedCustomer.addresses.add(saved);
    return saved;
  }

  Future<bool> _ensureInvoiceAddressBeforeSave() async {
    final isNewInvoice =
        selectedInvoice.id == null && selectedInvoice.uuid == null;
    if (!isNewInvoice ||
        selectedInvoice.addressUuid?.trim().isNotEmpty == true) {
      return true;
    }

    // The customer list normally loads addresses before opening the invoice.
    // Load them here as well so a quick tap on "تأیید" cannot bypass that data.
    if (selectedCustomer.uuid?.isNotEmpty == true &&
        selectedCustomer.addresses.isEmpty &&
        Get.isRegistered<PersonController>()) {
      await Get.find<PersonController>().selectPerson(person: selectedCustomer);
    }

    final addresses = _activeCustomerAddresses();
    if (addresses.isEmpty) {
      final contactAddress = await _contactOnlyAddressForInvoice();
      if (contactAddress == null) return true;
      selectedInvoice
        ..address = contactAddress
        ..addressUuid = contactAddress.uuid;
      return true;
    }
    if (addresses.length == 1) {
      selectedInvoice.address = addresses.single;
      selectedInvoice.addressUuid = addresses.single.uuid;
      return true;
    }

    final selectedAddress = await Get.dialog<Address>(
      AlertDialog(
        title: const Text('انتخاب آدرس فاکتور'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.separated(
            shrinkWrap: true,
            itemCount: addresses.length + 1,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              if (index == addresses.length) {
                return ListTile(
                  leading: const Icon(Icons.location_off_outlined),
                  title: const Text('بدون آدرس'),
                  subtitle: const Text('ذخیره نام و شماره تماس مشتری'),
                  onTap: () async {
                    final contactAddress =
                        await _contactOnlyAddressForInvoice();
                    if (contactAddress == null) {
                      Get.snackbar(
                        'آدرس فاکتور',
                        'نام یا شماره تماس مشتری برای ذخیره وجود ندارد.',
                      );
                      return;
                    }
                    Get.back(result: contactAddress);
                  },
                );
              }
              final address = addresses[index];
              final tag = address.tag?.trim() ?? '';
              return ListTile(
                leading: CircleAvatar(child: Text('${index + 1}')),
                title: Text(address.address!.trim()),
                subtitle: tag.isEmpty ? null : Text(tag),
                onTap: () => Get.back(result: address),
              );
            },
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('انصراف')),
        ],
      ),
      barrierDismissible: false,
    );

    if (selectedAddress == null) return false;
    selectedInvoice.address = selectedAddress;
    selectedInvoice.addressUuid = selectedAddress.uuid;
    return true;
  }

  saveInvoice(Function() afterSave) async {
    if (_isSavingInvoice) return;
    lastSavedInvoiceAmountChanged = false;
    lastSavedInvoiceWasCreated = false;
    _isSavingInvoice = true;
    final invoiceBeforeSave = selectedInvoice.copyWith();
    final submitBeforeSave = selectedSubmit.copyWith();
    final draftsBeforeSave = [
      for (final draft in _warehouseMovementDrafts)
        (
          detail: draft.copyWith(),
          invoiceDetailUuid: _movementInvoiceDetailUuids[draft],
        ),
    ];
    var committed = false;
    update([AppGetxId.invoiceSave]);
    try {
      final hasActiveDetails = selectedInvoice.details.any(
        (detail) => detail.syncStatus != SyncStatus.deleted && detail.qty > 0,
      );
      if (!hasActiveDetails) {
        if (selectedInvoice.uuid?.trim().isNotEmpty == true &&
            !selectedInvoice.isTemp) {
          await _markInvoiceDeletedWhenEmpty(selectedInvoice);
        }
        committed = true;
        afterSave();
        return;
      }
      final belowCostDetails = selectedInvoice.details
          .where((detail) {
            if (detail.syncStatus == SyncStatus.deleted || detail.qty <= 0) {
              return false;
            }
            final buyPrice =
                detail.buyPriceSnapshot ?? detail.ware?.buyPrice ?? 0;
            return buyPrice > detail.price;
          })
          .toList(growable: false);
      if (belowCostDetails.isNotEmpty) {
        final proceed = await Get.dialog<bool>(
          Directionality(
            textDirection: TextDirection.rtl,
            child: AlertDialog(
              title: const Text(
                'تذکر قیمت فاکتور',
                style: TextStyle(color: Colors.red),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final detail in belowCostDetails)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          'کالای ${detail.ware?.name.trim().isNotEmpty == true ? detail.ware!.name : detail.wareNameSnapshot ?? 'بدون نام'} قیمت خرید آن بیشتر از فروش می‌باشد',
                          textAlign: TextAlign.right,
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                    const SizedBox(height: 8),
                    const Text('با این حال ثبت فاکتور ادامه یابد؟'),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Get.back(result: false),
                  child: const Text('بازبینی فاکتور'),
                ),
                FilledButton(
                  onPressed: () => Get.back(result: true),
                  child: const Text('ادامه ثبت'),
                ),
              ],
            ),
          ),
          barrierDismissible: false,
        );
        if (proceed != true) return;
      }

      if (!await _ensureInvoiceAddressBeforeSave()) return;
      // Rebuild the invoice aggregate from its sale lines at the persistence
      // boundary. Warehouse/supply details belong to submits, not invoice sales.
      calculateTotals();
      await _applyReturnedTotals();
      lastSavedInvoiceWasCreated =
          selectedInvoice.uuid?.isNotEmpty != true && !selectedInvoice.isTemp;
      lastSavedInvoiceAmountChanged =
          selectedInvoice.uuid?.isNotEmpty == true &&
          (selectedInvoice.total - exInvoice.total).abs() >= 0.01;
      final lastId =
          selectedInvoice.id ??
          await (_newInvoiceIdReservation ??
              _invoiceRepository.reserveNextInvoiceId());
      _newInvoiceIdReservation = null;
      selectedInvoice.id = lastId;
      selectedInvoice.customerUuid = selectedCustomer.uuid ?? "";
      selectedInvoice.customer = selectedCustomer;
      final isNewRegisteredInvoice =
          selectedInvoice.uuid?.isNotEmpty != true && !selectedInvoice.isTemp;
      await _invoiceRepository.transaction(() async {
        var invoiceResult = await _invoiceRepository.insertInvoices([
          selectedInvoice,
        ]);
        if (invoiceResult.isEmpty) throw StateError('Invoice was not saved');
        selectedInvoice.uuid = invoiceResult.first.uuid;
        for (var element in selectedInvoice.details) {
          element.invoiceUuid = invoiceResult.first.uuid ?? "";
          element.wareUuid = element.ware?.uuid ?? element.wareUuid;
          element.colorUuid = element.color?.uuid ?? element.colorUuid;
          if (element.colorUuid?.isEmpty == true) element.colorUuid = null;
        }
        var invoiceDetailResult = await _invoiceRepository.insertInvoiceDetails(
          selectedInvoice.details,
        );
        for (var index = 0; index < invoiceDetailResult.length; index++) {
          selectedInvoice.details[index].uuid = invoiceDetailResult[index].uuid;
        }
        if (submitDetails().isNotEmpty) {
          await saveSubmit(refreshAfterSave: false);
        }
      });
      committed = true;
      final savedInvoice = selectedInvoice.copyWith(
        details: selectedInvoice.details,
        submits: selectedInvoice.submits,
      );
      final existingIndex = selectedCustomer.invoices.indexWhere(
        (invoice) => invoice.uuid == savedInvoice.uuid,
      );
      if (existingIndex >= 0) {
        selectedCustomer.invoices[existingIndex] = savedInvoice;
      } else {
        selectedCustomer.invoices.add(savedInvoice);
      }
      selectedCustomer.invoices.sort((a, b) => b.date.compareTo(a.date));
      // The database row remains pending for server sync. In memory, mark
      // this draft clean so the save action disappears until another edit.
      selectedInvoice.syncStatus = SyncStatus.synced;
      exInvoice = selectedInvoice.copyWith(
        details: selectedInvoice.details,
        submits: selectedInvoice.submits,
      );
      update([AppGetxId.invoiceList, AppGetxId.invoiceIconBox]);
      afterSave();
      // The invoice is already committed locally. Refresh summaries and
      // customer ordering in the background so the save action can finish
      // without waiting for extra aggregate queries.
      unawaited(_refreshCustomerLoadSummarySafely());
      if (isNewRegisteredInvoice &&
          selectedCustomer.uuid?.isNotEmpty == true &&
          Get.isRegistered<PersonController>()) {
        unawaited(_prioritizeNewInvoiceCustomerSafely(selectedCustomer.uuid!));
      }
    } catch (error) {
      if (!committed) {
        selectedInvoice = invoiceBeforeSave;
        selectedSubmit = submitBeforeSave;
        _warehouseMovementDrafts
          ..clear()
          ..addAll(draftsBeforeSave.map((draft) => draft.detail));
        _movementInvoiceDetailUuids
          ..clear()
          ..addEntries(
            draftsBeforeSave
                .where((draft) => draft.invoiceDetailUuid != null)
                .map(
                  (draft) => MapEntry(draft.detail, draft.invoiceDetailUuid!),
                ),
          );
      }
      Get.snackbar(
        'ذخیره فاکتور',
        committed
            ? 'فاکتور ذخیره شد؛ تازه‌سازی نمایش انجام نشد.'
            : 'ثبت فاکتور انجام نشد: $error',
      );
    } finally {
      _isSavingInvoice = false;
      update([AppGetxId.invoiceSave]);
    }
  }

  removeTempDetails() {
    selectedInvoice.details.removeWhere((element) => element.uuid == null);
  }

  removeTempSubmits() {
    selectedInvoice.details.forEach((element) {
      element.submits.removeWhere((sd) => sd.uuid == null);
    });
  }

  removeSelectedSupplier() {
    selectedSupplier = Person();
    selectedWareHouse = WareHouse();
  }

  selectAllInvoice({bool deselectAll = false}) {
    var v = deselectAll ? true : allInvoicesIsSelected;
    for (var element in selectedCustomer.invoices) {
      element.selected = !v;
      update([element.uuid ?? ""]);
    }
    selectedInvoiceCount.value = v ? 0 : selectedCustomer.invoices.length;
  }

  deleteAllSelectedInvoices() async {
    final before = selectedCustomer.invoices
        .map((invoice) => invoice.copyWith())
        .toList();
    try {
      await _invoiceRepository.transaction(() async {
        for (var element in selectedCustomer.invoices) {
          if (element.selected) {
            element.syncStatus = SyncStatus.deleted;
            // Mark the parent first. Supply-integrity guards allow the
            // confirmed submit rows to be retired only as part of this
            // invoice deletion cascade.
            await _invoiceRepository.insertInvoices([element]);
            for (var d in element.details) {
              d.syncStatus = SyncStatus.deleted;
            }
            var submits = await _submitRepository.invoiceSubmits(
              element.uuid ?? "",
            );
            for (final s in submits) {
              s.syncStatus = SyncStatus.deleted;
              s.details.forEach((sd) {
                sd.syncStatus = SyncStatus.deleted;
              });
              await _submitRepository.insertSubmits([s]);
              await _submitRepository.insertSubmitDetails(s.details);
            }

            //تغییر وضعیت جزئیات فاکتور در دیتابیس
            await _invoiceRepository.insertInvoiceDetails(
              element.details.where((d) => d.uuid != null).toList(),
            );
            element.selected = false;
          }
        }

        //تغییر وضعیت فاکتورهای حذف شده در دیتابیس
        await _invoiceRepository.insertInvoices(
          selectedCustomer.invoices
              .where(
                (i) => i.syncStatus == SyncStatus.deleted && i.uuid != null,
              )
              .toList(),
        );
      });
    } catch (error) {
      selectedCustomer.invoices = before;
      rethrow;
    }
    if (Get.isRegistered<SyncController>() &&
        selectedCustomer.uuid?.isNotEmpty == true) {
      await Get.find<SyncController>().calculateSummary(selectedCustomer.uuid!);
      if (Get.isRegistered<PersonController>()) {
        await Get.find<PersonController>().refreshCustomerSummary(
          selectedCustomer.uuid!,
        );
      }
    }
    selectedInvoiceCount.value = 0;
    update([AppGetxId.invoiceList]);
  }

  addWareToInvoice(Ware ware) {
    final colorUuid = ware.selectedCategoryColor?.color?.uuid ?? '';
    int i = selectedInvoice.details.lastIndexWhere(
      (d) => d.wareUuid == ware.uuid && (d.colorUuid ?? '') == colorUuid,
    );
    if (i < 0) {
      int r = selectedInvoice.details.isNotEmpty
          ? selectedInvoice.details.last.row
          : -1;
      selectedInvoice.details.add(
        InvoiceDetail(
          ware: ware,
          wareUuid: ware.uuid ?? "",
          colorUuid: colorUuid.isEmpty ? null : colorUuid,
          color: ware.selectedCategoryColor?.color,
          price: ware.salePrice ?? 0,
          buyPriceSnapshot: ware.buyPrice,
          salePriceSnapshot: ware.salePrice,
          qty: ware.qty,
          row: r++,
        ),
      );
    } else {
      selectedInvoice.details[i].qty = ware.qty;
    }
    update([AppGetxId.wareList, AppGetxId.invoiceDriverSupplyPanel]);
  }

  /// Adds a manually entered item to the current invoice. It deliberately
  /// does not require a factory/category selection.
  void addMiscellaneousWareToInvoice(
    Ware ware, {
    double qty = 1,
    int price = 0,
    int buyPrice = 0,
  }) {
    final double normalizedQty = qty > 0 ? qty : 1.0;
    ware.qty = normalizedQty;
    ware.buyPrice = buyPrice;
    ware.salePrice = price;
    final row = selectedInvoice.details.isEmpty
        ? 0
        : selectedInvoice.details
                  .map((detail) => detail.row)
                  .reduce((left, right) => left > right ? left : right) +
              1;
    selectedInvoice.details.add(
      InvoiceDetail(
        ware: ware,
        wareUuid: ware.uuid ?? '',
        row: row,
        qty: normalizedQty,
        price: price,
        buyPriceSnapshot: buyPrice,
        salePriceSnapshot: price,
        wareNameSnapshot: ware.name,
        wareUnitSnapshot: ware.unit,
        isMiscellaneous: true,
      ),
    );
    calculateTotals();
    // A manually entered line bypasses the normal ware dialog callbacks, so
    // explicitly mark the invoice dirty. This makes the app-bar save action
    // appear and allows the post-save SMS flow to run.
    checkChanges();
    update([
      AppGetxId.invoiceDetailList,
      AppGetxId.wareList,
      AppGetxId.invoiceIconBox,
      AppGetxId.invoiceSave,
    ]);
  }

  //////////////------------------ انتخاب کالا در فاکتور---------////////////

  selectWare(Ware ware) {
    selectedWare = ware;
    int i = selectedInvoice.details.lastIndexWhere(
      (d) => d.wareUuid == ware.uuid && d.qty > 0,
    );
    if (i >= 0) {
      selectedColor.value = selectedInvoice.details[i].color ?? Color();
      selectedUnit.value = ware.unit;
    } else {
      selectedColor.value = Color();
      selectedUnit.value = ware.unit;
    }
  }

  changeQty(
    String qty,
    String price, {
    double? maxQty,
    String? unit,
    WareHouse? wareHouse,
    bool allowWarehouseOverage = false,
    Color? color,
    bool allowNoColor = false,
  }) {
    wareDialogError.value = '';
    var q = double.tryParse(qty) ?? 0.0;
    if (maxQty != null && !allowWarehouseOverage) {
      if (q > maxQty) {
        wareDialogError.value = AppStrings.qtyNotAvailable;
        q = 0;
      }
    }

    //مواردی که تعداد صفر هستند از لیست حذف می شوند
    selectedInvoice.details.removeWhere((d) => d.qty == 0 && d.uuid == null);

    //انتخاب رنگ
    if (color != null) {
      selectedColor.value = color;
      int i = selectedInvoice.details.lastIndexWhere(
        (d) => d.wareUuid == selectedWare.uuid && d.colorUuid == color.uuid,
      );
      if (i >= 0) {
        q = selectedInvoice.details[i].qty;
      } else {
        // واحد انتخاب‌شده برای رنگ‌های بعدی ثابت می‌ماند و فقط با لمس
        // واحد دیگر تغییر می‌کند.
        qtyHint.value = "";
      }
    }

    //انتخاب واحد
    if (unit != null) {
      selectedUnit.value = unit;
    }

    //ثبت قیمت و تعداد
    final hasColor = selectedColor.value.uuid != null;
    if ((hasColor || allowNoColor) && selectedUnit.value.isNotEmpty) {
      var p = price.toIntFromFormatted();
      final qtyResult = selectedWare.qtyByPack(selectedUnit.value, q);

      //بروزرسانی تعداد
      int i = selectedInvoice.details.lastIndexWhere(
        (d) =>
            d.colorUuid == selectedColor.value.uuid &&
            d.wareUuid == selectedWare.uuid,
      );
      if (i >= 0) {
        selectedInvoice.details[i].qty = qtyResult;
        selectedInvoice.details[i].price = p;
        selectedInvoice.details[i].salePriceSnapshot = p;
        selectedInvoice.details[i].buyPriceSnapshot ??= selectedWare.buyPrice;
        selectedInvoice.details[i].syncStatus = SyncStatus.pending;
      } else {
        var f = InvoiceDetail(
          ware: selectedWare,
          wareUuid: selectedWare.uuid ?? '',
          qty: qtyResult,
          price: p,
          buyPriceSnapshot: selectedWare.buyPrice,
          salePriceSnapshot: p,
          color: hasColor ? selectedColor.value : null,
          colorUuid: hasColor ? selectedColor.value.uuid : null,
        );
        selectedInvoice.details.add(f);
      }
      if (wareHouse != null) {
        final invoiceDetailIndex = selectedInvoice.details.lastIndexWhere(
          (detail) =>
              detail.wareUuid == selectedWare.uuid &&
              detail.colorUuid == selectedColor.value.uuid,
        );
        if (invoiceDetailIndex < 0) return;
        final invoiceDetail = selectedInvoice.details[invoiceDetailIndex]
          ..wareUuid = selectedWare.uuid ?? ''
          ..colorUuid = selectedColor.value.uuid;
        final alreadySubmittedQty = _submittedQtyForSupply(invoiceDetail);
        final invoiceQtyStillToSupply = math.max(
          0.0,
          qtyResult - alreadySubmittedQty,
        );
        // انتخاب از انبار می‌تواند کل مقدار فاکتور را رزرو کند؛ حتی اگر
        // موجودی فعلی کمتر باشد. در زمان تأیید ارسال، view موجودی خروج کامل
        // را اعمال می‌کند و در صورت نیاز موجودی انبار منفی می‌شود.
        final qtyFromWarehouse = invoiceQtyStillToSupply;
        invoiceDetail.submits.removeWhere(
          (submit) =>
              submit.submitUuid == null &&
              submit.wareHouseUuid == wareHouse.uuid &&
              submit.wareUuid == selectedWare.uuid &&
              submit.colorUuid == selectedColor.value.uuid,
        );
        if (qtyFromWarehouse > 0) {
          invoiceDetail.submits.add(
            SubmitDetail(
              invoiceDetailUuid: invoiceDetail.uuid,
              ware: selectedWare,
              wareHouse: wareHouse,
              color: selectedColor.value,
              wareUuid: selectedWare.uuid ?? '',
              colorUuid: selectedColor.value.uuid,
              wareHouseType: -1,
              supplierUuid: null,
              wareHouseUuid: wareHouse.uuid,
              qty: qtyFromWarehouse,
              weight: qtyFromWarehouse * (selectedWare.unitWeight ?? 0),
            ),
          );
        }
      }
      calculateTotals();

      qtyHint.value = selectedWare.qtyString(qtyResult);
    }
    checkChanges();
    Get.find<WareController>().update([AppGetxId.selectColorInWareDialog]);
    update([
      selectedWare.uuid ?? "",
      AppGetxId.invoiceSelectedColors,
      AppGetxId.invoiceDriverSupplyPanel,
    ]);
  }

  double get maxValidSubmitQty => selectedWareHouse.uuid != null
      ? Get.find<WareHouseController>().getWareQtyByName(
          selectedInvoiceDetail.ware,
          color: selectedInvoiceDetail.color,
        )
      : selectedInvoiceDetail.qty -
            _submittedQtyForSupply(selectedInvoiceDetail);

  calculateSubmitQty(String qty, String price, {String? unit}) {
    var q = double.tryParse(qty) ?? 0.0;

    selectedWare = selectedInvoiceDetail.ware ?? Ware();

    //انتخاب واحد
    if (unit != null) {
      selectedUnit.value = unit;
    }

    //ثبت قیمت و تعداد
    if (selectedUnit.value.isNotEmpty) {
      //محاسبه تعداد بر حسب یکای انتخابی (بسته ، متر ...)
      double qtyResult = selectedWare.qtyByPack(selectedUnit.value, q);
      var p = price.toIntFromFormatted();

      submitOverFlow.value =
          selectedInvoiceDetail.qty -
          _submittedQtyForSupply(selectedInvoiceDetail) -
          qtyResult;

      if (selectedWareHouse.uuid != null) {
        double q = Get.find<WareHouseController>().getWareQtyByName(
          selectedInvoiceDetail.ware,
          color: selectedInvoiceDetail.color,
        );
        submitOverFlow.value = q - qtyResult;
      }

      if (submitOverFlow.value >= 0) {
        tempQty = qtyResult;
        tempPrice = p;
      } else {
        tempQty = 0;
        tempPrice = 0;
      }

      qtyHint.value = selectedWare.qtyString(qtyResult);
    }
    update([selectedInvoiceDetail.uuid ?? "", AppGetxId.invoiceSubmitTotalBox]);
  }

  setSubmitQty(double qty, int price, {SubmitDetail? submitDetail}) {
    //بروزرسانی تعداد

    if (submitDetail != null) {
      submitDetail.qty = qty;
      submitDetail.price = price;
    } else {
      int i = selectedInvoiceDetail.submits.lastIndexWhere(
        (s) =>
            (s.submitUuid == null || s.submitUuid == submitDetail?.uuid) &&
            (selectedWareHouse.uuid != null
                ? s.wareHouseUuid == selectedWareHouse.uuid
                : s.supplierUuid == selectedSupplier.uuid),
      );
      if (i >= 0) {
        selectedInvoiceDetail.submits[i].qty = qty;
        selectedInvoiceDetail.submits[i].price = price;
        selectedInvoiceDetail.submits[i].syncStatus = SyncStatus.pending;
      } else {
        var f = SubmitDetail(
          invoiceDetailUuid: selectedInvoiceDetail.uuid,
          supplier: selectedWareHouse.uuid == null ? selectedSupplier : null,
          // در صورت انتخاب ارسال از انبار تامین کننده خالی می شود
          wareHouseType: selectedWareHouse.uuid == null ? 0 : -1,
          //در صورتی که ارسال از انبار انتخاب شود خروج کالا از انبار است
          wareHouse: selectedWareHouse,
          ware: selectedInvoiceDetail.ware,
          color: selectedInvoiceDetail.color,
          supplierUuid: selectedWareHouse.uuid == null
              ? selectedSupplier.uuid
              : null,
          wareHouseUuid: selectedWareHouse.uuid,
          wareUuid: selectedInvoiceDetail.wareUuid,
          qty: qty,
          price: price,
        );
        selectedInvoiceDetail.submits.add(f);
        i = 0;
      }
    }

    update([selectedInvoiceDetail.uuid ?? "", AppGetxId.invoiceSubmitTotalBox]);
  }

  selectAllSubmitQty(InvoiceDetail invoiceDetail, bool addAll) {
    if (addAll) {
      var f = SubmitDetail(
        invoiceDetailUuid: invoiceDetail.uuid,
        supplier: selectedWareHouse.uuid == null ? selectedSupplier : null,
        // در صورت انتخاب ارسال از انبار تامین کننده خالی می شود
        wareHouseType: selectedWareHouse.uuid == null ? 0 : -1,
        //در صورتی که ارسال از انبار انتخاب شود خروج کالا از انبار است
        wareHouse: selectedWareHouse,
        ware: invoiceDetail.ware,
        color: invoiceDetail.color,
        supplierUuid: selectedWareHouse.uuid == null
            ? selectedSupplier.uuid
            : null,
        wareHouseUuid: selectedWareHouse.uuid,
        wareUuid: invoiceDetail.wareUuid,
        qty: invoiceDetail.qtyRemain,
        price: suggestedPurchasePrice(invoiceDetail.ware ?? Ware()),
      );
      if (selectedWareHouse.uuid != null) {
        double q = Get.find<WareHouseController>().getWareQtyByName(
          invoiceDetail.ware,
          color: invoiceDetail.color,
        );
        if (q >= invoiceDetail.qtyRemain) {
          invoiceDetail.submits.add(f);
        } else {
          Get.snackbar(
            'خطا در انتخاب کالا از انبار',
            'موجودی انبار ${q.toFormattedString()} می باشد.',
          );
        }
      } else {
        invoiceDetail.submits.add(f);
      }
    } else {
      for (var element in selectedInvoice.details) {
        if (element.uuid == invoiceDetail.uuid) {
          element.submits.removeWhere((element) => element.uuid == null);
        }
      }
    }
    update([invoiceDetail.uuid ?? "", AppGetxId.invoiceSubmitTotalBox]);
  }

  Map<Color, double> checkQty(Ware ware) {
    Map<Color, double> result = {};
    for (var d in selectedInvoice.details) {
      if (d.ware?.uuid == ware.uuid &&
          d.qty > 0 &&
          d.syncStatus != SyncStatus.deleted) {
        result[d.color ?? Color()] = d.qty;
      }
    }
    return result;
  }

  deleteDetail(Ware ware, Color color) {
    int i = selectedInvoice.details.lastIndexWhere(
      (d) => d.ware?.uuid == ware.uuid && d.color?.uuid == color.uuid,
    );
    _deleteDetailAt(i, ware.uuid);
  }

  /// Deletes the exact invoice row represented by the UI.
  ///
  /// Matching only by ware/color breaks for no-color wares and can target a
  /// different duplicate row. The detail UUID (or object identity for a new
  /// unsaved row) is the stable key for this action.
  void deleteInvoiceDetail(InvoiceDetail detail) {
    if (detail.invoiceUuid.trim().isNotEmpty &&
        selectedInvoice.uuid != detail.invoiceUuid) {
      final ownerIndex = selectedCustomer.invoices.indexWhere(
        (invoice) => invoice.uuid == detail.invoiceUuid,
      );
      if (ownerIndex >= 0) {
        selectedInvoice = selectedCustomer.invoices[ownerIndex];
      }
    }
    var index = -1;
    final uuid = detail.uuid?.trim() ?? '';
    if (uuid.isNotEmpty) {
      index = selectedInvoice.details.lastIndexWhere(
        (item) => item.uuid == uuid,
      );
    } else {
      index = selectedInvoice.details.lastIndexWhere(
        (item) => identical(item, detail),
      );
      if (index < 0) {
        final colorUuid = detail.colorUuid?.trim() ?? detail.color?.uuid ?? '';
        index = selectedInvoice.details.lastIndexWhere(
          (item) =>
              item.wareUuid == detail.wareUuid &&
              (item.colorUuid?.trim() ?? item.color?.uuid ?? '') == colorUuid &&
              item.syncStatus != SyncStatus.deleted,
        );
      }
    }
    _deleteDetailAt(index, detail.wareUuid);
  }

  void _deleteDetailAt(int index, String? wareUuid) {
    if (index >= 0) {
      if (selectedInvoice.details[index].uuid == null) {
        selectedInvoice.details.removeAt(index);
      } else {
        selectedInvoice.details[index].syncStatus = SyncStatus.deleted;
      }
    }
    selectedInvoice.details.removeWhere((d) => d.qty == 0);
    if (selectedInvoice.uuid?.trim().isNotEmpty == true &&
        !selectedInvoice.isTemp &&
        !selectedInvoice.details.any(
          (detail) => detail.syncStatus != SyncStatus.deleted && detail.qty > 0,
        )) {
      // Do not leave a zero-line invoice behind after its last item is
      // removed. The async persistence keeps the UI action lightweight while
      // retaining the normal pending-delete sync flow.
      _markInvoiceDeletedWhenEmpty(selectedInvoice);
    }
    calculateTotals();
    checkChanges();
    final invoiceUpdateId = selectedInvoice.uuid?.trim() ?? '';
    update([
      wareUuid ?? "",
      if (invoiceUpdateId.isNotEmpty) invoiceUpdateId,
      AppGetxId.invoiceSelectedColors,
      AppGetxId.invoiceDetailList,
      AppGetxId.invoiceDriverSupplyPanel,
    ]);
  }

  Future<void> _markInvoiceDeletedWhenEmpty(Invoice invoice) async {
    final uuid = invoice.uuid?.trim() ?? '';
    if (uuid.isEmpty ||
        invoice.isTemp ||
        invoice.syncStatus == SyncStatus.deleted) {
      return;
    }
    final hasActiveDetails = invoice.details.any(
      (detail) => detail.syncStatus != SyncStatus.deleted && detail.qty > 0,
    );
    if (hasActiveDetails) return;

    invoice.syncStatus = SyncStatus.deleted;
    for (final detail in invoice.details) {
      if (detail.uuid?.trim().isNotEmpty == true) {
        detail.syncStatus = SyncStatus.deleted;
      }
    }

    final submits = await _submitRepository.invoiceSubmits(uuid);
    for (final submit in submits) {
      submit.syncStatus = SyncStatus.deleted;
      for (final detail in submit.details) {
        detail.syncStatus = SyncStatus.deleted;
      }
    }

    await _invoiceRepository.transaction(() async {
      await _invoiceRepository.insertInvoices([invoice]);
      final persistedDetails = invoice.details
          .where((detail) => detail.uuid?.trim().isNotEmpty == true)
          .toList();
      if (persistedDetails.isNotEmpty) {
        await _invoiceRepository.insertInvoiceDetails(persistedDetails);
      }
      if (submits.isNotEmpty) {
        await _submitRepository.insertSubmits(submits);
        final submitDetails = submits
            .expand((submit) => submit.details)
            .toList();
        if (submitDetails.isNotEmpty) {
          await _submitRepository.insertSubmitDetails(submitDetails);
        }
      }
    });

    if (selectedInvoice.uuid == uuid && !identical(selectedInvoice, invoice)) {
      selectedInvoice.syncStatus = SyncStatus.deleted;
    }
    selectedCustomer.invoices.removeWhere((item) => item.uuid == uuid);
    selectedInvoiceCount.value = 0;
    update([
      AppGetxId.invoiceList,
      AppGetxId.invoiceIconBox,
      AppGetxId.invoiceDetailList,
    ]);
    await _refreshCustomerLoadSummary();
  }

  Map<String, double> totalCurrentSubmit() {
    Map<String, double> result = {};
    List<String> supplierUuidTemp = [];

    for (var element in selectedInvoice.details) {
      for (var s in element.submits) {
        if (s.submitUuid == null) {
          supplierUuidTemp.add(s.supplierUuid ?? "");
          result[AppStrings.totalWeight] ??= 0;
          result[AppStrings.qty] ??= 0;
          result[AppStrings.packQty] ??= 0;

          result[AppStrings.totalWeight] =
              result[AppStrings.totalWeight]! +
              (s.qty * (element.ware?.unitWeight ?? 0));
          result[AppStrings.qty] = result[AppStrings.qty]! + s.qty;
          if ((element.ware?.numberPerPack ?? 0) > 0) {
            int pq = (s.qty) ~/ (element.ware!.numberPerPack!);
            result[AppStrings.packQty] =
                result[AppStrings.packQty]! + pq.toDouble();
          }
        }
      }
    }
    supplierUuidTemp = supplierUuidTemp.toSet().toList();
    result[AppStrings.suppliers] ??= 0;
    result[AppStrings.suppliers] = supplierUuidTemp.length.toDouble();

    return result;
  }

  Future<void> selectSupplier(Person supplier) async {
    selectedSupplier = supplier;
    // A previously selected warehouse must not keep the next supplier flow
    // in warehouse mode.
    selectedWareHouse = WareHouse();
    selectedSubmit.address = null;
    selectedSubmit.addressUuid = null;
    invalidateWarehouseSelectionCache();
    final supplierUuid = supplier.uuid;
    if (supplierUuid != null && supplierUuid.isNotEmpty) {
      supplier.submits = await _submitRepository.allSupplierSubmitDetails(
        supplierUuid,
      );
    }
  }

  int suggestedPurchasePrice(Ware ware) {
    final catalogPrice = ware.buyPrice ?? 0;
    return catalogPrice > 0 ? catalogPrice : 0;
  }

  selectWareHouse(WareHouse requestedWarehouse) {
    final warehouseController = Get.find<WareHouseController>();
    final warehouse =
        warehouseController.warehouseInventory.firstWhereOrNull(
          WareHouseController.isActiveWarehouse,
        ) ??
        (WareHouseController.isActiveWarehouse(requestedWarehouse)
            ? requestedWarehouse
            : WareHouse());
    selectedWareHouse = warehouse;
    final warehouseAddress = warehouse.description.trim();
    selectedSubmit.address = warehouseAddress.isEmpty
        ? null
        : Address(
            address: warehouseAddress,
            tag: 'آدرس انبار ${warehouse.name}',
          );
    selectedSubmit.addressUuid = null;
    invalidateWarehouseSelectionCache();
    update([AppGetxId.invoiceDetailList, AppGetxId.invoiceDriverSupplyPanel]);
  }

  List<SubmitDetail> submitDetails() {
    List<SubmitDetail> result = [];
    for (var element in selectedInvoice.details) {
      for (final draft in element.submits.where(
        (s) => s.submitUuid == null && s.qty > 0,
      )) {
        draft.invoiceDetailUuid = element.uuid;
        result.add(draft);
      }
    }
    result.addAll(
      _warehouseMovementDrafts.where((detail) {
        if (detail.submitUuid != null || detail.qty <= 0) return false;
        detail.invoiceDetailUuid ??= _movementInvoiceDetailUuids[detail];
        return true;
      }),
    );
    return result;
  }

  submitByCustomer() {
    selectedSubmit.isByCustomer = !selectedSubmit.isByCustomer;
    if (selectedSubmit.uuid != null) {
      saveSubmit();
    }
    update([AppGetxId.invoiceSubmitTotalBox, selectedSubmit.uuid ?? ""]);
  }

  Future<void> selectDriver(
    Person? driver, {
    String? driverPhone,
    int? fare,
  }) async {
    final resolvedDriverPhone = driver == null
        ? null
        : (driverPhone?.trim().isNotEmpty == true
              ? driverPhone!.trim()
              : driver.phone?.trim().isNotEmpty == true
              ? driver.phone!.trim()
              : driver.phones
                    .firstWhereOrNull(
                      (phone) => phone.phone?.trim().isNotEmpty == true,
                    )
                    ?.phone
                    ?.trim());
    void applyDriver(Submit submit) {
      if (fare != null) submit.fare = fare;
      submit
        ..driver = driver
        ..driverPhone = resolvedDriverPhone
        ..driverUuid = driver?.uuid
        // A selected driver and customer delivery are mutually exclusive.
        ..isByCustomer = false
        ..syncStatus = SyncStatus.pending;
    }

    applyDriver(selectedSubmit);

    if (selectedSubmit.uuid != null) {
      final selectedSubmitUuid = selectedSubmit.uuid;
      // selectSubmit intentionally works on a copy. Keep the submit shown by
      // the invoice list in sync as well, otherwise the database is updated
      // but the card (and the customer's contact list) still holds the old
      // driver until the invoice is opened again.
      final invoiceSubmit = selectedInvoice.submits.firstWhereOrNull(
        (item) => item.uuid == selectedSubmitUuid,
      );
      if (invoiceSubmit != null && !identical(invoiceSubmit, selectedSubmit)) {
        applyDriver(invoiceSubmit);
      }
      await _submitRepository.insertSubmits([selectedSubmit]);
      // The selected submit is already part of selectedInvoice. Reloading the
      // whole invoice here made driver selection wait for several extra DB
      // queries before the card could react.
      update([
        selectedSubmit.uuid ?? '',
        AppGetxId.invoiceSubmitList,
        AppGetxId.invoiceDriverSupplyPanel,
      ]);
    }
  }

  Future<void> confirmDriverForSupplierSms(Submit submit) async {
    if (submit.driver == null) return;

    final supplierController = Get.find<SupplierController>();
    await supplierController.loadSuppliers();
    final suppliers = <Person>[];
    for (final detail in submit.details) {
      final supplier = detail.supplier;
      if (supplier == null) continue;
      final fullSupplier = supplierController.person.firstWhere(
        (item) => item.uuid == supplier.uuid,
        orElse: () => supplier,
      );
      if (!suppliers.any((item) => item.uuid == fullSupplier.uuid)) {
        suppliers.add(fullSupplier);
      }
    }

    final recipientPhones = <String>{};
    for (final supplier in suppliers) {
      recipientPhones.addAll(_supplierSmsRecipientPhones(supplier));
    }
    final message = SmsMessageGenerator.driverForSupplier(
      submit,
      driverPhone: submit.driverPhone,
    );
    if (message.isEmpty || recipientPhones.isEmpty) {
      Get.snackbar(
        'معرفی راننده به تأمین‌کننده',
        'برای این بار، تأمین‌کننده یا شماره مقصد پیامک پیدا نشد.',
      );
      return;
    }

    final confirmed = await Get.dialog<bool>(
      Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('تأیید پیامک معرفی راننده'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'این پیامک برای تأمین‌کننده‌های زیر ارسال شود؟\n${suppliers.map((item) => item.name).join('، ')}',
                ),
                const SizedBox(height: 12),
                Text('شماره مقصد: ${recipientPhones.join('، ')}'),
                const SizedBox(height: 12),
                SelectableText(message),
              ],
            ),
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Get.back(result: true),
              child: const Text('تأیید و ارسال'),
            ),
            TextButton(
              onPressed: () => Get.back(result: false),
              child: const Text('لغو'),
            ),
          ],
        ),
      ),
      barrierDismissible: false,
    );
    if (confirmed == true) {
      await sendSms(submit, [MessageType.driverForSupplier]);
    }
  }

  bool _isSavingSupply = false;
  Future<void> saveSubmit({bool refreshAfterSave = true}) async {
    if (_isSavingSupply) return;
    _isSavingSupply = true;
    try {
      await _saveSubmitAtomic(refreshAfterSave: refreshAfterSave);
    } catch (error) {
      Get.snackbar('ثبت تأمین انجام نشد', error.toString());
      rethrow;
    } finally {
      _isSavingSupply = false;
    }
  }

  Future<void> _saveSubmitAtomic({bool refreshAfterSave = true}) async {
    final newDetails = submitDetails();
    if (newDetails.isEmpty) return;

    // Driverless loads remain unassigned unless the user explicitly selected
    // customer delivery from the driver card.
    if (selectedSubmit.driver != null) selectedSubmit.isByCustomer = false;
    selectedSubmit.driverUuid = selectedSubmit.driver?.uuid;
    selectedSubmit.invoiceUuid = selectedInvoice.uuid;
    final addedWeight = newDetails.fold<double>(
      0,
      (total, detail) =>
          total +
          (detail.wareHouseUuid != null && detail.supplierUuid == null
              ? 0
              : detail.qty * (detail.ware?.unitWeight ?? 0)),
    );
    final isExistingSubmit = selectedSubmit.uuid != null;
    selectedSubmit.weight =
        (isExistingSubmit ? selectedSubmit.weight : 0) + addedWeight;
    final warehouseForSubmit = _warehouseFromSubmitDetails(newDetails);
    if (warehouseForSubmit != null &&
        warehouseForSubmit.description.trim().isNotEmpty) {
      final warehouseAddress = await _saveWarehouseAddressForSubmit(
        warehouseForSubmit,
      );
      selectedSubmit.address = warehouseAddress;
      selectedSubmit.addressUuid = warehouseAddress?.uuid;
    } else {
      selectedSubmit.addressUuid = selectedInvoice.addressUuid;
    }
    final insertedDetails = await _submitRepository.transaction(() async {
      final resultSubmit = await _submitRepository.insertSubmits([
        selectedSubmit,
      ]);
      final submitUuid = selectedSubmit.uuid ?? resultSubmit.first.uuid;
      if (submitUuid == null) throw StateError('Supply was not saved');
      // Persist copies: failed transactions leave the selected drafts retryable.
      final copies = newDetails.map((d) => d.copyWith()).toList();
      _prepareSubmitDetails(copies, submitUuid);
      return _submitRepository.insertSubmitDetails(copies);
    });
    if (insertedDetails.isNotEmpty) {
      for (var detail in selectedInvoice.details) {
        detail.submits.removeWhere(
          (submitDetail) => submitDetail.submitUuid == null,
        );
      }
      _warehouseMovementDrafts.clear();
      _movementInvoiceDetailUuids.clear();
      selectedSubmit = Submit();
      if (refreshAfterSave) await goToInvoice(selectedInvoice);
      if (refreshAfterSave && Get.isRegistered<PersonController>()) {
        await Get.find<PersonController>().refreshPendingLoadCustomers();
      }
    }
  }

  Future<bool> _confirmWarehouseShortage(Submit submit) async {
    if (!Get.isRegistered<WareHouseController>()) return true;

    final warehouseController = Get.find<WareHouseController>();
    await warehouseController.loadWarehouseInventory();

    // Use the product UUID as the primary identity. The submit detail may not
    // have its catalog object hydrated yet, while warehouse stocks always do;
    // comparing a fallback UUID to a "category|name" key would report a false
    // shortage even when the warehouse contains enough stock.
    final requested = <({String warehouseUuid, String itemKey}), double>{};
    final metadata =
        <
          ({String warehouseUuid, String itemKey}),
          ({String group, String name, String color, String unit})
        >{};
    final sourceInvoice =
        selectedCustomer.invoices.firstWhereOrNull(
          (invoice) => invoice.uuid == submit.invoiceUuid,
        ) ??
        (selectedInvoice.uuid == submit.invoiceUuid ? selectedInvoice : null);
    for (final detail in submit.details) {
      if (detail.syncStatus == SyncStatus.deleted ||
          detail.wareHouseType >= 0 ||
          detail.supplierUuid != null ||
          detail.wareHouseUuid != WareHouseController.activeWarehouseUuid ||
          detail.wareHouseUuid?.isNotEmpty != true ||
          detail.wareUuid.isEmpty ||
          detail.qty <= 0) {
        continue;
      }
      final invoiceDetail = sourceInvoice?.details.firstWhereOrNull(
        (item) =>
            detail.matchesInvoiceLine(item.uuid, item.wareUuid, item.colorUuid),
      );
      final ware = detail.ware ?? invoiceDetail?.ware;
      final colorModel = detail.color ?? invoiceDetail?.color;
      final itemKey = detail.wareUuid;
      final key = (warehouseUuid: detail.wareHouseUuid!, itemKey: itemKey);
      var detailQty = detail.qty;
      requested[key] = (requested[key] ?? 0) + detailQty;
      metadata[key] = (
        group: ware?.category?.name.trim() ?? '',
        name: ware?.name ?? detail.wareNameSnapshot ?? 'کالا',
        color: colorModel?.name.trim() ?? '',
        unit: ware?.unit ?? detail.wareUnitSnapshot ?? 'واحد',
      );
    }
    if (requested.isEmpty) return true;

    final shortages =
        <
          ({
            String name,
            String group,
            String color,
            String unit,
            double available,
            double requested,
            double shortage,
          })
        >[];
    for (final entry in requested.entries) {
      final warehouse = warehouseController.warehouseInventory.firstWhereOrNull(
        (item) => item.uuid == WareHouseController.activeWarehouseUuid,
      );
      final available =
          warehouse?.stocks
              .where((stock) => stock.ware?.uuid == entry.key.itemKey)
              .fold<double>(0, (total, stock) => total + stock.qty) ??
          0;
      final shortage = entry.value - math.max(0.0, available);
      if (shortage > 0.000001) {
        final info = metadata[entry.key]!;
        shortages.add((
          group: info.group,
          name: info.name,
          color: info.color,
          unit: info.unit,
          available: math.max(0.0, available),
          requested: entry.value,
          shortage: shortage,
        ));
      }
    }
    if (shortages.isEmpty) return true;

    final dialogHeight = math.max(200.0, math.min(360.0, Get.height * 0.45));
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('هشدار کسر موجودی'),
        content: SizedBox(
          width: 360,
          height: dialogHeight,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'مقدار ارسال از موجودی فعلی انبار بیشتر است. با تأیید، کسری در کاردکس ثبت و سپس موجودی با اصلاح موجودی صفر می‌شود.',
                  textAlign: TextAlign.right,
                ),
                const SizedBox(height: 12),
                ...shortages.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      '${[if (item.group.trim().isNotEmpty) item.group, item.name, if (item.color.trim().isNotEmpty && item.color != AppStrings.noColor) item.color].join(' ')}: موجودی ${item.available.toFormattedString()} ${item.unit}، ارسال ${item.requested.toFormattedString()} ${item.unit}، کسری ${item.shortage.toFormattedString()} ${item.unit}',
                      textAlign: TextAlign.right,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text('انصراف'),
          ),
          FilledButton(
            onPressed: () => Get.back(result: true),
            child: const Text('تأیید ارسال'),
          ),
        ],
      ),
      barrierDismissible: false,
    );
    if (confirmed != true) return false;
    return true;
  }

  /// متن تأیید نهایی بار را از همان جزئیاتی می‌سازد که قرار است ثبت شوند.
  /// کالاهای خریداری‌شده از تأمین‌کننده از برداشت انبار جدا نمایش داده می‌شوند.
  String submitDeliveryConfirmationMessage(Submit submit) {
    final sourceInvoice =
        selectedCustomer.invoices.firstWhereOrNull(
          (invoice) => invoice.uuid == submit.invoiceUuid,
        ) ??
        (selectedInvoice.uuid == submit.invoiceUuid ? selectedInvoice : null);
    final supplierGroups =
        <String, ({String supplier, String company, int amount})>{};
    final warehouseItems =
        <
          String,
          ({String group, String name, String color, String unit, double qty})
        >{};
    final warehouseNames = <String>{};

    for (final detail in submit.details.where(
      (item) => item.syncStatus != SyncStatus.deleted && item.qty > 0,
    )) {
      final invoiceDetail = sourceInvoice?.details.firstWhereOrNull(
        (item) =>
            detail.matchesInvoiceLine(item.uuid, item.wareUuid, item.colorUuid),
      );
      final ware = detail.ware ?? invoiceDetail?.ware;
      final colorModel = detail.color ?? invoiceDetail?.color;
      final supplierUuid = detail.supplierUuid?.trim() ?? '';
      final supplierName = detail.supplier?.name.trim() ?? '';
      if (supplierUuid.isNotEmpty || supplierName.isNotEmpty) {
        final companyName = ware?.category?.factory?.name.trim() ?? '';
        final supplierKey =
            '${supplierUuid.isNotEmpty ? supplierUuid : supplierName}|$companyName';
        final current = supplierGroups[supplierKey];
        supplierGroups[supplierKey] = (
          supplier: supplierName.isEmpty ? 'تأمین‌کننده' : supplierName,
          company: companyName.isEmpty ? 'نامشخص' : companyName,
          amount: (current?.amount ?? 0) + detail.totalPrice,
        );
        continue;
      }

      final isWarehouseItem =
          detail.wareHouseType < 0 || detail.wareHouseUuid?.isNotEmpty == true;
      if (!isWarehouseItem) continue;

      final warehouseName = detail.wareHouse?.name.trim() ?? '';
      if (warehouseName.isNotEmpty) warehouseNames.add(warehouseName);
      final name = ware?.name.trim().isNotEmpty == true
          ? ware!.name.trim()
          : (detail.wareNameSnapshot?.trim().isNotEmpty == true
                ? detail.wareNameSnapshot!.trim()
                : 'کالا');
      final unit = ware?.unit.trim().isNotEmpty == true
          ? ware!.unit.trim()
          : (detail.wareUnitSnapshot?.trim().isNotEmpty == true
                ? detail.wareUnitSnapshot!.trim()
                : 'واحد');
      final group = ware?.category?.name.trim() ?? '';
      final color = colorModel?.name.trim() ?? '';
      final itemKey =
          '${detail.wareHouseUuid ?? ''}|${detail.wareUuid}|${colorModel?.uuid ?? detail.colorUuid ?? ''}';
      final current = warehouseItems[itemKey];
      warehouseItems[itemKey] = (
        group: current?.group ?? group,
        name: current?.name ?? name,
        color: current?.color ?? color,
        unit: current?.unit ?? unit,
        qty: (current?.qty ?? 0) + detail.qty,
      );
    }

    final lines = <String>['با تأیید ارسال موارد زیر تأیید خواهد شد:'];
    var lineNumber = 1;
    for (final group in supplierGroups.values) {
      lines.add(
        '$lineNumber- مبلغ ${group.amount.toFormattedString()} ریال به حساب '
        'تأمین‌کننده ${group.supplier} از شرکت ${group.company} اضافه خواهد شد.',
      );
      lineNumber++;
    }

    if (warehouseItems.isNotEmpty) {
      final items = warehouseItems.values.map((item) {
        final identity = [
          if (item.group.isNotEmpty) item.group,
          item.name,
          if (item.color.isNotEmpty && item.color != AppStrings.noColor)
            item.color,
        ].join(' ');
        return 'تعداد ${item.qty.toFormattedString()} ${item.unit} $identity';
      }).toList();
      final numberedItems = items
          .asMap()
          .entries
          .map((entry) => '${entry.key + 1}-${entry.value}')
          .join('\n');
      final warehouseText = warehouseNames.isEmpty
          ? 'انبار'
          : 'انبار ${warehouseNames.join('، ')}';
      lines.add(
        '$lineNumber- اقلام زیر از موجودی $warehouseText کسر خواهد شد:\n$numberedItems',
      );
    }

    if (lines.length == 1) {
      lines.add('$lineNumber- اطلاعات این بار ثبت خواهد شد.');
    }
    return lines.join('\n');
  }

  WareHouse? _warehouseFromSubmitDetails(List<SubmitDetail> details) {
    for (final detail in details) {
      if (detail.wareHouseUuid != null && detail.wareHouse != null) {
        return detail.wareHouse;
      }
    }
    return null;
  }

  /// آدرس انبار مربوط به انبار است، نه مشتری؛ بنابراین نباید در فهرست
  /// آدرس‌های مشتری ذخیره یا همگام‌سازی شود.
  Future<Address?> _saveWarehouseAddressForSubmit(WareHouse warehouse) async {
    final addressText = warehouse.description.trim();
    if (addressText.isEmpty) return null;
    final warehouseKey = warehouse.uuid?.isNotEmpty == true
        ? warehouse.uuid
        : warehouse.name.trim();
    return Address(
      address: addressText,
      tag: '$warehouseAddressTagPrefix$warehouseKey',
    );
  }

  void _prepareSubmitDetails(List<SubmitDetail> details, String submitUuid) {
    for (final detail in details) {
      detail.wareUuid = detail.ware?.uuid ?? detail.wareUuid;
      detail.colorUuid = detail.color?.uuid ?? detail.colorUuid;
      if (detail.colorUuid?.isEmpty == true) detail.colorUuid = null;
      detail.weight = detail.qty * (detail.ware?.unitWeight ?? 0);
      detail.submitUuid = submitUuid;
    }
  }

  selectSubmit(Submit submit) {
    selectedSubmit = submit.copyWith(details: submit.details);
  }

  changeInvoiceDate(DateTime selected) {
    selectedInvoice.date = selected;
    checkChanges();
    update([AppGetxId.invoiceIconBox]);
  }

  void checkChanges() {
    if (selectedInvoice.uuid == null) {
      final hasDetails = selectedInvoice.details.any(
        (detail) => detail.syncStatus != SyncStatus.deleted && detail.qty > 0,
      );
      final hasSubmits = selectedInvoice.submits.any(
        (submit) =>
            submit.syncStatus != SyncStatus.deleted &&
            submit.details.any(
              (detail) =>
                  detail.syncStatus != SyncStatus.deleted && detail.qty > 0,
            ),
      );
      selectedInvoice.syncStatus = hasDetails || hasSubmits
          ? SyncStatus.pending
          : SyncStatus.synced;
      update([AppGetxId.invoiceSave]);
      return;
    }

    if (selectedInvoice.uuid != null) {
      // مقایسه تاریخ فاکتور
      if (!AppDate.isSameDate(selectedInvoice.date, exInvoice.date)) {
        _markAsPending();
        return;
      }

      // مقایسه پیش فاکتور بودن
      if (selectedInvoice.isTemp != exInvoice.isTemp) {
        _markAsPending();
        return;
      }

      // مقایسه توضیحات
      if (selectedInvoice.desc != exInvoice.desc) {
        _markAsPending();
        return;
      }

      // مقایسه آدرس
      if (selectedInvoice.addressUuid != exInvoice.addressUuid) {
        _markAsPending();
        return;
      }

      // مقایسه ارسال پیامک
      if (selectedInvoice.smsAllow != exInvoice.smsAllow) {
        _markAsPending();
        return;
      }

      // مقایسه تعداد ردیف های جزئیات فاکتور
      if (selectedInvoice.details
              .where((element) => element.syncStatus != SyncStatus.deleted)
              .length !=
          exInvoice.details.length) {
        _markAsPending();
        return;
      }

      for (int i = 0; i < selectedInvoice.details.length; i++) {
        if (selectedInvoice.details[i].wareUuid !=
            exInvoice.details[i].wareUuid) {
          _markAsPending();
          return;
        }
        if (selectedInvoice.details[i].colorUuid !=
            exInvoice.details[i].colorUuid) {
          _markAsPending();
          return;
        }
        if (selectedInvoice.details[i].qty != exInvoice.details[i].qty) {
          _markAsPending();
          return;
        }
        if (selectedInvoice.details[i].price != exInvoice.details[i].price) {
          _markAsPending();
          return;
        }
      }

      // اگر هیچ کدام از شرط‌ها برقرار نبود
      selectedInvoice.syncStatus = SyncStatus.synced;
      update([AppGetxId.invoiceSave]);
    }
  }

  void _markAsPending() {
    selectedInvoice.syncStatus = SyncStatus.pending;
    update([AppGetxId.invoiceSave]);
  }

  changeDiscount(Invoice invoice, double amount) async {
    final previousDiscount = invoice.discount;
    invoice.discount = amount;
    invoice.syncStatus = SyncStatus.pending;
    await _invoiceRepository.insertInvoices([invoice]);
    await Get.find<ReportController>().applyInvoiceDiscountChange(
      invoice,
      previousDiscount,
    );
    if (invoice.customerUuid.isNotEmpty) {
      await Get.find<SyncController>().calculateSummary(invoice.customerUuid);
    }
    selectCustomer(selectedCustomer);
  }

  changeSubmitDelivery(Submit submit) async {
    if (!submit.isTemp) return;
    try {
      if (!await _confirmWarehouseShortage(submit)) return;
      await _submitRepository.transaction(() async {
        final stored = await _submitRepository.getsubmit(submit.uuid);
        if (stored == null) throw StateError('بار ذخیره‌شده پیدا نشد.');
        if (!stored.isTemp) return;
        await _normalizeWarehouseSubmitDetailsForConfirmation(submit);
        await _submitRepository.priceWarehouseDelivery(submit);
        stored.driverUuid = submit.driverUuid;
        stored.driverPhone = submit.driverPhone;
        stored.isByCustomer = submit.isByCustomer;
        stored.addressUuid = submit.addressUuid;
        stored.fare = submit.fare;
        stored.isTemp = false;
        stored.syncStatus = SyncStatus.pending;
        await _submitRepository.insertSubmits([stored]);
      });
      submit.isTemp = false;
    } catch (error) {
      Get.snackbar('ارسال تأیید نشد', _submitDeliveryErrorMessage(error));
      return;
    }
    if (!submit.isTemp && submit.uuid?.isNotEmpty == true) {
      await _submitRepository.deleteSyncedMessagesForSubmit(submit.uuid!);
    }
    // Refresh both warehouse lists after confirming or undoing a delivery.
    if (Get.isRegistered<WareHouseController>()) {
      final warehouseController = Get.find<WareHouseController>();
      await warehouseController.loadWareHouseWares();
      await warehouseController.loadWarehouseInventory();
      invalidateWarehouseSelectionCache();
    }
    if (Get.isRegistered<PersonController>()) {
      await _refreshCustomerLoadSummary();
    }
    // Refresh the invoice aggregate as well. The confirmation changes the
    // submit row, but the invoice details keep their submittedQty snapshot
    // until they are reloaded; without this, the remaining-weight label and
    // the supply button can stay stale for this invoice.
    await goToInvoice(selectedInvoice);
    final supplierUuids = submit.details
        .where(
          (detail) =>
              detail.syncStatus != SyncStatus.deleted &&
              detail.wareHouseType >= 0 &&
              detail.supplierUuid?.isNotEmpty == true,
        )
        .map((detail) => detail.supplierUuid!)
        .toSet();
    for (final supplierUuid in supplierUuids) {
      await Get.find<SyncController>().calculateSummary(supplierUuid);
      if (Get.isRegistered<SupplierController>()) {
        await Get.find<SupplierController>().refreshSupplierAfterSubmit(
          supplierUuid,
        );
      }
    }
    update([submit.uuid ?? ""]);
  }

  String _submitDeliveryErrorMessage(Object error) {
    final raw = error.toString();
    if (raw.contains('supply_dispatch_event.detail_uuid')) {
      return 'این بار قبلاً در سوابق ارسال ثبت شده است. برنامه را کامل ببندید و دوباره باز کنید.';
    }
    if (raw.contains('SUPPLY_LIMIT_EXCEEDED')) {
      return 'مقدار تأمین‌شده از مقدار فاکتور بیشتر است.';
    }
    if (raw.contains('SUPPLY_INVALID_INVOICE_LINE')) {
      return 'ردیف کالا در فاکتور معتبر نیست؛ ابتدا فاکتور را دوباره باز کنید.';
    }
    if (raw.contains('SUPPLY_LEGACY_REVIEW_REQUIRED')) {
      return 'ساختار قدیمی این بار نیاز به بازبینی دارد.';
    }
    if (raw.length <= 240) return raw;
    return '${raw.substring(0, 237)}...';
  }

  /// Moves a confirmed load back to the waiting-for-delivery state.
  ///
  /// This is intentionally separate from [changeSubmitDelivery], which
  /// confirms a temporary load and prices its warehouse movement.
  Future<void> changeSubmitToPending(Submit submit) async {
    if (submit.isTemp || submit.uuid?.isNotEmpty != true) return;

    final supplierUuids = submit.details
        .where(
          (detail) =>
              detail.syncStatus != SyncStatus.deleted &&
              detail.wareHouseType >= 0 &&
              detail.supplierUuid?.isNotEmpty == true,
        )
        .map((detail) => detail.supplierUuid!)
        .toSet();

    try {
      await _submitRepository.transaction(() async {
        final stored = await _submitRepository.getsubmit(submit.uuid!);
        if (stored == null) throw StateError('بار ذخیره‌شده پیدا نشد.');
        if (stored.isTemp) return;
        stored.isTemp = true;
        stored.syncStatus = SyncStatus.pending;
        await _submitRepository.insertSubmits([stored]);
      });
      submit.isTemp = true;
      submit.syncStatus = SyncStatus.pending;
    } catch (error) {
      Get.snackbar('تغییر وضعیت بار انجام نشد', error.toString());
      return;
    }

    if (Get.isRegistered<WareHouseController>()) {
      final warehouseController = Get.find<WareHouseController>();
      await warehouseController.loadWareHouseWares();
      await warehouseController.loadWarehouseInventory();
      invalidateWarehouseSelectionCache();
    }
    if (Get.isRegistered<PersonController>()) {
      await _refreshCustomerLoadSummary();
    }
    await goToInvoice(selectedInvoice);
    for (final supplierUuid in supplierUuids) {
      await Get.find<SyncController>().calculateSummary(supplierUuid);
      if (Get.isRegistered<SupplierController>()) {
        await Get.find<SupplierController>().refreshSupplierAfterSubmit(
          supplierUuid,
        );
      }
    }
    update([submit.uuid ?? ""]);
  }

  Future<void> _normalizeWarehouseSubmitDetailsForConfirmation(
    Submit submit,
  ) async {
    if (!Get.isRegistered<WareHouseController>()) return;
    final warehouseController = Get.find<WareHouseController>();
    final changedDetails = <SubmitDetail>[];

    for (final detail in List<SubmitDetail>.from(submit.details)) {
      if (detail.syncStatus == SyncStatus.deleted ||
          detail.wareHouseType >= 0 ||
          detail.supplierUuid != null ||
          detail.wareHouseUuid != WareHouseController.activeWarehouseUuid ||
          detail.wareHouseUuid?.isNotEmpty != true) {
        continue;
      }

      final warehouse = warehouseController.warehouseInventory.firstWhereOrNull(
        (item) => item.uuid == WareHouseController.activeWarehouseUuid,
      );
      final sourceStock = warehouse?.stocks
          .where(
            (stock) =>
                stock.qty > 0 &&
                _sameWarehouseColor(stock.color, detail.color) &&
                (stock.ware?.uuid == detail.wareUuid ||
                    _sameWarehouseItem(
                      stock.ware,
                      detail.ware,
                      firstColor: stock.color,
                      secondColor: detail.color,
                    )),
          )
          .toList()
          .firstOrNull;
      final sourceWare = sourceStock?.ware;
      if (sourceWare?.uuid?.isNotEmpty != true) continue;

      final sourceColorUuid = sourceStock?.color?.uuid;
      final detailColorUuid = detail.colorUuid ?? '';
      final sameVariant =
          sourceWare!.uuid == detail.wareUuid &&
          (sourceColorUuid ?? '') == detailColorUuid;
      if (sameVariant) continue;

      // Keep the invoice-linked row with the invoice product identifiers.
      // Add a separate warehouse movement with the actual stock identifiers
      // so pricing and the warehouse balance use the matching stock variant.
      final warehouseUuid = detail.wareHouseUuid;
      detail.wareHouseUuid = null;
      detail.wareHouse = null;
      detail.warehouseCostFinal = null;
      detail.syncStatus = SyncStatus.pending;
      changedDetails.add(detail);

      final movement = SubmitDetail(
        submitUuid: submit.uuid,
        wareHouseUuid: warehouseUuid,
        wareHouse: warehouse,
        wareHouseType: -1,
        supplierUuid: null,
        wareUuid: sourceWare.uuid ?? '',
        colorUuid: sourceColorUuid,
        ware: sourceWare,
        color: sourceStock?.color,
        qty: detail.qty,
        price: sourceWare.buyPrice ?? detail.price,
        weight: detail.weight,
        syncStatus: SyncStatus.pending,
      );
      submit.details.add(movement);
      changedDetails.add(movement);
    }

    if (changedDetails.isNotEmpty) {
      await _submitRepository.insertSubmitDetails(changedDetails);
    }
  }

  Future<void> changeSubmitConfirmationDate(
    Submit submit,
    DateTime selected,
  ) async {
    submit.date = selected;
    submit.syncStatus = SyncStatus.pending;
    await _submitRepository.insertSubmits([submit]);

    if (Get.isRegistered<PersonController>()) {
      await _refreshCustomerLoadSummary();
    } else if (selectedInvoice.customerUuid.isNotEmpty) {
      await Get.find<SyncController>().calculateSummary(
        selectedInvoice.customerUuid,
      );
    }

    final supplierUuids = submit.details
        .where(
          (detail) =>
              detail.syncStatus != SyncStatus.deleted &&
              detail.wareHouseType >= 0 &&
              detail.supplierUuid?.isNotEmpty == true,
        )
        .map((detail) => detail.supplierUuid!)
        .toSet();
    for (final supplierUuid in supplierUuids) {
      await Get.find<SyncController>().calculateSummary(supplierUuid);
      if (Get.isRegistered<SupplierController>()) {
        await Get.find<SupplierController>().refreshSupplierAfterSubmit(
          supplierUuid,
        );
      }
    }

    update([submit.uuid ?? "", AppGetxId.invoiceDriverSupplyPanel]);
  }

  Widget _factoryReplacementPicker(
    BuildContext context,
    String sourceKey,
    Factory sourceFactory,
    List<Factory> availableFactories,
    Factory? selectedFactory,
    void Function(String sourceKey, Factory replacement) onChanged,
    bool showAddress,
  ) {
    final options = <String, Factory>{sourceKey: sourceFactory};
    for (final factory in availableFactories) {
      options.putIfAbsent(
        SmsMessageGenerator.factoryKey(factory),
        () => factory,
      );
    }
    final selected = selectedFactory ?? sourceFactory;
    final address = selected.address?.trim() ?? '';
    final shortAddress = address.length > 56
        ? '${address.substring(0, 56)}…'
        : address;

    return Card(
      margin: const EdgeInsets.only(top: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: options.length <= 1
            ? null
            : () async {
                final replacement = await showDialog<Factory>(
                  context: context,
                  builder: (dialogContext) => AlertDialog(
                    title: const Text('انتخاب کارخانه'),
                    content: SizedBox(
                      width: double.maxFinite,
                      child: ListView(
                        shrinkWrap: true,
                        children: options.values
                            .map(
                              (factory) => ListTile(
                                leading: const Icon(Icons.factory_outlined),
                                title: Text(factory.name),
                                subtitle: showAddress
                                    ? Text(
                                        factory.address?.trim() ?? '',
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      )
                                    : null,
                                onTap: () =>
                                    Navigator.pop(dialogContext, factory),
                              ),
                            )
                            .toList(growable: false),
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
                if (replacement != null) {
                  onChanged(sourceKey, replacement);
                }
              },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              const Icon(Icons.factory_outlined),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      selected.name,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    if (showAddress)
                      Text(
                        shortAddress.isEmpty ? 'آدرس ثبت نشده' : shortAddress,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12),
                      ),
                  ],
                ),
              ),
              if (options.length > 1)
                const Icon(Icons.touch_app_outlined, size: 20),
            ],
          ),
        ),
      ),
    );
  }

  void _hydrateSubmitDetailInvoiceIdentity(Submit submit) {
    for (final submitDetail in submit.details) {
      final candidates = selectedInvoice.details
          .where(
            (invoiceDetail) =>
                invoiceDetail.wareUuid == submitDetail.wareUuid &&
                (invoiceDetail.colorUuid ?? '') ==
                    (submitDetail.colorUuid ?? ''),
          )
          .toList();
      final sameWareDetails = selectedInvoice.details
          .where(
            (invoiceDetail) => invoiceDetail.wareUuid == submitDetail.wareUuid,
          )
          .toList();
      final invoiceDetail = candidates.length == 1
          ? candidates.single
          : (submitDetail.colorUuid?.trim().isEmpty == true &&
                    sameWareDetails.length == 1
                ? sameWareDetails.single
                : null);
      if (invoiceDetail == null) continue;

      submitDetail.invoiceDetailUuid ??= invoiceDetail.uuid;
      submitDetail.ware = invoiceDetail.ware;
      submitDetail.color = invoiceDetail.color;
      submitDetail.colorUuid = invoiceDetail.colorUuid;
    }
  }

  Future<void> sendSms(Submit submit, List<MessageType> selectedTypes) async {
    if (selectedTypes.isEmpty) return;
    _hydrateSubmitDetailInvoiceIdentity(submit);
    // Retired destination types are ignored so old selections can never
    // generate factory/customer-address messages for the wrong recipient.
    selectedTypes = selectedTypes
        .where(
          (type) =>
              type != MessageType.customerAddressForSupplier &&
              type != MessageType.factoryForCustomer,
        )
        .toList();
    if (selectedTypes.isEmpty) return;
    final personController = Get.find<PersonController>();
    // Use the customer bound to this invoice; the person controller can still
    // hold a different profile after navigating between customer screens.
    final customer = selectedCustomer;
    if (customer.uuid?.isNotEmpty == true && customer.selectedPhone == null) {
      // Some entry points load the invoice before loading the customer's
      // phone rows. Refresh the same object so the final SMS body has the
      // selected/primary number, not only the preview's cached value.
      await personController.selectPerson(person: customer);
    }
    if (selectedTypes.contains(MessageType.customerForDriver)) {
      await _resolveSubmitCustomerAddress(submit);
    }
    var customerAddressesForSms = <Address>[];
    String? selectedCustomerAddressForSms;
    if (selectedTypes.contains(MessageType.listForCustomer)) {
      final addressUuids = <String>{
        if (submit.addressUuid?.trim().isNotEmpty == true)
          submit.addressUuid!.trim(),
        if (selectedInvoice.addressUuid?.trim().isNotEmpty == true)
          selectedInvoice.addressUuid!.trim(),
      };
      if (customer.uuid?.isNotEmpty == true &&
          (customer.addresses.isEmpty ||
              addressUuids.any(
                (uuid) => !customer.addresses.any((item) => item.uuid == uuid),
              ))) {
        await personController.selectPerson(person: customer);
      }
      customerAddressesForSms = customer.addresses
          .where(isCustomerOwnedAddress)
          .toList(growable: false);
      if (customerAddressesForSms.length > 1) {
        selectedCustomerAddressForSms = _selectedCustomerAddressForSms(
          submit,
          customerAddressesForSms,
        );
      }
    }
    final selectedDriverUuid = submit.driver?.uuid ?? submit.driverUuid;
    if (selectedDriverUuid?.isNotEmpty == true) {
      final fullDriver = await personController.driverByUuid(
        selectedDriverUuid!,
      );
      if (fullDriver != null) submit.driver = fullDriver;
    }
    final cancelledDriverName = submit.driver?.name;
    final supplierController = Get.find<SupplierController>();
    final driverPhone = submit.driverPhone?.trim().isNotEmpty == true
        ? submit.driverPhone!.trim()
        : submit.driver?.phone?.trim();
    const driverRequiredTypes = <MessageType>{
      MessageType.factoryForDriver,
      MessageType.listForDriver,
      MessageType.customerForDriver,
      MessageType.supplierPhoneForDriver,
      MessageType.driverForCustomer,
      MessageType.driverForSupplier,
      MessageType.cancelDriverForSupplier,
    };
    final hasSelectedDriver =
        submit.driver != null ||
        submit.driverUuid?.trim().isNotEmpty == true ||
        submit.driverPhone?.trim().isNotEmpty == true;
    if (!hasSelectedDriver) {
      final blockedTypes = selectedTypes
          .where(driverRequiredTypes.contains)
          .toList(growable: false);
      if (blockedTypes.isNotEmpty) {
        selectedTypes = selectedTypes
            .where((type) => !driverRequiredTypes.contains(type))
            .toList();
        Get.snackbar(
          'ارسال پیامک',
          'راننده انتخاب نشده است؛ پیامک‌های وابسته به راننده ارسال نمی‌شوند.',
        );
        if (selectedTypes.isEmpty) return;
      }
    }
    final shouldCancelDriver = selectedTypes.contains(
      MessageType.cancelDriverForSupplier,
    );
    final driverPhoneMatchesCustomer =
        driverPhone != null && _sameSmsPhone(driverPhone, customer.phone);
    final hasDriverMessage = selectedTypes.any(
      (type) =>
          type == MessageType.customerForDriver ||
          type == MessageType.factoryForDriver ||
          type == MessageType.listForDriver ||
          type == MessageType.supplierPhoneForDriver,
    );
    if (driverPhoneMatchesCustomer && hasDriverMessage) {
      final confirmed = await Get.dialog<bool>(
        Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: const Text('شمارهٔ راننده و مشتری یکسان است'),
            content: Text(
              'شمارهٔ مقصد ${driverPhone!} است و برای مشتری هم ثبت شده. '
              'اگر راننده از همین شماره استفاده می‌کند، ارسال را تأیید کنید.',
            ),
            actions: [
              TextButton(
                onPressed: () => Get.back(result: false),
                child: const Text('لغو'),
              ),
              ElevatedButton(
                onPressed: () => Get.back(result: true),
                child: const Text('تأیید ارسال'),
              ),
            ],
          ),
        ),
        barrierDismissible: false,
      );
      if (confirmed != true) return;
    }
    if (selectedTypes.contains(MessageType.driverForSupplier) ||
        selectedTypes.contains(MessageType.supplierPhoneForDriver) ||
        selectedTypes.contains(MessageType.listForSupplier) ||
        selectedTypes.contains(MessageType.cancelDriverForSupplier)) {
      await supplierController.loadSuppliers();
    }
    List<Person> suppliers = [];
    List<Message> messages = [];
    final factoryReplacements = <String, Factory>{};
    final includeFactoryAddress = selectedTypes.contains(
      MessageType.factoryForDriver,
    );
    final includeInvoiceItems = selectedTypes.contains(
      MessageType.listForDriver,
    );
    final hasDriverLoadMessage = includeFactoryAddress || includeInvoiceItems;
    final driverLoadMessageType = includeFactoryAddress
        ? MessageType.factoryForDriver
        : MessageType.listForDriver;
    final factorySources = hasDriverLoadMessage
        ? SmsMessageGenerator.factorySources(
            submit,
            requireFactoryAddress: false,
          )
        : <Factory>[];
    var availableFactories = <Factory>[];
    if (factorySources.isNotEmpty && Get.isRegistered<WareController>()) {
      final wareController = Get.find<WareController>();
      await wareController.loadFactories();
      availableFactories = wareController.factories
          .where(
            (factory) =>
                factory.isActive && factory.address?.trim().isNotEmpty == true,
          )
          .toList(growable: false);
    }
    // جزئیات قدیمی فاکتور ممکن است فقط نام کارخانه را داشته باشند و
    // آدرسِ کارخانهٔ به‌روز در خودِ رکورد جزئیات ذخیره نشده باشد. در این
    // حالت از کارخانهٔ فعالِ موجود در فهرست کارخانه‌ها استفاده کن تا
    // آدرس در پیامک راننده حذف نشود.
    for (final sourceFactory in factorySources) {
      if (sourceFactory.address?.trim().isNotEmpty == true) continue;

      Factory? replacement;
      final sourceUuid = sourceFactory.uuid?.trim() ?? '';
      final sourceName = sourceFactory.name.trim();
      for (final factory in availableFactories) {
        final sameUuid =
            sourceUuid.isNotEmpty && factory.uuid?.trim() == sourceUuid;
        final sameName =
            sourceName.isNotEmpty && factory.name.trim() == sourceName;
        if (sameUuid || sameName) {
          replacement = factory;
          break;
        }
      }
      if (replacement != null) {
        factoryReplacements[SmsMessageGenerator.factoryKey(sourceFactory)] =
            replacement;
      }
    }
    for (var element in submit.details) {
      final supplier = element.supplier;
      if (supplier == null) continue;
      final fullSupplier = supplierController.person.firstWhere(
        (item) => item.uuid == supplier.uuid,
        orElse: () => supplier,
      );
      if (!suppliers.any((item) => item.uuid == fullSupplier.uuid)) {
        suppliers.add(fullSupplier);
      }
    }

    if (driverPhone?.isNotEmpty == true && hasDriverLoadMessage) {
      final loadMessages = SmsMessageGenerator.driverLoadMessages(
        submit,
        includeFactoryAddress: includeFactoryAddress,
        includeInvoiceItems: includeInvoiceItems,
        replacements: factoryReplacements,
      );
      for (final message in loadMessages) {
        messages.add(
          Message(
            type: driverLoadMessageType,
            personUuid: submit.driverUuid ?? '',
            phone: driverPhone,
            message: message,
            submitUuid: submit.uuid ?? '',
          ),
        );
      }
    }

    for (final element in selectedTypes) {
      switch (element) {
        case MessageType.fareForDriver:
          // Generated only after the customer introduction has been sent.
          break;
        case MessageType.customerAddressForSupplier:
          // Retained only for backwards compatibility with old records.
          // sendSms filters this retired type before reaching the switch.
          break;

        case MessageType.factoryForDriver:
          // The factory-address and invoice-items options are combined above
          // so selecting both never creates two driver SMS messages.
          break;

        case MessageType.listForDriver:
          // Handled together with factoryForDriver above.
          break;

        case MessageType.customerForDriver:
          if (driverPhone?.isNotEmpty == true) {
            messages.add(
              Message(
                type: element,
                personUuid: submit.driverUuid ?? '',
                phone: driverPhone,
                message: SmsMessageGenerator.customerForDriver(
                  submit,
                  customer.name,
                  customer.selectedPhone ?? '',
                ),
                submitUuid: submit.uuid ?? '',
              ),
            );
          }
          break;

        case MessageType.cancelDriverForSupplier:
          for (final supplier in suppliers) {
            for (final phone in _supplierSmsRecipientPhones(supplier)) {
              messages.add(
                Message(
                  type: element,
                  personUuid: supplier.uuid ?? '',
                  phone: phone,
                  message: SmsMessageGenerator.cancelDriverForSupplier(
                    driverName: cancelledDriverName,
                    driverPhone: driverPhone,
                  ),
                  submitUuid: submit.uuid ?? '',
                ),
              );
            }
          }
          break;

        case MessageType.driverForCustomer:
          if (customer.phone?.isNotEmpty == true) {
            messages.add(
              Message(
                type: element,
                personUuid: customer.uuid ?? '',
                phone: customer.phone!,
                message: SmsMessageGenerator.driverForCustomer(
                  submit,
                  driverPhone: driverPhone,
                ),
                submitUuid: submit.uuid ?? '',
              ),
            );
          }
          break;

        case MessageType.factoryForCustomer:
          // Retained only for backwards compatibility; factory messages are
          // never sent to customers.
          break;

        case MessageType.driverForSupplier:
          var m = SmsMessageGenerator.driverForSupplier(
            submit,
            driverPhone: driverPhone,
          );
          suppliers.forEach((s) {
            for (final phone in _supplierSmsRecipientPhones(s)) {
              messages.add(
                Message(
                  type: element,
                  personUuid: s.uuid ?? '',
                  message: m,
                  phone: phone,
                  submitUuid: submit.uuid ?? '',
                ),
              );
            }
          });
          break;

        case MessageType.supplierPhoneForDriver:
          if (driverPhone?.isNotEmpty == true) {
            for (final supplier in suppliers) {
              final message = SmsMessageGenerator.supplierPhoneForDriver(
                supplier,
              );
              if (message.isEmpty) continue;
              messages.add(
                Message(
                  type: element,
                  personUuid: submit.driverUuid ?? '',
                  phone: driverPhone,
                  message: message,
                  submitUuid: submit.uuid ?? '',
                ),
              );
            }
          }
          break;

        case MessageType.listForSupplier:
          suppliers.forEach((s) {
            for (final phone in _supplierSmsRecipientPhones(s)) {
              messages.add(
                Message(
                  type: element,
                  personUuid: s.uuid ?? '',
                  phone: phone,
                  message: SmsMessageGenerator.listForSupplier(
                    selectedInvoice,
                    submit,
                    customer,
                    s,
                  ),
                  submitUuid: submit.uuid ?? '',
                ),
              );
            }
          });
          break;

        case MessageType.listForDriver:
          // Handled together with factoryForDriver above so the selected
          // driver-load parts are sent as one message per factory.
          break;

        case MessageType.listForCustomer:
          if (customer.phone?.isNotEmpty == true) {
            messages.add(
              Message(
                type: element,
                personUuid: customer.uuid ?? '',
                phone: customer.phone!,
                message: SmsMessageGenerator.listForCustomer(
                  selectedInvoice,
                  submit,
                ),
                submitUuid: submit.uuid ?? '',
              ),
            );
            final deliveryAddress = selectedCustomerAddressForSms;
            if (customerAddressesForSms.length > 1 &&
                deliveryAddress?.isNotEmpty == true) {
              messages.add(
                Message(
                  type: element,
                  personUuid: customer.uuid ?? '',
                  phone: customer.phone!,
                  message: SmsMessageGenerator.customerDeliveryAddress(
                    deliveryAddress!,
                  ),
                  submitUuid: submit.uuid ?? '',
                ),
              );
            }
          }
          break;

        case MessageType.customerAlert:
          break;
        case MessageType.customerWelcome:
          if (customer.phone?.isNotEmpty == true) {
            messages.add(
              Message(
                type: element,
                personUuid: customer.uuid ?? '',
                phone: customer.phone!,
                message: SmsMessageGenerator.customerWelcome(),
              ),
            );
          }
          break;
        case MessageType.invoiceSave:
          if (customer.phone?.isNotEmpty == true) {
            messages.add(
              Message(
                type: element,
                personUuid: customer.uuid ?? '',
                phone: customer.phone!,
                invoiceUuid: selectedInvoice.uuid,
                message: SmsMessageGenerator.invoiceLink(
                  customer,
                  selectedInvoice,
                ),
              ),
            );
          }
          break;
      }
    }

    final driverAddressMessages = messages
        .where(
          (message) =>
              message.type == MessageType.factoryForDriver ||
              message.type == MessageType.listForDriver ||
              message.type == MessageType.customerForDriver,
        )
        .toList();
    if (driverAddressMessages.isNotEmpty) {
      final confirmed = await Get.dialog<bool>(
        Directionality(
          textDirection: TextDirection.rtl,
          child: StatefulBuilder(
            builder: (context, setState) {
              final factoryMessageIndexes = messages
                  .asMap()
                  .entries
                  .where(
                    (entry) =>
                        entry.value.type == MessageType.factoryForDriver ||
                        entry.value.type == MessageType.listForDriver,
                  )
                  .map((entry) => entry.key)
                  .toList(growable: false);

              void replaceFactory(String sourceKey, Factory replacement) {
                factoryReplacements[sourceKey] = replacement;
                final regenerated = SmsMessageGenerator.driverLoadMessages(
                  submit,
                  includeFactoryAddress: includeFactoryAddress,
                  includeInvoiceItems: includeInvoiceItems,
                  replacements: factoryReplacements,
                );
                if (factoryMessageIndexes.isEmpty) return;
                final firstFactoryIndex = factoryMessageIndexes.first;
                final template = messages[firstFactoryIndex];
                messages.removeWhere(
                  (message) =>
                      message.type == MessageType.factoryForDriver ||
                      message.type == MessageType.listForDriver,
                );
                final replacementMessages = regenerated
                    .map(
                      (message) => Message(
                        type: driverLoadMessageType,
                        personUuid: template.personUuid,
                        phone: template.phone,
                        message: message,
                        submitUuid: template.submitUuid,
                      ),
                    )
                    .toList(growable: false);
                final insertIndex = firstFactoryIndex
                    .clamp(0, messages.length)
                    .toInt();
                messages.insertAll(insertIndex, replacementMessages);
                driverAddressMessages
                  ..clear()
                  ..addAll(
                    messages.where(
                      (message) =>
                          message.type == MessageType.factoryForDriver ||
                          message.type == MessageType.listForDriver ||
                          message.type == MessageType.customerForDriver,
                    ),
                  );
                setState(() {});
              }

              Widget messagePreview(Message message) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12),
                    if (driverAddressMessages.length > 1)
                      Text(
                        message.type.label,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    SelectableText(message.message),
                    if (message.phone?.trim().isNotEmpty == true)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text('گیرنده: ${message.phone!.trim()}'),
                      ),
                  ],
                );
              }

              final factoryPickers = factorySources
                  .map((sourceFactory) {
                    final sourceKey = SmsMessageGenerator.factoryKey(
                      sourceFactory,
                    );
                    return _factoryReplacementPicker(
                      context,
                      sourceKey,
                      sourceFactory,
                      availableFactories,
                      factoryReplacements[sourceKey],
                      replaceFactory,
                      includeFactoryAddress,
                    );
                  })
                  .toList(growable: false);

              return AlertDialog(
                title: const Text('تأیید ارسال پیامک راننده'),
                content: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('پیش‌نمایش پیامک‌های انتخاب‌شده:'),
                      if (factorySources.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        const Text(
                          'در صورت نیاز، کارخانهٔ جایگزین را انتخاب کنید:',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        ...factoryPickers,
                      ],
                      for (final message in driverAddressMessages)
                        messagePreview(message),
                    ],
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Get.back(result: false),
                    child: const Text('انصراف'),
                  ),
                  ElevatedButton(
                    onPressed: () => Get.back(result: true),
                    child: const Text('تأیید و ارسال'),
                  ),
                ],
              );
            },
          ),
        ),
        barrierDismissible: false,
      );
      if (confirmed != true) return;
    }

    if (shouldCancelDriver) {
      final cancellationMessages = messages
          .where(
            (message) => message.type == MessageType.cancelDriverForSupplier,
          )
          .toList();
      final cancellationBody = SmsMessageGenerator.cancelDriverForSupplier(
        driverName: cancelledDriverName,
        driverPhone: driverPhone,
      );
      final cancellationRecipients = cancellationMessages
          .map((message) => message.phone?.trim() ?? '')
          .where((phone) => phone.isNotEmpty)
          .toSet()
          .join('، ');
      final hasCancellationRecipients = cancellationRecipients.isNotEmpty;
      final cancelledDriverLabel =
          cancelledDriverName?.trim().isNotEmpty == true
          ? 'راننده ${cancelledDriverName!.trim()}'
          : 'راننده انتخاب‌شده';
      final confirmed = await Get.dialog<bool>(
        Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: const Text('تأیید لغو راننده'),
            content: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    hasCancellationRecipients
                        ? '$cancelledDriverLabel از بار حذف می‌شود. آیا پیامک لغو برای تأمین‌کننده ارسال شود؟'
                        : '$cancelledDriverLabel از بار حذف شود؟ شمارهٔ پیامکی برای تأمین‌کننده ثبت نشده است.',
                  ),
                  const SizedBox(height: 12),
                  const Text('متن پیامک:'),
                  const SizedBox(height: 4),
                  SelectableText(cancellationBody),
                  if (hasCancellationRecipients) ...[
                    const SizedBox(height: 12),
                    Text('گیرنده: $cancellationRecipients'),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Get.back(result: false),
                child: Text(
                  hasCancellationRecipients ? 'خیر، فقط حذف شود' : 'انصراف',
                ),
              ),
              ElevatedButton(
                onPressed: () => Get.back(result: true),
                child: Text(
                  hasCancellationRecipients
                      ? 'حذف و ارسال پیامک'
                      : 'بلی، حذف شود',
                ),
              ),
            ],
          ),
        ),
        barrierDismissible: false,
      );
      // "خیر" means do not send the cancellation SMS; it must not cancel the
      // actual removal. The old implementation returned here, leaving the
      // driver_uuid in the submit and therefore keeping the driver in the
      // customer's contact information.
      if (confirmed != true && !hasCancellationRecipients) return;
      if (confirmed != true) {
        selectedTypes = selectedTypes
            .where((type) => type != MessageType.cancelDriverForSupplier)
            .toList();
      }

      submit
        ..driver = null
        ..driverUuid = null
        ..driverPhone = null
        ..isByCustomer = false
        ..syncStatus = SyncStatus.pending;
      await _submitRepository.insertSubmits([submit]);
      for (final invoiceSubmit in selectedInvoice.submits) {
        if (invoiceSubmit.uuid != submit.uuid ||
            identical(invoiceSubmit, submit)) {
          continue;
        }
        invoiceSubmit
          ..driver = null
          ..driverUuid = null
          ..driverPhone = null
          ..isByCustomer = false
          ..syncStatus = SyncStatus.pending;
      }
      if (selectedSubmit.uuid == submit.uuid &&
          !identical(selectedSubmit, submit)) {
        selectedSubmit
          ..driver = null
          ..driverUuid = null
          ..driverPhone = null
          ..isByCustomer = false
          ..syncStatus = SyncStatus.pending;
      }
      update([
        submit.uuid ?? '',
        AppGetxId.invoiceSubmitList,
        AppGetxId.invoiceDriverSupplyPanel,
      ]);
    }

    if (submit.fare > 0 &&
        driverPhone?.isNotEmpty == true &&
        messages.any(
          (message) => message.type == MessageType.driverForCustomer,
        )) {
      messages.add(
        Message(
          type: MessageType.fareForDriver,
          personUuid: submit.driverUuid ?? '',
          phone: driverPhone,
          message: SmsMessageGenerator.fareForDriver(submit),
          submitUuid: submit.uuid ?? '',
        ),
      );
    }
    var customerIntroductionSent = false;
    var sentCount = 0;
    var failedCount = 0;
    final sentRecipients = <String>{};
    for (var m in messages) {
      if (m.type == MessageType.fareForDriver && !customerIntroductionSent)
        continue;
      if (m.phone?.isNotEmpty == true && m.message.isNotEmpty) {
        m.invoiceUuid = selectedInvoice.uuid;
        final routedPhone = await SmsHelper.routedRecipient(m.phone!);
        // مقصد را قبل از ارسال عوض می‌کنیم تا هیچ نوع پیامکی، از جمله
        // «شمارهٔ تأمین‌کننده برای راننده»، به شمارهٔ اصلی نرود.
        m.phone = routedPhone;
        final result = await SmsHelper.sendSms(
          number: routedPhone,
          message: m.message,
          title: _smsTestTitle(m.type),
        );
        if (result) {
          if (m.type == MessageType.driverForCustomer)
            customerIntroductionSent = true;
          await _submitRepository.insertMessages([m]);
          sentCount++;
          sentRecipients.add(routedPhone);
          if (m.type == MessageType.invoiceSave) {
            final reminderResults = await SmsHelper.sendInvoiceProductReminders(
              invoice: selectedInvoice,
              number: routedPhone,
            );
            sentCount += reminderResults.where((sent) => sent).length;
            failedCount += reminderResults.where((sent) => !sent).length;
          }
        } else {
          failedCount++;
        }
      }
    }
    if (failedCount > 0) {
      Get.snackbar(
        'ارسال پیامک',
        SmsHelper.lastError ??
            'ارسال پیامک انجام نشد؛ مجوز پیامک و شماره تماس را بررسی کنید.',
      );
    } else if (sentCount > 0) {
      Get.snackbar(
        'ارسال پیامک',
        'پیامک به ${sentRecipients.join('، ')} ارسال شد.',
      );
    } else {
      Get.snackbar(
        'ارسال پیامک',
        'برای این نوع پیامک، شماره یا محتوای قابل ارسال پیدا نشد.',
      );
    }
  }

  String _smsTestTitle(MessageType type) {
    switch (type) {
      case MessageType.fareForDriver:
        return 'کرایه حمل و بارگیری برای راننده';
      case MessageType.factoryForDriver:
      case MessageType.customerForDriver:
      case MessageType.listForDriver:
      case MessageType.supplierPhoneForDriver:
        return 'راننده';
      case MessageType.driverForSupplier:
      case MessageType.customerAddressForSupplier:
      case MessageType.listForSupplier:
      case MessageType.cancelDriverForSupplier:
        return 'تأمین‌کننده';
      case MessageType.driverForCustomer:
      case MessageType.listForCustomer:
      case MessageType.factoryForCustomer:
      case MessageType.customerWelcome:
      case MessageType.customerAlert:
      case MessageType.invoiceSave:
        return 'مشتری';
    }
  }

  /// آدرس بعضی بارهای قدیمی فقط روی فاکتور ذخیره شده و روی خود بار کپی نشده
  /// است؛ پیام‌های وابسته به بار/راننده باید در هر دو حالت آدرس را پیدا کنند.
  Future<void> _resolveSubmitCustomerAddress(Submit submit) async {
    if (submit.address?.address?.trim().isNotEmpty == true) return;

    final addressUuids = <String>{
      if (submit.addressUuid?.trim().isNotEmpty == true)
        submit.addressUuid!.trim(),
      if (selectedInvoice.addressUuid?.trim().isNotEmpty == true)
        selectedInvoice.addressUuid!.trim(),
    }.toList();
    final personController = Get.find<PersonController>();
    // فهرست مشتریان ممکن است فقط خلاصهٔ مشتری را داشته باشد و آدرس‌ها هنوز
    // بارگذاری نشده باشند. در این حالت پروفایل کامل مشتری را می‌خوانیم.
    if (selectedCustomer.uuid?.isNotEmpty == true &&
        (selectedCustomer.addresses.isEmpty ||
            addressUuids.any(
              (uuid) =>
                  !selectedCustomer.addresses.any((item) => item.uuid == uuid),
            ))) {
      await personController.selectPerson(person: selectedCustomer);
    }

    var validCustomerAddresses = selectedCustomer.addresses
        .where((item) => isCustomerOwnedAddress(item))
        .toList();
    if (validCustomerAddresses.isEmpty &&
        selectedCustomer.uuid?.isNotEmpty == true) {
      await personController.selectPerson(person: selectedCustomer);
      validCustomerAddresses = selectedCustomer.addresses
          .where((item) => isCustomerOwnedAddress(item))
          .toList();
    }

    Address? address;

    for (final uuid in addressUuids) {
      address = selectedCustomer.addresses.firstWhereOrNull(
        (item) => item.uuid == uuid && isCustomerOwnedAddress(item),
      );
      if (address != null) break;
    }

    // اگر مشتری فقط یک آدرس دارد، نیازی به انتخاب دستی نیست.
    address ??= validCustomerAddresses.length == 1
        ? validCustomerAddresses.single
        : null;

    // بعضی مشتریان قدیمی آدرس را در فیلد اصلی شخص دارند، نه در جدول آدرس‌ها.
    if (address?.address?.trim().isEmpty != false &&
        selectedCustomer.address?.trim().isNotEmpty == true) {
      address = Address(
        uuid: selectedInvoice.addressUuid,
        personUuid: selectedCustomer.uuid,
        address: selectedCustomer.address!.trim(),
      );
    }

    final resolvedAddress = address;
    if (resolvedAddress == null ||
        resolvedAddress.address?.trim().isNotEmpty != true) {
      return;
    }

    submit.address = resolvedAddress;
    if (resolvedAddress.uuid != null &&
        submit.addressUuid != resolvedAddress.uuid) {
      submit.addressUuid = resolvedAddress.uuid;
      submit.syncStatus = SyncStatus.pending;
      if (submit.uuid?.isNotEmpty == true) {
        await _submitRepository.insertSubmits([submit]);
      }
    }
  }

  String? _selectedCustomerAddressForSms(
    Submit submit,
    List<Address> customerAddresses,
  ) {
    final requestedUuids = <String>{
      if (submit.addressUuid?.trim().isNotEmpty == true)
        submit.addressUuid!.trim(),
      if (selectedInvoice.addressUuid?.trim().isNotEmpty == true)
        selectedInvoice.addressUuid!.trim(),
    };
    for (final uuid in requestedUuids) {
      final address = customerAddresses.firstWhereOrNull(
        (item) => item.uuid == uuid,
      );
      if (address?.address?.trim().isNotEmpty == true) {
        return address!.address!.trim();
      }
    }

    for (final address in [selectedInvoice.address, submit.address]) {
      if (address != null &&
          isCustomerOwnedAddress(address) &&
          address.address?.trim().isNotEmpty == true) {
        return address.address!.trim();
      }
    }
    return null;
  }

  Future<bool> ensureSubmitCustomerAddress(Submit submit) async {
    await _resolveSubmitCustomerAddress(submit);
    return submit.address?.address?.trim().isNotEmpty == true;
  }

  List<String> _supplierSmsRecipientPhones(Person supplier) {
    String? accountantPhone;
    var recipientMode = 0;
    for (final phone in supplier.phones) {
      final metadata = supplierAccountantMetadata(phone.tag);
      if (metadata == null) continue;
      accountantPhone = phone.phone;
      recipientMode = (metadata['smsRecipientMode'] as num?)?.toInt() ?? 0;
      break;
    }
    final supplierPhone = supplier.phone;
    final recipients = <String>[];
    if (recipientMode == 1) {
      final phone = accountantPhone?.trim();
      if (phone?.isNotEmpty == true) recipients.add(phone!);
      if (recipients.isEmpty && supplierPhone?.trim().isNotEmpty == true) {
        recipients.add(supplierPhone!.trim());
      }
    } else {
      if (supplierPhone?.trim().isNotEmpty == true) {
        recipients.add(supplierPhone!.trim());
      }
      if (recipientMode == 2 && accountantPhone?.trim().isNotEmpty == true) {
        recipients.add(accountantPhone!.trim());
      }
    }
    return recipients.toSet().toList(growable: false);
  }

  bool _sameSmsPhone(String first, String? second) {
    String normalize(String value) {
      return value.replaceAll(RegExp(r'[^0-9۰-۹٠-٩]'), '').replaceAllMapped(
        RegExp(r'[۰-۹٠-٩]'),
        (match) {
          const digits = '۰۱۲۳۴۵۶۷۸۹';
          const arabicDigits = '٠١٢٣٤٥٦٧٨٩';
          final char = match.group(0)!;
          final index = digits.indexOf(char);
          return (index >= 0 ? index : arabicDigits.indexOf(char)).toString();
        },
      );
    }

    return second != null &&
        normalize(first).isNotEmpty &&
        normalize(first) == normalize(second);
  }

  Future<void> updateSubmitDetail(SubmitDetail submitDetail) async {
    submitDetail.weight =
        submitDetail.qty * (submitDetail.ware?.unitWeight ?? 0);
    submitDetail.updatedAt = DateTime.now();
    submitDetail.syncStatus = SyncStatus.pending;
    // The supplier profile stores the historical purchase price on this
    // submit-detail row. Do not overwrite the catalog's current buy price:
    // another historical purchase for the same ware must remain independent.
    await _submitRepository.insertSubmitDetails([submitDetail]);

    final invoiceUuid = submitDetail.submit?.invoice?.uuid;
    final submitUuid = submitDetail.submitUuid;
    if (invoiceUuid != null && submitUuid != null) {
      final invoiceSubmits = await _submitRepository.invoiceSubmits(
        invoiceUuid,
      );
      for (final submit in invoiceSubmits) {
        if (submit.uuid != submitUuid) continue;
        submit.weight = submit.details.fold<double>(
          0,
          (total, detail) =>
              total + detail.qty * (detail.ware?.unitWeight ?? 0),
        );
        submit.syncStatus = SyncStatus.pending;
        await _submitRepository.insertSubmits([submit]);
        update([submit.uuid ?? '']);
        break;
      }
    }

    final supplierUuid = submitDetail.supplierUuid;
    if (supplierUuid?.isNotEmpty == true) {
      await Get.find<SyncController>().calculateSummary(supplierUuid!);
    }
  }

  Future<bool> addWareReturn(
    SubmitDetail submitDetail,
    String returnType,
    String returnDescription,
    double qty, {
    WareHouse? wareHouse,
  }) async {
    if (qty <= 0) return false;
    final returnIndex = Returned.types.indexOf(returnType);
    if (returnIndex < 0) return false;

    final customerUuid = selectedCustomer.uuid?.trim() ?? '';
    final wareUuid = submitDetail.wareUuid.trim();
    if (customerUuid.isEmpty || wareUuid.isEmpty) {
      Get.snackbar(
        'مرجوعی کالا',
        'اطلاعات مشتری یا کالا برای ثبت مرجوعی ناقص است.',
      );
      return false;
    }
    if (returnIndex == 1 && wareHouse?.uuid?.trim().isNotEmpty != true) {
      Get.snackbar(
        'مرجوعی کالا',
        'برای برگشت به انبار، انبار مقصد را انتخاب کنید.',
      );
      return false;
    }

    final operationKey =
        'supplier:${selectedInvoice.uuid}:${submitDetail.uuid ?? submitDetail.wareUuid}:${submitDetail.colorUuid}';
    if (!_returnOperationsInFlight.add(operationKey)) return false;

    try {
      final previousReturned = (await _submitRepository.allReturneds())
          .where(
            (returned) =>
                returned.syncStatus != SyncStatus.deleted &&
                returned.submitDetailsUuid == submitDetail.uuid &&
                returned.invoiceUuid == selectedInvoice.uuid,
          )
          .fold<double>(0, (total, returned) => total + returned.qty);
      final maxQty = math.max(0, submitDetail.qty - previousReturned);
      if (qty > maxQty + 0.0001) {
        Get.snackbar(
          'مرجوعی کالا',
          'مقدار مرجوعی بیشتر از مقدار باقی‌مانده فاکتور است.',
        );
        return false;
      }

      final returned = Returned(
        customerUuid: customerUuid,
        supplierUuid: returnIndex == 0 ? submitDetail.supplierUuid : null,
        invoiceUuid: selectedInvoice.uuid,
        submitDetailsUuid: submitDetail.uuid,
        wareUuid: wareUuid,
        colorUuid: (submitDetail.colorUuid?.trim() ?? '').isEmpty
            ? null
            : submitDetail.colorUuid,
        qty: qty,
        price: submitDetail.price,
        weight: qty * (submitDetail.ware?.unitWeight ?? 0),
        type: returnIndex,
        desc: returnDescription.trim().isEmpty
            ? 'مرجوعی کالا'
            : returnDescription.trim(),
        date: DateTime.now(),
        remain: submitDetail.qty - qty,
        syncStatus: SyncStatus.pending,
      );
      await _submitRepository.transaction(() async {
        final returnedResult = await _submitRepository.insertReturneds([
          returned,
        ]);
        if (returnedResult.isEmpty) throw StateError('Return was not saved');
        // Keep the generated UUID on the in-memory return as well. This is
        // required by the invoice return actions (edit/cancel) before the next
        // full invoice reload.
        returned.uuid = returnedResult.first.uuid;

        if (returnIndex == 1 && wareHouse != null) {
          await _createWarehouseReturnMovementFromSubmitDetail(
            submitDetail,
            returned,
            wareHouse,
          );
        }
      });
      try {
        await goToInvoice(selectedInvoice);
      } catch (error) {
        // The local return is already saved and queued. A slow/offline
        // refresh must not make the user think that the return failed.
        debugPrint('Return saved locally, but invoice refresh failed: $error');
      }
      return true;
    } finally {
      _returnOperationsInFlight.remove(operationKey);
    }
  }

  Future<double> returnedQtyForInvoiceDetail(
    InvoiceDetail detail, {
    String? excludedReturnedUuid,
  }) async {
    final returns = await invoiceReturnsForDetail(detail);
    return returns.fold<double>(
      0,
      (total, returned) =>
          total + (returned.uuid == excludedReturnedUuid ? 0 : returned.qty),
    );
  }

  Future<List<Returned>> invoiceReturnsForDetail(InvoiceDetail detail) async {
    final allReturns = await _submitRepository.allReturneds();
    final invoiceUuid = detail.invoiceUuid.trim().isNotEmpty
        ? detail.invoiceUuid
        : selectedInvoice.uuid;
    return allReturns
        .where(
          (returned) =>
              returned.syncStatus != SyncStatus.deleted &&
              returned.customerUuid == selectedCustomer.uuid &&
              returned.invoiceUuid == invoiceUuid &&
              returned.wareUuid == detail.wareUuid &&
              returned.colorUuid == detail.colorUuid,
        )
        .toList();
  }

  Future<WareHouse?> warehouseForInvoiceReturn(Returned returned) async {
    if (returned.type != 1 || returned.uuid == null) return null;
    final marker = '[return:${returned.uuid}]';
    final submits = await _submitRepository.allSubmits();
    final details = await _submitRepository.allSubmitDetails();
    Submit? movement = submits.firstWhereOrNull(
      (submit) =>
          submit.syncStatus != SyncStatus.deleted &&
          submit.desc?.contains(marker) == true,
    );
    if (movement == null) {
      movement = submits.firstWhereOrNull((submit) {
        if (submit.syncStatus == SyncStatus.deleted ||
            submit.desc?.startsWith('مرجوعی مشتری به انبار') != true ||
            submit.date.difference(returned.date).inSeconds.abs() > 300) {
          return false;
        }
        return details.any(
          (detail) =>
              detail.submitUuid == submit.uuid &&
              detail.wareUuid == returned.wareUuid &&
              detail.colorUuid == returned.colorUuid &&
              (detail.qty - returned.qty).abs() < 0.0001,
        );
      });
    }
    if (movement?.uuid == null) return null;

    final movementDetail =
        details.firstWhereOrNull(
          (detail) =>
              detail.submitUuid == movement!.uuid &&
              detail.wareUuid == returned.wareUuid &&
              detail.colorUuid == returned.colorUuid,
        ) ??
        details.firstWhereOrNull(
          (detail) =>
              detail.submitUuid == movement!.uuid &&
              detail.wareHouseType > 0 &&
              detail.syncStatus != SyncStatus.deleted &&
              (detail.qty - returned.qty).abs() < 0.0001,
        );
    final warehouseUuid = movementDetail?.wareHouseUuid;
    if (warehouseUuid == null || warehouseUuid.isEmpty) return null;

    final warehouseController = Get.find<WareHouseController>();
    await warehouseController.loadWarehouseInventory();
    return warehouseController.warehouseInventory.firstWhereOrNull(
      (warehouse) => warehouse.uuid == warehouseUuid,
    );
  }

  Submit? _parentSubmitForDetail(SubmitDetail submitDetail) {
    final attached = submitDetail.submit;
    if (attached != null) return attached;
    final submitUuid = submitDetail.submitUuid;
    if (submitUuid == null || submitUuid.isEmpty) return null;
    return selectedInvoice.submits.firstWhereOrNull(
      (submit) => submit.uuid == submitUuid,
    );
  }

  bool _isConfirmedSubmitDetail(SubmitDetail submitDetail) {
    final submit = _parentSubmitForDetail(submitDetail);
    return submit != null &&
        !submit.isTemp &&
        submit.syncStatus != SyncStatus.deleted &&
        submit.syncStatus != SyncStatus.deletedSynced;
  }

  SubmitDetail? sourceSubmitDetailForInvoiceDetail(InvoiceDetail detail) {
    bool active(SubmitDetail submitDetail) =>
        submitDetail.submitUuid != null &&
        submitDetail.syncStatus != SyncStatus.deleted &&
        _isConfirmedSubmitDetail(submitDetail) &&
        submitDetail.qty > 0;
    bool warehouseSource(SubmitDetail submitDetail) =>
        active(submitDetail) &&
        submitDetail.supplierUuid == null &&
        submitDetail.wareHouseType < 0 &&
        submitDetail.wareHouseUuid?.trim().isNotEmpty == true;

    final direct = detail.submits.where(active).toList();
    final directWarehouse = direct.where(warehouseSource).toList();
    if (directWarehouse.length == 1) return directWarehouse.single;
    if (directWarehouse.length > 1) return null;
    if (direct.length == 1) return direct.single;
    if (direct.length > 1) return null;

    // A warehouse movement may use the warehouse catalogue UUID while the
    // invoice-linked fulfillment row uses the invoice catalogue UUID. Both
    // rows belong to the same submit; use the explicit invoice-line link to
    // recover the real warehouse source for returns.
    final explicitWarehouseSources = selectedInvoice.submits
        .expand((submit) => submit.details)
        .where(
          (submitDetail) =>
              warehouseSource(submitDetail) &&
              submitDetail.invoiceDetailUuid == detail.uuid,
        )
        .toList();
    if (explicitWarehouseSources.length == 1) {
      return explicitWarehouseSources.single;
    }
    if (explicitWarehouseSources.length > 1) return null;

    final relatedSubmitUuids = detail.submits
        .map((submitDetail) => submitDetail.submitUuid)
        .whereType<String>()
        .toSet();
    final relatedWarehouseSources = selectedInvoice.submits
        .where((submit) => relatedSubmitUuids.contains(submit.uuid))
        .expand((submit) => submit.details)
        .where(warehouseSource)
        .toList();
    return relatedWarehouseSources.length == 1
        ? relatedWarehouseSources.single
        : null;
  }

  bool canReturnInvoiceDetail(InvoiceDetail detail) {
    final source = sourceSubmitDetailForInvoiceDetail(detail);
    final hasSupplier = source?.supplierUuid?.trim().isNotEmpty == true;
    final hasWarehouse =
        (source?.wareHouseUuid ?? source?.wareHouse?.uuid)?.trim().isNotEmpty ==
        true;
    return hasSupplier || hasWarehouse;
  }

  Future<SubmitDetail?> loadInvoiceReturnSource(InvoiceDetail detail) async {
    if (detail.submits.isEmpty && detail.invoiceUuid.trim().isNotEmpty) {
      final submits = await _submitRepository.invoiceSubmits(
        detail.invoiceUuid,
      );
      for (final submit in submits) {
        for (final submitDetail in submit.details) {
          if (submitDetail.wareUuid != detail.wareUuid ||
              submitDetail.colorUuid != detail.colorUuid ||
              submitDetail.syncStatus == SyncStatus.deleted) {
            continue;
          }
          submitDetail.submit = submit;
          submitDetail.ware = detail.ware;
          submitDetail.color = detail.color;
          detail.submits.add(submitDetail);
        }
      }
    }
    return sourceSubmitDetailForInvoiceDetail(detail);
  }

  Future<bool> addInvoiceWareReturn(
    InvoiceDetail invoiceDetail,
    String returnType,
    double qty, {
    WareHouse? wareHouse,
    String? returnDescription,
  }) async {
    if (qty <= 0 || invoiceDetail.qty <= 0) return false;

    final operationKey =
        'add:${selectedInvoice.uuid}:${invoiceDetail.uuid ?? invoiceDetail.wareUuid}:${invoiceDetail.colorUuid}';
    if (!_returnOperationsInFlight.add(operationKey)) return false;

    try {
      final previousReturned = await returnedQtyForInvoiceDetail(invoiceDetail);
      final maxQty = math.max(0, invoiceDetail.qty - previousReturned);
      if (qty > maxQty + 0.0001) {
        Get.snackbar(
          'مرجوعی کالا',
          'مقدار مرجوعی بیشتر از مقدار باقی‌مانده فاکتور است.',
        );
        return false;
      }

      final source = sourceSubmitDetailForInvoiceDetail(invoiceDetail);
      if (source == null || !_isConfirmedSubmitDetail(source)) {
        Get.snackbar(
          'مرجوعی کالا',
          'مرجوعی فقط پس از تأیید ارسال بار امکان‌پذیر است.',
        );
        return false;
      }
      final hasSupplier = source?.supplierUuid?.trim().isNotEmpty == true;
      final hasWarehouse =
          (source?.wareHouseUuid ?? source?.wareHouse?.uuid)
              ?.trim()
              .isNotEmpty ==
          true;
      if (!hasSupplier && !hasWarehouse) {
        Get.snackbar(
          'مرجوعی کالا',
          'منبع تأمین این کالا پیدا نشد و امکان ثبت مرجوعی برای آن نیست.',
        );
        return false;
      }
      final returnIndex = Returned.types.indexOf(returnType);
      if (returnIndex == 0 && !hasSupplier) {
        Get.snackbar(
          'مرجوعی کالا',
          'این کالا از انبار تهیه شده است؛ مقصد مرجوعی باید انبار باشد.',
        );
        return false;
      }
      if (source == null &&
          invoiceDetail.submits
                  .where((d) => d.syncStatus != SyncStatus.deleted && d.qty > 0)
                  .length >
              1) {
        Get.snackbar(
          'مرجوعی کالا',
          'این کالا چند منبع تأمین دارد؛ مرجوعی را از ارسال مربوط ثبت کنید.',
        );
        return false;
      }
      if (returnIndex < 0) return false;
      if (returnIndex == 1 && wareHouse?.uuid?.trim().isNotEmpty != true) {
        Get.snackbar(
          'مرجوعی کالا',
          'برای برگشت به انبار، انبار مقصد را انتخاب کنید.',
        );
        return false;
      }

      // مشتری همیشه با قیمت فروش فاکتور بستانکار می‌شود؛ برای برگشت به
      // کارخانه، قیمت خریدِ همان ارسال مبنای بدهکار شدن تأمین‌کننده است.
      final supplierPrice =
          source?.price ??
          InvoicePurchaseCost.currentPriceForUndelivered(invoiceDetail);
      final sourceColorUuid = (source?.colorUuid ?? invoiceDetail.colorUuid)
          ?.trim();
      final normalizedDescription = returnDescription?.trim() ?? '';
      final returnDesc = normalizedDescription.isEmpty
          ? 'مرجوعی کالا'
          : normalizedDescription;
      final returned = Returned(
        customerUuid: selectedCustomer.uuid ?? '',
        supplierUuid: returnIndex == 0 ? source?.supplierUuid : null,
        invoiceUuid: selectedInvoice.uuid,
        submitDetailsUuid: source?.uuid,
        wareUuid: invoiceDetail.wareUuid,
        colorUuid: sourceColorUuid?.isEmpty == true ? null : sourceColorUuid,
        qty: qty,
        price: supplierPrice,
        weight: qty * (invoiceDetail.ware?.unitWeight ?? 0),
        type: returnIndex,
        desc: returnDesc,
        date: DateTime.now(),
        remain: maxQty - qty,
        syncStatus: SyncStatus.pending,
      );
      await _submitRepository.transaction(() async {
        final returnedResult = await _submitRepository.insertReturneds([
          returned,
        ]);
        if (returnedResult.isEmpty) throw StateError('Return was not saved');
        returned.uuid = returnedResult.first.uuid;

        if (returnIndex == 1 && wareHouse != null) {
          await _createWarehouseReturnMovement(
            invoiceDetail,
            returned,
            wareHouse,
            source: source,
          );
        }
      });

      unawaited(
        _refreshAfterInvoiceReturnSafely(invoiceDetail, source?.supplierUuid),
      );
      return true;
    } finally {
      _returnOperationsInFlight.remove(operationKey);
    }
  }

  Future<bool> editInvoiceWareReturn(
    InvoiceDetail invoiceDetail,
    Returned returned,
    String returnType,
    double qty, {
    WareHouse? wareHouse,
    String? returnDescription,
  }) async {
    if (returned.uuid == null || qty <= 0 || invoiceDetail.qty <= 0) {
      return false;
    }

    final operationKey = 'edit:${returned.uuid}';
    if (!_returnOperationsInFlight.add(operationKey)) return false;

    try {
      final previousReturned = await returnedQtyForInvoiceDetail(
        invoiceDetail,
        excludedReturnedUuid: returned.uuid,
      );
      final maxQty = math.max(0, invoiceDetail.qty - previousReturned);
      if (qty > maxQty + 0.0001) {
        Get.snackbar(
          'مرجوعی کالا',
          'مقدار مرجوعی بیشتر از مقدار باقی‌مانده فاکتور است.',
        );
        return false;
      }

      final source =
          invoiceDetail.submits.firstWhereOrNull(
            (d) =>
                returned.submitDetailsUuid != null &&
                d.uuid == returned.submitDetailsUuid,
          ) ??
          sourceSubmitDetailForInvoiceDetail(invoiceDetail);
      if (source == null || !_isConfirmedSubmitDetail(source)) {
        Get.snackbar(
          'مرجوعی کالا',
          'ویرایش مرجوعی فقط پس از تأیید ارسال بار امکان‌پذیر است.',
        );
        return false;
      }
      final hasSupplier = source?.supplierUuid?.trim().isNotEmpty == true;
      final hasWarehouse =
          (source?.wareHouseUuid ?? source?.wareHouse?.uuid)
              ?.trim()
              .isNotEmpty ==
          true;
      if (!hasSupplier && !hasWarehouse) {
        Get.snackbar(
          'مرجوعی کالا',
          'منبع تأمین این کالا پیدا نشد و امکان ویرایش مرجوعی برای آن نیست.',
        );
        return false;
      }
      final returnIndex = Returned.types.indexOf(returnType);
      if (returnIndex == 0 && !hasSupplier) {
        Get.snackbar(
          'مرجوعی کالا',
          'این کالا از انبار تهیه شده است؛ مقصد مرجوعی باید انبار باشد.',
        );
        return false;
      }
      if (source == null &&
          invoiceDetail.submits
                  .where((d) => d.syncStatus != SyncStatus.deleted && d.qty > 0)
                  .length >
              1) {
        Get.snackbar(
          'مرجوعی کالا',
          'منبع مرجوعی مشخص نیست؛ آن را از ارسال مربوط ویرایش کنید.',
        );
        return false;
      }
      if (returnIndex < 0) return false;
      if (returnIndex == 1 && wareHouse?.uuid?.trim().isNotEmpty != true) {
        Get.snackbar(
          'مرجوعی کالا',
          'برای برگشت به انبار، انبار مقصد را انتخاب کنید.',
        );
        return false;
      }

      await _reverseWarehouseReturnMovement(returned, invoiceDetail);
      final supplierPrice =
          source?.price ??
          InvoicePurchaseCost.currentPriceForUndelivered(invoiceDetail);
      final sourceColorUuid = (source?.colorUuid ?? invoiceDetail.colorUuid)
          ?.trim();
      final normalizedDescription = returnDescription?.trim() ?? '';
      returned
        ..customerUuid = selectedCustomer.uuid ?? ''
        ..supplierUuid = returnIndex == 0 ? source?.supplierUuid : null
        ..invoiceUuid = selectedInvoice.uuid
        ..submitDetailsUuid = source?.uuid
        ..wareUuid = invoiceDetail.wareUuid
        ..colorUuid = sourceColorUuid?.isEmpty == true ? null : sourceColorUuid
        ..qty = qty
        ..price = supplierPrice
        ..weight = qty * (invoiceDetail.ware?.unitWeight ?? 0)
        ..type = returnIndex
        ..desc = normalizedDescription.isEmpty
            ? 'مرجوعی کالا'
            : normalizedDescription
        ..remain = maxQty - qty
        ..syncStatus = SyncStatus.pending;
      await _submitRepository.updateReturned(returned);

      if (returnIndex == 1 && wareHouse != null) {
        await _createWarehouseReturnMovement(
          invoiceDetail,
          returned,
          wareHouse,
          source: source,
        );
      }
      unawaited(
        _refreshAfterInvoiceReturnSafely(invoiceDetail, source?.supplierUuid),
      );
      return true;
    } finally {
      _returnOperationsInFlight.remove(operationKey);
    }
  }

  Future<bool> cancelInvoiceWareReturn(
    InvoiceDetail invoiceDetail,
    Returned returned,
  ) async {
    if (returned.syncStatus == SyncStatus.deleted) {
      return false;
    }

    // A return created from the supplier/load flow can still be represented
    // by an in-memory object without its generated database UUID. Resolve it
    // from the persisted record so the cancel action remains available.
    if (returned.uuid == null || returned.uuid!.isEmpty) {
      final persisted = (await _submitRepository.allReturneds())
          .where(
            (item) =>
                item.syncStatus != SyncStatus.deleted &&
                item.customerUuid == returned.customerUuid &&
                item.invoiceUuid == returned.invoiceUuid &&
                item.submitDetailsUuid == returned.submitDetailsUuid &&
                item.wareUuid == returned.wareUuid &&
                item.colorUuid == returned.colorUuid &&
                item.type == returned.type &&
                (item.qty - returned.qty).abs() < 0.0001,
          )
          .toList();
      if (persisted.isEmpty) return false;
      persisted.sort(
        (a, b) => a.date
            .difference(returned.date)
            .inMilliseconds
            .abs()
            .compareTo(b.date.difference(returned.date).inMilliseconds.abs()),
      );
      returned = persisted.first;
    }
    final sourceSupplierUuid = returned.supplierUuid;
    await _reverseWarehouseReturnMovement(returned, invoiceDetail);
    returned.syncStatus = SyncStatus.deleted;
    await _submitRepository.updateReturned(returned);
    await _refreshAfterInvoiceReturn(invoiceDetail, sourceSupplierUuid);
    return true;
  }

  Future<void> _createWarehouseReturnMovement(
    InvoiceDetail invoiceDetail,
    Returned returned,
    WareHouse wareHouse, {
    SubmitDetail? source,
  }) async {
    final customerName = selectedCustomer.name.trim().isEmpty
        ? 'نامشخص'
        : selectedCustomer.name.trim();
    final movement = await _submitRepository.insertSubmits([
      Submit(
        isTemp: false,
        date: returned.date,
        invoiceUuid: returned.invoiceUuid,
        desc:
            'مرجوعی از آقای $customerName به ${wareHouse.name} '
            '[return:${returned.uuid}]',
        weight: returned.weight,
      ),
    ]);
    if (movement.isEmpty) throw StateError('Return movement was not saved');
    final sourceColorUuid = (source?.colorUuid ?? invoiceDetail.colorUuid)
        ?.trim();
    await _submitRepository.insertSubmitDetails([
      SubmitDetail(
        submitUuid: movement.first.uuid,
        invoiceDetailUuid: invoiceDetail.uuid,
        supplierUuid: null,
        wareHouseUuid: wareHouse.uuid,
        wareHouseType: 1,
        wareUuid: source?.wareUuid ?? invoiceDetail.wareUuid,
        colorUuid: sourceColorUuid?.isEmpty == true ? null : sourceColorUuid,
        ware: source?.ware ?? invoiceDetail.ware,
        color: source?.color ?? invoiceDetail.color,
        qty: returned.qty,
        price: returned.price,
        weight: returned.weight,
      ),
    ]);
  }

  Future<void> _createWarehouseReturnMovementFromSubmitDetail(
    SubmitDetail source,
    Returned returned,
    WareHouse wareHouse,
  ) async {
    final customerName = selectedCustomer.name.trim().isEmpty
        ? 'نامشخص'
        : selectedCustomer.name.trim();
    final movement = await _submitRepository.insertSubmits([
      Submit(
        isTemp: false,
        date: returned.date,
        invoiceUuid: returned.invoiceUuid,
        desc:
            'مرجوعی از آقای $customerName به ${wareHouse.name} '
            '[return:${returned.uuid}]',
        weight: returned.weight,
        syncStatus: SyncStatus.pending,
      ),
    ]);
    if (movement.isEmpty) throw StateError('Return movement was not saved');
    final colorUuid = source.colorUuid?.trim();
    await _submitRepository.insertSubmitDetails([
      SubmitDetail(
        submitUuid: movement.first.uuid,
        invoiceDetailUuid: source.invoiceDetailUuid,
        supplierUuid: null,
        wareHouseUuid: wareHouse.uuid,
        wareHouseType: 1,
        wareUuid: source.wareUuid,
        colorUuid: colorUuid?.isEmpty == true ? null : colorUuid,
        ware: source.ware,
        color: source.color,
        qty: returned.qty,
        price: returned.price,
        weight: returned.weight,
        syncStatus: SyncStatus.pending,
      ),
    ]);
  }

  Future<void> _reverseWarehouseReturnMovement(
    Returned returned,
    InvoiceDetail invoiceDetail,
  ) async {
    if (returned.type != 1 || returned.uuid == null) return;
    final marker = '[return:${returned.uuid}]';
    final submits = await _submitRepository.allSubmits();
    final details = await _submitRepository.allSubmitDetails();
    Submit? movementSubmit;
    List<SubmitDetail> movementDetails = [];
    for (final submit in submits) {
      final isMarkedMovement = submit.desc?.contains(marker) == true;
      final isLegacyMovement =
          submit.desc?.startsWith('مرجوعی مشتری به انبار') == true;
      if ((!isMarkedMovement && !isLegacyMovement) ||
          submit.syncStatus == SyncStatus.deleted) {
        continue;
      }
      final matchingDetails = details
          .where(
            (detail) =>
                detail.submitUuid == submit.uuid &&
                detail.wareUuid == invoiceDetail.wareUuid &&
                detail.colorUuid == invoiceDetail.colorUuid &&
                (detail.qty - returned.qty).abs() < 0.0001,
          )
          .toList();
      if (matchingDetails.isEmpty && isMarkedMovement) {
        matchingDetails.addAll(
          details.where(
            (detail) =>
                detail.submitUuid == submit.uuid &&
                detail.wareHouseType > 0 &&
                detail.syncStatus != SyncStatus.deleted &&
                (detail.qty - returned.qty).abs() < 0.0001,
          ),
        );
      }
      if (matchingDetails.isEmpty) continue;
      final closeToReturn =
          submit.date.difference(returned.date).inSeconds.abs() <= 300;
      if (!isMarkedMovement && !closeToReturn) continue;
      movementSubmit = submit;
      movementDetails = matchingDetails;
      if (isMarkedMovement) break;
    }
    if (movementSubmit != null) {
      for (final detail in movementDetails) {
        detail.syncStatus = SyncStatus.deleted;
      }
      await _submitRepository.insertSubmitDetails(movementDetails);
      movementSubmit.syncStatus = SyncStatus.deleted;
      await _submitRepository.insertSubmits([movementSubmit]);
    }
  }

  Future<void> _refreshAfterInvoiceReturn(
    InvoiceDetail invoiceDetail,
    String? sourceSupplierUuid,
  ) async {
    await goToInvoice(selectedInvoice);
    update([invoiceDetail.uuid ?? '']);
    if (Get.isRegistered<SyncController>()) {
      if (sourceSupplierUuid?.isNotEmpty == true) {
        await Get.find<SyncController>().calculateSummary(sourceSupplierUuid!);
      }
      await Get.find<SyncController>().calculateSummary(
        selectedCustomer.uuid ?? '',
      );
    }
  }

  Future<void> _refreshAfterInvoiceReturnSafely(
    InvoiceDetail invoiceDetail,
    String? sourceSupplierUuid,
  ) async {
    try {
      await _refreshAfterInvoiceReturn(invoiceDetail, sourceSupplierUuid);
    } catch (error) {
      debugPrint('Return saved locally, but invoice refresh failed: $error');
    }
  }

  Future<void> deleteSubmitDetail(SubmitDetail submitDetail) =>
      deleteSubmitDetails([submitDetail]);

  Future<void> deleteSubmitLoad(Submit submit) async {
    submit.syncStatus = SyncStatus.deleted;
    for (final detail in submit.details) {
      detail.syncStatus = SyncStatus.deleted;
    }
    await _submitRepository.insertSubmitDetails(submit.details);
    await _submitRepository.insertSubmits([submit]);
    await goToInvoice(selectedInvoice);
    await _refreshCustomerLoadSummary();
  }

  Future<void> updateSubmitDetailQuantity(
    List<SubmitDetail> details,
    double quantity,
  ) async {
    if (details.isEmpty || quantity <= 0) return;
    final primary = details.first;
    primary.qty = quantity;
    if (primary.wareHouseType < 0) primary.warehouseCostFinal = false;
    primary.weight = quantity * (primary.ware?.unitWeight ?? 0);
    primary.syncStatus = SyncStatus.pending;
    final removed = details.skip(1).toList();
    for (final detail in removed) {
      detail.syncStatus = SyncStatus.deleted;
    }
    await _submitRepository.insertSubmitDetails([primary, ...removed]);
    final parent = selectedInvoice.submits.firstWhereOrNull(
      (submit) => submit.uuid == primary.submitUuid,
    );
    if (parent != null) {
      parent.details.removeWhere((detail) => removed.contains(detail));
      parent.weight = parent.details
          .where((detail) => detail.syncStatus != SyncStatus.deleted)
          .fold<double>(
            0,
            (total, detail) =>
                total +
                (detail.weight > 0
                    ? detail.weight
                    : detail.qty * (detail.ware?.unitWeight ?? 0)),
          );
      parent.syncStatus = SyncStatus.pending;
      await _submitRepository.insertSubmits([parent]);
    }
    await goToInvoice(selectedInvoice);
  }

  Future<void> deleteSubmitDetails(List<SubmitDetail> submitDetails) async {
    if (submitDetails.isEmpty) return;

    for (final detail in submitDetails) {
      detail.syncStatus = SyncStatus.deleted;
    }
    await _submitRepository.insertSubmitDetails(submitDetails);

    final deletedUuids = submitDetails
        .map((detail) => detail.uuid)
        .whereType<String>()
        .toSet();
    final parentUuids = submitDetails
        .map((detail) => detail.submitUuid)
        .whereType<String>()
        .toSet();
    final changedSubmits = <Submit>[];

    for (final submit in selectedInvoice.submits) {
      if (!parentUuids.contains(submit.uuid)) continue;

      submit.details.removeWhere(
        (detail) => detail.uuid != null && deletedUuids.contains(detail.uuid),
      );
      final remainingDetails = submit.details
          .where((detail) => detail.syncStatus != SyncStatus.deleted)
          .toList();
      submit.weight = remainingDetails.fold<double>(
        0,
        (total, detail) =>
            total +
            (detail.weight > 0
                ? detail.weight
                : detail.qty * (detail.ware?.unitWeight ?? 0)),
      );
      submit.syncStatus = remainingDetails.isEmpty
          ? SyncStatus.deleted
          : SyncStatus.pending;
      changedSubmits.add(submit);
    }

    if (changedSubmits.isNotEmpty) {
      await _submitRepository.insertSubmits(changedSubmits);
    }
    await goToInvoice(selectedInvoice);
    await _refreshCustomerLoadSummary();
  }

  Future<void> _refreshCustomerLoadSummary() async {
    final customerUuid = selectedInvoice.customerUuid.isNotEmpty
        ? selectedInvoice.customerUuid
        : selectedCustomer.uuid;
    if (customerUuid == null || customerUuid.isEmpty) return;

    if (Get.isRegistered<SyncController>()) {
      await Get.find<SyncController>().calculateSummary(customerUuid);
    }
    if (Get.isRegistered<PersonController>()) {
      await Get.find<PersonController>().refreshCustomerSummary(customerUuid);
    }
  }

  Future<void> _refreshCustomerLoadSummarySafely() async {
    try {
      await _refreshCustomerLoadSummary();
    } catch (error) {
      debugPrint('Invoice saved, but customer summary refresh failed: $error');
    }
  }

  Future<void> _prioritizeNewInvoiceCustomerSafely(String customerUuid) async {
    try {
      await Get.find<PersonController>().prioritizeNewInvoiceCustomer(
        customerUuid,
      );
    } catch (error) {
      debugPrint('Invoice saved, but customer ordering refresh failed: $error');
    }
  }
}

import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:khesht/models/category_model.dart';
import 'package:khesht/models/color_model.dart';
import 'package:khesht/models/factory_model.dart';
import 'package:khesht/controllers/report_controller.dart';
import 'package:khesht/controllers/sync_controller.dart';
import 'package:khesht/controllers/ware_controller.dart';
import 'package:khesht/models/person_model.dart';
import 'package:khesht/models/pending_warehouse_order_model.dart';
import 'package:khesht/models/stock_model.dart';
import 'package:khesht/models/submit_detail_model.dart';
import 'package:khesht/models/submit_model.dart';
import 'package:khesht/models/ware_house_model.dart';
import 'package:khesht/models/ware_model.dart';
import 'package:khesht/repositories/submit_repository.dart';
import 'package:khesht/utils/getx_id.dart';
import 'package:khesht/utils/platform_io.dart';
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:khesht/utils/theme.dart';
import 'package:shamsi_date/shamsi_date.dart';
import 'package:path/path.dart' as p;

class WareHouseController extends GetxController {
  final SubmitRepository _submitRepository;
  bool wait = false;
  List<WareHouse> wareHouses = [];
  List<SubmitDetail> cardex = [];
  Map<Stock, List<Ware>> wares = {};
  bool wareStoredLoading = false;
  Completer<void>? _wareStoredLoadCompletion;
  bool _fixedSelectionPreferencesLoaded = false;
  bool _legacyFixedSelectionNeedsCleanup = false;
  bool _legacyHiddenSelectionNeedsCleanup = false;
  final Set<String> _fixedStockKeys = <String>{};
  final Set<String> _hiddenStockKeys = <String>{};
  List<WareHouse> warehouseInventory = [];
  List<PendingWarehouseOrder> pendingWarehouseOrders = [];
  bool pendingWarehouseOrdersLoading = false;
  bool inventoryLoading = false;
  WareHouse selectedWareHouse = WareHouse();
  RxBool justNoneZero = true.obs;
  RxString selectedUnit = ''.obs;
  static const _selectedSupplierFileName = 'warehouse_selected_suppliers.json';
  static const _warehouseCatalogAsset = 'assets/marketer_catalog.json';
  String? _pendingWarehouseReturnStockKey;
  String? _pendingWarehouseReturnWarehouseUuid;
  String? _pendingWarehouseReturnCategoryName;
  String? _pendingWarehouseReturnWareName;
  String? _pendingWarehouseReturnColorName;
  String? _pendingWarehouseReturnWareUuid;
  String? _pendingWarehouseReturnColorUuid;
  static const _primaryWarehouseStockKeys = <String>{
    '$activeWarehouseUuid|124dcfe6-cd25-11f1-9200-000c29914d50|c78f6182-cd24-11f1-9200-000c29914d50',
    '$activeWarehouseUuid|12a16856-cd25-11f1-9200-000c29914d50|c7d959ef-cd24-11f1-9200-000c29914d50',
    '$activeWarehouseUuid|12a17005-cd25-11f1-9200-000c29914d50|c7d959ef-cd24-11f1-9200-000c29914d50',
    '$activeWarehouseUuid|12a17a05-cd25-11f1-9200-000c29914d50|c7d959ef-cd24-11f1-9200-000c29914d50',
    '$activeWarehouseUuid|12a46cf6-cd25-11f1-9200-000c29914d50|c78f6182-cd24-11f1-9200-000c29914d50',
    '$activeWarehouseUuid|12a57b8c-cd25-11f1-9200-000c29914d50|c78f6182-cd24-11f1-9200-000c29914d50',
    '$activeWarehouseUuid|12a5f7a7-cd25-11f1-9200-000c29914d50|c78f6182-cd24-11f1-9200-000c29914d50',
    '$activeWarehouseUuid|12a5fd65-cd25-11f1-9200-000c29914d50|c78f6182-cd24-11f1-9200-000c29914d50',
    '$activeWarehouseUuid|1cbceabb-2bb2-4a87-b19a-3b5f0aa24d86|',
  };

  WareHouseController(this._submitRepository);

  static const _pendingWarehouseOrdersFileName =
      'pending_warehouse_orders.json';
  static const activeWarehouseName = 'انبار آجر';

  String warehouseStockKey({
    String? warehouseUuid,
    String? wareUuid,
    String? colorUuid,
  }) =>
      '${warehouseUuid ?? ''}|${wareUuid ?? ''}|${colorUuid ?? ''}';

  void rememberWarehouseReturn(SubmitDetail detail) {
    _pendingWarehouseReturnWarehouseUuid =
        detail.wareHouseUuid ?? detail.wareHouse?.uuid;
    _pendingWarehouseReturnCategoryName =
        detail.ware?.category?.name.trim() ?? '';
    _pendingWarehouseReturnWareName =
        detail.ware?.name.trim() ?? detail.wareNameSnapshot?.trim() ?? '';
    _pendingWarehouseReturnColorName =
        detail.color?.displayName.trim() ?? detail.color?.name.trim() ?? '';
    _pendingWarehouseReturnWareUuid = detail.wareUuid;
    _pendingWarehouseReturnColorUuid =
        detail.colorUuid?.trim().isNotEmpty == true
        ? detail.colorUuid
        : detail.color?.uuid;
    _pendingWarehouseReturnStockKey = warehouseStockKey(
      warehouseUuid: _pendingWarehouseReturnWarehouseUuid,
      wareUuid: detail.wareUuid,
      colorUuid: detail.colorUuid?.trim().isNotEmpty == true
          ? detail.colorUuid
          : detail.color?.uuid,
    );
  }

  String? get pendingWarehouseReturnStockKey =>
      _pendingWarehouseReturnStockKey;

  void clearPendingWarehouseReturn() {
    _pendingWarehouseReturnStockKey = null;
    _pendingWarehouseReturnWarehouseUuid = null;
    _pendingWarehouseReturnCategoryName = null;
    _pendingWarehouseReturnWareName = null;
    _pendingWarehouseReturnColorName = null;
    _pendingWarehouseReturnWareUuid = null;
    _pendingWarehouseReturnColorUuid = null;
  }

  bool matchesPendingWarehouseReturn(Stock stock) {
    if (_pendingWarehouseReturnStockKey == null) return false;
    final stockKey = warehouseStockKey(
      warehouseUuid: stock.wareHouse?.uuid,
      wareUuid: stock.ware?.uuid,
      colorUuid: stock.color?.uuid,
    );
    if (stockKey == _pendingWarehouseReturnStockKey) return true;
    if (stock.wareHouse?.uuid != _pendingWarehouseReturnWarehouseUuid) {
      return false;
    }
    String normalize(String value) => value
        .toLowerCase()
        .replaceAll('ي', 'ی')
        .replaceAll('ك', 'ک')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    final targetCategory =
        normalize(_pendingWarehouseReturnCategoryName ?? '');
    final stockCategory = normalize(stock.ware?.category?.name ?? '');
    final categoryMatches =
        targetCategory.isEmpty || stockCategory == targetCategory;
    final targetWareName = normalize(_pendingWarehouseReturnWareName ?? '');
    final stockWareName = normalize(stock.ware?.name ?? '');
    final wareMatches = targetWareName.isNotEmpty
        ? stockWareName == targetWareName
        : stock.ware?.uuid == _pendingWarehouseReturnWareUuid;
    final targetColorUuid = _pendingWarehouseReturnColorUuid ?? '';
    final stockColorUuid = stock.color?.uuid ?? '';
    final stockColor = normalize(stock.color?.displayName ?? '');
    final targetColor = normalize(_pendingWarehouseReturnColorName ?? '');
    final colorMatches = targetColorUuid.isNotEmpty && stockColorUuid.isNotEmpty
        ? targetColorUuid == stockColorUuid
        : targetColor.isEmpty
        ? stockColor.isEmpty
        : stockColor == targetColor;
    return categoryMatches && wareMatches && colorMatches;
  }

  Future<void> loadPendingWarehouseOrders() async {
    if (pendingWarehouseOrdersLoading) return;
    pendingWarehouseOrdersLoading = true;
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File(
        p.join(directory.path, _pendingWarehouseOrdersFileName),
      );
      if (!await file.exists()) {
        pendingWarehouseOrders = [];
        return;
      }
      final decoded = jsonDecode(await file.readAsString());
      pendingWarehouseOrders = (decoded as List? ?? [])
          .whereType<Map>()
          .map(
            (item) =>
                PendingWarehouseOrder.fromJson(Map<String, dynamic>.from(item)),
          )
          .map(_withPermanentWarehouse)
          .where((order) => order.items.isNotEmpty)
          .toList();
    } catch (_) {
      pendingWarehouseOrders = [];
    } finally {
      pendingWarehouseOrdersLoading = false;
      update([AppGetxId.wareStoredList, AppGetxId.wareHouseStockList]);
    }
  }

  Future<void> _savePendingWarehouseOrders() async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File(p.join(directory.path, _pendingWarehouseOrdersFileName));
    await file.writeAsString(
      jsonEncode(
        pendingWarehouseOrders.map((order) => order.toJson()).toList(),
      ),
      flush: true,
    );
  }

  PendingWarehouseOrder _withPermanentWarehouse(PendingWarehouseOrder order) =>
      PendingWarehouseOrder(
        id: order.id,
        createdAt: order.createdAt,
        warehouseUuid: activeWarehouseUuid,
        warehouseName: activeWarehouseName,
        supplierUuid: order.supplierUuid,
        supplierName: order.supplierName,
        supplierPhone: order.supplierPhone,
        recipientPhones: order.recipientPhones,
        driverUuid: order.driverUuid,
        driverName: order.driverName,
        driverPhone: order.driverPhone,
        factoryAddresses: order.factoryAddresses,
        selectedFactoryAddresses: order.selectedFactoryAddresses,
        items: order.items,
      );

  Future<void> addPendingWarehouseOrder(PendingWarehouseOrder order) async {
    await loadPendingWarehouseOrders();
    pendingWarehouseOrders.insert(0, _withPermanentWarehouse(order));
    await _savePendingWarehouseOrders();
    update([AppGetxId.wareStoredList]);
  }

  Future<void> updatePendingWarehouseOrder(PendingWarehouseOrder order) async {
    await loadPendingWarehouseOrders();
    final index = pendingWarehouseOrders.indexWhere(
      (value) => value.id == order.id,
    );
    if (index < 0) return;
    pendingWarehouseOrders[index] = _withPermanentWarehouse(order);
    await _savePendingWarehouseOrders();
    update([AppGetxId.wareStoredList, AppGetxId.wareHouseStockList]);
  }

  Future<void> discardPendingWarehouseOrder(PendingWarehouseOrder order) async {
    await loadPendingWarehouseOrders();
    pendingWarehouseOrders.removeWhere((value) => value.id == order.id);
    await _savePendingWarehouseOrders();
    update([AppGetxId.wareStoredList, AppGetxId.wareHouseStockList]);
  }

  Future<bool> confirmPendingWarehouseOrder(PendingWarehouseOrder order) async {
    final warehouse = await _submitRepository.getWareHouse(activeWarehouseUuid);
    if (warehouse == null || order.items.isEmpty) {
      Get.snackbar('تأیید دریافت', 'انبار یا اقلام سفارش پیدا نشد.');
      return false;
    }

    final supplier = Person(
      uuid: order.supplierUuid,
      name: order.supplierName,
      phone: order.supplierPhone,
    );
    final submit = await _submitRepository.insertSubmits([
      Submit(
        desc: 'تأیید دریافت سفارش انبار',
        weight: order.items.fold<double>(
          0,
          (sum, item) => sum + item.qty * item.unitWeight,
        ),
        driverUuid: order.driverUuid,
        driverPhone: order.driverPhone,
        isTemp: false,
      ),
    ]);
    if (submit.isEmpty) {
      Get.snackbar('تأیید دریافت', 'ثبت ورود سفارش انجام نشد.');
      return false;
    }

    final details = <SubmitDetail>[];
    for (final item in order.items) {
      final ware = Ware(
        uuid: item.wareUuid,
        name: item.wareName,
        categoryUuid: '',
        unit: item.unit,
        unitWeight: item.unitWeight,
        numberPerPack: item.numberPerPack,
        numberPerMeter: item.numberPerMeter,
        buyPrice: item.buyPrice,
      )..category = Category(name: item.categoryName);
      ware.category!.factory = Factory(name: item.factoryName);
      final color = item.colorUuid?.trim().isNotEmpty == true
          ? Color(uuid: item.colorUuid, name: item.colorName ?? '')
          : null;
      details.add(
        SubmitDetail(
          submitUuid: submit.first.uuid,
          ware: ware,
          wareUuid: item.wareUuid,
          color: color,
          colorUuid: item.colorUuid,
          qty: item.qty,
          price: item.buyPrice,
          weight: item.qty * item.unitWeight,
          supplier: supplier,
          supplierUuid: supplier.uuid,
          wareHouse: warehouse,
          wareHouseUuid: warehouse.uuid,
          wareHouseType: 1,
        ),
      );
    }
    final inserted = await _submitRepository.insertSubmitDetails(details);
    if (inserted.length != details.length) {
      Get.snackbar('تأیید دریافت', 'ثبت کامل اقلام سفارش انجام نشد.');
      return false;
    }

    await _unhideReceivedWares(warehouse, details.map((item) => item.wareUuid));
    await loadPendingWarehouseOrders();
    pendingWarehouseOrders.removeWhere((value) => value.id == order.id);
    await _savePendingWarehouseOrders();
    // Refresh both warehouse screen data sources after new items are received.
    await loadWarehouseInventory();
    await loadWareHouseWares();
    update([AppGetxId.wareStoredList, AppGetxId.wareHouseStockList]);
    return true;
  }

  Future<List<Stock>> _catalogWarehouseStocks() async {
    final source = jsonDecode(
      await rootBundle.loadString(_warehouseCatalogAsset),
    ) as Map<String, dynamic>;
    List<Map<String, dynamic>> rows(String table) => (source[table] as List)
        .map((row) => Map<String, dynamic>.from(row as Map))
        .toList();

    final factories = {
      for (final row in rows('factory'))
        if (Factory.fromJson(row).uuid != null)
          Factory.fromJson(row).uuid!: Factory.fromJson(row),
    };
    final categories = {
      for (final row in rows('category'))
        if (Category.fromJson(row).uuid != null)
          Category.fromJson(row).uuid!: Category.fromJson(row),
    };
    for (final category in categories.values) {
      category.factory = factories[category.factoryUuid];
    }
    final wares = {
      for (final row in rows('ware'))
        if (Ware.fromJson(row).uuid != null)
          Ware.fromJson(row).uuid!: Ware.fromJson(row),
    };
    for (final ware in wares.values) {
      ware.category = categories[ware.categoryUuid];
    }
    final colors = {
      for (final row in rows('color'))
        if (Color.fromJson(row).uuid != null)
          Color.fromJson(row).uuid!: Color.fromJson(row),
    };

    return (source['warehouse_stock'] as List? ?? [])
        .map(
          (row) => Stock(
            ware: wares[row['ware_uuid']],
            color: colors[row['color_uuid']],
            wareHouse: WareHouse(
              uuid: row['warehouse_uuid'],
              name: row['warehouse_name'],
            ),
            qty: (row['qty'] as num).toDouble(),
          ),
        )
        .where((stock) => stock.qty > 0 && stock.ware != null)
        .toList();
  }

  Future<List<Stock>> _catalogWarehouseStocksSafely() async {
    try {
      return await _catalogWarehouseStocks();
    } catch (_) {
      // The catalog is only a fallback for restored/incomplete data. The
      // warehouse view must still be populated from the local stock tables
      // when the bundled catalog is unavailable or malformed.
      return const <Stock>[];
    }
  }

  void _appendCatalogStocks(
    WareHouse warehouse,
    Iterable<Stock> catalogStocks,
  ) {
    String key(Stock stock) => '${warehouse.uuid}|${stock.ware?.uuid}';
    final existingKeys = warehouse.stocks.map(key).toSet();
    for (final stock in catalogStocks) {
      if (stock.wareHouse?.uuid != warehouse.uuid || stock.ware == null) {
        continue;
      }
      if (!existingKeys.add(key(stock))) continue;
      stock.wareHouse = warehouse;
      warehouse.stocks.add(stock);
    }
  }

  Future<int?> latestPurchasePriceFor({
    required String supplierUuid,
    required String wareUuid,
  }) => _submitRepository.latestWarehousePurchasePrice(supplierUuid, wareUuid);

  Future<void> _fillMissingWarehousePurchasePrices(
    Iterable<Stock> stocks,
  ) async {
    for (final stock in stocks) {
      final currentWarePrice = stock.ware?.buyPrice;
      if (currentWarePrice != null && currentWarePrice > 0) {
        stock.purchasePrice = currentWarePrice;
      }
    }
    final missing = stocks
        .where(
          (stock) =>
              stock.wareHouse?.uuid?.isNotEmpty == true &&
              stock.ware?.uuid?.isNotEmpty == true &&
              (stock.ware?.buyPrice ?? 0) <= 0 &&
              (stock.purchasePrice ?? 0) <= 0,
        )
        .toList();
    final byWarehouse = <String, List<Stock>>{};
    for (final stock in missing) {
      byWarehouse
          .putIfAbsent(stock.wareHouse!.uuid!, () => <Stock>[])
          .add(stock);
    }
    try {
      await Future.wait(
        byWarehouse.entries.map((entry) async {
          final prices = await _submitRepository
              .latestWarehouseStockPurchasePrices(entry.key);
          for (final stock in entry.value) {
            final price = prices[stock.ware!.uuid!];
            if (price != null && price > 0) stock.purchasePrice = price;
          }
        }),
      );
    } catch (_) {
      // Price enrichment is optional. A failed price lookup must not remove
      // warehouse items from the list or prevent the report from loading.
    }
  }

  Future<Set<String>?> loadSelectedSupplierUuids() async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File(p.join(directory.path, _selectedSupplierFileName));
    if (!await file.exists()) return null;
    try {
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is List) {
        return decoded
            .map((value) => value.toString())
            .where((value) => value.trim().isNotEmpty)
            .toSet();
      }
    } catch (_) {}
    return <String>{};
  }

  Future<void> saveSelectedSupplierUuids(Iterable<String> uuids) async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File(p.join(directory.path, _selectedSupplierFileName));
    final values = uuids
        .map((uuid) => uuid.trim())
        .where((uuid) => uuid.isNotEmpty)
        .toSet()
        .toList();
    await file.writeAsString(jsonEncode(values), flush: true);
  }

  static const activeWarehouseUuid = '12295993-cd25-11f1-9200-000c29914d50';

  static bool isActiveWarehouse(WareHouse warehouse) =>
      warehouse.uuid?.trim() == activeWarehouseUuid;

  String fixedStockKey(Stock stock) =>
      '${stock.wareHouse?.uuid ?? selectedWareHouse.uuid}|${stock.ware?.uuid}|${stock.color?.uuid ?? ''}';

  String warehouseReportStockKey(Stock stock) {
    final warehouseUuid = stock.wareHouse?.uuid ?? selectedWareHouse.uuid ?? '';
    final categoryName = stock.ware?.category?.name.trim() ?? '';
    final wareName = stock.ware?.name.trim() ?? '';
    return '$warehouseUuid|$categoryName|$wareName';
  }

  bool _isPrimaryWarehouseStock(Stock stock) {
    final prefix =
        '${stock.wareHouse?.uuid ?? selectedWareHouse.uuid}|${stock.ware?.uuid}|';
    return _primaryWarehouseStockKeys.any((key) => key.startsWith(prefix));
  }

  bool _isWarehouseDisplayStock(Stock stock) {
    // Ignore floating-point residue such as 0.0000000000000007, which is
    // displayed as zero but would otherwise enter the warehouse report. The
    // predefined warehouse items are kept visible even when their current
    // balance is zero so the nine configured items do not disappear.
    if (stock.ware == null ||
        (stock.qty <= 0.000001 && !_isPrimaryWarehouseStock(stock))) {
      return false;
    }
    final categoryName = stock.ware?.category?.name.trim() ?? '';
    final wareName = stock.ware?.name.trim() ?? '';
    if (categoryName == 'ارزش' && wareName == 'افزوده') return false;
    final key = fixedStockKey(stock);
    final warehouse = stock.wareHouse ?? selectedWareHouse;
    return !_hiddenStockKeys.contains(key) &&
        !warehouse.hiddenStockKeys.contains(key);
  }

  bool isFixedStock(Stock stock) {
    final key = fixedStockKey(stock);
    return _fixedStockKeys.contains(key);
  }

  Stock _inventoryTargetStock(WareHouse warehouse, Stock requested) {
    final requestedWare = requested.ware;
    if (requestedWare == null) return requested;

    final requestedWareName = requestedWare.name.trim();
    final requestedCategoryName = requestedWare.category?.name.trim() ?? '';
    final requestedCategoryUuid = requestedWare.categoryUuid?.trim() ?? '';
    if (requestedWareName.isEmpty ||
        (requestedCategoryName.isEmpty && requestedCategoryUuid.isEmpty)) {
      return requested;
    }

    final candidates = warehouse.stocks.where((candidate) {
      final ware = candidate.ware;
      final category = ware?.category;
      final sameCategory = requestedCategoryName.isNotEmpty
          ? category?.name.trim() == requestedCategoryName
          : ware?.categoryUuid == requestedCategoryUuid;
      return ware != null &&
          ware.name.trim() == requestedWareName &&
          sameCategory;
    }).toList();
    if (candidates.isEmpty) return requested;

    // The warehouse catalog may contain several rows for the same item name
    // with different colors or legacy UUIDs. For inventory additions the
    // business identity is category name + item name, so keep the canonical
    // primary row when one exists and never split the new receipt by color.
    candidates.sort((a, b) {
      final aPrimary = _isPrimaryWarehouseStock(a);
      final bPrimary = _isPrimaryWarehouseStock(b);
      if (aPrimary != bPrimary) return aPrimary ? -1 : 1;

      final aSameWare = a.ware?.uuid == requestedWare.uuid;
      final bSameWare = b.ware?.uuid == requestedWare.uuid;
      if (aSameWare != bSameWare) return aSameWare ? -1 : 1;

      final aPositive = a.qty > 0.000001;
      final bPositive = b.qty > 0.000001;
      if (aPositive != bPositive) return aPositive ? -1 : 1;
      return 0;
    });
    return candidates.first;
  }

  // Keep the warehouse list aligned with the database stock view. The
  // "selected suppliers" preference only controls selection state and must
  // not hide stock that already exists in the warehouse.
  bool isWarehouseStockVisible(Stock stock) => _isWarehouseDisplayStock(stock);

  Future<void> loadWarehouseDisplayPreferences() async {
    await _loadFixedStockPreferences();
    _mergeServerHiddenStockKeys(await _submitRepository.allWareHouses());
  }

  void _mergeServerHiddenStockKeys(Iterable<WareHouse> warehouses) {
    for (final warehouse in warehouses) {
      _hiddenStockKeys.addAll(warehouse.hiddenStockKeys);
    }
  }

  Future<void> _loadFixedStockPreferences() async {
    if (_fixedSelectionPreferencesLoaded) return;
    _fixedSelectionPreferencesLoaded = true;
    final directory = await getApplicationDocumentsDirectory();
    final file = File(p.join(directory.path, 'warehouse_fixed_stocks.json'));
    if (!await file.exists()) return;
    try {
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is Map) {
        _legacyFixedSelectionNeedsCleanup = decoded['version'] == null;
        final fixedValues = (decoded['fixed'] as List? ?? [])
            .map((value) => value.toString())
            .toList();
        final hiddenValues = (decoded['hidden'] as List? ?? [])
            .map((value) => value.toString())
            .toList();
        // Version 2 accidentally treated every item that was unmarked as
        // "fixed" as hidden. If there are no fixed items, repair that legacy
        // state once the real positive warehouse stocks are known.
        _legacyHiddenSelectionNeedsCleanup =
            decoded['version'] == 2 &&
            fixedValues.isEmpty &&
            hiddenValues.isNotEmpty;
        _fixedStockKeys
          ..clear()
          ..addAll(fixedValues);
        _hiddenStockKeys
          ..clear()
          ..addAll(hiddenValues);
      } else if (decoded is List) {
        _legacyFixedSelectionNeedsCleanup = true;
        _fixedStockKeys
          ..clear()
          ..addAll(decoded.map((value) => value.toString()));
      }
    } catch (_) {
      _fixedStockKeys.clear();
      _hiddenStockKeys.clear();
      _legacyFixedSelectionNeedsCleanup = false;
    }
  }

  Future<void> _saveFixedStockPreferences() async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File(p.join(directory.path, 'warehouse_fixed_stocks.json'));
    await file.writeAsString(
      jsonEncode({
        'version': 2,
        'fixed': _fixedStockKeys.toList(),
        'hidden': _hiddenStockKeys.toList(),
      }),
      flush: true,
    );
  }

  Future<void> setFixedStock(Stock stock, bool fixed) async {
    await _loadFixedStockPreferences();
    final key = fixedStockKey(stock);
    if (fixed) {
      _fixedStockKeys.add(key);
      _hiddenStockKeys.remove(key);
    } else {
      _fixedStockKeys.remove(key);
    }
    await _saveFixedStockPreferences();
    update([AppGetxId.wareStoredList]);
  }

  Future<void> _unhideReceivedWares(
    WareHouse warehouse,
    Iterable<String> wareUuids,
  ) async {
    await _loadFixedStockPreferences();
    final prefixes = wareUuids
        .where((uuid) => uuid.isNotEmpty)
        .map((uuid) => '${warehouse.uuid}|$uuid|')
        .toList();
    // Stock balances are shared across colors, so clear every color's flag.
    bool matches(String key) => prefixes.any(key.startsWith);
    final previousCount = warehouse.hiddenStockKeys.length;
    warehouse.hiddenStockKeys.removeWhere(matches);
    if (warehouse.hiddenStockKeys.length != previousCount) {
      await _submitRepository.updateWareHouse(warehouse);
    }
    _hiddenStockKeys.removeWhere(matches);
    for (final cached in [selectedWareHouse, ...warehouseInventory]) {
      if (cached.uuid == warehouse.uuid) {
        cached.hiddenStockKeys.removeWhere(matches);
      }
    }
    await _saveFixedStockPreferences();
  }

  Future<void> hideStock(Stock stock) async {
    await _loadFixedStockPreferences();
    final key = fixedStockKey(stock);
    final warehouse = stock.wareHouse ?? selectedWareHouse;
    warehouse.hiddenStockKeys.add(key);
    _fixedStockKeys.remove(key);
    _hiddenStockKeys.add(key);
    wares.remove(stock);
    selectedWareHouse.stocks.remove(stock);
    wares.removeWhere((item, _) => fixedStockKey(item) == key);
    selectedWareHouse.stocks.removeWhere((item) => fixedStockKey(item) == key);
    for (final inventoryWarehouse in warehouseInventory) {
      if (inventoryWarehouse.uuid != warehouse.uuid) continue;
      inventoryWarehouse.stocks.removeWhere(
        (item) => fixedStockKey(item) == key,
      );
    }
    await _saveFixedStockPreferences();
    if (warehouse.uuid?.isNotEmpty == true) {
      await _submitRepository.updateWareHouse(warehouse);
      if (Get.isRegistered<SyncController>()) {
        unawaited(
          Get.find<SyncController>().startSyncing(
            force: true,
            showError: false,
          ),
        );
      }
    }
    if (Get.isRegistered<ReportController>()) {
      unawaited(Get.find<ReportController>().refreshWarehousePurchaseValue());
    }
    update([AppGetxId.wareStoredList, AppGetxId.wareHouseStockList]);
  }

  Future<void> loadWareHouses() async {
    wait = true;
    update([AppGetxId.wareHouseList]);
    final warehouses = await _submitRepository.allWareHouses();
    final loadedWarehouses = await Future.wait(
      warehouses.map(
        (warehouse) => _submitRepository.getWareHouse(warehouse.uuid ?? ''),
      ),
    );
    wareHouses = loadedWarehouses
        .whereType<WareHouse>()
        .where(isActiveWarehouse)
        .toList();
    wait = false;
    update([AppGetxId.wareHouseList]);
  }

  Future<void> loadWarehouseInventory() async {
    inventoryLoading = true;
    try {
      await _loadFixedStockPreferences();
      final warehouses = await _submitRepository.allWareHouses();
      warehouseInventory = (await Future.wait(
        warehouses.map(
          (warehouse) => _submitRepository.getWareHouse(warehouse.uuid ?? ''),
        ),
      )).whereType<WareHouse>().where(isActiveWarehouse).toList();
      if (warehouseInventory.isNotEmpty) {
        final selectedUuid = selectedWareHouse.uuid;
        selectedWareHouse = warehouseInventory.firstWhere(
          (warehouse) => warehouse.uuid == selectedUuid,
          orElse: () => warehouseInventory.first,
        );
      }
      final catalogStocks = await _catalogWarehouseStocksSafely();
      _mergeServerHiddenStockKeys(warehouseInventory);
      for (final warehouse in warehouseInventory) {
        _appendCatalogStocks(warehouse, catalogStocks);
        for (final stock in warehouse.stocks) {
          stock.wareHouse = warehouse;
        }
      }
      await _fillMissingWarehousePurchasePrices(
        warehouseInventory.expand((warehouse) => warehouse.stocks),
      );
    } finally {
      inventoryLoading = false;
      update([AppGetxId.wareHouseStockList]);
    }
  }

  selectWareHouse(WareHouse _) async {
    var result = await _submitRepository.getWareHouse(activeWarehouseUuid);

    if (result != null) {
      _appendCatalogStocks(result, await _catalogWarehouseStocksSafely());
      _mergeServerHiddenStockKeys([result]);
      selectedWareHouse = result;
      for (final stock in selectedWareHouse.stocks) {
        stock.wareHouse = selectedWareHouse;
      }
      await _fillMissingWarehousePurchasePrices(selectedWareHouse.stocks);
      selectedWareHouse.stocks.sort((a, b) => b.qty.compareTo(a.qty));
      selectedWareHouse.stocks = selectedWareHouse.stocks
          .where(
            (element) => element.qty > 0 || _isPrimaryWarehouseStock(element),
          )
          .toList();
    }
    update([AppGetxId.wareHouseStockList]);
  }

  Future<List<SubmitDetail>> getWareHouseCardex(
    String wareUuid,
    String colorUuid, {
    String? warehouseUuid,
  }) async {
    final targetWarehouseUuid = warehouseUuid ?? selectedWareHouse.uuid ?? '';
    if (targetWarehouseUuid.isEmpty) return [];
    var result = await _submitRepository.getWareHouseCardex(
      targetWarehouseUuid,
      wareUuid,
      colorUuid,
      true,
    );
    result.removeWhere((detail) => detail.syncStatus == SyncStatus.deleted);
    final undated = DateTime.fromMillisecondsSinceEpoch(0);
    result.sort(
      (a, b) => (b.warehouseMovementDate ?? undated).compareTo(
        a.warehouseMovementDate ?? undated,
      ),
    );
    cardex.clear();
    cardex.assignAll(result);

    update([AppGetxId.cardexList]);
    return result;
  }

  Future<Map<String, Map<String, double>>> warehouseYearAmounts(
    List<Stock> stocks,
  ) async {
    final result = <String, Map<String, double>>{};
    final year = Jalali.now().year;
    final yearStart = Jalali(year, 1, 1).toDateTime();
    final nextYearStart = Jalali(year + 1, 1, 1).toDateTime();
    for (final stock in stocks) {
      final warehouseUuid = stock.wareHouse?.uuid;
      final wareUuid = stock.ware?.uuid;
      if (warehouseUuid == null || wareUuid == null) continue;

      final details = await _submitRepository.getWareHouseCardex(
        warehouseUuid,
        wareUuid,
        '',
        true,
      );
      var purchaseAmount = 0.0;
      var saleAmount = 0.0;
      final salePriceCache = <String, int?>{};
      for (final detail in details) {
        final invoiceUuid = detail.submit?.invoiceUuid;
        if (detail.wareHouseType == 0 ||
            detail.syncStatus == SyncStatus.deleted ||
            detail.submit?.isTemp == true) {
          continue;
        }
        if (detail.wareHouseType > 0) {
          final purchaseDate = detail.submit?.date;
          if (purchaseDate == null ||
              purchaseDate.isBefore(yearStart) ||
              !purchaseDate.isBefore(nextYearStart)) {
            continue;
          }
          final purchasePrice = detail.price.toDouble();
          purchaseAmount += detail.qty.abs() * purchasePrice;
          continue;
        }
        // The warehouse movement date anchors the report period. The linked
        // customer invoice supplies the sale price, even if it is older.
        final warehouseExitDate = detail.submit?.date;
        if (invoiceUuid == null ||
            invoiceUuid.isEmpty ||
            warehouseExitDate == null ||
            warehouseExitDate.isBefore(yearStart) ||
            !warehouseExitDate.isBefore(nextYearStart)) {
          continue;
        }
        final priceKey =
            '$invoiceUuid|${detail.wareUuid}|${detail.colorUuid ?? ''}';
        final invoicePrice = salePriceCache.containsKey(priceKey)
            ? salePriceCache[priceKey]
            : await _submitRepository.invoiceSalePrice(
                invoiceUuid,
                detail.wareUuid,
                detail.colorUuid ?? '',
              );
        salePriceCache[priceKey] = invoicePrice;
        final salePrice =
            (invoicePrice ??
                    detail.ware?.salePrice ??
                    stock.ware?.salePrice ??
                    0)
                .toDouble();
        saleAmount += detail.qty.abs() * salePrice;
      }
      final key = warehouseReportStockKey(stock);
      final totals = result.putIfAbsent(
        key,
        () => <String, double>{'purchase': 0, 'sale': 0},
      );
      totals['purchase'] = (totals['purchase'] ?? 0) + purchaseAmount;
      totals['sale'] = (totals['sale'] ?? 0) + saleAmount;
    }
    return result;
  }

  addWareHouse(WareHouse wareHouse) async {
    await _submitRepository.insertWareHouses([wareHouse]);
    loadWareHouses();
  }

  changeNoneZero() {
    setJustNoneZero(!justNoneZero.value);
  }

  setJustNoneZero(bool value) {
    if (justNoneZero.value == value) return;
    justNoneZero.value = value;
    if (selectedWareHouse.uuid != null) {
      selectWareHouse(selectedWareHouse);
    }
  }

  inventoryModification(
    Stock stock,
    String inventory, {
    String description = AppStrings.inventoryModification,
    bool increase = false,
    bool refreshAfterSave = true,
  }) async {
    final warehouse = await _submitRepository.getWareHouse(activeWarehouseUuid);
    if (warehouse == null) {
      Get.snackbar('اصلاح موجودی', 'انبار انتخاب نشده است.');
      return;
    }
    for (final item in warehouse.stocks) {
      item.wareHouse = warehouse;
    }

    double i = (double.tryParse(inventory) ?? 0)
        .clamp(0.0, double.infinity)
        .toDouble();
    i = stock.ware?.qtyByPack(selectedUnit.value, i) ?? i;
    final currentQty = stock.qty;
    final q = currentQty + (increase ? i : -i);
    final w = i * (stock.ware?.unitWeight ?? 0);
    var submit = await _submitRepository.insertSubmits([
      Submit(desc: description, weight: w.abs(), isTemp: false),
    ]);
    if (submit.isNotEmpty) {
      var sd = await _submitRepository.insertSubmitDetails([
        SubmitDetail(
          submitUuid: submit.first.uuid,
          weight: w.abs(),
          colorUuid: stock.color?.uuid,
          wareUuid: stock.ware?.uuid ?? '',
          // The detail stores the moved quantity. The sign comes from the
          // warehouse movement type; q is the resulting stock balance.
          qty: i,
          supplierUuid: null,
          wareHouseType: increase ? 1 : -1,
          wareHouseUuid: warehouse.uuid,
        ),
      ]);
      if (sd.isNotEmpty) {
        if (!refreshAfterSave) return;
        stock.qty = q;
        for (var element in warehouse.stocks) {
          if (_sameWarehouseItemByName(element.ware, stock.ware)) {
            element.qty = q;
          }
        }
        selectedWareHouse = warehouse;
        final cachedWarehouseIndex = warehouseInventory.indexWhere(
          (item) => item.uuid == warehouse.uuid,
        );
        if (cachedWarehouseIndex >= 0) {
          warehouseInventory[cachedWarehouseIndex] = warehouse;
        } else {
          warehouseInventory = [...warehouseInventory, warehouse];
        }
        update([AppGetxId.wareHouseStockList]);
        await loadWarehouseInventory();
        await loadWareHouseWares();
      }
    }
  }

  Future<double> currentInventoryFor(Ware ware) async {
    final warehouse = await _submitRepository.getWareHouse(activeWarehouseUuid);
    if (warehouse == null) return 0;
    final target = _inventoryTargetStock(warehouse, Stock(ware: ware));
    return target.qty;
  }

  Future<bool> isInventoryHiddenFor(Ware ware) async {
    await _loadFixedStockPreferences();
    final warehouse = await _submitRepository.getWareHouse(activeWarehouseUuid);
    if (warehouse == null) return false;
    final target = _inventoryTargetStock(warehouse, Stock(ware: ware));
    final prefix = '${warehouse.uuid}|${target.ware?.uuid ?? ware.uuid}|';
    return _hiddenStockKeys.any((key) => key.startsWith(prefix)) ||
        warehouse.hiddenStockKeys.any((key) => key.startsWith(prefix));
  }

  Future<bool> addInventory(
    Stock stock,
    Person supplier,
    String qty, {
    String price = '',
  }) async {
    final warehouse = await _submitRepository.getWareHouse(activeWarehouseUuid);
    if (warehouse == null) {
      Get.snackbar('افزایش موجودی', 'انبار انتخاب نشده است.');
      return false;
    }
    for (final item in warehouse.stocks) {
      item.wareHouse = warehouse;
    }

    // Items opened from the warehouse add flow can arrive without a color.
    // Resolve them by category + item name so the receipt joins the existing
    // warehouse balance instead of creating a separate color bucket.
    final targetStock = _inventoryTargetStock(warehouse, stock);
    final targetWare = targetStock.ware ?? stock.ware;
    final targetColor = targetStock.color;

    final normalizedQty = qty.replaceAll(',', '').replaceAll('٬', '');
    double q = (double.tryParse(normalizedQty) ?? 0)
        .clamp(0.0, double.infinity)
        .toDouble();
    if (q <= 0) {
      Get.snackbar('افزایش موجودی', 'تعداد کالا باید بیشتر از صفر باشد.');
      return false;
    }
    q = targetWare?.qtyByPack(selectedUnit.value, q) ?? q;
    final w = q * (stock.ware?.unitWeight ?? 0);
    final purchasePrice = price.toIntFromFormatted();
    final ware = targetWare;
    final previousWarePrice = ware?.buyPrice;
    var warePriceUpdated = false;
    var purchaseRecorded = false;

    Future<void> restoreWarePrice() async {
      if (!warePriceUpdated || purchaseRecorded || ware == null) return;
      try {
        await Get.find<WareController>().updateWareBuyPrice(
          ware,
          previousWarePrice ?? 0,
        );
      } catch (_) {
        // Preserve the original inventory-save error.
      }
      warePriceUpdated = false;
    }

    try {
      if (ware != null) {
        await Get.find<WareController>().updateWareBuyPrice(
          ware,
          purchasePrice,
        );
        warePriceUpdated = true;
      }

      // ورود خرید از تأمین‌کننده به انبار، خودِ تأیید تحویل است؛ نباید این
      // رکورد به‌عنوان بارِ در انتظار تأیید در حساب تأمین‌کننده بماند.
      final submit = await _submitRepository.insertSubmits([
        Submit(
          desc: AppStrings.inventoryModification,
          weight: w.abs(),
          isTemp: false,
        ),
      ]);
      if (submit.isEmpty) {
        await restoreWarePrice();
        Get.snackbar('افزایش موجودی', 'ثبت ورود کالا انجام نشد.');
        return false;
      }

      final details = await _submitRepository.insertSubmitDetails([
        SubmitDetail(
          submitUuid: submit.first.uuid,
          weight: w.abs(),
          colorUuid: targetColor?.uuid,
          ware: targetWare,
          wareUuid: targetWare?.uuid ?? '',
          qty: q,
          price: purchasePrice,
          supplierUuid: supplier.uuid,
          supplier: supplier,
          wareHouseType: 1,
          wareHouseUuid: warehouse.uuid,
          wareHouse: warehouse,
        ),
      ]);
      if (details.isEmpty) {
        await restoreWarePrice();
        Get.snackbar('افزایش موجودی', 'جزئیات ورود کالا ثبت نشد.');
        return false;
      }
      purchaseRecorded = true;
      await _unhideReceivedWares(warehouse, [targetWare?.uuid ?? '']);

      var stockUpdated = false;
      if (warehouse.stocks.contains(targetStock)) {
        targetStock.qty = (targetStock.qty + q)
            .clamp(0.0, double.infinity)
            .toDouble();
        stockUpdated = true;
      }
      if (!stockUpdated) {
        warehouse.stocks.add(
          Stock(
            wareHouse: warehouse,
            ware: targetWare,
            color: targetColor,
            qty: q,
          ),
        );
      }
      // Publish the updated local balance immediately. The warehouse screen
      // may still hold a different in-memory warehouse snapshot than the one
      // returned by the add-inventory flow.
      selectedWareHouse = warehouse;
      final cachedWarehouseIndex = warehouseInventory.indexWhere(
        (item) => item.uuid == warehouse.uuid,
      );
      if (cachedWarehouseIndex >= 0) {
        warehouseInventory[cachedWarehouseIndex] = warehouse;
      } else {
        warehouseInventory = [...warehouseInventory, warehouse];
      }
      // The selected warehouse can be an older in-memory snapshot (especially
      // when this flow starts from the catalog). Reload it from the stock view
      // after the purchase is persisted so the new supplier entry is visible
      // immediately in the warehouse screen as well.
      update([AppGetxId.wareHouseStockList, AppGetxId.wareStoredList]);
      await loadWarehouseInventory();
      await loadWareHouseWares();
      return true;
    } catch (_) {
      await restoreWarePrice();
      Get.snackbar(
        'افزایش موجودی',
        'ثبت ورود کالا انجام نشد. دوباره تلاش کنید.',
      );
      return false;
    }
  }

  selectWareUnit(String string) {
    selectedUnit.value = string;
  }

  Future<void> loadWareHouseWares() async {
    // A reload requested after a purchase must run after any older load,
    // otherwise that older snapshot can remain visible until restart.
    while (_wareStoredLoadCompletion != null) {
      await _wareStoredLoadCompletion!.future;
    }
    final completion = Completer<void>();
    _wareStoredLoadCompletion = completion;
    wareStoredLoading = true;
    update([AppGetxId.wareStoredList]);

    try {
      await _loadFixedStockPreferences();
      final allWareHouses = await _submitRepository.allWareHouses();
      _mergeServerHiddenStockKeys(allWareHouses);
      final loadedWares = <Stock, List<Ware>>{};
      var loadedWarehouses = await Future.wait(
        allWareHouses
            .where(isActiveWarehouse)
            .map(
              (warehouse) =>
                  _submitRepository.getWareHouse(warehouse.uuid ?? ''),
            ),
      );

      var fixedPreferencesChanged = false;
      final positiveStockKeys = <String>{};
      for (final wh in loadedWarehouses.whereType<WareHouse>()) {
        for (final stock in wh.stocks) {
          stock.wareHouse = wh;
          if (stock.qty > 0.000001 && stock.ware != null) {
            positiveStockKeys.add(fixedStockKey(stock));
          }
        }
      }

      final catalogStocks = await _catalogWarehouseStocksSafely();
      await _fillMissingWarehousePurchasePrices([
        ...loadedWarehouses.whereType<WareHouse>().expand((wh) => wh.stocks),
        ...catalogStocks,
      ]);
      for (final stock in catalogStocks) {
        if (stock.qty > 0.000001 &&
            stock.ware != null &&
            stock.wareHouse != null &&
            isActiveWarehouse(stock.wareHouse!)) {
          positiveStockKeys.add(fixedStockKey(stock));
        }
      }

      if (_legacyHiddenSelectionNeedsCleanup &&
          positiveStockKeys.isNotEmpty &&
          positiveStockKeys.every(_hiddenStockKeys.contains)) {
        _hiddenStockKeys.removeAll(positiveStockKeys);
        var serverHiddenKeysChanged = false;
        for (final wh in loadedWarehouses.whereType<WareHouse>()) {
          final oldHiddenCount = wh.hiddenStockKeys.length;
          wh.hiddenStockKeys.removeAll(positiveStockKeys);
          serverHiddenKeysChanged |=
              oldHiddenCount != wh.hiddenStockKeys.length;
        }
        if (serverHiddenKeysChanged) {
          try {
            await Future.wait(
              loadedWarehouses
                  .whereType<WareHouse>()
                  .where((warehouse) => warehouse.uuid?.isNotEmpty == true)
                  .map(_submitRepository.updateWareHouse),
            );
          } catch (_) {
            // The local list is still repaired even if the server-side
            // preference update needs to be retried by the normal sync flow.
          }
        }
        fixedPreferencesChanged = true;
      }
      if (positiveStockKeys.isNotEmpty) {
        _legacyHiddenSelectionNeedsCleanup = false;
      }

      final availableStockKeys = <String>{};
      final recordedProductKeys = <String>{
        for (final wh in loadedWarehouses.whereType<WareHouse>())
          for (final stock in wh.stocks) '${wh.uuid}|${stock.ware?.uuid}',
      };
      for (final wh in loadedWarehouses.whereType<WareHouse>()) {
        for (final stock in wh.stocks) {
          // The warehouse UUID is part of the hide key. Set the parent
          // warehouse before checking visibility so a hidden stock does not
          // reappear after the list is reloaded.
          stock.wareHouse = wh;
          // The warehouse screen is intentionally limited to real positive
          // balances. Keep zero/negative rows out of the loaded display data.
          if (!_isWarehouseDisplayStock(stock)) continue;
          final ware = stock.ware!;
          final key = fixedStockKey(stock);
          availableStockKeys.add(key);
          loadedWares.putIfAbsent(stock, () => []).add(ware);
        }
      }

      for (final stock in catalogStocks) {
        final productKey = '${stock.wareHouse?.uuid}|${stock.ware?.uuid}';
        if (!recordedProductKeys.add(productKey)) continue;
        final key = fixedStockKey(stock);
        if (!availableStockKeys.add(key)) continue;
        loadedWares[stock] = [stock.ware!];
      }

      // The old implementation automatically wrote every existing stock into
      // the fixed list. Keep a real manual list (for example 15 selected
      // items), but discard that legacy all-items snapshot once.
      if (_legacyFixedSelectionNeedsCleanup &&
          _hiddenStockKeys.isEmpty &&
          availableStockKeys.isNotEmpty &&
          availableStockKeys.every(_fixedStockKeys.contains)) {
        _fixedStockKeys.clear();
        fixedPreferencesChanged = true;
      }
      _legacyFixedSelectionNeedsCleanup = false;
      if (fixedPreferencesChanged) await _saveFixedStockPreferences();

      // داده قبلی تا آماده‌شدن نتیجه جدید روی صفحه می‌ماند و صفحه خالی نمی‌شود.
      wares = loadedWares;
    } finally {
      wareStoredLoading = false;
      _wareStoredLoadCompletion = null;
      completion.complete();
      update([AppGetxId.wareStoredList]);
    }
  }

  Future<void> refreshAfterWareEdit() async {
    final currentWareHouse = selectedWareHouse;
    await loadWareHouseWares();

    if (currentWareHouse.uuid != null && currentWareHouse.uuid!.isNotEmpty) {
      await selectWareHouse(currentWareHouse);
    } else {
      update([AppGetxId.wareHouseStockList]);
    }
  }

  double getWareQty(String? wareUuid, String? colorUuid) {
    double result = 0;
    selectedWareHouse.stocks.forEach((element) {
      if (isWarehouseStockVisible(element) && element.ware?.uuid == wareUuid) {
        result += element.qty;
      }
    });
    return result;
  }

  double getWareQtyByName(Ware? ware, {Color? color}) {
    final requestedName = ware?.name.trim() ?? '';
    final requestedCategoryName = ware?.category?.name.trim() ?? '';
    final requestedCategoryUuid = ware?.categoryUuid?.trim() ?? '';
    final requestedColorName = color?.displayName.trim() ?? '';
    if (requestedName.isEmpty) return 0;

    return selectedWareHouse.stocks
        .where((stock) {
          if (!isWarehouseStockVisible(stock)) return false;
          final stockWare = stock.ware;
          if (stockWare?.name.trim() != requestedName) return false;
          if (requestedCategoryName.isNotEmpty) {
            if (stockWare?.category?.name.trim() != requestedCategoryName) {
              return false;
            }
          } else if (requestedCategoryUuid.isNotEmpty &&
              stockWare?.categoryUuid != requestedCategoryUuid) {
            return false;
          }
          final stockColorName = stock.color?.displayName.trim() ?? '';
          return stockColorName == requestedColorName;
        })
        .fold<double>(0, (total, stock) => total + stock.qty);
  }

  bool _sameWarehouseItemByName(Ware? first, Ware? second) {
    final firstName = first?.name.trim() ?? '';
    final secondName = second?.name.trim() ?? '';
    if (firstName.isEmpty || secondName.isEmpty || firstName != secondName) {
      return false;
    }
    final firstCategory = first?.category?.name.trim() ?? '';
    final secondCategory = second?.category?.name.trim() ?? '';
    if (firstCategory.isNotEmpty && secondCategory.isNotEmpty) {
      return firstCategory == secondCategory;
    }
    return first?.categoryUuid == second?.categoryUuid;
  }
}

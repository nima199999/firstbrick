import 'dart:convert';

import 'package:khesht/utils/platform_io.dart';

import 'package:get/get.dart';
import 'package:khesht/models/category_color_model.dart';
import 'package:khesht/models/category_model.dart';
import 'package:khesht/models/color_model.dart';
import 'package:khesht/models/factory_model.dart';
import 'package:khesht/models/ware_model.dart';
import 'package:khesht/repositories/ware_repository.dart';
import 'package:khesht/utils/getx_id.dart';
import 'package:khesht/utils/search_utils.dart';
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:khesht/utils/theme.dart';
import 'package:path/path.dart' as p;
import 'package:khesht/utils/platform_io.dart';
import 'package:uuid/uuid.dart';

class WareController extends GetxController {
  // These records only provide the local foreign-key anchor required for an
  // invoice line. They are intentionally hidden from the catalog and are not
  // synchronized as ordinary factory/category/ware records.
  static const String miscellaneousFactoryUuid =
      '00000000-0000-0000-0000-000000000001';
  static const String miscellaneousCategoryUuid =
      '00000000-0000-0000-0000-000000000002';

  static bool isMiscellaneousWare(Ware ware) =>
      ware.categoryUuid == miscellaneousCategoryUuid;

  WareController(this._wareRepository);

  bool _selectMode = false;
  bool _warehouseInventorySelectionMode = false;
  bool isFactoryMenuOpen = false;
  final WareRepository _wareRepository;
  final RxBool editSelectionMode = false.obs;
  final RxList<Factory> factories = <Factory>[].obs;
  final RxList<Color> colors = <Color>[].obs;
  final RxList<Color> searchedColors = <Color>[].obs;
  final RxList<Ware> searchWares = <Ware>[].obs;
  final RxList<Ware> selectedWares = <Ware>[].obs;
  final RxBool activeOnly = true.obs;
  int catalogCategoryCount = 0;
  int catalogWareCount = 0;
  Factory selectedFactory = Factory();
  Category selectedCategory = Category();
  String? selectedUnitType;
  final List<String> _wareUnits = [];
  Future<void>? _wareUnitsLoad;

  Ware selectedWare = Ware();
  double? warehouseEditStockQty;
  String? lastWareSaveError;

  Map<String, double> scrollOffset = {};
  final Map<String, Set<String>> _factorySupplierIds = {};
  Future<void>? _factorySupplierPreferencesLoad;
  final Map<String, List<String>> _categoryWareOrder = {};
  Future<void>? _categoryWareOrderLoad;
  final Map<String, List<String>> _factoryCategoryOrder = {};
  Future<void>? _factoryCategoryOrderLoad;
  List<Ware>? _searchWaresCache;

  @override
  void onInit() {
    super.onInit();
    loadFactorySupplierPreferences();
    loadFactoryActiveFilter();
    loadWareUnits();
  }

  Future<void> loadWareUnits() {
    return _wareUnitsLoad ??= _readWareUnits();
  }

  Future<void> _readWareUnits() async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File(p.join(directory.path, 'ware_units.json'));
    if (!await file.exists()) return;
    try {
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is List) {
        _wareUnits
          ..clear()
          ..addAll(
            decoded
                .map((value) => value.toString().trim())
                .where((value) => value.isNotEmpty)
                .toSet(),
          );
      }
    } catch (_) {
      _wareUnits.clear();
    }
  }

  List<String> get wareUnits => List.unmodifiable(_wareUnits);

  Future<void> saveWareUnit(String unit) async {
    final value = unit.trim();
    if (value.isEmpty) return;
    await loadWareUnits();
    _wareUnits.removeWhere((item) => item.toLowerCase() == value.toLowerCase());
    _wareUnits.insert(0, value);
    final directory = await getApplicationDocumentsDirectory();
    final file = File(p.join(directory.path, 'ware_units.json'));
    await file.writeAsString(jsonEncode(_wareUnits), flush: true);
  }

  Future<void> loadFactoryActiveFilter() async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File(p.join(directory.path, 'factory_active_filter.json'));
    if (!await file.exists()) return;
    try {
      activeOnly.value = jsonDecode(await file.readAsString()) as bool;
    } catch (_) {
      activeOnly.value = true;
    }
  }

  Future<void> setFactoryActiveFilter(bool value) async {
    activeOnly.value = value;
    final directory = await getApplicationDocumentsDirectory();
    final file = File(p.join(directory.path, 'factory_active_filter.json'));
    await file.writeAsString(jsonEncode(value), flush: true);
  }

  Future<void> loadFactorySupplierPreferences() {
    return _factorySupplierPreferencesLoad ??=
        _readFactorySupplierPreferences();
  }

  Future<void> _readFactorySupplierPreferences() async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File(p.join(directory.path, 'factory_suppliers.json'));
    if (!await file.exists()) return;

    try {
      final decoded = jsonDecode(await file.readAsString()) as Map;
      _factorySupplierIds
        ..clear()
        ..addAll(
          decoded.map((factoryUuid, supplierUuids) {
            final ids = (supplierUuids as List)
                .map((uuid) => uuid.toString())
                .toSet();
            return MapEntry(factoryUuid.toString(), ids);
          }),
        );
    } catch (_) {
      _factorySupplierIds.clear();
    }
  }

  Future<void> _loadCategoryWareOrder() {
    return _categoryWareOrderLoad ??= _readCategoryWareOrder();
  }

  Future<void> _readCategoryWareOrder() async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File(p.join(directory.path, 'category_ware_order.json'));
    if (!await file.exists()) return;
    try {
      final decoded = jsonDecode(await file.readAsString()) as Map;
      _categoryWareOrder
        ..clear()
        ..addAll(
          decoded.map(
            (key, value) => MapEntry(
              key.toString(),
              (value as List).map((uuid) => uuid.toString()).toList(),
            ),
          ),
        );
    } catch (_) {
      _categoryWareOrder.clear();
    }
  }

  Future<void> _loadFactoryCategoryOrder() {
    return _factoryCategoryOrderLoad ??= _readFactoryCategoryOrder();
  }

  Future<void> _readFactoryCategoryOrder() async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File(p.join(directory.path, 'factory_category_order.json'));
    if (!await file.exists()) return;
    try {
      final decoded = jsonDecode(await file.readAsString()) as Map;
      _factoryCategoryOrder
        ..clear()
        ..addAll(
          decoded.map(
            (key, value) => MapEntry(
              key.toString(),
              (value as List).map((uuid) => uuid.toString()).toList(),
            ),
          ),
        );
    } catch (_) {
      _factoryCategoryOrder.clear();
    }
  }

  Future<Set<String>> preferredSuppliersForFactories(
    Iterable<String> factoryUuids,
  ) async {
    await loadFactorySupplierPreferences();
    return factoryUuids
        .expand((uuid) => _factorySupplierIds[uuid] ?? const <String>{})
        .toSet();
  }

  Future<Set<String>> factoriesForSupplier(String supplierUuid) async {
    await loadFactorySupplierPreferences();
    return _factorySupplierIds.entries
        .where((entry) => entry.value.contains(supplierUuid))
        .map((entry) => entry.key)
        .toSet();
  }

  Future<void> saveSupplierFactories(
    String supplierUuid,
    Set<String> factoryUuids,
  ) async {
    await loadFactorySupplierPreferences();
    for (final entry in _factorySupplierIds.entries) {
      entry.value.remove(supplierUuid);
    }
    _factorySupplierIds.removeWhere((_, supplierIds) => supplierIds.isEmpty);
    for (final factoryUuid in factoryUuids) {
      _factorySupplierIds.putIfAbsent(factoryUuid, () => <String>{});
      _factorySupplierIds[factoryUuid]!.add(supplierUuid);
    }

    final directory = await getApplicationDocumentsDirectory();
    final file = File(p.join(directory.path, 'factory_suppliers.json'));
    await file.writeAsString(
      jsonEncode(
        _factorySupplierIds.map((key, value) => MapEntry(key, value.toList())),
      ),
    );
  }

  bool get selectMode => _selectMode;

  bool get warehouseInventorySelectionMode => _warehouseInventorySelectionMode;

  String get packCount => (selectedWare.numberPerPack ?? 0) > 0
      ? "\n(${(selectedWare.qty ~/ selectedWare.numberPerPack!).toFormattedString()} ${AppStrings.pack})"
      : "";

  String get totalSalePrice =>
      (selectedWare.qty > 0 && (selectedWare.salePrice ?? 0) > 0)
      ? "${AppStrings.totalPrice} : ${(selectedWare.qty * selectedWare.salePrice!).toFormattedString()} ${AppStrings.rial}"
      : "";

  String get totalBuyPrice =>
      (selectedWare.qty > 0 && (selectedWare.buyPrice ?? 0) > 0)
      ? "${AppStrings.totalBuyPrice} : ${(selectedWare.qty * selectedWare.buyPrice!).toFormattedString()} ${AppStrings.rial}"
      : "";

  bool checkSelected(Ware ware) =>
      selectedWares.value.any((element) => element.uuid == ware.uuid);

  void changeSelectMode(bool value) {
    _selectMode = value;
  }

  void changeWarehouseInventorySelectionMode(bool value) {
    _warehouseInventorySelectionMode = value;
  }

  void setEditSelectionMode(bool value) {
    editSelectionMode.value = value;
    update([AppGetxId.wareList, AppGetxId.categoryList]);
  }

  void toggleEditSelectionMode() {
    setEditSelectionMode(!editSelectionMode.value);
  }

  setScrollOffset(String screen, double offset) {
    scrollOffset[screen] = offset;
  }

  double getScrollOffset(String screen) {
    return scrollOffset[screen] ?? 0;
  }

  Future<void> loadFactories() async {
    try {
      final factoriesTemp = (await _wareRepository.allFactories())
          .where((factory) => factory.uuid != miscellaneousFactoryUuid)
          .toList();
      final orderedFactories = await _applySavedFactoryOrder(factoriesTemp);
      final categories = (await _wareRepository.allCategories())
          .where(
            (category) =>
                category.uuid != miscellaneousCategoryUuid &&
                category.factoryUuid != miscellaneousFactoryUuid,
          )
          .toList();
      final categoriesByFactory = <String, List<Category>>{};
      for (final category in categories) {
        if (category.syncStatus == SyncStatus.deleted) continue;
        categoriesByFactory
            .putIfAbsent(category.factoryUuid, () => <Category>[])
            .add(category);
      }
      for (final factory in orderedFactories) {
        factory.categories = categoriesByFactory[factory.uuid] ?? <Category>[];
      }
      factories.assignAll(orderedFactories);
      update([AppGetxId.factoryList]);
    } catch (e) {
      Get.snackbar('Error', 'Failed to load factories: $e');
    }
  }

  Future<void> loadCatalogSummary() async {
    try {
      final categories = (await _wareRepository.allCategories())
          .where((category) => category.uuid != miscellaneousCategoryUuid)
          .toList();
      final wares = (await _wareRepository.allWares())
          .where((ware) => !isMiscellaneousWare(ware))
          .toList();
      catalogCategoryCount = categories.length;
      catalogWareCount = wares.length;
      update([AppGetxId.factoryList]);
    } catch (_) {
      // The catalog list remains usable even if summary counts are unavailable.
    }
  }

  Future<List<Factory>> _applySavedFactoryOrder(List<Factory> items) async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File(p.join(directory.path, 'factory_order.json'));
    if (!await file.exists()) return items;
    try {
      final savedOrder = (jsonDecode(await file.readAsString()) as List)
          .map((value) => value.toString())
          .toList();
      final byUuid = {for (final item in items) item.uuid: item};
      final ordered = <Factory>[];
      for (final uuid in savedOrder) {
        final factory = byUuid.remove(uuid);
        if (factory != null) ordered.add(factory);
      }
      ordered.addAll(byUuid.values);
      return ordered;
    } catch (_) {
      return items;
    }
  }

  Future<void> reorderFactories(
    List<Factory> visibleFactories,
    int oldIndex,
    int newIndex,
  ) async {
    if (oldIndex < 0 || oldIndex >= visibleFactories.length) return;
    if (newIndex > oldIndex) newIndex--;
    if (newIndex < 0 || newIndex >= visibleFactories.length) return;

    final visibleIds = visibleFactories.map((factory) => factory.uuid).toSet();
    final reorderedVisible = visibleFactories.toList();
    final moved = reorderedVisible.removeAt(oldIndex);
    reorderedVisible.insert(newIndex, moved);
    var visibleIndex = 0;
    final reorderedAll = factories.map((factory) {
      if (!visibleIds.contains(factory.uuid)) return factory;
      return reorderedVisible[visibleIndex++];
    }).toList();
    factories.assignAll(reorderedAll);
    update([AppGetxId.factoryList]);

    final directory = await getApplicationDocumentsDirectory();
    final file = File(p.join(directory.path, 'factory_order.json'));
    await file.writeAsString(
      jsonEncode(factories.map((factory) => factory.uuid).toList()),
      flush: true,
    );
  }

  Future<void> reorderCategoryWares(
    String categoryUuid,
    List<Ware> visibleWares,
    int oldIndex,
    int newIndex,
  ) async {
    if (oldIndex < 0 || oldIndex >= visibleWares.length) return;
    if (newIndex > oldIndex) newIndex--;
    if (newIndex < 0 || newIndex >= visibleWares.length) return;

    final visibleIds = visibleWares.map((ware) => ware.uuid).toSet();
    final reorderedVisible = visibleWares.toList();
    final moved = reorderedVisible.removeAt(oldIndex);
    reorderedVisible.insert(newIndex, moved);
    var visibleIndex = 0;
    final reorderedAll = selectedCategory.wares.map((ware) {
      if (!visibleIds.contains(ware.uuid)) return ware;
      return reorderedVisible[visibleIndex++];
    }).toList();
    selectedCategory.wares = reorderedAll;
    for (final category in selectedFactory.categories) {
      if (category.uuid == categoryUuid) {
        category.wares = reorderedAll;
      }
    }

    await _loadCategoryWareOrder();
    _categoryWareOrder[categoryUuid] = selectedCategory.wares
        .map((ware) => ware.uuid)
        .whereType<String>()
        .toList();
    final directory = await getApplicationDocumentsDirectory();
    final file = File(p.join(directory.path, 'category_ware_order.json'));
    await file.writeAsString(jsonEncode(_categoryWareOrder), flush: true);
    update([AppGetxId.wareList, AppGetxId.categoryList]);
  }

  Future<void> reorderFactoryCategories(
    String factoryUuid,
    List<Category> visibleCategories,
    int oldIndex,
    int newIndex,
  ) async {
    if (oldIndex < 0 || oldIndex >= visibleCategories.length) return;
    if (newIndex > oldIndex) newIndex--;
    if (newIndex < 0 || newIndex >= visibleCategories.length) return;

    final visibleIds = visibleCategories
        .map((category) => category.uuid)
        .toSet();
    final reorderedVisible = visibleCategories.toList();
    final moved = reorderedVisible.removeAt(oldIndex);
    reorderedVisible.insert(newIndex, moved);
    var visibleIndex = 0;
    selectedFactory.categories = selectedFactory.categories.map((category) {
      if (!visibleIds.contains(category.uuid)) return category;
      return reorderedVisible[visibleIndex++];
    }).toList();

    await _loadFactoryCategoryOrder();
    _factoryCategoryOrder[factoryUuid] = selectedFactory.categories
        .map((category) => category.uuid)
        .whereType<String>()
        .toList();
    final directory = await getApplicationDocumentsDirectory();
    final file = File(p.join(directory.path, 'factory_category_order.json'));
    await file.writeAsString(jsonEncode(_factoryCategoryOrder), flush: true);
    update([AppGetxId.categoryList, AppGetxId.factoryList]);
  }

  ///*******************************************************************************
  ///
  /// select functions
  ///
  selectFactory(Factory factory) async {
    selectedFactory = factory;
    if (selectedFactory.categories.isEmpty) {
      selectedFactory.categories = await _wareRepository.getFactoryCategories(
        factory.uuid ?? "",
      );
    }
    await _loadFactoryCategoryOrder();
    final savedOrder = _factoryCategoryOrder[factory.uuid];
    if (savedOrder != null && savedOrder.isNotEmpty) {
      final ranks = {
        for (var index = 0; index < savedOrder.length; index++)
          savedOrder[index]: index,
      };
      selectedFactory.categories.sort(
        (left, right) => (ranks[left.uuid] ?? 1 << 30).compareTo(
          ranks[right.uuid] ?? 1 << 30,
        ),
      );
    }
    update([AppGetxId.categoryList]);
  }

  Future<void> selectCategory(Category category) async {
    selectedCategory =
        await _wareRepository.getCategoryWithColors(category.uuid ?? "") ??
        Category();
    await _loadCategoryWareOrder();
    final savedOrder = _categoryWareOrder[category.uuid];
    if (savedOrder != null && savedOrder.isNotEmpty) {
      final ranks = {
        for (var index = 0; index < savedOrder.length; index++)
          savedOrder[index]: index,
      };
      selectedCategory.wares.sort(
        (left, right) => (ranks[left.uuid] ?? 1 << 30).compareTo(
          ranks[right.uuid] ?? 1 << 30,
        ),
      );
    }

    update([AppGetxId.wareList, AppGetxId.selectColorInWareDialog]);
  }

  Future<Category> loadCategoryForWarehouseOrder(Category category) async {
    final loaded = await _wareRepository.getCategoryWithColors(
      category.uuid ?? '',
    );
    final result = loaded ?? category;
    result.factory ??= selectedFactory;
    return result;
  }

  Ware selectWare(Ware ware) {
    warehouseEditStockQty = null;
    selectedWare = ware;
    if (isMiscellaneousWare(selectedWare)) {
      selectedFactory = Factory(
        uuid: miscellaneousFactoryUuid,
        name: '',
        isActive: false,
        syncStatus: SyncStatus.synced,
      );
      selectedCategory = Category(
        uuid: miscellaneousCategoryUuid,
        factoryUuid: miscellaneousFactoryUuid,
        name: '',
        isActive: false,
        syncStatus: SyncStatus.synced,
      )..factory = selectedFactory;
      selectedWare.category = selectedCategory;
    } else if (selectedWare.category == null) {
      selectedWare.category = selectedCategory;
      selectedWare.category?.factory = selectedFactory;
    } else {
      selectCategory(selectedWare.category!);
    }
    selectedUnitType = null;
    selectedWare.selectedCategoryColor = null;
    update([AppGetxId.selectColorInWareDialog]);
    return selectedWare;
  }

  Ware selectWareForWarehouseEdit(Ware ware, double stockQty) {
    final selected = selectWare(ware);
    warehouseEditStockQty = stockQty;
    return selected;
  }

  selectColor(Color? color) {
    int i = selectedCategory.colors.indexWhere(
      (element) => element.color?.name == color?.name,
    );
    if (i >= 0) {
      selectedCategory.colors[i].syncStatus = SyncStatus.synced;
    } else {
      selectedCategory.colors.add(CategoryColor(color: color));
    }
    update([AppGetxId.colorList]);
  }

  unselectColor(Color? color, {Category? category}) {
    final targetCategory = category ?? selectedCategory;
    int i = targetCategory.colors.indexWhere(
      (element) => element.color?.name == color?.name,
    );
    if (i >= 0) {
      if (targetCategory.colors[i].uuid != null) {
        targetCategory.colors[i].syncStatus = SyncStatus.deleted;
      } else {
        targetCategory.colors.removeAt(i);
      }
    }
    update([AppGetxId.colorList]);
  }

  Future<void> removeSelectedCategoryColor(
    CategoryColor categoryColor, {
    Category? category,
  }) async {
    final targetCategory =
        category ?? selectedWare.category ?? selectedCategory;
    final index = targetCategory.colors.indexWhere((item) {
      if (categoryColor.uuid?.isNotEmpty == true) {
        return item.uuid == categoryColor.uuid;
      }
      return identical(item, categoryColor);
    });
    if (index < 0) return;

    final item = targetCategory.colors[index];
    if (item.uuid?.isNotEmpty == true) {
      item.syncStatus = SyncStatus.deleted;
      item.updatedAt = DateTime.now();
      await _wareRepository.insertCategoryColors([item]);
    } else {
      targetCategory.colors.removeAt(index);
    }

    update([AppGetxId.colorList, AppGetxId.selectColorInWareDialog]);
  }

  bool checkSelectColor(Color? color) {
    return selectedCategory.colors.any(
      (element) =>
          element.color?.name == color?.name &&
          element.syncStatus != SyncStatus.deleted,
    );
  }

  selectCategoryColor(CategoryColor color) {
    selectedWare.selectedCategoryColor = color;
    update([AppGetxId.selectWareDialog]);
  }

  changeUnitSalePrice(String price) {
    selectedWare.salePrice = price.toIntFromFormatted();
    update([AppGetxId.selectWareDialog]);
  }

  changeUnitBuyPrice(String price) {
    selectedWare.buyPrice = price.toIntFromFormatted();
    update([AppGetxId.selectWareDialog]);
  }

  Future<void> updateWareBuyPrice(Ware ware, int price) async {
    final wareUuid = ware.uuid;
    if (wareUuid == null || wareUuid.isEmpty) {
      throw StateError('شناسه کالا برای ذخیره قیمت خرید موجود نیست');
    }
    final updatedAt = DateTime.now();
    final previousPrice = ware.buyPrice;
    final previousSyncStatus = ware.syncStatus;
    final previousUpdatedAt = ware.updatedAt;
    ware.buyPrice = price;
    ware.syncStatus = SyncStatus.pending;
    ware.updatedAt = updatedAt;

    bool saved;
    try {
      saved = await _wareRepository.updatePurchasePrice(
        wareUuid,
        price,
        updatedAt,
      );
    } catch (_) {
      ware.buyPrice = previousPrice;
      ware.syncStatus = previousSyncStatus;
      ware.updatedAt = previousUpdatedAt;
      rethrow;
    }
    if (!saved) {
      ware.buyPrice = previousPrice;
      ware.syncStatus = previousSyncStatus;
      ware.updatedAt = previousUpdatedAt;
      throw StateError('ذخیره کالا در پایگاه داده انجام نشد');
    }

    final categories = <Category>{
      selectedCategory,
      ...factories.expand((factory) => factory.categories),
    };
    for (final category in categories) {
      for (final categoryWare in category.wares.where(
        (item) => item.uuid == wareUuid,
      )) {
        categoryWare.buyPrice = price;
        categoryWare.syncStatus = SyncStatus.pending;
        categoryWare.updatedAt = updatedAt;
      }
    }
    for (final cachedWare in _searchWaresCache ?? const <Ware>[]) {
      if (cachedWare.uuid == wareUuid) {
        cachedWare.buyPrice = price;
        cachedWare.syncStatus = SyncStatus.pending;
        cachedWare.updatedAt = updatedAt;
      }
    }
    update([AppGetxId.wareList, AppGetxId.wareSearchList]);
  }

  addWareToInvoice() {
    selectedCategory.factory = selectedFactory;
    selectedWare.category = selectedCategory;
    selectedWares.value.add(selectedWare);
    update([AppGetxId.wareList]);
  }

  /// Creates a free-text invoice item without exposing a category in the
  /// catalog. The hidden local records keep invoice_detail's existing FK
  /// contract intact while the invoice stores the entered name in its
  /// snapshot fields.
  Future<Ware?> createMiscellaneousWare(
    String name, {
    String unit = 'عدد',
    int salePrice = 0,
    int buyPrice = 0,
  }) async {
    final normalizedName = name.trim();
    if (normalizedName.isEmpty) return null;
    final normalizedUnit = unit.trim().isEmpty ? 'عدد' : unit.trim();

    final factory = Factory(
      uuid: miscellaneousFactoryUuid,
      name: 'کالاهای متفرقه',
      isActive: false,
      syncStatus: SyncStatus.synced,
    );
    final category = Category(
      uuid: miscellaneousCategoryUuid,
      factoryUuid: miscellaneousFactoryUuid,
      name: 'متفرقه',
      isActive: false,
      syncStatus: SyncStatus.synced,
    );

    final ware = Ware(
      uuid: const Uuid().v4(),
      name: normalizedName,
      categoryUuid: miscellaneousCategoryUuid,
      unit: normalizedUnit,
      buyPrice: buyPrice,
      salePrice: salePrice,
      isActive: true,
      syncStatus: SyncStatus.synced,
    );
    final result = await _wareRepository.insertMiscellaneousWare(
      factory: factory,
      category: category,
      ware: ware,
    );
    category.factory = factory;
    result.category = category;
    return result;
  }

  Future<bool> hideWare(Ware ware) async {
    final uuid = ware.uuid;
    if (uuid == null || uuid.isEmpty) return false;

    try {
      final updatedAt = DateTime.now();
      ware.isActive = false;
      ware.syncStatus = SyncStatus.pending;
      ware.updatedAt = updatedAt;
      final savedWares = await _wareRepository.insertWares([ware]);
      if (savedWares.isEmpty) return false;

      final savedWare = savedWares.first..category = ware.category;
      for (final category in selectedFactory.categories) {
        final index = category.wares.indexWhere((item) => item.uuid == uuid);
        if (index >= 0) category.wares[index] = savedWare;
      }
      final selectedIndex = selectedCategory.wares.indexWhere(
        (item) => item.uuid == uuid,
      );
      if (selectedIndex >= 0) {
        selectedCategory.wares[selectedIndex] = savedWare;
      }
      _searchWaresCache?.removeWhere((item) => item.uuid == uuid);
      update([AppGetxId.wareList, AppGetxId.wareSearchList]);
      return true;
    } catch (_) {
      return false;
    }
  }

  ///*******************************************************************************
  ///
  /// save functions
  ///

  Future<void> saveFactory(Factory factory) async {
    factory.syncStatus = SyncStatus.pending;
    var result = await _wareRepository.insertFactories([factory]);
    if (result.isNotEmpty) {
      if (factory.uuid == null) {
        factories.value.addAll(result);
      } else {
        int i = factories.value.lastIndexWhere(
          (element) => element.uuid == factory.uuid,
        );
        if (i >= 0) {
          factories.value[i] = result.first;
        }
      }
      update([AppGetxId.factoryList]);
    }
  }

  saveCategory(Category category) async {
    final factoryUuid = selectedFactory.uuid?.trim() ?? '';
    if (factoryUuid.isEmpty) {
      Get.snackbar(
        'ثبت گروه کالا',
        'برای ذخیره گروه کالا، ابتدا کارخانه را انتخاب کنید.',
      );
      return;
    }
    category.syncStatus = SyncStatus.pending;
    category.factoryUuid = factoryUuid;
    category.factory = selectedFactory;
    var result = await _wareRepository.insertCategories([category]);
    if (result.isNotEmpty) {
      category.colors.forEach((element) {
        if (element.uuid == null) {
          element.syncStatus = SyncStatus.pending;
          element.categoryUuid = result.first.uuid ?? "";
          element.colorUuid = element.color?.uuid ?? "";
        }
      });
      var colrorsResult = await _wareRepository.insertCategoryColors(
        category.colors,
      );
      if (category.uuid == null) {
        selectedFactory.categories.addAll(result);
      } else {
        int i = selectedFactory.categories.lastIndexWhere(
          (element) => element.uuid == category.uuid,
        );
        if (i >= 0) {
          selectedFactory.categories[i] = result.first;
        }
      }
      update([AppGetxId.categoryList]);
    }
  }

  Future<bool> saveWare(Ware ware) async {
    lastWareSaveError = null;
    final isNewWare = ware.uuid == null || ware.uuid!.isEmpty;
    ware.syncStatus = SyncStatus.pending;
    if (!isNewWare) ware.uuid = selectedWare.uuid;
    if (ware.categoryUuid.isEmpty) {
      ware.categoryUuid = selectedCategory.uuid ?? "";
    }

    final targetCategory = ware.categoryUuid == selectedCategory.uuid
        ? selectedCategory
        : selectedFactory.categories.cast<Category?>().firstWhere(
            (category) => category?.uuid == ware.categoryUuid,
            orElse: () => null,
          );
    if (targetCategory == null || targetCategory.uuid == null) {
      lastWareSaveError = 'زیرگروه کالا معتبر نیست.';
      return false;
    }

    final duplicate = await _wareRepository.hasWareNameInCategory(
      targetCategory.uuid!,
      ware.name,
      excludingUuid: ware.uuid,
    );
    if (duplicate) {
      lastWareSaveError = 'کالایی با این نام قبلاً در همین گروه ثبت شده است.';
      return false;
    }

    ware.category = targetCategory;
    targetCategory.factory ??= selectedFactory;
    var result = await _wareRepository.insertWares([ware]);
    if (result.isNotEmpty) {
      final savedWare = result.first..category = targetCategory;
      await saveWareUnit(savedWare.unit);
      for (final category in selectedFactory.categories) {
        category.wares.removeWhere((element) => element.uuid == savedWare.uuid);
      }
      selectedCategory.wares.removeWhere(
        (element) => element.uuid == savedWare.uuid,
      );
      targetCategory.wares.add(savedWare);
      selectedWare = savedWare;
      update([AppGetxId.wareList]);
      return true;
    }
    return false;
  }

  searchWare(String name) async {
    if (AppSearch.normalize(name).isNotEmpty) {
      _searchWaresCache ??= await _wareRepository.allWares();
      final matches = _searchWaresCache!
          .where(
            (ware) =>
                !isMiscellaneousWare(ware) &&
                AppSearch.matches('${ware.name} ${ware.fullName}', name),
          )
          .toList();
      searchWares.value = AppSearch.exactMatchesFirst(
        matches,
        name,
        (ware) => ware.name,
      );
    } else {
      searchWares.value.clear();
    }
    final normalizedQuery = AppSearch.normalize(name);
    searchWares.sort((a, b) {
      final aExact =
          normalizedQuery.isNotEmpty &&
          AppSearch.normalize(a.name) == normalizedQuery;
      final bExact =
          normalizedQuery.isNotEmpty &&
          AppSearch.normalize(b.name) == normalizedQuery;
      if (aExact != bExact) return aExact ? -1 : 1;
      return a.categoryUuid.compareTo(b.categoryUuid);
    });
    update([AppGetxId.wareSearchList]);
  }

  loadColors() async {
    if (colors.isEmpty) {
      colors.value = await _wareRepository.allColors();
      searchedColors.clear();
      searchedColors.value.addAll(colors.value);
      update([AppGetxId.colorList]);
    }
  }

  searchColor(String name) {
    searchedColors.clear();
    if (name.isNotEmpty) {
      searchedColors.value.addAll(
        colors.value.where((element) => AppSearch.matches(element.name, name)),
      );
    } else {
      searchedColors.value.addAll(colors.value);
    }
    update([AppGetxId.colorList]);
  }

  //بررسی میکند رنگی با نام دقیقا برابر وجود دارد یا خیر
  bool checkColorNotExists(String name) {
    return colors.value.where((element) => element.name == name).isEmpty;
  }

  Future<Color?> createNewColor(String text) async {
    final name = text.trim();
    if (name.isEmpty) return null;
    var result = await _wareRepository.insertColors([
      Color(name: name, syncStatus: SyncStatus.pending),
    ]);
    if (result.isNotEmpty) {
      colors.value.addAll(result);
      searchedColors.value.addAll(result);
    }
    update([AppGetxId.colorList]);
    return result.isEmpty ? null : result.first;
  }

  Future<Color?> addNewColorToSelectedCategory(
    String text, {
    Category? category,
  }) async {
    final name = text.trim();
    if (name.isEmpty) return null;
    final targetCategory = category ?? selectedCategory;

    // The invoice form can open the add-color dialog before the global color
    // list has ever been opened. Load it first so an existing color is reused
    // instead of being inserted again and rejected by the unique name index.
    await loadColors();
    Color? color;
    for (final item in colors) {
      if (item.name.trim() == name) {
        color = item;
        break;
      }
    }
    color ??= await createNewColor(name);
    if (color == null) return null;

    final existing = targetCategory.colors.where(
      (item) =>
          item.syncStatus != SyncStatus.deleted &&
          (item.color?.uuid == color!.uuid || item.color?.name == name),
    );
    if (existing.isNotEmpty) {
      update([AppGetxId.colorList, AppGetxId.selectColorInWareDialog]);
      return color;
    }

    var categoryColor = CategoryColor(
      categoryUuid: targetCategory.uuid ?? '',
      colorUuid: color.uuid ?? '',
      color: color,
      syncStatus: SyncStatus.pending,
    );
    if (targetCategory.uuid?.isNotEmpty == true) {
      final inserted = await _wareRepository.insertCategoryColors([
        categoryColor,
      ]);
      if (inserted.isNotEmpty) {
        categoryColor = inserted.first..color = color;
      }
    }
    targetCategory.colors.add(categoryColor);
    update([AppGetxId.colorList, AppGetxId.selectColorInWareDialog]);
    return color;
  }

  clearSelectedWares() {
    selectedWares.value.clear();
  }
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/person_controller.dart';
import 'package:khesht/controllers/supplier_controller.dart';
import 'package:khesht/controllers/ware_controller.dart';
import 'package:khesht/controllers/ware_house_controller.dart';
import 'package:khesht/models/category_model.dart';
import 'package:khesht/models/factory_model.dart';
import 'package:khesht/models/phone_model.dart';
import 'package:khesht/models/pending_warehouse_order_model.dart';
import 'package:khesht/models/person_model.dart';
import 'package:khesht/models/stock_model.dart';
import 'package:khesht/models/ware_model.dart';
import 'package:khesht/services/sms_helper.dart';
import 'package:khesht/utils/supplier_contact.dart';

class WarehouseOrderDialog extends StatefulWidget {
  final bool selectionOnly;
  final bool warehouseOnly;

  const WarehouseOrderDialog({
    super.key,
    this.selectionOnly = false,
    this.warehouseOnly = false,
  });

  @override
  State<WarehouseOrderDialog> createState() => _WarehouseOrderDialogState();
}

class _WarehouseOrderDialogState extends State<WarehouseOrderDialog> {
  final _warehouseController = Get.find<WareHouseController>();
  final _wareController = Get.find<WareController>();
  final _supplierController = Get.find<SupplierController>();
  final _personController = Get.find<PersonController>();

  final Map<String, Category> _categories = {};
  final Map<String, TextEditingController> _quantities = {};
  final Map<String, double> _warehouseStockQuantities = {};
  final Set<String> _recipients = {};
  final Set<String> _selectedSupplierUuids = {};
  final Set<String> _warehouseStockKeys = {};
  Person? _supplier;
  Factory? _selectedFactory;
  Category? _selectedCategory;
  Category? _quantityCategory;
  Ware? _quantityWare;
  Future<double>? _quantityBalance;
  Future<bool>? _quantityHidden;
  String? _quantityColorUuid;
  TextEditingController? _quantityInput;
  List<Person> _suppliers = [];
  List<Person> _allSuppliers = [];
  List<Phone> _supplierPhones = [];
  bool _loading = true;
  bool _loadFailed = false;
  bool _catalogLoading = false;
  bool _catalogPreloading = true;
  bool _showAllCatalog = false;
  bool _supplierSelectionChanged = false;
  bool _suppliersExpanded = false;
  bool _sending = false;
  bool _sendConfirmation = false;
  String? _smsPreviewMessage;

  @override
  void initState() {
    super.initState();
    _showAllCatalog = widget.selectionOnly && !widget.warehouseOnly;
    _load();
  }

  @override
  void dispose() {
    for (final controller in _quantities.values) {
      controller.dispose();
    }
    _quantityInput?.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    if (mounted)
      setState(() {
        _loading = true;
        _loadFailed = false;
      });
    try {
      final loadingTasks = <Future<void>>[
        _supplierController.loadSuppliers(),
        _wareController.loadFactories(),
      ];
      if (widget.selectionOnly) {
        loadingTasks.add(_warehouseController.loadWarehouseInventory());
      }
      await Future.wait(loadingTasks);
      if (!mounted) return;
      if (_warehouseController.warehouseInventory.isEmpty) {
        Navigator.of(context).pop(false);
        Get.snackbar(
          'افزودن کالا به انبار',
          'انبار فعالی برای انتخاب وجود ندارد.',
        );
        return;
      }
      final allSuppliers = _supplierController.person
          .where((supplier) => supplier.uuid?.trim().isNotEmpty == true)
          .where((supplier) => supplier.isActive)
          .where((supplier) => supplier.name.trim() != 'انبار آجر')
          .toList();
      final selectedSupplierUuids = await _warehouseController
          .loadSelectedSupplierUuids();
      final initialSelectedSupplierUuids = selectedSupplierUuids == null
          ? allSuppliers.map((supplier) => supplier.uuid!).toSet()
          : {...selectedSupplierUuids};
      final suppliers = allSuppliers
          .where(
            (supplier) => initialSelectedSupplierUuids.contains(supplier.uuid),
          )
          .toList();
      final displayedStocks = _warehouseStocks();
      _warehouseStockKeys
        ..clear()
        ..addAll(
          displayedStocks
              .where((stock) => stock.ware?.uuid?.isNotEmpty == true)
              .map((stock) => '${stock.ware!.uuid}|${stock.color?.uuid ?? ''}'),
        );
      _warehouseStockQuantities
        ..clear()
        ..addEntries(
          displayedStocks
              .where((stock) => stock.ware?.uuid?.isNotEmpty == true)
              .map(
                (stock) =>
                    MapEntry(_key(stock.ware!, stock.color?.uuid), stock.qty),
              ),
        );
      setState(() {
        _allSuppliers = allSuppliers;
        _selectedSupplierUuids
          ..clear()
          ..addAll(initialSelectedSupplierUuids);
        _suppliers = suppliers;
        _supplier = null;
        _loading = false;
      });
      unawaited(_preloadCatalogCategories());
    } catch (_) {
      if (mounted)
        setState(() {
          _loading = false;
          _loadFailed = true;
        });
    }
  }

  Future<void> _preloadCatalogCategories() async {
    final entries = <(Factory, Category)>[];
    for (final factory in _wareController.factories.where(
      (item) => item.isActive,
    )) {
      for (final category in factory.categories.where(
        (item) => item.isActive,
      )) {
        category.factory ??= factory;
        entries.add((factory, category));
      }
    }
    final loaded = await Future.wait(
      entries.map((entry) async {
        final category = await _wareController.loadCategoryForWarehouseOrder(
          entry.$2,
        );
        category.factory ??= entry.$1;
        return category;
      }),
    );
    if (!mounted) return;
    for (final category in loaded) {
      if (category.uuid?.isNotEmpty == true) {
        _categories[category.uuid!] = category;
      }
    }
    _catalogPreloading = false;
    setState(() {});
  }

  Future<void> _saveSupplierSelection() async {
    await _warehouseController.saveSelectedSupplierUuids(
      _selectedSupplierUuids,
    );
    if (!mounted) return;
    final suppliers = _allSuppliers
        .where((supplier) => _selectedSupplierUuids.contains(supplier.uuid))
        .toList();
    setState(() {
      _suppliers = suppliers;
      _supplierSelectionChanged = false;
      if (_supplier?.uuid != null &&
          !_selectedSupplierUuids.contains(_supplier!.uuid)) {
        _supplier = null;
        _supplierPhones = [];
        _recipients.clear();
      }
    });
  }

  Widget _buildSupplierSelection() {
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      initiallyExpanded: _suppliersExpanded,
      title: Text(
        'تأمین‌کنندگان منتخب انبار (${_selectedSupplierUuids.length})',
        style: const TextStyle(fontWeight: FontWeight.w800),
      ),
      onExpansionChanged: (expanded) =>
          setState(() => _suppliersExpanded = expanded),
      children: [
        Container(
          constraints: const BoxConstraints(maxHeight: 220),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFD6E1EC)),
            borderRadius: BorderRadius.circular(12),
          ),
          child: _allSuppliers.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('تأمین‌کننده‌ای ثبت نشده است.'),
                )
              : ListView.separated(
                  shrinkWrap: true,
                  itemCount: _allSuppliers.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final supplier = _allSuppliers[index];
                    final uuid = supplier.uuid!;
                    return CheckboxListTile(
                      dense: true,
                      title: Text(supplier.name),
                      value: _selectedSupplierUuids.contains(uuid),
                      onChanged: (selected) => setState(() {
                        _supplierSelectionChanged = true;
                        if (selected == true) {
                          _selectedSupplierUuids.add(uuid);
                        } else {
                          _selectedSupplierUuids.remove(uuid);
                        }
                      }),
                    );
                  },
                ),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: _supplierSelectionChanged
                ? _saveSupplierSelection
                : null,
            icon: const Icon(Icons.save_outlined),
            label: const Text('ذخیره منتخبین انبار'),
          ),
        ),
      ],
    );
  }

  Future<void> _loadSupplierContacts(Person supplier) async {
    final uuid = supplier.uuid;
    final phones = uuid == null || uuid.isEmpty
        ? <Phone>[]
        : await _personController.phonesForPerson(uuid);
    if (!mounted || _supplier?.uuid != supplier.uuid) return;
    supplier.phones = phones;
    setState(() {
      _supplierPhones = phones;
      _recipients
        ..clear()
        ..add(supplier.phone?.trim() ?? '');
    });
    _recipients.removeWhere((phone) => phone.isEmpty);
  }

  String _key(Ware ware, String? colorUuid) =>
      '${ware.uuid}|${colorUuid ?? ''}';

  Future<Category> _category(Category category) async {
    final uuid = category.uuid ?? '';
    final cached = _categories[uuid];
    if (cached != null) return cached;
    final loaded = await _wareController.loadCategoryForWarehouseOrder(
      category,
    );
    loaded.factory ??= category.factory;
    if (mounted) setState(() => _categories[uuid] = loaded);
    return loaded;
  }

  TextEditingController _quantityFor(String key) {
    return _quantities.putIfAbsent(key, TextEditingController.new);
  }

  List<_Recipient> _recipientOptions() {
    final result = <_Recipient>[];
    final supplierPhone = _supplier?.phone?.trim() ?? '';
    if (supplierPhone.isNotEmpty) {
      result.add(_Recipient('تأمین‌کننده ${_supplier!.name}', supplierPhone));
    }
    for (final phone in _supplierPhones) {
      final number = phone.phone?.trim() ?? '';
      final metadata = supplierAccountantMetadata(phone.tag);
      if (number.isEmpty || metadata == null) continue;
      final name = metadata['name']?.toString().trim();
      result.add(
        _Recipient(
          name?.isNotEmpty == true ? 'حسابدار $name' : 'حسابدار',
          number,
        ),
      );
    }
    final seen = <String>{};
    return result.where((item) => seen.add(item.phone)).toList();
  }

  double _readQty(String key) =>
      double.tryParse(
        _quantityFor(key).text.replaceAll(',', '').replaceAll('٬', ''),
      ) ??
      0;

  List<Stock> _warehouseStocks() {
    // Combine the marketer snapshot and the main warehouse list. A product
    // may exist in only one of these sources, but it must still be selectable.
    final source = <Stock>[
      ..._warehouseController.warehouseInventory.expand(
        (warehouse) => warehouse.stocks,
      ),
      ..._warehouseController.wares.keys,
      ..._warehouseController.selectedWareHouse.stocks,
    ];
    final seen = <String>{};
    return source
        .where((stock) => stock.qty > 0.000001)
        .where(_warehouseController.isWarehouseStockVisible)
        .where((stock) => stock.ware?.uuid?.trim().isNotEmpty == true)
        .where(
          (stock) => seen.add('${stock.ware!.uuid}|${stock.color?.uuid ?? ''}'),
        )
        .toList();
  }

  Category _categoryForWare(Ware ware) {
    final direct = ware.category;
    if (direct != null && direct.name.trim().isNotEmpty) return direct;
    for (final category in _categories.values) {
      if (category.wares.any((item) => item.uuid == ware.uuid)) {
        return category;
      }
    }
    return direct ?? Category();
  }

  List<PendingWarehouseOrderItem> _selectedItems() {
    final selected = <PendingWarehouseOrderItem>[];
    final warehouseStocks = {
      for (final stock in _warehouseStocks())
        _key(stock.ware!, stock.color?.uuid): stock,
    };

    void addItem(
      Category category,
      Ware ware,
      String? colorUuid,
      Stock? stock,
    ) {
      final qty = _readQty(_key(ware, colorUuid));
      if (qty <= 0) return;
      if (ware.uuid?.isNotEmpty != true) return;
      final colorName =
          stock?.color?.displayName ??
          category.colors
              .firstWhereOrNull((item) => item.colorUuid == colorUuid)
              ?.color
              ?.displayName;
      selected.add(
        PendingWarehouseOrderItem(
          wareUuid: ware.uuid!,
          wareName: ware.name,
          categoryName: category.name,
          factoryName: category.factory?.name ?? '',
          unit: ware.unit,
          qty: qty,
          buyPrice: ware.buyPrice ?? stock?.purchasePrice ?? 0,
          unitWeight: ware.unitWeight ?? 0,
          numberPerPack: ware.numberPerPack,
          numberPerMeter: ware.numberPerMeter,
          colorUuid: colorUuid,
          colorName: colorName,
        ),
      );
    }

    for (final entry in warehouseStocks.entries) {
      final stock = entry.value;
      final ware = stock.ware!;
      final category = _categoryForWare(ware);
      addItem(category, ware, stock.color?.uuid, stock);
    }
    for (final entry in _allCatalogProducts()) {
      final key = _key(entry.$2, entry.$3);
      if (warehouseStocks.containsKey(key)) continue;
      addItem(entry.$1, entry.$2, entry.$3, null);
    }
    return selected;
  }

  String _qtyText(double value) => value == value.roundToDouble()
      ? value.toInt().toString()
      : value.toString();

  String _message(List<PendingWarehouseOrderItem> items) {
    final lines = <String>[
      'همکار گرامی لیست اقلام زیر برای بارگیری بحضورتان ارسال میگردد',
    ];
    for (var index = 0; index < items.length; index++) {
      final item = items[index];
      final factory = item.factoryName.trim();
      final category = item.categoryName.trim();
      final group = [
        if (factory.isNotEmpty) factory,
        if (category.isNotEmpty) category,
      ].join(' / ');
      final groupPrefix = group.isEmpty ? '' : '$group - ';
      final color = item.colorName?.trim().isNotEmpty == true
          ? ' (${item.colorName!.trim()})'
          : '';
      lines.add(
        '${index + 1}-${groupPrefix}${item.wareName}$color  ${_qtyText(item.qty)} ${item.unit}',
      );
    }
    return lines.join('\n');
  }

  Widget _buildSmsPreview() {
    final message = _smsPreviewMessage!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _catalogHeader(
          _sendConfirmation ? 'تأیید ارسال پیامک' : 'پیش‌نمایش پیامک',
          () => _sendConfirmation
              ? setState(() => _sendConfirmation = false)
              : _cancelSmsPreviewAndClearItems(),
        ),
        if (_sendConfirmation) ...[
          const SizedBox(height: 12),
          Text(
            'آیا پیامک سفارش انبار برای تأمین‌کننده ${_supplier?.name ?? ''} ارسال شود؟',
            textAlign: TextAlign.right,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            'تعداد مخاطبان انتخاب‌شده: ${_recipients.length}',
            textAlign: TextAlign.right,
            style: const TextStyle(color: Colors.black54),
          ),
        ],
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFF5F8FC),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFD6E1EC)),
          ),
          child: SelectableText(
            message,
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }

  Future<void> _submit() async {
    final supplier = _supplier;
    final warehouse = _warehouseController.selectedWareHouse;
    final items = _selectedItems();
    if (supplier == null) {
      Get.snackbar('تأمین‌کننده', 'ابتدا تأمین‌کننده را انتخاب کنید.');
      return;
    }
    if (items.isEmpty) {
      Get.snackbar('اقلام سفارش', 'حداقل یک کالا با مقدار مشخص انتخاب کنید.');
      return;
    }
    final message = _message(items);
    setState(() {
      _smsPreviewMessage = message;
      _sendConfirmation = true;
    });
  }

  void _clearSelectedQuantities() {
    for (final controller in _quantities.values) {
      controller.dispose();
    }
    _quantities.clear();
  }

  void _cancelSmsPreviewAndClearItems() {
    _clearSelectedQuantities();
    _quantityInput?.dispose();
    _quantityInput = null;
    setState(() {
      _quantityCategory = null;
      _quantityWare = null;
      _quantityColorUuid = null;
      _sendConfirmation = false;
      _smsPreviewMessage = null;
    });
  }

  void _requestSmsSendConfirmation() {
    setState(() => _sendConfirmation = true);
  }

  Future<void> _sendOrder({bool sendSms = true}) async {
    final items = _selectedItems();
    if (widget.selectionOnly) {
      if (items.isEmpty) {
        Get.snackbar('افزودن کالا', 'حداقل یک کالا با مقدار مشخص انتخاب کنید.');
        return;
      }
      Navigator.of(context).pop(items);
      return;
    }

    final supplier = _supplier;
    final warehouse = _warehouseController.selectedWareHouse;
    final message = _smsPreviewMessage ?? _message(items);
    if (supplier == null || items.isEmpty) return;
    final recipientPhones = _recipientOptions()
        .map((option) => option.phone)
        .toSet()
        .toList();
    final factoryAddresses = <String, String>{
      for (final factory in _wareController.factories)
        if (factory.name.trim().isNotEmpty &&
            factory.address?.trim().isNotEmpty == true)
          factory.name.trim(): factory.address!.trim(),
    };
    final selectedFactoryAddresses = <String, String>{
      for (final item in items)
        if (factoryAddresses.containsKey(item.factoryName.trim()))
          item.factoryName.trim(): factoryAddresses[item.factoryName.trim()]!,
    };
    if (sendSms && recipientPhones.isEmpty) {
      Get.snackbar('مخاطبان پیامک', 'شماره‌ای برای ارسال انتخاب نشده است.');
      return;
    }
    setState(() => _sending = true);
    final order = PendingWarehouseOrder(
      warehouseUuid: warehouse.uuid ?? '',
      warehouseName: warehouse.name,
      supplierUuid: supplier.uuid ?? '',
      supplierName: supplier.name,
      supplierPhone: supplier.phone ?? '',
      recipientPhones: recipientPhones,
      factoryAddresses: factoryAddresses,
      selectedFactoryAddresses: selectedFactoryAddresses,
      items: items,
    );
    await _warehouseController.addPendingWarehouseOrder(order);
    final failed = <String>[];
    if (sendSms) {
      for (final phone in recipientPhones) {
        final sent = await SmsHelper.sendSms(number: phone, message: message);
        if (!sent) failed.add(phone);
      }
    }
    if (!mounted) return;
    setState(() => _sending = false);
    if (!sendSms) {
      Get.snackbar(
        'سفارش انبار',
        'سفارش و اقلام برای انبار ثبت شد؛ پیامک ارسال نشد.',
      );
    } else if (failed.isEmpty) {
      Get.snackbar('سفارش انبار', 'سفارش ذخیره و پیامک برای مخاطبان ارسال شد.');
    } else {
      Get.snackbar(
        'سفارش انبار',
        'سفارش ذخیره شد اما ارسال بعضی پیامک‌ها انجام نشد.',
      );
    }
    Navigator.of(context).pop(true);
  }

  double _savedQuantity(String key) =>
      double.tryParse(
        _quantities[key]?.text.replaceAll(',', '').replaceAll('٬', '') ?? '',
      ) ??
      0;

  String? _warehouseStockBadge(Ware ware, String? colorUuid) {
    final quantity = _warehouseStockQuantities[_key(ware, colorUuid)];
    if (quantity == null || quantity <= 0) return null;
    return 'موجودی: ${_qtyText(quantity)} ${ware.unit}';
  }

  Widget _catalogCard({
    required String title,
    required VoidCallback onTap,
    IconData icon = Icons.category_outlined,
    String? subtitle,
    String? badge,
    String? warehouseBadge,
    bool compactTitle = false,
    bool showArrow = true,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          child: Row(
            children: [
              if (!compactTitle) ...[
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: const Color(0xFFDDECF8),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(icon, color: const Color(0xFF164A78), size: 29),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: compactTitle
                      ? CrossAxisAlignment.center
                      : CrossAxisAlignment.stretch,
                  children: [
                    if (compactTitle)
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        softWrap: false,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      )
                    else
                      Text(
                        title,
                        textAlign: TextAlign.right,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    if (warehouseBadge?.isNotEmpty == true)
                      Align(
                        alignment: compactTitle
                            ? Alignment.center
                            : Alignment.centerRight,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Chip(
                            label: Text(warehouseBadge!),
                            backgroundColor: const Color(0xFFE5F0FF),
                            labelStyle: const TextStyle(
                              color: Color(0xFF1769AA),
                              fontWeight: FontWeight.w800,
                            ),
                            visualDensity: VisualDensity.compact,
                          ),
                        ),
                      ),
                    if (subtitle?.trim().isNotEmpty == true)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          subtitle!,
                          textAlign: compactTitle
                              ? TextAlign.center
                              : TextAlign.right,
                          style: const TextStyle(color: Colors.black54),
                        ),
                      ),
                  ],
                ),
              ),
              if (badge?.isNotEmpty == true) ...[
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Chip(
                      label: Text(badge!),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
              ] else if (showArrow)
                const Icon(Icons.chevron_left_rounded),
            ],
          ),
        ),
      ),
    );
  }

  Widget _catalogHeader(String title, VoidCallback onBack) {
    return Row(
      children: [
        IconButton(
          tooltip: 'بازگشت به سطح قبل',
          onPressed: onBack,
          icon: const Icon(Icons.arrow_forward_rounded),
        ),
        Expanded(
          child: Text(
            title,
            textAlign: TextAlign.right,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );
  }

  Future<void> _openCategory(Category category) async {
    final factory = _selectedFactory;
    if (factory == null) return;
    category.factory ??= factory;
    setState(() {
      _selectedCategory = null;
      _catalogLoading = true;
    });
    final loaded = await _category(category);
    if (!mounted) return;
    loaded.factory ??= factory;
    setState(() {
      _selectedCategory = loaded;
      _catalogLoading = false;
    });
  }

  void _openQuantityForm(Category category, Ware ware, String? colorUuid) {
    final key = _key(ware, colorUuid);
    _quantityInput?.dispose();
    final input = TextEditingController(
      text: _savedQuantity(key) > 0 ? _qtyText(_savedQuantity(key)) : '',
    );
    setState(() {
      _quantityCategory = category;
      _quantityWare = ware;
      _quantityBalance = _warehouseController.currentInventoryFor(ware);
      _quantityHidden = _warehouseController.isInventoryHiddenFor(ware);
      _quantityColorUuid = colorUuid;
      _quantityInput = input;
    });
  }

  void _cancelQuantityForm() {
    _quantityInput?.dispose();
    setState(() {
      _quantityCategory = null;
      _quantityWare = null;
      _quantityColorUuid = null;
      _quantityInput = null;
    });
  }

  void _saveQuantityForm() {
    final ware = _quantityWare;
    final input = _quantityInput;
    if (ware == null || input == null) return;
    final value = double.tryParse(
      input.text.replaceAll(',', '').replaceAll('٬', ''),
    );
    if (value == null) {
      Get.snackbar('تعداد کالا', 'تعداد واردشده معتبر نیست.');
      return;
    }
    final key = _key(ware, _quantityColorUuid);
    final old = _quantities[key];
    if (value <= 0) {
      old?.dispose();
      _quantities.remove(key);
    } else {
      final saved = old ?? TextEditingController();
      saved.text = _qtyText(value);
      _quantities[key] = saved;
    }
    _cancelQuantityForm();
  }

  bool _hasWarehouseStock(Ware ware, String? colorUuid) {
    if (_showAllCatalog) return true;
    return _warehouseStockKeys.contains(_key(ware, colorUuid));
  }

  bool _categoryHasWarehouseStock(Category category) {
    if (_showAllCatalog) return true;
    final loadedCategory = _categories[category.uuid] ?? category;
    return loadedCategory.wares.any((ware) {
      final colors = loadedCategory.colors
          .where((item) => item.colorUuid.trim().isNotEmpty)
          .toList();
      if (colors.isEmpty) return _hasWarehouseStock(ware, null);
      return colors.any((item) => _hasWarehouseStock(ware, item.colorUuid));
    });
  }

  bool _factoryHasWarehouseStock(Factory factory) => factory.categories
      .where((category) => category.isActive)
      .any(_categoryHasWarehouseStock);

  Widget _catalogFilterButton() {
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        onPressed: () => setState(() => _showAllCatalog = !_showAllCatalog),
        icon: Icon(
          _showAllCatalog ? Icons.inventory_2_outlined : Icons.apps_outlined,
        ),
        label: Text(
          _showAllCatalog ? 'فقط کالاهای موجود انبار' : 'نمایش همه کالاها',
        ),
      ),
    );
  }

  Widget _buildQuantityForm() {
    final ware = _quantityWare!;
    final category = _quantityCategory!;
    final color = category.colors
        .firstWhereOrNull((item) => item.colorUuid == _quantityColorUuid)
        ?.color;
    final title = color?.displayName.trim().isNotEmpty == true
        ? '${category.name} • ${ware.name} • ${color!.displayName}'
        : '${category.name} • ${ware.name}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _catalogHeader(title, _cancelQuantityForm),
        const SizedBox(height: 16),
        Text(
          'گروه کالا: ${category.name}\nکالا: ${ware.name}${color?.displayName.trim().isNotEmpty == true ? '\nرنگ: ${color!.displayName}' : ''}',
          textAlign: TextAlign.right,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        FutureBuilder<bool>(
          future: _quantityHidden,
          builder: (context, snapshot) {
            if (snapshot.data != true) return const SizedBox.shrink();
            return const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Text(
                'هشدار: این کالا در انبار پنهان است. پس از تأیید دریافت، از حالت پنهان خارج می‌شود.',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            );
          },
        ),
        FutureBuilder<double>(
          future: _quantityBalance,
          builder: (context, snapshot) {
            final qty = snapshot.data;
            if (qty == null || qty >= 0) return const SizedBox.shrink();
            final amount = qty == qty.roundToDouble()
                ? qty.toInt().toString()
                : qty.toString();
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                'هشدار: موجودی این کالا منفی است.\nموجودی فعلی: $amount ${ware.unit}',
                style: const TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            );
          },
        ),
        TextField(
          controller: _quantityInput,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: 'تعداد (${ware.unit})'),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _cancelQuantityForm,
                child: const Text('انصراف'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton(
                onPressed: _saveQuantityForm,
                child: const Text('ثبت مقدار'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildWareCards(Category category) {
    final cards = <Widget>[];
    for (final ware in category.wares) {
      final colors = category.colors
          .where((item) => item.colorUuid.trim().isNotEmpty)
          .toList();
      final variants = colors.isEmpty
          ? <String?>[null]
          : colors.map((item) => item.colorUuid).toList();
      for (final colorUuid in variants) {
        if (!_hasWarehouseStock(ware, colorUuid)) continue;
        final color = category.colors
            .firstWhereOrNull((item) => item.colorUuid == colorUuid)
            ?.color;
        final colorName = color?.displayName.trim() ?? '';
        final title = [
          ware.name,
          if (colorName.isNotEmpty) colorName,
        ].join(' • ');
        final quantity = _savedQuantity(_key(ware, colorUuid));
        cards.add(
          _catalogCard(
            title: title,
            badge: quantity > 0 ? '${_qtyText(quantity)} ${ware.unit}' : null,
            warehouseBadge: _warehouseStockBadge(ware, colorUuid),
            icon: Icons.inventory_2_outlined,
            compactTitle: true,
            showArrow: false,
            onTap: () => _openQuantityForm(category, ware, colorUuid),
          ),
        );
      }
    }
    if (cards.isEmpty) return const Text('کالایی در این گروه ثبت نشده است.');
    return Column(children: cards);
  }

  List<(Category, Ware, String?)> _allCatalogProducts() {
    final products = <(Category, Ware, String?)>[];
    final seen = <String>{};
    for (final factory in _wareController.factories.where(
      (item) => item.isActive,
    )) {
      for (final sourceCategory in factory.categories.where(
        (item) => item.isActive,
      )) {
        final category = sourceCategory.uuid == null
            ? sourceCategory
            : _categories[sourceCategory.uuid!] ?? sourceCategory;
        category.factory ??= factory;
        final colors = category.colors
            .where((item) => item.colorUuid.trim().isNotEmpty)
            .toList();
        final variants = colors.isEmpty
            ? <String?>[null]
            : colors.map((item) => item.colorUuid).toList();
        for (final ware in category.wares) {
          for (final colorUuid in variants) {
            if (seen.add(_key(ware, colorUuid))) {
              products.add((category, ware, colorUuid));
            }
          }
        }
      }
    }
    return products;
  }

  Widget _buildAllProductCards() {
    if (_catalogPreloading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    final cards = <Widget>[];
    for (final entry in _allCatalogProducts()) {
      final category = entry.$1;
      final ware = entry.$2;
      final colorUuid = entry.$3;
      final color = category.colors
          .firstWhereOrNull((item) => item.colorUuid == colorUuid)
          ?.color;
      final colorName = color?.displayName.trim() ?? '';
      final title = [
        ware.name,
        if (colorName.isNotEmpty) colorName,
      ].join(' • ');
      final factoryName = category.factory?.name.trim() ?? '';
      final subtitle = factoryName.isEmpty ? null : 'شرکت: $factoryName';
      final quantity = _savedQuantity(_key(ware, colorUuid));
      cards.add(
        _catalogCard(
          title: title,
          subtitle: subtitle,
          badge: quantity > 0 ? '${_qtyText(quantity)} ${ware.unit}' : null,
          warehouseBadge: _warehouseStockBadge(ware, colorUuid),
          icon: Icons.inventory_2_outlined,
          compactTitle: true,
          showArrow: false,
          onTap: () => _openQuantityForm(category, ware, colorUuid),
        ),
      );
    }
    if (cards.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 18),
        child: Text(
          'کالایی از شرکت‌های تولیدی پیدا نشد.',
          textAlign: TextAlign.center,
        ),
      );
    }
    return Column(children: cards);
  }

  Widget _buildAllCatalog() {
    final selectedFactory = _selectedFactory;
    final selectedCategory = _selectedCategory;

    if (selectedCategory != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _catalogHeader(
            selectedCategory.name,
            () => setState(() => _selectedCategory = null),
          ),
          if (_catalogLoading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: CircularProgressIndicator()),
            )
          else
            _buildWareCards(selectedCategory),
        ],
      );
    }

    if (selectedFactory != null) {
      final categories = selectedFactory.categories
          .where((category) => category.isActive)
          .toList();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _catalogHeader(
            selectedFactory.name,
            () => setState(() => _selectedFactory = null),
          ),
          ...categories.map(
            (category) => _catalogCard(
              title: category.name,
              subtitle: 'گروه کالا',
              icon: Icons.category_outlined,
              onTap: () => _openCategory(category),
            ),
          ),
          if (categories.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 18),
              child: Text(
                'گروهی برای این شرکت ثبت نشده است.',
                textAlign: TextAlign.center,
              ),
            ),
        ],
      );
    }

    final factories = _wareController.factories
        .where((factory) => factory.isActive)
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _catalogHeader(
          'همه کالاها',
          () => setState(() => _showAllCatalog = false),
        ),
        const Padding(
          padding: EdgeInsets.only(bottom: 8),
          child: Text(
            'شرکت‌های تولیدی',
            style: TextStyle(fontWeight: FontWeight.w700),
            textAlign: TextAlign.right,
          ),
        ),
        ...factories.map(
          (factory) => _catalogCard(
            title: factory.name,
            subtitle:
                '${factory.categories.where((category) => category.isActive).length} گروه کالا',
            icon: Icons.factory_outlined,
            onTap: () => setState(() {
              _selectedFactory = factory;
              _selectedCategory = null;
            }),
          ),
        ),
        if (factories.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 18),
            child: Text('شرکت تولیدی پیدا نشد.', textAlign: TextAlign.center),
          ),
      ],
    );
  }

  Widget _buildCatalog() {
    final stocks = _warehouseStocks();
    final cards = stocks.map((stock) {
      final ware = stock.ware!;
      final category = _categoryForWare(ware);
      final colorName = stock.color?.displayName.trim() ?? '';
      final title = [
        if (category.name.trim().isNotEmpty) category.name.trim(),
        ware.name,
        if (colorName.isNotEmpty) colorName,
      ].join(' • ');
      final quantity = _savedQuantity(_key(ware, stock.color?.uuid));
      return _catalogCard(
        title: title,
        badge: quantity > 0 ? '${_qtyText(quantity)} ${ware.unit}' : null,
        warehouseBadge: _warehouseStockBadge(ware, stock.color?.uuid),
        icon: Icons.inventory_2_outlined,
        compactTitle: true,
        showArrow: false,
        onTap: () => _openQuantityForm(category, ware, stock.color?.uuid),
      );
    }).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!widget.warehouseOnly) ...[
          _catalogCard(
            title: 'همه کالاها',
            subtitle: 'نمایش کالاهای شرکت‌های تولیدی برای انتخاب',
            icon: Icons.apps_outlined,
            onTap: () => setState(() => _showAllCatalog = true),
          ),
          const SizedBox(height: 8),
        ],
        const Text(
          'کالاهای موجود در این انبار',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        if (cards.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 18),
            child: Text(
              'کالای دارای موجودی در این انبار پیدا نشد.',
              textAlign: TextAlign.center,
            ),
          )
        else
          ...cards,
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _selectedItems();
    return AlertDialog(
      title: Text(
        widget.selectionOnly ? 'افزودن کالا به سفارش' : 'سفارش جدید انبار',
      ),
      content: SizedBox(
        width: 680,
        child: _loading
            ? const SizedBox(
                height: 80,
                child: Center(child: CircularProgressIndicator()),
              )
            : _loadFailed
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('بارگذاری سفارش انبار انجام نشد.'),
                  TextButton(onPressed: _load, child: const Text('تلاش مجدد')),
                ],
              )
            : Directionality(
                textDirection: TextDirection.rtl,
                child: SingleChildScrollView(
                  child: _smsPreviewMessage != null
                      ? _buildSmsPreview()
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (!widget.selectionOnly) ...[
                              _buildSupplierSelection(),
                              const Divider(),
                              DropdownButtonFormField<Person>(
                                isExpanded: true,
                                value: _supplier,
                                decoration: const InputDecoration(
                                  labelText: 'تأمین‌کننده',
                                ),
                                items: _suppliers
                                    .map(
                                      (supplier) => DropdownMenuItem(
                                        value: supplier,
                                        child: Text(supplier.name),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (value) async {
                                  if (value == null) return;
                                  setState(() => _supplier = value);
                                  await _loadSupplierContacts(value);
                                },
                              ),
                              const Divider(),
                            ],
                            if (_supplier == null && !widget.selectionOnly)
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 18),
                                child: Text(
                                  'ابتدا یک تأمین‌کننده را انتخاب کنید تا کالاها نمایش داده شوند.',
                                  textAlign: TextAlign.center,
                                ),
                              )
                            else if (_quantityWare != null)
                              _buildQuantityForm()
                            else if (_showAllCatalog)
                              _buildAllCatalog()
                            else
                              _buildCatalog(),
                            if (items.isNotEmpty) ...[
                              const Divider(),
                              const Text(
                                'اقلام انتخاب‌شده',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              ...items.map(
                                (item) => ListTile(
                                  dense: true,
                                  title: Text(
                                    '${item.factoryName} / ${item.categoryName} - ${item.displayName}',
                                  ),
                                  trailing: Text(
                                    '${_qtyText(item.qty)} ${item.unit}',
                                  ),
                                ),
                              ),
                              Text(
                                _message(items),
                                style: const TextStyle(fontSize: 12),
                              ),
                            ],
                          ],
                        ),
                ),
              ),
      ),
      actions: [
        if (widget.selectionOnly && _quantityWare == null) ...[
          TextButton(
            onPressed: _sending ? null : () => Navigator.of(context).pop(),
            child: const Text('انصراف'),
          ),
          FilledButton.icon(
            onPressed: _sending ? null : () => _sendOrder(sendSms: false),
            icon: const Icon(Icons.playlist_add_outlined),
            label: const Text('افزودن کالا'),
          ),
        ] else if (_smsPreviewMessage != null) ...[
          if (_sendConfirmation) ...[
            TextButton(
              onPressed: _sending ? null : () => _sendOrder(sendSms: false),
              child: const Text('خیر، بدون پیامک'),
            ),
            FilledButton.icon(
              onPressed: _sending ? null : _sendOrder,
              icon: _sending
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.send_outlined),
              label: Text(_sending ? 'در حال ارسال…' : 'بله، ارسال شود'),
            ),
          ] else ...[
            TextButton(
              onPressed: _sending ? null : _cancelSmsPreviewAndClearItems,
              child: const Text('خیر، ویرایش'),
            ),
            FilledButton.icon(
              onPressed: _sending ? null : _requestSmsSendConfirmation,
              icon: const Icon(Icons.send_outlined),
              label: const Text('ارسال پیامک'),
            ),
          ],
        ] else if (_quantityWare == null) ...[
          TextButton(
            onPressed: _sending ? null : () => Navigator.of(context).pop(false),
            child: const Text('انصراف'),
          ),
          FilledButton.icon(
            onPressed: _sending ? null : () => _sendOrder(sendSms: false),
            icon: const Icon(Icons.save_outlined),
            label: const Text('ثبت کالا'),
          ),
        ],
      ],
    );
  }
}

class _Recipient {
  final String label;
  final String phone;

  const _Recipient(this.label, this.phone);
}

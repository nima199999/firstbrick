import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/ware_house_controller.dart';
import 'package:khesht/models/pending_warehouse_order_model.dart';
import 'package:khesht/ui/dialogs/warehouse_order_dialog.dart';

class PendingWarehouseOrderEditDialog extends StatefulWidget {
  final PendingWarehouseOrder order;

  const PendingWarehouseOrderEditDialog({required this.order, super.key});

  static Future<bool?> show(BuildContext context, PendingWarehouseOrder order) {
    return showDialog<bool>(
      context: context,
      builder: (_) => PendingWarehouseOrderEditDialog(order: order),
    );
  }

  @override
  State<PendingWarehouseOrderEditDialog> createState() =>
      _PendingWarehouseOrderEditDialogState();
}

class _PendingWarehouseOrderEditDialogState
    extends State<PendingWarehouseOrderEditDialog> {
  late final List<TextEditingController> _quantityControllers;
  late List<PendingWarehouseOrderItem> _items;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _items = [...widget.order.items];
    _quantityControllers = [];
    _resetQuantityControllers();
  }

  @override
  void dispose() {
    for (final controller in _quantityControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  static String _formatQty(double value) => value == value.roundToDouble()
      ? value.toInt().toString()
      : value.toString();

  static double? _parseQty(String value) {
    const persian = '۰۱۲۳۴۵۶۷۸۹';
    const arabic = '٠١٢٣٤٥٦٧٨٩';
    var normalized = value.trim();
    for (var index = 0; index < 10; index++) {
      normalized = normalized
          .replaceAll(persian[index], '$index')
          .replaceAll(arabic[index], '$index');
    }
    return double.tryParse(normalized.replaceAll(',', '').replaceAll('٬', ''));
  }

  void _resetQuantityControllers() {
    for (final controller in _quantityControllers) {
      controller.dispose();
    }
    _quantityControllers
      ..clear()
      ..addAll(
        _items.map((item) => TextEditingController(text: _formatQty(item.qty))),
      );
  }

  String _itemKey(PendingWarehouseOrderItem item) =>
      '${item.wareUuid}|${item.colorUuid ?? ''}';

  Future<void> _addItem({bool warehouseOnly = false}) async {
    final addedItems = await showDialog<List<PendingWarehouseOrderItem>>(
      context: context,
      builder: (_) => WarehouseOrderDialog(
        selectionOnly: true,
        warehouseOnly: warehouseOnly,
      ),
    );
    if (!mounted || addedItems == null || addedItems.isEmpty) return;

    for (final addedItem in addedItems) {
      final existingIndex = _items.indexWhere(
        (item) => _itemKey(item) == _itemKey(addedItem),
      );
      if (existingIndex < 0) {
        _items.add(addedItem);
      } else {
        final existing = _items[existingIndex];
        _items[existingIndex] = existing.copyWith(
          qty: existing.qty + addedItem.qty,
        );
      }
    }
    _resetQuantityControllers();
    setState(() {});
  }

  Future<void> _save() async {
    if (_saving) return;
    final editedItems = <PendingWarehouseOrderItem>[];
    for (var index = 0; index < _items.length; index++) {
      final quantity = _parseQty(_quantityControllers[index].text);
      if (quantity == null || quantity < 0) {
        Get.snackbar('ویرایش سفارش', 'مقدار واردشده معتبر نیست.');
        return;
      }
      if (quantity > 0) {
        editedItems.add(_items[index].copyWith(qty: quantity));
      }
    }
    if (editedItems.isEmpty) {
      Get.snackbar(
        'ویرایش سفارش',
        'حداقل یک قلم با مقدار بیشتر از صفر لازم است.',
      );
      return;
    }

    setState(() => _saving = true);
    await Get.find<WareHouseController>().updatePendingWarehouseOrder(
      widget.order.copyWith(items: editedItems),
    );
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('ویرایش سفارش در انتظار'),
      content: SizedBox(
        width: 430,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'تأمین‌کننده: ${widget.order.supplierName}',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _saving ? null : _addItem,
                      icon: const Icon(Icons.add_shopping_cart_outlined),
                      label: const Text('افزودن کالا'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _saving
                          ? null
                          : () => _addItem(warehouseOnly: true),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: const Color(0xFFE5F0FF),
                        foregroundColor: const Color(0xFF1769AA),
                        side: const BorderSide(color: Color(0xFF86B7E8)),
                      ),
                      icon: const Icon(Icons.inventory_2_outlined),
                      label: const Text('انبار'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ..._items.asMap().entries.map((entry) {
                final item = entry.value;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${item.categoryName} - ${item.displayName}\nواحد: ${item.unit}',
                          textAlign: TextAlign.right,
                        ),
                      ),
                      const SizedBox(width: 10),
                      SizedBox(
                        width: 100,
                        child: TextField(
                          controller: _quantityControllers[entry.key],
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          textAlign: TextAlign.center,
                          decoration: const InputDecoration(
                            labelText: 'تعداد',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
              const Text(
                'برای حذف یک قلم، مقدار آن را صفر وارد کنید.',
                style: TextStyle(color: Colors.black54, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: const Text('انصراف'),
        ),
        FilledButton.icon(
          onPressed: _saving ? null : _save,
          icon: _saving
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.save_outlined),
          label: const Text('ذخیره'),
        ),
      ],
    );
  }
}

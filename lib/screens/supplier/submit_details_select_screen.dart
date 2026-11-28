import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/invoice_controller.dart';
import 'package:khesht/controllers/main_controller.dart';
import 'package:khesht/controllers/person_controller.dart';
import 'package:khesht/controllers/supplier_controller.dart';
import 'package:khesht/controllers/ware_controller.dart';
import 'package:khesht/controllers/ware_house_controller.dart';
import 'package:khesht/models/invoice_detail_model.dart';
import 'package:khesht/models/invoice_model.dart';
import 'package:khesht/models/ware_model.dart';
import 'package:khesht/ui/dialogs/supplier_dialogs.dart';
import 'package:khesht/ui/items/invoice_detail_list_item.dart';
import 'package:khesht/utils/constants.dart';
import 'package:khesht/utils/dimensions.dart';
import 'package:khesht/utils/getx_id.dart';
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/theme.dart';

class SubmitDetailsSelectScreen extends StatefulWidget {
  const SubmitDetailsSelectScreen({Key? key}) : super(key: key);

  @override
  _SubmitDetailsSelectScreenState createState() =>
      _SubmitDetailsSelectScreenState();
}

class _SubmitDetailsSelectScreenState extends State<SubmitDetailsSelectScreen> {
  final WareController _wareController = Get.find();
  final InvoiceController _invoiceController = Get.find();
  final MainController _mainController = Get.find();
  final SupplierController _supplierController = Get.find();
  final WareHouseController _wareHouseController = Get.find();
  bool _isFinishing = false;
  final Set<String> _selectedWarehouseDetailKeys = <String>{};

  @override
  void initState() {
    super.initState();
    _loadAllWarehouseInventory();
  }

  Future<void> _loadAllWarehouseInventory() async {
    await _wareHouseController.loadWarehouseInventory();
    if (!mounted) return;

    _invoiceController.invalidateWarehouseSelectionCache();
    _selectRecognizedWarehouseDetails();
    _invoiceController.update([
      AppGetxId.invoiceDetailList,
      AppGetxId.invoiceSubmitTotalBox,
      ..._invoiceController.selectedInvoice.details.map(
        (detail) => detail.uuid ?? '',
      ),
    ]);
  }

  void _selectRecognizedWarehouseDetails() {
    if (_invoiceController.selectedWareHouse.uuid == null) return;

    final details = _invoiceController.needSubmitDetails();
    final requestedUuid = _invoiceController.selectedInvoiceDetail.uuid;
    final requested = requestedUuid == null
        ? const <InvoiceDetail>[]
        : details.where((detail) => detail.uuid == requestedUuid).toList();
    final requestedWithStock = requested
        .where(
          (detail) =>
              _invoiceController.availableWarehouseQtyForSubmit(detail) > 0,
        )
        .toList();
    final recognized = requestedWithStock.isNotEmpty
        ? requestedWithStock
        : details
              .where(
                (detail) =>
                    _invoiceController.availableWarehouseQtyForSubmit(detail) >
                    0,
              )
              .toList();
    if (recognized.isEmpty) return;

    setState(() {
      for (final detail in recognized) {
        _selectedWarehouseDetailKeys.add(_warehouseDetailKey(detail));
      }
    });
    for (final detail in recognized) {
      _selectFullWarehouseQuantity(detail);
    }
  }

  void _selectFullWarehouseQuantity(InvoiceDetail detail) {
    final available = _invoiceController.availableWarehouseQtyForSubmit(detail);
    if (available > 0 && _warehouseSelectedQty(detail) <= 0) {
      _invoiceController.addWarehouseStockToSubmit(
        detail,
        qty: available,
      );
    }
  }

  String _warehouseDetailKey(InvoiceDetail detail) =>
      detail.uuid ?? '${detail.wareUuid}|${detail.colorUuid ?? ''}';

  bool _isWarehouseDetailSelected(InvoiceDetail detail) =>
      _selectedWarehouseDetailKeys.contains(_warehouseDetailKey(detail)) ||
      _warehouseSelectedQty(detail) > 0;

  void _setWarehouseDetailSelected(InvoiceDetail detail, bool selected) {
    final key = _warehouseDetailKey(detail);
    setState(() {
      if (selected) {
        _selectedWarehouseDetailKeys.add(key);
      } else {
        _selectedWarehouseDetailKeys.remove(key);
      }
    });
    if (selected) {
      _selectFullWarehouseQuantity(detail);
    } else {
      _invoiceController.removeWarehouseStockFromSubmit(detail);
    }
    _invoiceController.update([
      detail.uuid ?? '',
      AppGetxId.invoiceSubmitTotalBox,
    ]);
  }

  bool _hasWarehouseSelection(InvoiceController controller) {
    if (_selectedWarehouseDetailKeys.isNotEmpty) return true;
    return controller.needSubmitDetails().any(
      (detail) => _warehouseSelectedQty(detail) > 0,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_invoiceController.selectedWareHouse.uuid == null) {
      return Column(
        children: [
          Expanded(child: _detailsList()),
          GetBuilder<InvoiceController>(
            id: AppGetxId.invoiceSubmitTotalBox,
            builder: (controller) {
              final hasSelection = controller.totalCurrentSubmit().values.any(
                (value) => value > 0,
              );
              if (!hasSelection) return const SizedBox.shrink();

              return Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppDimensions.medium,
                  AppDimensions.small,
                  AppDimensions.medium,
                  AppDimensions.bottomList,
                ),
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: FilledButton(
                    onPressed: _isFinishing ? null : _finishSelection,
                    child: _isFinishing
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text('پایان'),
                  ),
                ),
              );
            },
          ),
        ],
      );
    }

    return _detailsList();
  }

  _detailsList() {
    return GetBuilder<InvoiceController>(
      id: AppGetxId.invoiceDetailList,
      builder: (cont) {
        var list = cont.needSubmitDetails();
        return ListView(
          children: [
            ...List.generate(
              list.length,
              (index) => Padding(
                padding: EdgeInsets.only(
                  bottom:
                      index == list.length - 1 &&
                          cont.selectedWareHouse.uuid == null
                      ? AppDimensions.bottomList
                      : 0,
                ),
                child: Column(
                  children: [
                    InvoiceDetailListItem(
                      index: index,
                      detail: list[index],
                      selected: cont.selectedWareHouse.uuid != null
                          ? _isWarehouseDetailSelected(list[index])
                          : null,
                      onClick: () {
                        _wareController.selectWare(list[index].ware ?? Ware());
                        _invoiceController.selectInvoiceDetail(list[index]);
                        if (_invoiceController.selectedWareHouse.uuid != null) {
                          if (!_isWarehouseDetailSelected(list[index])) {
                            _setWarehouseDetailSelected(list[index], true);
                            return;
                          }
                          final selectedQty = _warehouseSelectedQty(
                            list[index],
                          );
                          if (selectedQty > 0) {
                            _chooseWarehouseQuantity(
                              list[index],
                              maxQtyOverride: _invoiceController
                                  .maxWarehouseQtyForSubmit(list[index]),
                            );
                            return;
                          }
                          if (_invoiceController.availableWarehouseQtyForSubmit(
                                list[index],
                              ) >
                              0) {
                            _chooseWarehouseQuantity(list[index]);
                          } else {
                            Get.snackbar(
                              'تأمین از انبار',
                              'این کالا در انبار موجود نیست.',
                            );
                            _chooseWarehouseQuantity(list[index]);
                          }
                          return;
                        }
                        SupplierDialogs.selectWareForSupply(
                          context,
                          list[index].ware ?? Ware(),
                        );
                      },
                      onSelect: (value) {
                        if (_invoiceController.selectedWareHouse.uuid != null) {
                          if (value == true) {
                            _setWarehouseDetailSelected(list[index], true);
                          } else {
                            _setWarehouseDetailSelected(list[index], false);
                          }
                          return;
                        }
                        _invoiceController.selectAllSubmitQty(
                          list[index],
                          value == true,
                        );
                      },
                    ),
                    GetBuilder<InvoiceController>(
                      id: list[index].uuid ?? '',
                      builder: (invoiceController) {
                        if (invoiceController.selectedWareHouse.uuid == null) {
                          final warehouseQty = invoiceController
                              .brickWarehouseQtyForProduct(
                                list[index].ware,
                                color: list[index].color,
                              );
                          if (invoiceController.selectedSupplier.uuid != null &&
                              warehouseQty > 0) {
                            return Padding(
                              padding: const EdgeInsets.only(
                                left: AppDimensions.large,
                                right: AppDimensions.large,
                                bottom: AppDimensions.small,
                              ),
                              child: Row(
                                textDirection: TextDirection.rtl,
                                children: [
                                  const Icon(
                                    Icons.info_outline_rounded,
                                    size: 18,
                                    color: Colors.orange,
                                  ),
                                  const SizedBox(width: AppDimensions.small),
                                  Expanded(
                                    child: Text(
                                      'توجه: ${warehouseQty.toFormattedString()} ${list[index].ware?.unit ?? ''} از این کالا در انبار آجر موجود دارید.',
                                      textAlign: TextAlign.right,
                                      style: const TextStyle(
                                        color: Colors.deepOrange,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }
                          return const SizedBox.shrink();
                        }
                        final availableQty = invoiceController
                            .availableWarehouseQtyForSubmit(list[index]);
                        final inventoryQty = invoiceController
                            .warehouseInventoryQtyForProduct(
                              list[index].ware,
                              color: list[index].color,
                            );
                        if (inventoryQty <= 0) {
                          return Padding(
                            padding: const EdgeInsets.only(
                              left: AppDimensions.large,
                              right: AppDimensions.large,
                              bottom: AppDimensions.small,
                            ),
                            child: Row(
                              textDirection: TextDirection.rtl,
                              children: [
                                const Icon(
                                  Icons.warning_amber_rounded,
                                  size: 18,
                                  color: Colors.deepOrange,
                                ),
                                const SizedBox(width: AppDimensions.small),
                                Expanded(
                                  child: Text(
                                    'این کالا در انبار موجود نیست؛ در صورت ادامه، کمبود موجودی هنگام تأیید اعلام می‌شود.',
                                    textAlign: TextAlign.right,
                                    style: const TextStyle(
                                      color: Colors.deepOrange,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }

                        return Padding(
                          padding: const EdgeInsets.only(
                            left: AppDimensions.large,
                            right: AppDimensions.large,
                            bottom: AppDimensions.small,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (inventoryQty > 0)
                                OutlinedButton.icon(
                                  onPressed: availableQty > 0
                                      ? () => _chooseWarehouseQuantity(
                                          list[index],
                                        )
                                      : null,
                                  icon: const Icon(Icons.warehouse_outlined),
                                  label: Text(
                                    'موجودی انبار: ${inventoryQty.toFormattedString()} ${list[index].ware?.unit ?? ''}\nقابل تأمین این فاکتور: ${availableQty.toFormattedString()} ${list[index].ware?.unit ?? ''}',
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            if (cont.selectedWareHouse.uuid != null)
              GetBuilder<InvoiceController>(
                id: AppGetxId.invoiceSubmitTotalBox,
                builder: (controller) {
                  final hasSelection = _hasWarehouseSelection(controller);
                  if (!hasSelection) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppDimensions.medium,
                      AppDimensions.medium,
                      AppDimensions.medium,
                      AppDimensions.bottomList,
                    ),
                    child: FilledButton.icon(
                      onPressed: _showWarehouseConfirmation,
                      icon: const Icon(Icons.check_rounded),
                      label: const Text('ذخیره'),
                    ),
                  );
                },
              ),
          ],
        );
      },
    );
  }

  Future<void> _showWarehouseConfirmation() async {
    final selectedWithoutQuantity = _invoiceController
        .needSubmitDetails()
        .where(
          (detail) =>
              _isWarehouseDetailSelected(detail) &&
              _warehouseSelectedQty(detail) <= 0,
        )
        .toList();
    if (selectedWithoutQuantity.isNotEmpty) {
      await _chooseWarehouseQuantity(
        selectedWithoutQuantity.first,
      );
      return;
    }

    final totals = _invoiceController.totalCurrentSubmit();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('تأیید تأمین از انبار'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('اقلام انتخاب‌شده برای تأمین از انبار ثبت شوند؟'),
              const SizedBox(height: AppDimensions.medium),
              ...totals.entries.map(
                (entry) => Padding(
                  padding: const EdgeInsets.only(bottom: AppDimensions.small),
                  child: Text(
                    '${entry.key}: ${entry.value.toFormattedString()}',
                    textAlign: TextAlign.right,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('انصراف'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('تأیید'),
            ),
          ],
        ),
      ),
    );
    if (confirmed != true || !mounted) return;

    await _finishSelection();
  }

  Future<void> _finishSelection() async {
    if (_isFinishing) return;
    setState(() => _isFinishing = true);
    try {
      await _invoiceController.saveSubmit(refreshAfterSave: false);
      final invoice = _invoiceController.selectedInvoice;
      _invoiceController.removeSelectedSupplier();
      _supplierController.changeSelectMode(false);
      _mainController.to(
        ScreenNames.invoice,
        forgetList: [
          ScreenNames.suppliers,
          ScreenNames.drivers,
          ScreenNames.confirmSubmit,
          ScreenNames.submitDetailSelect,
        ],
      );
      unawaited(_refreshAfterFinish(invoice));
    } catch (_) {
      if (mounted) {
        Get.snackbar('خطا', 'ثبت تأمین انجام نشد. دوباره تلاش کنید.');
      }
    } finally {
      if (mounted) setState(() => _isFinishing = false);
    }
  }

  Future<void> _refreshAfterFinish(Invoice invoice) async {
    try {
      await _invoiceController.goToInvoice(invoice);
      await _wareHouseController.loadWareHouseWares();
      await _wareHouseController.loadWarehouseInventory();
      if (Get.isRegistered<PersonController>()) {
        await Get.find<PersonController>().refreshPendingLoadCustomers();
      }
    } catch (_) {
      // The supply is already saved; the invoice can refresh when reopened.
    }
  }

  Future<void> _chooseWarehouseQuantity(
    InvoiceDetail detail, {
    double? maxQtyOverride,
  }) async {
    final maxQty =
        maxQtyOverride ?? _invoiceController.maxWarehouseQtyForSubmit(detail);
    if (maxQty <= 0) {
      Get.snackbar(
        'تأمین از انبار',
        'مقدار قابل ثبت برای این کالا وجود ندارد.',
      );
      return;
    }

    final quantity = await showDialog<double>(
      context: context,
      builder: (dialogContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: _WarehouseQuantityDialog(
          maxQty: maxQty,
          unit: detail.ware?.unit ?? 'واحد',
          parseQuantity: _parseQuantity,
        ),
      ),
    );

    if (!mounted || quantity == null) return;

    if (maxQtyOverride != null) {
      _invoiceController.removeWarehouseStockFromSubmit(detail);
    }
    _invoiceController.addWarehouseStockToSubmit(detail, qty: quantity);
  }

  double _warehouseSelectedQty(InvoiceDetail detail) {
    return detail.submits
        .where(
          (submit) => submit.submitUuid == null && submit.wareHouseType < 0,
        )
        .fold<double>(0, (total, submit) => total + submit.qty);
  }

  double? _parseQuantity(String value) {
    var normalized = value
        .replaceAll('٫', '.')
        .replaceAll(',', '')
        .replaceAll('٬', '');
    const persianDigits = '۰۱۲۳۴۵۶۷۸۹';
    const arabicDigits = '٠١٢٣٤٥٦٧٨٩';
    for (var i = 0; i < 10; i++) {
      normalized = normalized
          .replaceAll(persianDigits[i], '$i')
          .replaceAll(arabicDigits[i], '$i');
    }
    return double.tryParse(normalized.trim());
  }
}

class _WarehouseQuantityDialog extends StatefulWidget {
  final double maxQty;
  final String unit;
  final double? Function(String) parseQuantity;

  const _WarehouseQuantityDialog({
    required this.maxQty,
    required this.unit,
    required this.parseQuantity,
  });

  @override
  State<_WarehouseQuantityDialog> createState() =>
      _WarehouseQuantityDialogState();
}

class _WarehouseQuantityDialogState extends State<_WarehouseQuantityDialog> {
  late final TextEditingController _quantityController;

  @override
  void initState() {
    super.initState();

    final maxQty = widget.maxQty;
    _quantityController = TextEditingController(
      text: maxQty.toStringAsFixed(maxQty == maxQty.roundToDouble() ? 0 : 2),
    );
  }

  @override
  void dispose() {
    _quantityController.dispose();
    super.dispose();
  }

  void _confirm() {
    final enteredQty = widget.parseQuantity(_quantityController.text);

    if (enteredQty == null || enteredQty <= 0) {
      Get.snackbar('تأمین از انبار', 'مقدار معتبر وارد کنید.');
      return;
    }

    if (enteredQty > widget.maxQty) {
      Get.snackbar(
        'تأمین از انبار',
        'حداکثر مقدار قابل تأمین '
            '${widget.maxQty.toFormattedString()} است.',
      );
      return;
    }

    Navigator.of(context).pop(enteredQty);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('تعیین مقدار تأمین از انبار'),
      content: SizedBox(
        width: AppDimensions.dialogWidth,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'حداکثر قابل تأمین: '
              '${widget.maxQty.toFormattedString()} ${widget.unit}',
            ),
            const SizedBox(height: AppDimensions.medium),
            TextField(
              controller: _quantityController,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9۰-۹٠-٩.,٫]')),
              ],
              decoration: InputDecoration(
                labelText: 'مقدار (${widget.unit})',
                border: const OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('انصراف'),
        ),
        FilledButton(onPressed: _confirm, child: const Text('تأیید')),
      ],
    );
  }
}

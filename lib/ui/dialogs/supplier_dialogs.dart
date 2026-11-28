import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/invoice_controller.dart';
import 'package:khesht/controllers/supplier_controller.dart';
import 'package:khesht/controllers/ware_controller.dart';
import 'package:khesht/controllers/ware_house_controller.dart';
import 'package:khesht/models/invoice_detail_model.dart';
import 'package:khesht/models/returned_model.dart';
import 'package:khesht/models/submit_detail_model.dart';
import 'package:khesht/models/ware_house_model.dart';
import 'package:khesht/models/ware_model.dart';
import 'package:khesht/ui/widgets/money_input.dart';
import 'package:khesht/ui/widgets/number_input.dart';
import 'package:khesht/ui/widgets/ware.dart';
import 'package:khesht/ui/dialogs/invoice_dialogs.dart';
import 'package:khesht/utils/colors.dart';
import 'package:khesht/utils/dimensions.dart';
import 'package:khesht/utils/theme.dart';

import '../../utils/strings.dart';

class SupplierDialogs {
  static final InvoiceController _invoiceController = Get.find();
  static final Set<String> _openReturnDialogs = <String>{};

  static Future<void> selectSupplierFactories(BuildContext context) async {
    final wareController = Get.find<WareController>();
    final supplier = Get.find<SupplierController>().selectedSupplier;
    final supplierUuid = supplier.uuid;
    if (supplierUuid == null || supplierUuid.isEmpty) {
      Get.snackbar('خطا', 'ابتدا تأمین‌کننده را انتخاب کنید.');
      return;
    }

    await Future.wait([
      wareController.loadFactorySupplierPreferences(),
      wareController.loadFactories(),
    ]);
    if (!context.mounted) return;
    final selectedFactoryUuids = await wareController.factoriesForSupplier(
      supplierUuid,
    );

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: Text(
              'شرکت‌هایی که ${supplier.name} از آن‌ها تأمین می‌کند',
              style: AppTheme.titleMedium(context),
            ),
            content: SizedBox(
              width: AppDimensions.dialogWidth,
              height: AppDimensions.dialogLargeHeight,
              child: wareController.factories.isEmpty
                  ? const Center(child: Text('شرکتی ثبت نشده است'))
                  : ListView.builder(
                      itemCount: wareController.factories.length,
                      itemBuilder: (context, index) {
                        final factory = wareController.factories[index];
                        final factoryUuid = factory.uuid;
                        if (factoryUuid == null) return const SizedBox();
                        return CheckboxListTile(
                          value: selectedFactoryUuids.contains(factoryUuid),
                          title: Text(factory.name),
                          controlAffinity: ListTileControlAffinity.leading,
                          onChanged: (selected) {
                            setState(() {
                              if (selected == true) {
                                selectedFactoryUuids.add(factoryUuid);
                              } else {
                                selectedFactoryUuids.remove(factoryUuid);
                              }
                            });
                          },
                        );
                      },
                    ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: Text(AppStrings.close),
              ),
              TextButton(
                onPressed: () async {
                  await wareController.saveSupplierFactories(
                    supplierUuid,
                    selectedFactoryUuids,
                  );
                  if (dialogContext.mounted) Navigator.pop(dialogContext);
                },
                child: Text(
                  AppStrings.save,
                  style: AppTheme.titleSmall(context)
                      .copyWith(color: AppColors.primaryColor),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Future<void> selectWareForSupply(
    BuildContext context,
    Ware ware, {
    SubmitDetail? submitDetail,
    Function(bool result)? then,
  }) async {
    final suggestedPrice = _invoiceController.suggestedPurchasePrice(ware);
    final initialPrice = submitDetail?.price ?? suggestedPrice;
    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Directionality(
            textDirection: TextDirection.rtl,
            child: Text(
              AppStrings.selectWare,
              style: AppTheme.titleMedium(context),
            ),
          ),
          content: Directionality(
            textDirection: TextDirection.rtl,
            child: SizedBox(
              height: submitDetail == null
                  ? AppDimensions.dialogHeight
                  : AppDimensions.dialogSmallHeight,
              width: AppDimensions.dialogWidth,
              child: WareWidget(
                ware: ware,
                maxQty:
                    _invoiceController.maxValidSubmitQty +
                    (submitDetail?.qty ?? 0),
                currentQty:
                    submitDetail?.qty ??
                    _invoiceController.selectedInvoiceDetail.qtyRemain,
                price: initialPrice,
                simpleEdit: submitDetail != null,
                onChange: (qty, price, overFlow) => _invoiceController
                    .setSubmitQty(qty, price, submitDetail: submitDetail),
                overFlowError: AppStrings.submitOverFlow,
              ),
            ),
          ),
          actions: [
            if (submitDetail != null)
              TextButton(
                onPressed: () async {
                  if (submitDetail != null) {
                    await _invoiceController.updateSubmitDetail(submitDetail);
                  }
                  Navigator.pop(context, true);
                },
                child: Text(
                  AppStrings.save,
                  style: AppTheme.titleSmall(context)
                      .copyWith(color: AppColors.primaryColor),
                ),
              ),
            if (submitDetail == null)
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(
                  AppStrings.confirm,
                  style: AppTheme.titleSmall(context)
                      .copyWith(color: AppColors.primaryColor),
                ),
              ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text(AppStrings.close, style: AppTheme.bodySmall(context)),
            ),
          ],
        );
      },
    ).then((value) => value == true && then != null ? then(value) : null);
  }

  static Future<void> returnWare(
    BuildContext context,
    SubmitDetail submitDetail,
  ) async {
    final dialogKey =
        'supplier-dialog:${_invoiceController.selectedInvoice.uuid}:${submitDetail.uuid ?? submitDetail.wareUuid}:${submitDetail.colorUuid}';
    if (!_openReturnDialogs.add(dialogKey)) {
      Get.snackbar('مرجوعی کالا', 'فرم مرجوعی این کالا از قبل باز است.');
      return;
    }
    String? returnType = Returned.types[0];
    double qty = 0;
    var saving = false;
    final returnDescriptionController = TextEditingController();
    final warehouseController = Get.find<WareHouseController>();
    await warehouseController.loadWarehouseInventory();
    final warehouses = List<WareHouse>.from(
      warehouseController.warehouseInventory,
    );
    WareHouse? selectedWarehouse;
    StateSetter? dialogState;
    final sourceWarehouseUuid = submitDetail.wareHouseUuid?.trim();
    if (sourceWarehouseUuid?.isNotEmpty == true) {
      for (final warehouse in warehouses) {
        if (warehouse.uuid == sourceWarehouseUuid) {
          selectedWarehouse = warehouse;
          break;
        }
      }
    }

    final _formKey = GlobalKey<FormState>();
    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Directionality(
            textDirection: TextDirection.rtl,
            child: Text(
              AppStrings.returnSubmittedWare,
              style: AppTheme.titleMedium(context),
            ),
          ),
          content: StatefulBuilder(
            builder: (cont, state) {
              dialogState = state;
              return Directionality(
                textDirection: TextDirection.rtl,
                child: SizedBox(
                  width: AppDimensions.dialogWidth,
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // نوع مرجوعی
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              AppStrings.returnType,
                              style: AppTheme.labelMedium(context),
                            ),
                            const SizedBox(width: AppDimensions.medium),
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                value: returnType,
                                items: Returned.types
                                    .map(
                                      (type) => DropdownMenuItem(
                                        value: type,
                                        child: Text(type),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (v) => state(() {
                                  returnType = v;
                                  if (v != Returned.types[1]) {
                                    selectedWarehouse = null;
                                  }
                                }),
                              ),
                            ),
                            const SizedBox(width: AppDimensions.medium),
                          ],
                        ),
                        if (returnType == Returned.types[1]) ...[
                          const SizedBox(height: AppDimensions.medium),
                          DropdownButtonFormField<WareHouse>(
                            value: selectedWarehouse,
                            decoration: const InputDecoration(
                              labelText: 'انبار مقصد',
                            ),
                            items: warehouses
                                .map(
                                  (warehouse) => DropdownMenuItem(
                                    value: warehouse,
                                    child: Text(warehouse.name),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) =>
                                state(() => selectedWarehouse = value),
                            validator: (value) => returnType == Returned.types[1]
                                ? value == null
                                    ? 'انبار مقصد را انتخاب کنید'
                                    : null
                                : null,
                          ),
                        ],
                        const SizedBox(height: AppDimensions.medium),

                        TextFormField(
                          controller: returnDescriptionController,
                          minLines: 1,
                          maxLines: 3,
                          textDirection: TextDirection.rtl,
                          decoration: const InputDecoration(
                            labelText: 'توضیحات مرجوعی',
                            hintText: 'مثلاً: بعلت شکستگی یا مغایرت کالا',
                            alignLabelWithHint: true,
                          ),
                        ),
                        const SizedBox(height: AppDimensions.medium),

                        WareWidget(
                          ware: submitDetail.ware ?? Ware(),
                          onChange: (q, p, o) {
                            if (o >= 0) {
                              qty = q;
                            }
                          },
                          maxQty: submitDetail.remainQty,
                          showPrice: false,
                          overFlowError: AppStrings.returnOverFlow,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: saving
                  ? null
                  : () async {
                      if (returnType == null || qty <= 0) return;
                      if (returnType == Returned.types[1] &&
                          selectedWarehouse?.uuid?.trim().isNotEmpty != true) {
                        Get.snackbar(
                          'مرجوعی کالا',
                          'برای برگشت به انبار، انبار مقصد را انتخاب کنید.',
                        );
                        return;
                      }
                      dialogState?.call(() => saving = true);
                      try {
                        final saved = await _invoiceController.addWareReturn(
                          submitDetail,
                          returnType!,
                          returnDescriptionController.text,
                          qty,
                          wareHouse: selectedWarehouse,
                        );
                        if (saved && context.mounted) {
                          Navigator.pop(context, true);
                        } else if (context.mounted) {
                          dialogState?.call(() => saving = false);
                        }
                      } catch (error) {
                        if (context.mounted) {
                          dialogState?.call(() => saving = false);
                        }
                        Get.snackbar(
                          'مرجوعی کالا',
                          'ثبت مرجوعی انجام نشد: $error',
                        );
                      }
                    },
              child: saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(
                      AppStrings.saveReturnSubmittedWare,
                      style: AppTheme.titleMedium(context)
                          .copyWith(color: AppColors.primaryColor),
                    ),
            ),
            TextButton(
              onPressed: () {
                // _invoiceController.setSubmitQty(submitDetail: submitDetail);
                Navigator.pop(context);
              },
              child: Text(AppStrings.close, style: AppTheme.bodySmall(context)),
            ),
          ],
        );
      },
    );
    _openReturnDialogs.remove(dialogKey);
    returnDescriptionController.dispose();
  }

  static Future<void> returnInvoiceWare(
    BuildContext context,
    InvoiceDetail invoiceDetail, {
    Returned? existingReturn,
  }) async {
    final source = await _invoiceController.loadInvoiceReturnSource(
      invoiceDetail,
    );
    final hasSupplier = source?.supplierUuid?.trim().isNotEmpty == true;
    final sourceWarehouseUuid =
        source?.wareHouseUuid ?? source?.wareHouse?.uuid;
    final hasWarehouse = sourceWarehouseUuid?.trim().isNotEmpty == true;
    if (!hasSupplier && !hasWarehouse) {
      Get.snackbar(
        'مرجوعی کالا',
        'منبع تأمین این کالا پیدا نشد و امکان ثبت مرجوعی برای آن نیست.',
      );
      return;
    }
    final otherReturnedQty = await _invoiceController
        .returnedQtyForInvoiceDetail(
          invoiceDetail,
          excludedReturnedUuid: existingReturn?.uuid,
        );
    final maxQty = invoiceDetail.qty - otherReturnedQty;
    if (maxQty <= 0) {
      Get.snackbar(
        'مرجوعی کالا',
        'از این کالا مقدار قابل مرجوعی باقی نمانده است.',
      );
      return;
    }

    final warehouseController = Get.find<WareHouseController>();
    await warehouseController.loadWarehouseInventory();
    final warehouses = warehouseController.warehouseInventory;
    WareHouse? selectedWarehouse;
    if (sourceWarehouseUuid != null) {
      for (final warehouse in warehouses) {
        if (warehouse.uuid == sourceWarehouseUuid) {
          selectedWarehouse = warehouse;
          break;
        }
      }
    }

    String? returnType =
        existingReturn != null &&
            existingReturn.type >= 0 &&
            existingReturn.type < Returned.types.length
        ? Returned.types[existingReturn.type]
        : hasWarehouse && !hasSupplier
        ? Returned.types[1]
        : Returned.types[0];
    final rawDescription = existingReturn?.desc?.trim() ?? '';
    // برای مرجوعی جدید، کل مقدار باقی‌مانده قابل مرجوعی را پیشنهاد بده؛
    // کاربر همچنان می‌تواند مقدار داخل کادر را کاهش یا ویرایش کند.
    final initialReturnQty = existingReturn?.qty ?? maxQty;
    double qty = initialReturnQty;
    final returnDescriptionController = TextEditingController(
      text: rawDescription == 'مرجوعی کالا' ? '' : rawDescription,
    );
    final formKey = GlobalKey<FormState>();
    var saving = false;
    var returnSaved = false;
    final dialogKey =
        '${_invoiceController.selectedInvoice.uuid}:${invoiceDetail.uuid ?? invoiceDetail.wareUuid}:${invoiceDetail.colorUuid}:${existingReturn?.uuid ?? 'new'}';
    if (!_openReturnDialogs.add(dialogKey)) {
      returnDescriptionController.dispose();
      Get.snackbar('مرجوعی کالا', 'فرم مرجوعی این کالا از قبل باز است.');
      return;
    }

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            final isWarehouseReturn = returnType == Returned.types[1];
            return AlertDialog(
              title: Directionality(
                textDirection: TextDirection.rtl,
                child: Text(
                  '${existingReturn == null ? 'مرجوعی' : 'ویرایش مرجوعی'} ${invoiceDetail.ware?.nameWithColor(invoiceDetail.color) ?? ''}',
                  style: AppTheme.titleMedium(context),
                ),
              ),
              content: Directionality(
                textDirection: TextDirection.rtl,
                child: SizedBox(
                  width: AppDimensions.dialogWidth,
                  child: Form(
                    key: formKey,
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          DropdownButtonFormField<String>(
                            value: returnType,
                            decoration: const InputDecoration(
                              labelText: 'ارجاع به کجا',
                            ),
                            items: Returned.types
                                .map(
                                  (type) => DropdownMenuItem(
                                    value: type,
                                    child: Text(type),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) {
                              setState(() {
                                returnType = value;
                                if (value != Returned.types[1]) {
                                  selectedWarehouse = null;
                                }
                              });
                            },
                            validator: (value) => value == null
                                ? 'مقصد مرجوعی را انتخاب کنید'
                                : null,
                          ),
                          if (isWarehouseReturn) ...[
                            const SizedBox(height: AppDimensions.medium),
                            DropdownButtonFormField<WareHouse>(
                              value: selectedWarehouse,
                              decoration: const InputDecoration(
                                labelText: 'انبار مقصد',
                              ),
                              items: warehouses
                                  .map(
                                    (warehouse) => DropdownMenuItem(
                                      value: warehouse,
                                      child: Text(warehouse.name),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (value) =>
                                  setState(() => selectedWarehouse = value),
                              validator: (value) => value == null
                                  ? 'انبار مقصد را انتخاب کنید'
                                  : null,
                            ),
                          ],
                          const SizedBox(height: AppDimensions.medium),
                          TextFormField(
                            controller: returnDescriptionController,
                            minLines: 1,
                            maxLines: 3,
                            textDirection: TextDirection.rtl,
                            decoration: const InputDecoration(
                              labelText: 'توضیحات مرجوعی',
                              hintText: 'مثلاً: بعلت شکستگی یا مغایرت کالا',
                              alignLabelWithHint: true,
                            ),
                          ),
                          const SizedBox(height: AppDimensions.medium),
                          WareWidget(
                            ware: invoiceDetail.ware ?? Ware(),
                            currentQty: initialReturnQty,
                            maxQty: maxQty,
                            showPrice: false,
                            overFlowError: AppStrings.returnOverFlow,
                            onChange: (value, _, overflow) {
                              if (overflow >= 0) qty = value;
                            },
                          ),
                          const SizedBox(height: AppDimensions.medium),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton(
                              onPressed: saving
                                  ? null
                                  : () async {
                                      if (!formKey.currentState!.validate() ||
                                          returnType == null ||
                                          qty <= 0) {
                                        return;
                                      }
                                      setState(() => saving = true);
                                      var saved = false;
                                      try {
                                        if (existingReturn == null) {
                                          saved = await _invoiceController
                                              .addInvoiceWareReturn(
                                                invoiceDetail,
                                                returnType!,
                                                qty,
                                                wareHouse: selectedWarehouse,
                                                returnDescription:
                                                    returnDescriptionController
                                                        .text,
                                              );
                                        } else {
                                          saved = await _invoiceController
                                              .editInvoiceWareReturn(
                                                invoiceDetail,
                                                existingReturn,
                                                returnType!,
                                                qty,
                                                wareHouse: selectedWarehouse,
                                                returnDescription:
                                                    returnDescriptionController
                                                        .text,
                                              );
                                        }
                                      } catch (error) {
                                        if (dialogContext.mounted) {
                                          setState(() => saving = false);
                                        }
                                        Get.snackbar(
                                          'مرجوعی کالا',
                                          'ثبت مرجوعی انجام نشد: $error',
                                        );
                                        return;
                                      }
                                      if (dialogContext.mounted) {
                                        if (saved) {
                                          returnSaved = true;
                                          Navigator.pop(dialogContext);
                                        } else {
                                          setState(() => saving = false);
                                        }
                                      }
                                    },
                              child: saving
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Text(
                                      AppStrings.saveReturnSubmittedWare,
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              actions: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    child: Text(
                      AppStrings.close,
                      style: AppTheme.bodySmall(context),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
    _openReturnDialogs.remove(dialogKey);
    returnDescriptionController.dispose();
    if (returnSaved && context.mounted) {
      await InvoiceDialogs.askForSendInvoiceSms(
        context,
        _invoiceController.selectedInvoice,
        invoiceAmountChanged: true,
      );
    }
  }
}

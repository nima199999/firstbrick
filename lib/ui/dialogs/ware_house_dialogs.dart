import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/invoice_controller.dart';
import 'package:khesht/controllers/main_controller.dart';
import 'package:khesht/controllers/supplier_controller.dart';
import 'package:khesht/controllers/ware_controller.dart';
import 'package:khesht/controllers/ware_house_controller.dart';
import 'package:khesht/models/factory_model.dart';
import 'package:khesht/models/person_model.dart';
import 'package:khesht/models/stock_model.dart';
import 'package:khesht/models/ware_house_model.dart';
import 'package:khesht/models/ware_model.dart';
import 'package:khesht/ui/items/amount_item.dart';
import 'package:khesht/ui/items/amount_item_horizontal.dart';
import 'package:khesht/ui/items/cardex_list_item.dart';
import 'package:khesht/ui/widgets/money_input.dart';
import 'package:khesht/ui/widgets/normal_input.dart';
import 'package:khesht/ui/widgets/number_input.dart';
import 'package:khesht/utils/colors.dart';
import 'package:khesht/utils/constants.dart';
import 'package:khesht/utils/dimensions.dart';
import 'package:khesht/utils/getx_id.dart';
import 'package:khesht/utils/responsive.dart';
import 'package:khesht/utils/theme.dart';

import '../../utils/strings.dart';

class WareHouseDialogs {
  static final WareHouseController wareHouseController =
      Get.find<WareHouseController>();
  static final MainController mainController = Get.find<MainController>();
  static final SupplierController supplierController =
      Get.find<SupplierController>();

  static addWareHouse(
    BuildContext context, {
    WareHouse? wareHouse,
    Function(WareHouse wareHouse)? then,
  }) {
    wareHouse ??= WareHouse();
    final _formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: wareHouse.name);
    final costsController = TextEditingController();
    final addressController = TextEditingController(
      text: wareHouse.description,
    );
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Directionality(
            textDirection: TextDirection.rtl,
            child: Text(
              AppStrings.addWareHouse,
              style: AppTheme.titleMedium(context),
            ),
          ),
          content: Directionality(
            textDirection: TextDirection.rtl,
            child: SizedBox(
              height: AppDimensions.dialogHeight,
              width: AppDimensions.dialogWidth,
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    AppNormalInput(
                      controller: nameController,
                      label: AppStrings.name,
                      required: true,
                    ),
                    const SizedBox(height: AppDimensions.large),
                    AppMoneyInput(
                      controller: costsController,
                      label: AppStrings.wareHouseCosts,
                    ),
                    const SizedBox(height: AppDimensions.large),
                    AppNormalInput(
                      controller: addressController,
                      label: AppStrings.address,
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text(
                AppStrings.cancel,
                style: AppTheme.bodySmall(context),
              ),
            ),
            TextButton(
              onPressed: () {
                if (_formKey.currentState!.validate()) {
                  wareHouse!.name = nameController.text;
                  wareHouse.description = addressController.text;
                  wareHouse.costs = int.tryParse(costsController.text) ?? 0;
                  Navigator.of(context).pop(wareHouse);
                }
              },
              child: const Text(AppStrings.add),
            ),
          ],
        );
      },
    ).then((value) => value != null && then != null ? then(value) : null);
  }

  static cardex(BuildContext context, Stock stock) {
    wareHouseController.getWareHouseCardex(
      stock.ware?.uuid ?? '',
      stock.color?.uuid ?? '',
    );
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Directionality(
            textDirection: TextDirection.rtl,
            child: Text(
              stock.ware?.fullNameWithColor(stock.color) ?? '',
              style: AppTheme.titleMedium(context),
            ),
          ),
          content: Directionality(
            textDirection: TextDirection.rtl,
            child: Container(
              width: AppDimensions.dialogWidth,
              child: GetBuilder<WareHouseController>(
                id: AppGetxId.cardexList,
                builder: (cont) {
                  double input = 0;
                  double output = 0;
                  double remain = 0;
                  cont.cardex.forEach((element) {
                    if ((element.wareHouseType * element.qty) > 0) {
                      input += element.qty.abs();
                    }
                    if ((element.wareHouseType * element.qty) < 0) {
                      output += element.qty.abs();
                    }
                  });
                  remain = input - output;

                  return ListView(
                    shrinkWrap: true,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              AmountItem(
                                title: AppStrings.input,
                                amount: input,
                                amountSensitive: true,
                              ),
                              AmountItem(
                                title: AppStrings.output,
                                amount: -output,
                                amountSensitive: true,
                              ),
                            ],
                          ),
                          AmountItemHorizontal(
                            title: AppStrings.remain,
                            amount: remain.toFormattedString(),
                          ),
                        ],
                      ),
                      AppTheme.horeizentalLine(context),
                      ...List.generate(cont.cardex.length, (index) {
                        return CardexListItem(detail: cont.cardex[index]);
                      }),
                    ],
                  );
                },
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text(AppStrings.ok, style: AppTheme.bodySmall(context)),
            ),
          ],
        );
      },
    );
  }

  static Future<void> inventoryModification(
    BuildContext context,
    Stock stock,
  ) async {
    wareHouseController.selectWareUnit(stock.ware?.unit ?? '');
    final amount = TextEditingController();
    var increase = true;
    var saving = false;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('اصلاح موجودی'),
          content: Directionality(
            textDirection: TextDirection.rtl,
            child: SizedBox(
              width: AppDimensions.dialogWidth,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(stock.ware?.fullNameWithColor(stock.color) ?? ''),
                    const SizedBox(height: 12),
                    Text(
                      'موجودی فعلی: ${stock.qty.toFormattedString()} ${stock.ware?.unit ?? ''}',
                    ),
                    const SizedBox(height: 12),
                    SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(
                          value: true,
                          label: Text('افزایش موجودی'),
                        ),
                        ButtonSegment(value: false, label: Text('کاهش موجودی')),
                      ],
                      selected: {increase},
                      onSelectionChanged: saving
                          ? null
                          : (value) =>
                                setDialogState(() => increase = value.first),
                    ),
                    TextField(
                      controller: amount,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: 'مقدار (${stock.ware?.unit ?? ''})',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: saving ? null : () => Navigator.pop(dialogContext),
              child: const Text('انصراف'),
            ),
            FilledButton(
              onPressed: saving
                  ? null
                  : () async {
                      var text = amount.text
                          .trim()
                          .replaceAll(',', '')
                          .replaceAll('٬', '')
                          .replaceAll('٫', '.');
                      const persian = '۰۱۲۳۴۵۶۷۸۹';
                      const arabic = '٠١٢٣٤٥٦٧٨٩';
                      for (var i = 0; i < 10; i++) {
                        text = text
                            .replaceAll(persian[i], '$i')
                            .replaceAll(arabic[i], '$i');
                      }
                      final qty = double.tryParse(text);
                      if (qty == null || !qty.isFinite || qty <= 0) {
                        Get.snackbar(
                          'اصلاح موجودی',
                          'مقدار معتبر و بیشتر از صفر وارد کنید.',
                        );
                        return;
                      }
                      setDialogState(() => saving = true);
                      try {
                        await wareHouseController.inventoryModification(
                          stock,
                          qty.toString(),
                          increase: increase,
                          refreshAfterSave: false,
                          description: increase
                              ? 'افزایش دستی موجودی'
                              : 'کاهش دستی موجودی',
                        );
                        if (dialogContext.mounted) Navigator.pop(dialogContext);
                        await Future<void>.delayed(
                          const Duration(milliseconds: 350),
                        );
                        await wareHouseController.loadWarehouseInventory();
                        await wareHouseController.loadWareHouseWares();
                      } catch (_) {
                        if (dialogContext.mounted) {
                          setDialogState(() => saving = false);
                          Get.snackbar(
                            'اصلاح موجودی',
                            'ثبت تغییر موجودی انجام نشد.',
                          );
                        }
                      }
                    },
              child: const Text('ثبت'),
            ),
          ],
        ),
      ),
    );
    // Keep the controller alive until the dialog's exit animation finishes.
    Future<void>.delayed(const Duration(milliseconds: 500), amount.dispose);
  }

  static Future<bool> addInventoryForWare(BuildContext context, Ware ware) {
    return addInventory(
      context,
      Stock(wareHouse: wareHouseController.selectedWareHouse, ware: ware),
    );
  }

  static Future<bool> addInventory(BuildContext context, Stock stock) async {
    final currentQty = stock.ware == null
        ? 0.0
        : await wareHouseController.currentInventoryFor(stock.ware!);
    final isHidden =
        stock.ware != null &&
        await wareHouseController.isInventoryHiddenFor(stock.ware!);
    if (!context.mounted) return false;
    final qtyController = TextEditingController();
    final priceController = TextEditingController(
      text: stock.ware?.buyPrice?.toFormattedString() ?? "",
    );

    List<String> selectableUnits = stock.ware?.selectableUnits() ?? [];

    wareHouseController.selectWareUnit(stock.ware?.unit ?? '');
    await supplierController.loadSuppliers();

    final _formKey = GlobalKey<FormState>();
    final savedSupplierUuids = await wareHouseController
        .loadSelectedSupplierUuids();
    final suppliers = supplierController.person
        .where((supplier) => supplier.uuid?.trim().isNotEmpty == true)
        .where((supplier) => supplier.name.trim() != 'انبار آجر')
        .toList();
    final selectedSupplierUuids = <String>{
      ...(savedSupplierUuids ?? const <String>{}),
    };
    final initialSupplier = suppliers.firstWhere(
      (supplier) => selectedSupplierUuids.contains(supplier.uuid),
      orElse: () => Person(),
    );
    Person? selectedSupplier = initialSupplier.uuid == null
        ? null
        : initialSupplier;
    var suppliersExpanded = false;

    if (selectedSupplier?.uuid != null && stock.ware?.uuid != null) {
      final previousPrice = await wareHouseController.latestPurchasePriceFor(
        supplierUuid: selectedSupplier!.uuid!,
        wareUuid: stock.ware!.uuid!,
      );
      if (previousPrice != null && previousPrice > 0) {
        priceController.text = previousPrice.toFormattedString();
      }
    }

    final added = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 24,
          ),
          title: Directionality(
            textDirection: TextDirection.rtl,
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.primaryColor.withOpacity(.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.inventory_2_outlined,
                    color: AppColors.primaryColor,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    AppStrings.addInventory,
                    style: AppTheme.titleMedium(context)
                        .copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
          ),
          content: Directionality(
            textDirection: TextDirection.rtl,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * .68,
              ),
              child: SizedBox(
                width: AppDimensions.dialogWidth,
                child: Form(
                  key: _formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: AppDimensions.medium),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF4F8FC),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0xFFD9E5F0)),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.category_outlined,
                                color: AppColors.primaryColor,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  stock.ware?.fullNameWithColor(stock.color) ??
                                      'کالا',
                                  textAlign: TextAlign.right,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (isHidden)
                          const Padding(
                            padding: EdgeInsets.only(top: 12),
                            child: Text(
                              'هشدار: این کالا در انبار پنهان است. پس از ثبت ورود، از حالت پنهان خارج می‌شود.',
                              style: TextStyle(
                                color: Colors.red,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        if (currentQty < 0)
                          Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: Text(
                              'هشدار: موجودی این کالا منفی است.\nموجودی فعلی: ${currentQty.toFormattedString()} ${stock.ware?.unit ?? ''}',
                              style: const TextStyle(
                                color: Colors.red,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        const SizedBox(height: AppDimensions.large),
                        StatefulBuilder(
                          builder: (context, setState) {
                            Future<void> loadPreviousPrice(
                              Person? supplier,
                            ) async {
                              final supplierUuid = supplier?.uuid;
                              final wareUuid = stock.ware?.uuid;
                              if (supplierUuid == null || wareUuid == null) {
                                return;
                              }
                              final previousPrice = await wareHouseController
                                  .latestPurchasePriceFor(
                                    supplierUuid: supplierUuid,
                                    wareUuid: wareUuid,
                                  );
                              if (!context.mounted) return;
                              setState(() {
                                priceController.text =
                                    previousPrice != null && previousPrice > 0
                                    ? previousPrice.toFormattedString()
                                    : (stock.ware?.buyPrice
                                              ?.toFormattedString() ??
                                          '');
                              });
                            }

                            final selectedSuppliers = suppliers
                                .where(
                                  (supplier) => selectedSupplierUuids.contains(
                                    supplier.uuid,
                                  ),
                                )
                                .toList();
                            if (selectedSupplier != null &&
                                !selectedSupplierUuids.contains(
                                  selectedSupplier!.uuid,
                                )) {
                              selectedSupplier = selectedSuppliers.isEmpty
                                  ? null
                                  : selectedSuppliers.first;
                            }

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                OutlinedButton.icon(
                                  onPressed: suppliers.isEmpty
                                      ? null
                                      : () => setState(
                                          () => suppliersExpanded =
                                              !suppliersExpanded,
                                        ),
                                  icon: AnimatedRotation(
                                    turns: suppliersExpanded ? 0.5 : 0,
                                    duration: const Duration(milliseconds: 180),
                                    child: const Icon(
                                      Icons.keyboard_arrow_down_rounded,
                                    ),
                                  ),
                                  label: const Text('افزودن تأمین‌کننده'),
                                ),
                                if (suppliersExpanded)
                                  Container(
                                    height: 150,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: AppDimensions.verySmall,
                                    ),
                                    decoration: BoxDecoration(
                                      border: Border.all(color: Colors.black26),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: ListView.separated(
                                      itemCount: suppliers.length,
                                      separatorBuilder: (_, __) =>
                                          const Divider(height: 1),
                                      itemBuilder: (context, index) {
                                        final supplier = suppliers[index];
                                        final isSelected = selectedSupplierUuids
                                            .contains(supplier.uuid);
                                        return ListTile(
                                          dense: true,
                                          title: Text(
                                            supplier.name,
                                            textAlign: TextAlign.right,
                                          ),
                                          trailing: Icon(
                                            isSelected
                                                ? Icons.check_circle
                                                : Icons.add_circle_outline,
                                            color: isSelected
                                                ? AppColors.primaryColor
                                                : null,
                                          ),
                                          onTap: () async {
                                            Person? supplierToLoad;
                                            setState(() {
                                              if (isSelected) {
                                                selectedSupplierUuids.remove(
                                                  supplier.uuid,
                                                );
                                                if (selectedSupplier?.uuid ==
                                                    supplier.uuid) {
                                                  final nextSupplier = suppliers
                                                      .firstWhere(
                                                        (item) =>
                                                            selectedSupplierUuids
                                                                .contains(
                                                                  item.uuid,
                                                                ),
                                                        orElse: () => Person(),
                                                      );
                                                  selectedSupplier =
                                                      nextSupplier.uuid == null
                                                      ? null
                                                      : nextSupplier;
                                                  supplierToLoad =
                                                      selectedSupplier;
                                                }
                                              } else {
                                                selectedSupplierUuids.add(
                                                  supplier.uuid!,
                                                );
                                                selectedSupplier = supplier;
                                                supplierToLoad = supplier;
                                              }
                                            });
                                            await wareHouseController
                                                .saveSelectedSupplierUuids(
                                                  selectedSupplierUuids,
                                                );
                                            await loadPreviousPrice(
                                              supplierToLoad,
                                            );
                                          },
                                        );
                                      },
                                    ),
                                  ),
                                const SizedBox(height: AppDimensions.medium),
                                Row(
                                  children: [
                                    Expanded(
                                      child: DropdownButtonFormField<Person>(
                                        isExpanded: true,
                                        value: selectedSupplier,
                                        items: selectedSuppliers
                                            .map(
                                              (supplier) => DropdownMenuItem(
                                                value: supplier,
                                                child: Text(
                                                  supplier.name,
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  textAlign: TextAlign.right,
                                                ),
                                              ),
                                            )
                                            .toList(),
                                        decoration: const InputDecoration(
                                          labelText: AppStrings.supplier,
                                        ),
                                        onChanged: (value) async {
                                          setState(
                                            () => selectedSupplier = value,
                                          );
                                          await loadPreviousPrice(value);
                                        },
                                        validator: (_) =>
                                            selectedSupplier == null
                                            ? 'یک تامین‌کننده منتخب را انتخاب کنید.'
                                            : null,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            );
                          },
                        ),

                        const SizedBox(height: AppDimensions.large),

                        //تعداد
                        Row(
                          children: [
                            Expanded(
                              child: AppNumberInput(
                                controller: qtyController,
                                label: AppStrings.qty,
                                required: true,
                              ),
                            ),
                            const SizedBox(width: AppDimensions.small),
                            Obx(
                              () => Row(
                                children: List.generate(
                                  selectableUnits.length,
                                  (index) => Padding(
                                    padding: const EdgeInsets.all(
                                      AppDimensions.verySmall,
                                    ),
                                    child: InkWell(
                                      onTap: () =>
                                          wareHouseController.selectWareUnit(
                                            selectableUnits[index],
                                          ),
                                      child: Chip(
                                        backgroundColor:
                                            wareHouseController
                                                    .selectedUnit
                                                    .value ==
                                                selectableUnits[index]
                                            ? AppColors.primaryColor
                                            : AppColors.itemLight,
                                        label: Text(selectableUnits[index]),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppDimensions.medium),

                        //قیمت
                        AppMoneyInput(
                          controller: priceController,
                          label: 'قیمت خرید (آخرین قیمت این تأمین‌کننده)',
                          required: true,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: Text(
                AppStrings.cancel,
                style: AppTheme.bodySmall(context),
              ),
            ),
            FilledButton.icon(
              onPressed: () async {
                final supplier = selectedSupplier;
                if (supplier == null) {
                  Get.snackbar(
                    'تأمین‌کننده',
                    'ابتدا یک تأمین‌کننده انتخاب یا اضافه کنید.',
                  );
                  return;
                }
                if (_formKey.currentState!.validate()) {
                  final saved = await wareHouseController.addInventory(
                    stock,
                    supplier,
                    qtyController.text,
                    price: priceController.text,
                  );
                  if (saved && context.mounted) {
                    Navigator.of(context).pop(true);
                  }
                }
              },
              label: const Text('ذخیره موجودی'),
              icon: const Icon(Icons.save_outlined),
            ),
          ],
        );
      },
    );
    return added ?? false;
  }
}

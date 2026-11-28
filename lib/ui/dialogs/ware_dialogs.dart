import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/invoice_controller.dart';
import 'package:khesht/controllers/main_controller.dart';
import 'package:khesht/controllers/ware_controller.dart';
import 'package:khesht/models/category_color_model.dart';
import 'package:khesht/models/category_model.dart';
import 'package:khesht/models/color_model.dart' as model;
import 'package:khesht/models/factory_model.dart';
import 'package:khesht/models/invoice_detail_model.dart';
import 'package:khesht/models/ware_house_model.dart';
import 'package:khesht/models/ware_model.dart';
import 'package:khesht/ui/widgets/money_input.dart';
import 'package:khesht/ui/widgets/number_input.dart';
import 'package:khesht/utils/colors.dart';
import 'package:khesht/utils/constants.dart';
import 'package:khesht/utils/dimensions.dart';
import 'package:khesht/utils/getx_id.dart';
import 'package:khesht/utils/jalali_date.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:khesht/utils/theme.dart';

import '../../utils/strings.dart';

///دیالوگ های مربوط به صفحات لیست کالا
enum _WareInvoiceDialogAction { editWare }

class WareDialogs {
  static final WareController _wareController = Get.find();
  static final InvoiceController _invoiceController = Get.find();
  static final MainController _mainController = Get.find();

  ///افزودن/ویرایش کارخانه
  static addFactory(
    BuildContext context, {
    Factory? factory,
    Function(Factory factory)? then,
  }) {
    factory ??= Factory();
    final _formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: factory.name);
    final discountController = TextEditingController(
      text: factory.discount?.toString() ?? '',
    );
    final addressController = TextEditingController(text: factory.address);
    final isEditing = factory.uuid != null;
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Directionality(
            textDirection: TextDirection.rtl,
            child: Text(
              isEditing ? 'ویرایش کارخانه' : AppStrings.addFactory,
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
                    TextFormField(
                      controller: nameController,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: AppStrings.factoryName,
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return AppStrings.enterFactoryName;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppDimensions.large),
                    TextFormField(
                      controller: discountController,
                      textInputAction: TextInputAction.next,
                      keyboardType: TextInputType.number,
                      inputFormatters: [AppTheme.doubleInputFormat],
                      decoration: const InputDecoration(
                        labelText: AppStrings.factoryDiscount,
                        suffix: Icon(Icons.percent),
                      ),
                    ),
                    const SizedBox(height: AppDimensions.large),
                    TextFormField(
                      controller: addressController,
                      textInputAction: TextInputAction.newline,
                      keyboardType: TextInputType.multiline,
                      minLines: 4,
                      maxLines: 7,
                      textAlignVertical: TextAlignVertical.top,
                      decoration: const InputDecoration(
                        labelText: AppStrings.address,
                        alignLabelWithHint: true,
                      ),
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
                  factory!.name = nameController.text;
                  factory.address = addressController.text;
                  factory.discount =
                      double.tryParse(discountController.text) ?? 0;
                  Navigator.of(context).pop(factory);
                }
              },
              child: const Text(AppStrings.add),
            ),
          ],
        );
      },
    ).then((value) => value != null && then != null ? then(value) : null);
  }

  ///افزودن/ویرایش دسته بندی کالا
  static addCategory(
    BuildContext context, {
    Category? category,
    Function(Category category)? then,
  }) {
    category ??= Category();
    // A new category must start with no colors from the previously selected
    // category. Colors can still be added explicitly from this dialog.
    _wareController.selectedCategory = category;
    final _formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: category.name);
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Directionality(
            textDirection: TextDirection.rtl,
            child: Text(
              AppStrings.addCategory,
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
                    TextFormField(
                      controller: nameController,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: AppStrings.categoryName,
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return AppStrings.enterCategoryName;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppDimensions.large),
                    GetBuilder<WareController>(
                      id: AppGetxId.colorList,
                      builder: (cont) {
                        final list = category!.colors
                            .where(
                              (element) =>
                                  element.syncStatus != SyncStatus.deleted,
                            )
                            .toList();
                        return Wrap(
                          spacing: AppDimensions.small,
                          children: List.generate(
                            list.length,
                            (index) => Chip(
                              onDeleted: () {
                                cont.unselectColor(
                                  list[index].color,
                                  category: category,
                                );
                              },
                              label: Text(list[index].color?.displayName ?? ""),
                            ),
                          ),
                        );
                      },
                    ),
                    TextButton.icon(
                      onPressed: () => addColor(context, category: category),
                      icon: const Icon(Icons.add),
                      label: const Text(AppStrings.addColor),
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
                  category!.name = nameController.text;
                  Navigator.of(context).pop(category);
                }
              },
              child: const Text(AppStrings.add),
            ),
          ],
        );
      },
    ).then((value) => value != null && then != null ? then(value) : null);
  }

  ///انتخاب از بین رنگ های موجود برای افزودن به رنگ های مجاز دسته بندی کالا
  static void addColor(BuildContext context, {Category? category}) {
    final nameController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('افزودن رنگ'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: nameController,
            autofocus: true,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(labelText: 'نام رنگ'),
            validator: (value) =>
                value?.trim().isEmpty == true ? 'نام رنگ را وارد کنید' : null,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text(AppStrings.cancel),
          ),
          TextButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              final color = await _wareController.addNewColorToSelectedCategory(
                nameController.text,
                category: category,
              );
              if (color != null && dialogContext.mounted) {
                Navigator.pop(dialogContext);
              }
            },
            child: const Text(AppStrings.save),
          ),
        ],
      ),
    ).whenComplete(nameController.dispose);
  }

  static selectColor(
    BuildContext context, {
    Function(Category category)? then,
  }) {
    final _searchController = TextEditingController();
    _searchController.addListener(() {
      _wareController.searchColor(_searchController.text);
    });

    showDialog(
      context: context,
      builder: (context) {
        _wareController.loadColors();
        return AlertDialog(
          title: Directionality(
            textDirection: TextDirection.rtl,
            child: Text(
              AppStrings.selectableColors,
              style: AppTheme.titleMedium(context),
            ),
          ),
          content: Directionality(
            textDirection: TextDirection.rtl,
            child: SizedBox(
              height: AppDimensions.dialogHeight * 1.5,
              width: AppDimensions.dialogWidth,
              child: GetBuilder<WareController>(
                id: AppGetxId.colorList,
                builder: (cont) {
                  return Column(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: TextField(
                            controller: _searchController,
                            decoration: InputDecoration(
                              hintStyle: AppTheme.labelMedium(context),
                              prefixIcon: const Icon(Icons.search),
                              suffixIcon: GestureDetector(
                                onTap: () => _searchController.clear(),
                                child: const Icon(Icons.close),
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8.0),
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (_wareController.searchedColors.length < 4 &&
                          _wareController.checkColorNotExists(
                            _searchController.text,
                          ))
                        TextButton.icon(
                          onPressed: () => _wareController.createNewColor(
                            _searchController.text,
                          ),
                          icon: Icon(Icons.add),
                          label: Text(
                            'ایجاد رنگ جدید با نام " ${_searchController.text} "',
                          ),
                        ),
                      Expanded(
                        flex: 4,
                        child: ListView.builder(
                          itemCount: _wareController.searchedColors.length,
                          itemBuilder: (context, index) {
                            return CheckboxListTile(
                              title: Text(
                                _wareController
                                    .searchedColors[index]
                                    .displayName,
                              ),
                              onChanged: (bool? value) {
                                if (value == true) {
                                  _wareController.selectColor(
                                    _wareController.searchedColors[index],
                                  );
                                } else {
                                  _wareController.unselectColor(
                                    _wareController.searchedColors[index],
                                  );
                                }
                              },
                              value: _wareController.checkSelectColor(
                                _wareController.searchedColors[index],
                              ),
                            );
                          },
                        ),
                      ),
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
              child: Text(AppStrings.close, style: AppTheme.bodySmall(context)),
            ),
          ],
        );
      },
    ).then((value) => value != null && then != null ? then(value) : null);
  }

  ///دریافت تعداد، رنگ و قیمت فروش برای ثبت در فاکتور
  static selectWareForInvoice(
    BuildContext context, {
    double? qty,
    int? initialPrice,
    double? previousQty,
    String? previousDate,
    double? maxQty,
    CategoryColor? singleColor,
    CategoryColor? initialColor,
    InvoiceDetail? editingDetail,
    WareHouse? wareHouse,
    bool allowWarehouseOverage = false,
    bool historySelection = false,
    Function(bool result)? then,
    VoidCallback? onEditWare,
  }) {
    // در انتخاب از انبار، موجودی فقط سقف برداشت است و نباید سقف تعداد فاکتور
    // باشد؛ مازاد در فاکتور ثبت و برای تأمین بعدی نگه‌داری می‌شود.
    final qtyValidationMax = allowWarehouseOverage ? null : maxQty;
    final qtyController = TextEditingController(
      text: historySelection ? '' : qty?.toFormattedString() ?? '',
    );
    final priceController = TextEditingController(
      text:
          (initialPrice ?? _wareController.selectedWare.salePrice)
              ?.toFormattedString() ??
          "",
    );
    final originalEditingQty = editingDetail?.qty;
    final originalEditingPrice = editingDetail?.price;
    final originalEditingColorUuid = editingDetail?.colorUuid;

    Ware ware = _wareController.selectedWare;
    model.Color? defaultColor;
    for (final categoryColor in _wareController.selectedCategory.colors) {
      if (categoryColor.syncStatus != SyncStatus.deleted &&
          categoryColor.color?.uuid != null) {
        defaultColor = categoryColor.color;
        break;
      }
    }
    bool hasSelectableColors() => _wareController.selectedCategory.colors.any(
      (categoryColor) =>
          categoryColor.syncStatus != SyncStatus.deleted &&
          categoryColor.color?.uuid != null,
    );
    // واحد اصلی کالا و اولین رنگ مجاز، هنگام باز شدن کارت به‌صورت پیش‌فرض
    // انتخاب می‌شوند تا ورود تعداد و قیمت نیاز به لمس اضافه نداشته باشد.
    _invoiceController.selectedUnit.value = ware.unit;
    if (editingDetail == null &&
        wareHouse == null &&
        singleColor == null &&
        defaultColor != null) {
      _invoiceController.selectedColor.value = defaultColor;
    }

    qtyController.addListener(() {
      _invoiceController.changeQty(
        qtyController.text,
        priceController.text,
        maxQty: qtyValidationMax,
        wareHouse: wareHouse,
        allowWarehouseOverage: allowWarehouseOverage,
        allowNoColor:
            singleColor == null &&
            (wareHouse != null || !hasSelectableColors()),
      );
    });
    priceController.addListener(() {
      _invoiceController.changeQty(
        qtyController.text,
        priceController.text,
        maxQty: qtyValidationMax,
        wareHouse: wareHouse,
        allowWarehouseOverage: allowWarehouseOverage,
        allowNoColor:
            singleColor == null &&
            (wareHouse != null || !hasSelectableColors()),
      );
    });

    if (initialColor?.color != null) {
      _invoiceController.selectedColor.value = initialColor!.color!;
      _invoiceController.selectedUnit.value = ware.unit;
    } else if (singleColor != null) {
      // کالاهای انتخاب‌شده از انبار فقط یک رنگ دارند؛ همان رنگ و واحد را
      // از ابتدا انتخاب کن تا ورود تعداد مستقیماً روی فاکتور اعمال شود.
      _invoiceController.selectedColor.value = singleColor.color!;
      _invoiceController.selectedUnit.value = ware.unit;
      if (!historySelection) {
        _invoiceController.changeQty(
          qtyController.text,
          priceController.text,
          maxQty: qtyValidationMax,
          wareHouse: wareHouse,
          allowWarehouseOverage: allowWarehouseOverage,
          color: singleColor.color!,
          unit: ware.unit,
          allowNoColor: false,
        );
      }
    }

    double baseQuantityForInput(String unit, double quantity) {
      return ware.qtyByPack(unit, quantity);
    }

    double quantityForUnit(String unit) {
      final rawQuantity =
          double.tryParse(qtyController.text.replaceAll(',', '')) ?? 0;
      if (rawQuantity <= 0 || _invoiceController.selectedUnit.value.isEmpty) {
        return 0;
      }
      final baseQuantity = baseQuantityForInput(
        _invoiceController.selectedUnit.value,
        rawQuantity,
      );
      if (unit == ware.unit) {
        return ware.isSquareMeterUnit && (ware.numberPerMeter ?? 0) > 0
            ? baseQuantity / ware.numberPerMeter!
            : baseQuantity;
      }
      if (unit == AppStrings.pack && (ware.numberPerPack ?? 0) > 0) {
        return baseQuantity / ware.numberPerPack!;
      }
      if (unit == AppStrings.meter && (ware.numberPerMeter ?? 0) > 0) {
        return baseQuantity / ware.numberPerMeter!;
      }
      return 0;
    }

    String formatQuantity(double value) {
      final rounded = double.parse(value.toStringAsFixed(1));
      final parts = rounded.toString().split('.');
      final integerPart = int.parse(parts.first).toFormattedString();
      return parts.length == 1 ? integerPart : '$integerPart.${parts[1]}';
    }

    String firstNameOrDash(Iterable<String?> values) {
      for (final value in values) {
        final text = value?.trim() ?? '';
        if (text.isNotEmpty) return text;
      }
      return '-';
    }

    final companyName = firstNameOrDash([
      _wareController.selectedFactory.name,
      _wareController.selectedCategory.factory?.name,
      ware.category?.factory?.name,
    ]);
    final groupName = firstNameOrDash([
      _wareController.selectedCategory.name,
      ware.category?.name,
    ]);

    final _formKey = GlobalKey<FormState>();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 24,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          content: Directionality(
            textDirection: TextDirection.rtl,
            child: SizedBox(
              width: AppDimensions.dialogWidth,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(16),
                  border: const Border(
                    left: BorderSide(color: Color(0xFFE0E5EC)),
                    right: BorderSide(color: Color(0xFFE0E5EC)),
                  ),
                ),
                child: GetBuilder<WareController>(
                  id: AppGetxId.selectWareDialog,
                  builder: (cont) {
                    final categoryColors = _wareController
                        .selectedCategory
                        .colors
                        .where(
                          (categoryColor) =>
                              categoryColor.syncStatus != SyncStatus.deleted &&
                              categoryColor.color?.uuid != null,
                        )
                        .toList();
                    final showColorSelection =
                        wareHouse == null &&
                        singleColor == null;
                    if (wareHouse == null &&
                        singleColor == null &&
                        categoryColors.length == 1 &&
                        _invoiceController.selectedColor.value.uuid == null) {
                      final onlyColor = categoryColors.first.color;
                      if (onlyColor != null) {
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (_invoiceController.selectedColor.value.uuid ==
                              null) {
                            _invoiceController.selectedColor.value = onlyColor;
                          }
                        });
                      }
                    }
                    return Form(
                      key: _formKey,
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppDimensions.small,
                                vertical: AppDimensions.small,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.itemLight.withOpacity(0.55),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: AppColors.primaryColor.withOpacity(
                                    0.25,
                                  ),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    companyName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                    style: AppTheme.titleSmall(context).copyWith(
                                      color: AppColors.textSecondary.withOpacity(
                                        0.5,
                                      ),
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Obx(() {
                                          final colorName = _invoiceController
                                              .selectedColor
                                              .value
                                              .displayName
                                              .trim();
                                          final fullProductName = [
                                            groupName,
                                            ware.name,
                                            colorName,
                                          ].where((part) {
                                            return part.trim().isNotEmpty &&
                                                part.trim() != '-';
                                          }).join(' ');
                                          return Text(
                                            fullProductName,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            textAlign: TextAlign.center,
                                            style: AppTheme.titleSmall(context)
                                                .copyWith(
                                                  fontWeight: FontWeight.w900,
                                                ),
                                          );
                                        }),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const Padding(
                              padding: EdgeInsets.only(top: 6),
                              child: SizedBox(
                                width: double.infinity,
                                child: Text(
                                  'کالا با این مشخصات در فاکتور چاپی نوشته می‌شود',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Color(0xFFB39DDB),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: AppDimensions.medium),
                            if (showColorSelection) ...[
                              Text(
                                AppStrings.selectableColors,
                                style: AppTheme.labelMedium(context),
                              ),
                              SizedBox(
                                height: 60,
                                child: GetBuilder<WareController>(
                                  id: AppGetxId.selectColorInWareDialog,
                                  builder: (cont) {
                                    final colors = _wareController
                                        .selectedCategory
                                        .colors
                                        .where(
                                          (categoryColor) =>
                                              categoryColor.syncStatus !=
                                                  SyncStatus.deleted &&
                                              categoryColor.color?.uuid != null,
                                        )
                                        .toList();
                                    return SingleChildScrollView(
                                      scrollDirection: Axis.horizontal,
                                      child: Row(
                                        children: [
                                          ...List.generate(colors.length, (
                                            index,
                                          ) {
                                            final color = colors[index].color;
                                            final colorQuantities =
                                                _invoiceController
                                                    .checkQty(ware)
                                                    .entries;
                                            var colorQuantity = 0.0;
                                            for (final entry
                                                in colorQuantities) {
                                              if (entry.key.uuid ==
                                                  color?.uuid) {
                                                colorQuantity = entry.value;
                                                break;
                                              }
                                            }
                                            final isSelected =
                                                _invoiceController
                                                    .selectedColor
                                                    .value ==
                                                color;
                                            return Padding(
                                              padding: EdgeInsets.only(
                                                left: AppDimensions.small,
                                                right: AppDimensions.small,
                                              ),
                                              child: InkWell(
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                                onDoubleTap: color == null
                                                    ? null
                                                    : () {
                                                        _invoiceController
                                                            .deleteDetail(
                                                              ware,
                                                              color,
                                                            );
                                                        if (_invoiceController
                                                                .selectedColor
                                                                .value
                                                                .uuid ==
                                                            color.uuid) {
                                                          _invoiceController
                                                                  .selectedColor
                                                                  .value =
                                                              model.Color();
                                                          qtyController.clear();
                                                        }
                                                      },
                                                onTap: () {
                                                  final selectedColor =
                                                      colors[index].color;
                                                  if (editingDetail != null &&
                                                      selectedColor != null) {
                                                    final colorAlreadyExists = _invoiceController
                                                        .selectedInvoice
                                                        .details
                                                        .any(
                                                          (detail) =>
                                                              !identical(
                                                                detail,
                                                                editingDetail,
                                                              ) &&
                                                              detail.wareUuid ==
                                                                  ware.uuid &&
                                                              detail
                                                                      .color
                                                                      ?.uuid ==
                                                                  selectedColor
                                                                      .uuid &&
                                                              detail.syncStatus !=
                                                                  SyncStatus
                                                                      .deleted,
                                                        );
                                                    if (colorAlreadyExists) {
                                                      Get.snackbar(
                                                        'تغییر رنگ',
                                                        'این رنگ از کالا در فاکتور وجود دارد',
                                                      );
                                                      return;
                                                    }
                                                    editingDetail.color =
                                                        selectedColor;
                                                    editingDetail.colorUuid =
                                                        selectedColor.uuid;
                                                    editingDetail.syncStatus =
                                                        SyncStatus.pending;
                                                    _invoiceController.update([
                                                      AppGetxId
                                                          .invoiceDetailList,
                                                    ]);
                                                  }
                                                  double? selectedColorQuantity;
                                                  for (final entry
                                                      in _invoiceController
                                                          .checkQty(ware)
                                                          .entries) {
                                                    if (entry.key.uuid ==
                                                        selectedColor?.uuid) {
                                                      selectedColorQuantity =
                                                          entry.value;
                                                      break;
                                                    }
                                                  }
                                                  final nextQuantity =
                                                      selectedColorQuantity ==
                                                          null
                                                      ? ''
                                                      : formatQuantity(
                                                          selectedColorQuantity!,
                                                        );
                                                  var nextPrice =
                                                      initialPrice ??
                                                      ware.salePrice ??
                                                      0;
                                                  if (selectedColor?.uuid !=
                                                      null) {
                                                    for (final detail
                                                        in _invoiceController
                                                            .selectedInvoice
                                                            .details
                                                            .reversed) {
                                                      if (detail.wareUuid ==
                                                              ware.uuid &&
                                                          detail.colorUuid ==
                                                              selectedColor
                                                                  ?.uuid) {
                                                        nextPrice = detail.price;
                                                        break;
                                                      }
                                                    }
                                                  }
                                                  _invoiceController.changeQty(
                                                    nextQuantity,
                                                    priceController.text,
                                                    wareHouse: wareHouse,
                                                    allowWarehouseOverage:
                                                        allowWarehouseOverage,
                                                    color: selectedColor,
                                                  );
                                                  qtyController.text =
                                                      nextQuantity;
                                                  priceController.text =
                                                      nextPrice.toFormattedString();
                                                },
                                                child: Column(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    Container(
                                                      width: 92,
                                                      height: 36,
                                                      alignment:
                                                          Alignment.center,
                                                      padding:
                                                          const EdgeInsets.symmetric(
                                                            horizontal: 8,
                                                          ),
                                                      decoration: BoxDecoration(
                                                        color: isSelected
                                                            ? AppColors
                                                                  .primaryColor
                                                                  .withOpacity(
                                                                    0.14,
                                                                  )
                                                            : AppColors
                                                                  .itemLight,
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              8,
                                                            ),
                                                        border: Border.all(
                                                          color: isSelected
                                                              ? AppColors
                                                                    .primaryColor
                                                                    .withOpacity(
                                                                      0.8,
                                                                    )
                                                              : const Color(
                                                                  0xFFD5DDE6,
                                                                ),
                                                          width: isSelected
                                                              ? 1.4
                                                              : 1,
                                                        ),
                                                        boxShadow: [
                                                          BoxShadow(
                                                            color: Colors.black
                                                                .withOpacity(
                                                                  isSelected
                                                                      ? 0.1
                                                                      : 0.08,
                                                                ),
                                                            blurRadius:
                                                                isSelected
                                                                ? 3
                                                                : 2,
                                                            offset:
                                                                const Offset(
                                                                  0,
                                                                  2,
                                                                ),
                                                          ),
                                                        ],
                                                      ),
                                                      child: Text(
                                                        color?.displayName ??
                                                            "",
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        textAlign:
                                                            TextAlign.center,
                                                        style:
                                                            AppTheme.bodySmall(
                                                              context,
                                                            ).copyWith(
                                                              fontSize: 11,
                                                              color: isSelected
                                                                  ? AppColors
                                                                        .textPrimary
                                                                  : null,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w800,
                                                            ),
                                                      ),
                                                    ),
                                                    if (colorQuantity > 0)
                                                      Text(
                                                        '${formatQuantity(colorQuantity)} ${ware.unit}',
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style:
                                                            AppTheme.labelMedium(
                                                              context,
                                                            ).copyWith(
                                                              fontSize: 10,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w900,
                                                              color: AppColors
                                                                  .textPrimary,
                                                            ),
                                                      ),
                                                  ],
                                                ),
                                              ),
                                            );
                                          }),
                                          if (singleColor == null)
                                            Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal:
                                                        AppDimensions.small,
                                                  ),
                                              child: InkWell(
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                                onTap: () => addColor(context),
                                                child: Container(
                                                  width: 44,
                                                  height: 36,
                                                  alignment: Alignment.center,
                                                  decoration: BoxDecoration(
                                                    color: AppColors.itemLight,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          8,
                                                        ),
                                                    border: Border.all(
                                                      color: AppColors
                                                          .primaryColor,
                                                      width: 1.4,
                                                    ),
                                                  ),
                                                  child: const Icon(
                                                    Icons.add,
                                                    color:
                                                        AppColors.primaryColor,
                                                  ),
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(height: AppDimensions.medium),
                            ],

                            if (previousQty != null) ...[
                              IgnorePointer(
                                child: Opacity(
                                  opacity: 0.45,
                                  child: Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(
                                      AppDimensions.small,
                                    ),
                                    decoration: AppTheme.itemDecoration,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'سابقه خرید قبلی',
                                          style: AppTheme.titleSmall(context),
                                        ),
                                        const SizedBox(
                                          height: AppDimensions.verySmall,
                                        ),
                                        Text(
                                          'قیمت قبلی: ${(initialPrice ?? 0).toFormattedString()}',
                                        ),
                                        Text(
                                          'تعداد قبلی: ${previousQty.toFormattedString()}',
                                        ),
                                        if (previousDate != null)
                                          Text('تاریخ خرید: $previousDate'),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppDimensions.medium),
                            ],

                            //واحدها
                            Obx(() {
                              final units = ware.selectableUnits();
                              // وابستگی به این مقدار باعث می‌شود تعداد زیر
                              // واحدها با هر تغییر در کادر تعداد تازه شود.
                              final calculatedQuantity =
                                  _invoiceController.qtyHint.value;
                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: units
                                    .map(
                                      (unit) => Expanded(
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 3,
                                          ),
                                          child: InkWell(
                                            onTap: () =>
                                                _invoiceController.changeQty(
                                                  qtyController.text,
                                                  priceController.text,
                                                  wareHouse: wareHouse,
                                                  allowWarehouseOverage:
                                                      allowWarehouseOverage,
                                                  unit: unit,
                                                  allowNoColor:
                                                      singleColor == null &&
                                                      (wareHouse != null ||
                                                          !hasSelectableColors()),
                                                ),
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Container(
                                                  height: 36,
                                                  alignment: Alignment.center,
                                                  decoration: BoxDecoration(
                                                    color:
                                                        _invoiceController
                                                                .selectedUnit
                                                                .value ==
                                                            unit
                                                        ? AppColors.primaryColor
                                                        : AppColors.itemLight,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          8,
                                                        ),
                                                    border: Border.all(
                                                      color: AppColors
                                                          .primaryColor
                                                          .withOpacity(0.35),
                                                    ),
                                                  ),
                                                  child: Text(
                                                    unit,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style:
                                                        AppTheme.bodySmall(
                                                          context,
                                                        ).copyWith(
                                                          fontWeight:
                                                              FontWeight.w800,
                                                          color:
                                                              _invoiceController
                                                                      .selectedUnit
                                                                      .value ==
                                                                  unit
                                                              ? Colors.white
                                                              : null,
                                                        ),
                                                  ),
                                                ),
                                                if (calculatedQuantity
                                                    .isNotEmpty)
                                                  Text(
                                                    '${formatQuantity(quantityForUnit(unit))} $unit',
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style:
                                                        AppTheme.labelMedium(
                                                          context,
                                                        ).copyWith(
                                                          fontSize: 10,
                                                          fontWeight:
                                                              FontWeight.w900,
                                                          color: AppColors
                                                              .textPrimary,
                                                        ),
                                                  ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    )
                                    .toList(),
                              );
                            }),
                            const SizedBox(height: AppDimensions.medium),

                            //تعداد و قیمت
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Obx(() {
                                    final hasColor =
                                        _invoiceController
                                                .selectedColor
                                                .value
                                                .uuid !=
                                            null ||
                                        (singleColor == null &&
                                            (wareHouse != null ||
                                                !hasSelectableColors()));
                                    final hasUnit = _invoiceController
                                        .selectedUnit
                                        .value
                                        .isNotEmpty;
                                    return AppNumberInput(
                                      controller: qtyController,
                                      label: AppStrings.qty,
                                      required: true,
                                      enabled: hasColor && hasUnit,
                                      prominent: true,
                                      compact: true,
                                    );
                                  }),
                                ),
                                const SizedBox(width: AppDimensions.small),
                                Expanded(
                                  child: AppMoneyInput(
                                    controller: priceController,
                                    label: AppStrings.price,
                                    required: true,
                                    prominent: true,
                                    compact: true,
                                    showSuffix: false,
                                    counter: cont.selectedWare.qty > 0
                                        ? cont.totalSalePrice
                                        : "",
                                  ),
                                ),
                              ],
                            ),
                            if (wareHouse != null && maxQty != null)
                              Padding(
                                padding: const EdgeInsets.only(
                                  top: AppDimensions.small,
                                ),
                                child: Text(
                                  'موجودی انبار: ${maxQty.toFormattedString()} ${ware.unit}. مقدار کمتر یا بیشتر هم در فاکتور ثبت می‌شود؛ مازاد برای تأمین بعدی باقی می‌ماند.',
                                  style: AppTheme.bodySmall(context).copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .tertiary,
                                  ),
                                  textAlign: TextAlign.right,
                                ),
                              ),
                            Obx(
                              () => Text(
                                _invoiceController.wareDialogError.value,
                                style: AppTheme.error(context),
                              ),
                            ),
                            const SizedBox(height: AppDimensions.medium),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          actions: [
            if (historySelection || editingDetail != null || wareHouse != null)
              GetBuilder<InvoiceController>(
                id: AppGetxId.invoiceSave,
                builder: (_) {
                  final editingHasChanges =
                      editingDetail != null &&
                      (editingDetail!.qty != originalEditingQty ||
                          editingDetail!.price != originalEditingPrice ||
                          editingDetail!.colorUuid != originalEditingColorUuid);
                  final canSave =
                      historySelection ||
                      editingHasChanges ||
                      wareHouse != null;
                  return TextButton.icon(
                    onPressed: canSave
                        ? () async {
                            final isValid =
                                _formKey.currentState?.validate() ?? false;
                            final colorReady =
                                _invoiceController.selectedColor.value.uuid !=
                                    null ||
                                (singleColor == null &&
                                    (wareHouse != null ||
                                        !hasSelectableColors()));
                            if (isValid &&
                                colorReady &&
                                _invoiceController
                                    .selectedUnit
                                    .value
                                    .isNotEmpty &&
                                qtyController.text.isNotEmpty &&
                                priceController.text.isNotEmpty) {
                              if (historySelection) {
                                final newSalePrice = priceController.text
                                    .toIntFromFormatted();
                                if (newSalePrice != ware.salePrice) {
                                  final previousSalePrice = ware.salePrice;
                                  ware.salePrice = newSalePrice;
                                  final priceSaved = await _wareController
                                      .saveWare(ware);
                                  if (!priceSaved) {
                                    ware.salePrice = previousSalePrice;
                                    Get.snackbar(
                                      'ذخیره قیمت',
                                      'به‌روزرسانی قیمت فروش کالا انجام نشد',
                                    );
                                    return;
                                  }
                                }
                              }
                              if (wareHouse != null) {
                                _invoiceController.changeQty(
                                  qtyController.text
                                      .replaceAll(',', '')
                                      .replaceAll('٬', ''),
                                  priceController.text,
                                  maxQty: qtyValidationMax,
                                  wareHouse: wareHouse,
                                  allowWarehouseOverage: allowWarehouseOverage,
                                  allowNoColor: singleColor == null,
                                );
                                if (_invoiceController
                                    .wareDialogError
                                    .value
                                    .isNotEmpty)
                                  return;
                              }
                              Navigator.pop(context, true);
                            }
                          }
                        : null,
                    icon: const Icon(Icons.check),
                    label: Text(
                      wareHouse != null ? 'ثبت در فاکتور' : AppStrings.save,
                    ),
                  );
                },
              ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text(AppStrings.close, style: AppTheme.bodySmall(context)),
            ),
            IconButton(
              tooltip: 'ویرایش کالا',
              onPressed: () => Navigator.of(
                context,
              ).pop(_WareInvoiceDialogAction.editWare),
              icon: const Icon(Icons.edit_outlined),
            ),
          ],
        );
      },
    ).then((value) {
      if (value == _WareInvoiceDialogAction.editWare) {
        _wareController.changeSelectMode(false);
        final returnScreen = _mainController.selectedScreen.value;
        final savedQty = double.tryParse(
          qtyController.text.replaceAll(',', '').replaceAll('٬', ''),
        );
        final savedPrice = priceController.text.toIntFromFormatted();
        final selectedColor = _invoiceController.selectedColor.value;
        final savedColor = selectedColor.uuid == null
            ? null
            : CategoryColor(
                color: selectedColor,
                colorUuid: selectedColor.uuid!,
              );
        if (onEditWare == null) {
          late final Worker editReturnWorker;
          editReturnWorker = ever<String>(
            _mainController.selectedScreen,
            (screen) {
              if (screen != returnScreen) return;
              editReturnWorker.dispose();
              WidgetsBinding.instance.addPostFrameCallback((_) {
                final reopenContext = Get.context;
                if (reopenContext == null || !reopenContext.mounted) return;
                selectWareForInvoice(
                  reopenContext,
                  qty: savedQty,
                  initialPrice: savedPrice,
                  maxQty: maxQty,
                  singleColor: singleColor,
                  initialColor: savedColor,
                  editingDetail: editingDetail,
                  wareHouse: wareHouse,
                  allowWarehouseOverage: allowWarehouseOverage,
                  historySelection: historySelection,
                  then: then,
                  onEditWare: onEditWare,
                );
              });
            },
          );
        }
        if (onEditWare != null) {
          onEditWare();
        } else {
          _mainController.to(ScreenNames.waresEdit);
        }
        return;
      }
      then?.call(value == true);
    });
  }
}

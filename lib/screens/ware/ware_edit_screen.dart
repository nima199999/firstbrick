import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:khesht/controllers/main_controller.dart';
import 'package:khesht/controllers/ware_controller.dart';
import 'package:khesht/controllers/ware_house_controller.dart';
import 'package:khesht/models/category_color_model.dart';
import 'package:khesht/models/category_model.dart';
import 'package:khesht/models/ware_model.dart';
import 'package:khesht/ui/dialogs/ware_dialogs.dart';
import 'package:khesht/ui/widgets/money_input.dart';
import 'package:khesht/ui/widgets/normal_input.dart';
import 'package:khesht/ui/widgets/number_input.dart';
import 'package:khesht/utils/constants.dart';
import 'package:khesht/utils/dimensions.dart';
import 'package:khesht/utils/getx_id.dart';
import 'package:khesht/utils/responsive.dart';
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:khesht/utils/theme.dart';

class WareEditScreen extends StatefulWidget {
  const WareEditScreen({Key? key}) : super(key: key);

  @override
  _WareEditScreenState createState() => _WareEditScreenState();
}

class _WareEditScreenState extends State<WareEditScreen> {
  static const _newUnitOption = '__new_unit__';
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _unitController = TextEditingController();
  final _groupNameController = TextEditingController();
  final _factoryNameController = TextEditingController();
  final _factoryAddressController = TextEditingController();
  final _buyPriceController = TextEditingController();
  final _salePriceController = TextEditingController();
  final _widthController = TextEditingController();
  final _lengthController = TextEditingController();
  final _thicknessController = TextEditingController();
  final _unitWeightController = TextEditingController();
  final _numberPerPackController = TextEditingController();
  final _numberPerMeterController = TextEditingController();
  final _factoryDiscountController = TextEditingController();
  final _nameFocusNode = FocusNode();
  final _buyPriceFocusNode = FocusNode();
  final _unitWeightFocusNode = FocusNode();
  final MainController _mainController = Get.find();
  final WareController _wareController = Get.find();
  Ware ware = Ware();
  List<String> _knownUnits = [];
  String? _selectedUnit;
  bool _enteringNewUnit = false;
  bool _hidingWare = false;

  void _goToWareList() {
    // هنگام افزودن کالای جدید از مسیر انتخاب کالا در فاکتور، حالت انتخاب
    // باید حفظ شود تا کالای ذخیره‌شده در همان گروه قابل انتخاب باشد.
    if (!_wareController.selectMode) {
      _wareController.changeSelectMode(false);
    }
    _wareController.setEditSelectionMode(false);
    if (!_mainController.goBack()) {
      _mainController.to(ScreenNames.wares, rememberScreen: false);
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    ware = _wareController.selectedWare;
    _nameController.text = _wareController.selectedWare.name;
    _unitController.text = _wareController.selectedWare.unit;
    final editingCategory = _editingCategory;
    final editingFactory =
        editingCategory.factory ?? _wareController.selectedFactory;
    _groupNameController.text = editingCategory.name;
    _factoryNameController.text = editingFactory.name;
    _factoryAddressController.text = editingFactory.address ?? '';
    _buyPriceController.text = (_wareController.selectedWare.buyPrice ?? 0)
        .toFormattedString();
    _salePriceController.text = (_wareController.selectedWare.salePrice ?? 0)
        .toFormattedString();
    _widthController.text =
        _wareController.selectedWare.width?.toString() ?? "";
    _lengthController.text =
        _wareController.selectedWare.length?.toString() ?? "";
    _thicknessController.text =
        _wareController.selectedWare.thickness?.toString() ?? "";
    _unitWeightController.text =
        _wareController.selectedWare.unitWeight?.toString() ?? "";
    _numberPerPackController.text =
        _wareController.selectedWare.numberPerPack?.toString() ?? "";
    _numberPerMeterController.text =
        _wareController.selectedWare.numberPerMeter?.toString() ?? "";
    _factoryDiscountController.text =
        _wareController.selectedWare.factoryDiscount?.toString() ?? "";

    _nameController.addListener(() {
      ware.name = _nameController.text;
      if (mounted) setState(() {});
    });
    _groupNameController.addListener(() {
      if (mounted) setState(() {});
    });
    _factoryNameController.addListener(() {
      if (mounted) setState(() {});
    });
    _unitController.addListener(() {
      ware.unit = _unitController.text;
    });
    _buyPriceController.addListener(() {
      ware.buyPrice = _buyPriceController.text.toIntFromFormatted();
    });
    _salePriceController.addListener(() {
      ware.salePrice =
          int.tryParse(_salePriceController.text.replaceAll(',', '')) ?? 0;
    });
    _widthController.addListener(() {
      ware.width = double.tryParse(_widthController.text) ?? 0;
      if (mounted) setState(() {});
    });
    _lengthController.addListener(() {
      ware.length = double.tryParse(_lengthController.text) ?? 0;
      if (mounted) setState(() {});
    });
    _thicknessController.addListener(() {
      ware.thickness = double.tryParse(_thicknessController.text) ?? 0;
      if (mounted) setState(() {});
    });
    _unitWeightController.addListener(() {
      ware.unitWeight = double.tryParse(_unitWeightController.text) ?? 0;
      if (mounted) setState(() {});
    });
    _numberPerPackController.addListener(() {
      ware.numberPerPack = int.tryParse(_numberPerPackController.text) ?? 0;
      if (mounted) setState(() {});
    });
    _numberPerMeterController.addListener(() {
      ware.numberPerMeter =
          double.tryParse(_numberPerMeterController.text) ?? 0;
      if (mounted) setState(() {});
    });
    _factoryDiscountController.addListener(() {
      ware.factoryDiscount =
          double.tryParse(_factoryDiscountController.text) ?? 0;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _loadUnitsForForm();
        _buyPriceFocusNode.requestFocus();
      }
    });
  }

  Future<void> _loadUnitsForForm() async {
    await _wareController.loadWareUnits();
    if (!mounted) return;

    final units = <String>[..._wareController.wareUnits];
    final currentUnit = ware.unit.trim();
    if (currentUnit.isNotEmpty && !units.contains(currentUnit)) {
      units.insert(0, currentUnit);
    }

    if (currentUnit.isEmpty && units.isNotEmpty) {
      _unitController.text = units.first;
      ware.unit = units.first;
    }
    setState(() {
      _knownUnits = units;
      _selectedUnit = ware.unit.trim().isEmpty ? null : ware.unit.trim();
      _enteringNewUnit = false;
    });
  }

  Widget _buildUnitField() {
    if (_knownUnits.length <= 1 || _enteringNewUnit) {
      return AppNormalInput(
        controller: _unitController,
        label: AppStrings.unit,
        required: true,
        centerText: true,
        bold: true,
      );
    }

    return DropdownButtonFormField<String>(
      value: _selectedUnit,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: AppStrings.unit,
        labelStyle: AppTheme.labelMedium(context)
            .copyWith(fontWeight: FontWeight.w900),
        border: const OutlineInputBorder(),
      ),
      items: [
        ..._knownUnits.map(
          (unit) => DropdownMenuItem<String>(
            value: unit,
            child: Text(unit, overflow: TextOverflow.ellipsis),
          ),
        ),
        const DropdownMenuItem<String>(
          value: _newUnitOption,
          child: Text('افزودن واحد جدید'),
        ),
      ],
      validator: (value) => value == null || value == _newUnitOption
          ? '${AppStrings.unit} ${AppStrings.enterField}'
          : null,
      onChanged: (value) {
        if (value == null) return;
        if (value == _newUnitOption) {
          setState(() {
            _enteringNewUnit = true;
            _selectedUnit = null;
            _unitController.clear();
            ware.unit = '';
          });
          return;
        }
        setState(() {
          _selectedUnit = value;
          _unitController.text = value;
          ware.unit = value;
        });
      },
    );
  }

  void _saveWare() async {
    if (_formKey.currentState!.validate()) {
      final category = _editingCategory;
      final factory = _wareController.selectedFactory;
      factory.name = _factoryNameController.text.trim();
      factory.address = _factoryAddressController.text.trim().isEmpty
          ? null
          : _factoryAddressController.text.trim();
      category.name = _groupNameController.text.trim();
      category.factory = factory;
      final purchasePrice = _buyPriceController.text.toIntFromFormatted();
      ware.buyPrice = purchasePrice;

      //ذخیره در دیتابیس
      final saved = await _wareController.saveWare(ware);
      if (!saved) {
        Get.snackbar(
          'ذخیره کالا',
          _wareController.lastWareSaveError ?? 'ذخیره کالا انجام نشد.',
        );
        return;
      }

      try {
        await _wareController.updateWareBuyPrice(
          _wareController.selectedWare,
          purchasePrice,
        );
      } catch (error) {
        Get.snackbar('ذخیره قیمت خرید', 'قیمت خرید ذخیره نشد: $error');
        return;
      }

      await _wareController.saveFactory(factory);
      await _wareController.saveCategory(category);
      await Get.find<WareHouseController>().refreshAfterWareEdit();

      _clearForm();
      // بعد از ویرایش، همیشه به فهرست کالاها برگرد؛ history قبلی ممکن است
      // شامل صفحه شرکت‌ها باشد و مقصد اشتباه ایجاد کند.
      _goToWareList();
    }
  }

  Future<void> _hideWare() async {
    if (ware.uuid == null || _hidingWare) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('پنهان کردن کالا'),
        content: Text('کالای «${ware.name}» پنهان شود؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text(AppStrings.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              foregroundColor: Colors.white,
            ),
            child: const Text('پنهان کردن'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _hidingWare = true);
    final wareToHide = ware;
    _goToWareList();
    unawaited(_hideWareInBackground(wareToHide));
  }

  Future<void> _hideWareInBackground(Ware wareToHide) async {
    final hidden = await _wareController.hideWare(wareToHide);
    if (!hidden) {
      Get.snackbar('پنهان کردن کالا', 'پنهان کردن کالا انجام نشد.');
      return;
    }
    // پنهان‌سازی کالا باید همان لحظه از فهرست موجودی انبار هم بازخوانی شود.
    await Get.find<WareHouseController>().refreshAfterWareEdit();
  }

  String _fullWareName() {
    final category = _editingCategory;
    final factory = category.factory ?? _wareController.selectedFactory;
    final parts = [
      _factoryNameController.text.trim().isEmpty
          ? factory.name.trim()
          : _factoryNameController.text.trim(),
      _groupNameController.text.trim().isEmpty
          ? category.name.trim()
          : _groupNameController.text.trim(),
      _nameController.text.trim(),
    ].where((part) => part.isNotEmpty).toList();
    return parts.isEmpty ? 'کالای بدون نام' : parts.join(' ، ');
  }

  List<CategoryColor> _registeredColors() {
    return _editingCategory.colors
        .where(
          (categoryColor) =>
              categoryColor.syncStatus != SyncStatus.deleted &&
              categoryColor.color?.displayName.isNotEmpty == true,
        )
        .toList();
  }

  Future<void> _removeRegisteredColor(CategoryColor categoryColor) async {
    await _wareController.removeSelectedCategoryColor(
      categoryColor,
      category: _editingCategory,
    );
  }

  Category get _editingCategory {
    final selectedCategory = _wareController.selectedCategory;
    final wareCategory = ware.category;
    if (wareCategory == null || wareCategory.uuid == selectedCategory.uuid) {
      return selectedCategory;
    }
    return wareCategory;
  }

  Widget _buildWareIdentity() {
    final registeredColors = _registeredColors();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'ویرایش کالا',
          style: AppTheme.titleLarge(context)
              .copyWith(fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 3),
        Text(
          _fullWareName(),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.right,
          style: AppTheme.bodySmall(context).copyWith(
            fontSize: 11,
            color: const Color(0xFF173B4D),
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          'همه مشخصات کالا را از همین کارت تغییر دهید',
          style: AppTheme.bodySmall(context)
              .copyWith(color: Colors.black54, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 7),
        Text(
          registeredColors.isEmpty ? 'رنگ ثبت‌شده‌ای ندارد' : 'رنگ‌های ثبت‌شده',
          style: AppTheme.bodySmall(context)
              .copyWith(color: Colors.black54, fontWeight: FontWeight.w800),
        ),
        if (registeredColors.isNotEmpty) ...[
          const SizedBox(height: 3),
          Wrap(
            alignment: WrapAlignment.start,
            runAlignment: WrapAlignment.start,
            spacing: 7,
            runSpacing: 6,
            children: [
              ...registeredColors.map(
                (categoryColor) => InputChip(
                  label: Text(categoryColor.color!.displayName),
                  onDeleted: () => _removeRegisteredColor(categoryColor),
                  deleteIcon: const Icon(Icons.close_rounded, size: 16),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  visualDensity: VisualDensity.compact,
                ),
              ),
              IconButton.filledTonal(
                onPressed: () => WareDialogs.addColor(context),
                tooltip: 'افزودن رنگ',
                icon: const Icon(Icons.add_rounded, size: 20),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
        ],
      ],
    );
  }

  bool _isAdditionalSpecEmpty(TextEditingController controller) {
    final value = double.tryParse(controller.text.replaceAll(',', '').trim());
    return value == null || value == 0;
  }

  Widget _buildMissingSpecIndicators() {
    final missingSpecs = <String, TextEditingController>{
      AppStrings.width: _widthController,
      AppStrings.length: _lengthController,
      AppStrings.thickness: _thicknessController,
      AppStrings.unitWeight: _unitWeightController,
      AppStrings.numberPerMeter: _numberPerMeterController,
      AppStrings.numberPerPack: _numberPerPackController,
    }..removeWhere((_, controller) => !_isAdditionalSpecEmpty(controller));

    if (missingSpecs.isEmpty) return const SizedBox.shrink();

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: missingSpecs.keys
          .map(
            (label) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Tooltip(
                message: '$label وارد نشده است',
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF2A93B),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),
          )
          .toList(),
    );
  }

  void _clearForm() {
    _nameController.clear();
    _unitController.clear();
    _groupNameController.clear();
    _factoryNameController.clear();
    _factoryAddressController.clear();
    _buyPriceController.clear();
    _salePriceController.clear();
    _widthController.clear();
    _lengthController.clear();
    _thicknessController.clear();
    _unitWeightController.clear();
    _numberPerPackController.clear();
    _numberPerMeterController.clear();
    _factoryDiscountController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isTablet = AppResponsive.isTablet(context);
        final formHeight = isTablet
            ? (constraints.maxHeight < 470.0 ? constraints.maxHeight : 470.0)
            : constraints.maxHeight * 0.94;
        return Center(
          child: SizedBox(
            width: isTablet
                ? (constraints.maxWidth < 430 ? constraints.maxWidth : 430)
                : constraints.maxWidth * 0.94,
            height: formHeight,
            child: Material(
              color: Colors.white,
              elevation: 9,
              shadowColor: const Color(0x55000000),
              borderRadius: BorderRadius.circular(28),
              clipBehavior: Clip.antiAlias,
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: const Color(0xFF263238),
                    width: 1.5,
                  ),
                  borderRadius: BorderRadius.circular(28),
                ),
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 10),
                child: Form(
                  key: _formKey,
                  child: ListView(
                    children: [
                      Stack(
                        children: [
                          Padding(
                            padding: EdgeInsets.only(
                              left: ware.uuid != null ? 38 : 0,
                            ),
                            child: GetBuilder<WareController>(
                              id: AppGetxId.colorList,
                              builder: (_) => _buildWareIdentity(),
                            ),
                          ),
                          if (ware.uuid != null)
                            Positioned(
                              left: 0,
                              top: 0,
                              child: IconButton(
                                onPressed: _hidingWare ? null : _hideWare,
                                tooltip: 'پنهان کردن کالا',
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(
                                  minWidth: 32,
                                  minHeight: 32,
                                ),
                                visualDensity: VisualDensity.compact,
                                color: Colors.red,
                                icon: const Icon(
                                  Icons.visibility_off_outlined,
                                  size: 22,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppDimensions.medium),
                      Text(
                        'اطلاعات اصلی',
                        style: AppTheme.titleMedium(context)
                            .copyWith(fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: AppDimensions.small),
                      AppNormalInput(
                        controller: _nameController,
                        focusNode: _nameFocusNode,
                        label: AppStrings.wareName,
                        required: true,
                        centerText: true,
                        bold: true,
                      ),
                      const SizedBox(height: AppDimensions.small),
                      _buildUnitField(),

                      const SizedBox(height: AppDimensions.medium),
                      AppMoneyInput(
                        controller: _salePriceController,
                        label: 'قیمت فروش',
                        centerText: true,
                        bold: true,
                      ),
                      const SizedBox(height: AppDimensions.small),
                      AppMoneyInput(
                        controller: _buyPriceController,
                        focusNode: _buyPriceFocusNode,
                        label: 'قیمت خرید',
                        centerText: true,
                        bold: true,
                      ),
                      if (_wareController.warehouseEditStockQty != null) ...[
                        const SizedBox(height: AppDimensions.small),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEAF6F4),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFF9CCFC8)),
                          ),
                          child: Text(
                            'تعداد موجودی انبار: ${_wareController.warehouseEditStockQty!.toFormattedString()}',
                            textAlign: TextAlign.center,
                            style: AppTheme.titleMedium(context).copyWith(
                              color: const Color(0xFF176B62),
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: AppDimensions.large),
                      AppNumberInput(
                        controller: _factoryDiscountController,
                        label: 'تخفیف کارخانه (درصد)',
                        centerText: true,
                        bold: true,
                      ),
                      const SizedBox(height: AppDimensions.medium),
                      Container(
                        padding: const EdgeInsets.all(AppDimensions.medium),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF7FBFD),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: const Color(0xFFB8CCD5),
                            width: 1.2,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x16000000),
                              blurRadius: 7,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Theme(
                          data: Theme.of(context)
                              .copyWith(dividerColor: Colors.transparent),
                          child: ExpansionTile(
                            initiallyExpanded: false,
                            tilePadding: EdgeInsets.zero,
                            childrenPadding: EdgeInsets.zero,
                            title: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'مشخصات تکمیلی',
                                  style: AppTheme.titleMedium(context)
                                      .copyWith(fontWeight: FontWeight.w900),
                                ),
                                const SizedBox(width: 8),
                                _buildMissingSpecIndicators(),
                              ],
                            ),
                            children: [
                              const SizedBox(height: AppDimensions.small),
                              Text(
                                'مشخصات گروه و شرکت',
                                style: AppTheme.titleSmall(context)
                                    .copyWith(fontWeight: FontWeight.w900),
                              ),
                              const SizedBox(height: AppDimensions.small),
                              AppNormalInput(
                                controller: _groupNameController,
                                label: 'نام گروه',
                                required: true,
                                centerText: true,
                                bold: true,
                              ),
                              const SizedBox(height: AppDimensions.small),
                              AppNormalInput(
                                controller: _factoryNameController,
                                label: 'نام شرکت',
                                required: true,
                                centerText: true,
                                bold: true,
                              ),
                              const SizedBox(height: AppDimensions.small),
                              TextFormField(
                                controller: _factoryAddressController,
                                textAlign: TextAlign.right,
                                minLines: 2,
                                maxLines: 3,
                                decoration: const InputDecoration(
                                  labelText: 'آدرس شرکت',
                                  border: OutlineInputBorder(),
                                ),
                              ),
                              const SizedBox(height: AppDimensions.medium),
                              Row(
                                children: [
                                  Expanded(
                                    flex: 3,
                                    child: AppNumberInput(
                                      controller: _widthController,
                                      label: AppStrings.width,
                                      counter: AppStrings.centimeter,
                                      decimalDigits: 2,
                                      centerText: true,
                                      bold: true,
                                    ),
                                  ),
                                  const Expanded(
                                    child: SizedBox(
                                      height: AppDimensions.verySmall,
                                    ),
                                  ),
                                  Expanded(
                                    flex: 3,
                                    child: AppNumberInput(
                                      controller: _lengthController,
                                      label: AppStrings.length,
                                      decimalDigits: 2,
                                      centerText: true,
                                      bold: true,
                                    ),
                                  ),
                                  const Expanded(
                                    child: SizedBox(
                                      height: AppDimensions.verySmall,
                                    ),
                                  ),
                                  Expanded(
                                    flex: 3,
                                    child: AppNumberInput(
                                      controller: _thicknessController,
                                      label: AppStrings.thickness,
                                      decimalDigits: 2,
                                      centerText: true,
                                      bold: true,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppDimensions.medium),
                              Row(
                                children: [
                                  Expanded(
                                    flex: 3,
                                    child: AppNumberInput(
                                      controller: _unitWeightController,
                                      label: AppStrings.unitWeight,
                                      counter: AppStrings.kg,
                                      centerText: true,
                                      bold: true,
                                      focusNode: _unitWeightFocusNode,
                                    ),
                                  ),
                                  const Expanded(
                                    child: SizedBox(
                                      height: AppDimensions.verySmall,
                                    ),
                                  ),
                                  Expanded(
                                    flex: 3,
                                    child: AppNumberInput(
                                      controller: _numberPerMeterController,
                                      label: AppStrings.numberPerMeter,
                                      counter: ware.unit,
                                      centerText: true,
                                      bold: true,
                                    ),
                                  ),
                                  const Expanded(
                                    child: SizedBox(
                                      height: AppDimensions.verySmall,
                                    ),
                                  ),
                                  Expanded(
                                    flex: 3,
                                    child: AppNumberInput(
                                      controller: _numberPerPackController,
                                      label: AppStrings.numberPerPack,
                                      counter: ware.unit,
                                      centerText: true,
                                      bold: true,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: AppDimensions.medium),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton.icon(
                          onPressed: _saveWare,
                          icon: const Icon(Icons.save_rounded),
                          label: const Text(AppStrings.save),
                          style: ElevatedButton.styleFrom(
                            elevation: 3,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _unitController.dispose();
    _groupNameController.dispose();
    _factoryNameController.dispose();
    _factoryAddressController.dispose();
    _buyPriceController.dispose();
    _salePriceController.dispose();
    _widthController.dispose();
    _lengthController.dispose();
    _thicknessController.dispose();
    _unitWeightController.dispose();
    _numberPerPackController.dispose();
    _numberPerMeterController.dispose();
    _factoryDiscountController.dispose();
    _nameFocusNode.dispose();
    _buyPriceFocusNode.dispose();
    _unitWeightFocusNode.dispose();
    super.dispose();
  }
}

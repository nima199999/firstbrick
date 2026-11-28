import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:khesht/controllers/invoice_controller.dart';
import 'package:khesht/controllers/main_controller.dart';
import 'package:khesht/controllers/person_controller.dart';
import 'package:khesht/controllers/ware_controller.dart';
import 'package:khesht/models/category_color_model.dart';
import 'package:khesht/models/color_model.dart' as m;
import 'package:khesht/models/color_model.dart' as model;
import 'package:khesht/models/stock_model.dart';
import 'package:khesht/models/ware_model.dart';
import 'package:khesht/ui/dialogs/ware_dialogs.dart';
import 'package:khesht/ui/dialogs/ware_house_dialogs.dart';
import 'package:khesht/ui/items/amount_item.dart';
import 'package:khesht/utils/colors.dart';
import 'package:khesht/utils/constants.dart';
import 'package:khesht/utils/jalali_date.dart';
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/theme.dart';
import 'package:khesht/utils/dimensions.dart';
import 'package:khesht/utils/build_mode.dart';
import 'package:khesht/repositories/marketer_repository.dart';

class WareListItem extends StatefulWidget {
  Ware ware;
  bool showCategory;
  Stock? stock;
  double? buyHistoryQty;
  m.Color? singleColor;
  String? buyHistoryDate;
  final bool reorderable;

  WareListItem({
    required this.ware,
    this.showCategory = false,
    this.stock,
    this.buyHistoryQty,
    this.buyHistoryDate,
    this.singleColor,
    this.reorderable = false,
    Key? key,
  }) : super(key: key);

  @override
  State<WareListItem> createState() => _WareListItemState();
}

class _WareListItemState extends State<WareListItem> {
  final WareController _wareController = Get.find();
  final InvoiceController _invoiceController = Get.find();
  final MainController _mainController = Get.find();
  Timer? _cardTapTimer;
  double _horizontalDragDistance = 0;

  Future<bool> _saveCardEdit(String value) async {
    if (isMarketerBuild && !Get.find<MarketerRepository>().isActive)
      return false;
    if (value.trim().isEmpty) return false;
    _wareController.selectWare(widget.ware);
    final saved = await _wareController.saveWare(widget.ware);
    if (!saved && mounted) {
      Get.snackbar(
        'ویرایش کالا',
        _wareController.lastWareSaveError ?? 'ذخیره تغییرات انجام نشد.',
      );
    }
    if (mounted) setState(() {});
    return saved;
  }

  String _normalizeDigits(String value) {
    const persian = '۰۱۲۳۴۵۶۷۸۹';
    const arabic = '٠١٢٣٤٥٦٧٨٩';
    final result = StringBuffer();
    for (final rune in value.runes) {
      final char = String.fromCharCode(rune);
      final persianIndex = persian.indexOf(char);
      final arabicIndex = arabic.indexOf(char);
      if (persianIndex >= 0) {
        result.write(persianIndex);
      } else if (arabicIndex >= 0) {
        result.write(arabicIndex);
      } else if (char != ',' && char != '٬') {
        result.write(char == '٫' ? '.' : char);
      }
    }
    return result.toString();
  }

  void _beginCardEdit() {
    _cardTapTimer?.cancel();
  }

  void _scheduleCardTap({
    required double? maxQty,
    required CategoryColor? singleColor,
  }) {
    _cardTapTimer?.cancel();
    _cardTapTimer = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;

      if (_wareController.warehouseInventorySelectionMode) {
        WareHouseDialogs.addInventoryForWare(context, widget.ware).then((added) {
          if (!mounted || !added) return;
          _wareController.changeSelectMode(false);
          _wareController.changeWarehouseInventorySelectionMode(false);
          _mainController.to(
            ScreenNames.wareHouse,
            forgetList: [
              ScreenNames.factories,
              ScreenNames.categories,
              ScreenNames.wares,
              ScreenNames.waresSearch,
              ScreenNames.waresEdit,
            ],
          );
        });
        return;
      }

      _invoiceController.selectWare(_wareController.selectWare(widget.ware));
      WareDialogs.selectWareForInvoice(
        context,
        maxQty: maxQty,
        wareHouse: isMarketerBuild ? null : widget.stock?.wareHouse,
        singleColor: singleColor,
        then: (saved) {
          // بستن فرم بدون ثبت کالا نباید مثل افزودن کالا، مسیر را تغییر دهد
          // یا روی فاکتور پردازشی انجام دهد.
          if (!saved) return;
          _wareController.changeSelectMode(false);
          _mainController.to(
            ScreenNames.invoice,
            forgetList: [
              ScreenNames.factories,
              ScreenNames.categories,
              ScreenNames.wares,
              ScreenNames.waresSearch,
              ScreenNames.wareStored,
              ScreenNames.buyHistory,
              ScreenNames.waresEdit,
            ],
          );
        },
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    double? maxQty = isMarketerBuild ? null : widget.stock?.qty;
    CategoryColor? singleColor = widget.singleColor != null
        ? CategoryColor(color: widget.singleColor!)
        : null;

    return GetBuilder<InvoiceController>(
      id: widget.ware.uuid,
      builder: (cont) {
        //رنگ های انتخاب شده در فاکتور
        Map<model.Color, double> selectedColors = cont.checkQty(widget.ware);
        if (singleColor != null) {
          selectedColors.removeWhere(
            (key, value) => key.uuid != widget.singleColor?.uuid,
          );
        }
        final showNumberPerMeter = (widget.ware.numberPerMeter ?? 0) != 0;
        final showNumberPerPack = (widget.ware.numberPerPack ?? 0) != 0;
        final showBuyPrice =
            !isMarketerBuild && (widget.ware.buyPrice ?? 0) != 0;
        final showSalePrice = (widget.ware.salePrice ?? 0) != 0;
        final showWareMetrics =
            showNumberPerMeter ||
            showNumberPerPack ||
            showBuyPrice ||
            showSalePrice;
        final categoryName = widget.ware.category?.name.trim() ?? '';
        final companyName = widget.ware.category?.factory?.name.trim() ?? '';
        final displayName = widget.showCategory && categoryName.isNotEmpty
            ? '$categoryName ${widget.ware.nameWithColor(widget.singleColor)}'
            : widget.ware.nameWithColor(widget.singleColor);

        return GestureDetector(
          onHorizontalDragStart: isMarketerBuild
              ? null
              : (_) => _horizontalDragDistance = 0,
          onHorizontalDragUpdate: isMarketerBuild
              ? null
              : (details) {
                  _horizontalDragDistance += details.delta.dx;
                },
          onHorizontalDragEnd: isMarketerBuild
              ? null
              : (_) {
                  if (_horizontalDragDistance > 60) {
                    _wareController.selectWare(widget.ware);
                    _mainController.to(ScreenNames.waresEdit);
                  }
                  _horizontalDragDistance = 0;
                },
          child: GestureDetector(
            onLongPress: widget.reorderable || isMarketerBuild
                ? null
                : () {
                    _wareController.selectWare(widget.ware);
                    _mainController.to(ScreenNames.waresEdit);
                  },
            onTap: _wareController.editSelectionMode.value
                ? () {
                    _wareController.selectWare(widget.ware);
                    _wareController.setEditSelectionMode(false);
                    _mainController.to(ScreenNames.waresEdit);
                  }
                : _wareController.selectMode
                ? () => _scheduleCardTap(
                    maxQty: maxQty,
                    singleColor: singleColor,
                  )
                : null,
            child: Container(
              decoration: BoxDecoration(
                color: selectedColors.isNotEmpty
                    ? const Color(0xFFFFEAD9)
                    : const Color(0xFFFFF5E5),
                borderRadius: BorderRadius.circular(14),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x22000000),
                    blurRadius: 5,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              margin: const EdgeInsets.symmetric(
                vertical: AppDimensions.medium,
                horizontal: AppDimensions.large,
              ),
              padding: const EdgeInsets.symmetric(
                vertical: AppDimensions.medium,
                horizontal: AppDimensions.small,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Center(
                          child: _InlineCardEditor(
                            editable: false,
                            label: AppStrings.wareName,
                            initialValue: widget.ware.name,
                            width: 180,
                            onEditStart: _beginCardEdit,
                            onSave: (value) async {
                              if (value.trim().isEmpty) return false;
                              widget.ware.name = value.trim();
                              return _saveCardEdit(value);
                            },
                            display: SizedBox(
                              width: double.infinity,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Text(
                                    displayName,
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTheme.titleMedium(context),
                                  ),
                                  if (widget.showCategory &&
                                      companyName.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 2),
                                      child: Text(
                                        companyName,
                                        textAlign: TextAlign.center,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTheme.bodySmall(context)
                                            .copyWith(
                                          color: const Color(0xFF64748B),
                                          fontSize: 10,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (widget.buyHistoryDate != null)
                        InkWell(
                          onTap: () {
                            _invoiceController.selectWare(
                              _wareController.selectWare(widget.ware),
                            );
                            _invoiceController.changeQty(
                              widget.buyHistoryQty.toString(),
                              widget.ware.salePrice?.toString() ?? '',
                              color: singleColor?.color,
                              unit: widget.ware.unit,
                            );
                          },
                          child: Container(
                            padding: EdgeInsets.all(AppDimensions.small),
                            decoration: AppTheme.itemDecoration.copyWith(
                              color: AppColors.primaryColor.withOpacity(
                                selectedColors.isNotEmpty ? 0 : 0.5,
                              ),
                            ),
                            child: Row(
                              children: [
                                Column(
                                  children: [
                                    Text(
                                      widget.buyHistoryQty!.toFormattedString(),
                                      style: AppTheme.link(context).copyWith(
                                        fontSize: AppDimensions.medium,
                                      ),
                                    ),
                                    SizedBox(height: AppDimensions.verySmall),
                                    Text(widget.buyHistoryDate!),
                                  ],
                                ),
                                Icon(
                                  Icons.history,
                                  color: AppColors.textPrimary,
                                  size: AppDimensions.medium,
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                  if (widget.stock != null)
                    Center(child: _stock()),
                  const SizedBox(height: AppDimensions.medium),
                  //ردیف اول دیتا
                  if (showWareMetrics)
                    Row(
                      children: [
                        //تعداد در هر متر
                        if (showNumberPerMeter)
                          Expanded(
                            child: Center(
                              child: _InlineCardEditor(
                                editable: false,
                                label: AppStrings.numberPerMeter,
                                initialValue:
                                    '${widget.ware.numberPerMeter ?? 0}',
                                width: 82,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                onEditStart: _beginCardEdit,
                                onSave: (value) async {
                                  final parsed = double.tryParse(
                                    _normalizeDigits(value),
                                  );
                                  if (parsed == null) return false;
                                  widget.ware.numberPerMeter = parsed;
                                  return _saveCardEdit(value);
                                },
                                display: AmountItem(
                                  title: AppStrings.numberPerMeter,
                                  amount: (widget.ware.numberPerMeter ?? 0)
                                      .toDouble(),
                                ),
                              ),
                            ),
                          ),

                        //تعداد در بسته
                        if (showNumberPerPack)
                          Expanded(
                            child: Center(
                              child: _InlineCardEditor(
                                editable: false,
                                label: AppStrings.numberPerPack,
                                initialValue:
                                    '${widget.ware.numberPerPack ?? 0}',
                                width: 82,
                                keyboardType: TextInputType.number,
                                onEditStart: _beginCardEdit,
                                onSave: (value) async {
                                  final parsed = int.tryParse(
                                    _normalizeDigits(value),
                                  );
                                  if (parsed == null) return false;
                                  widget.ware.numberPerPack = parsed;
                                  return _saveCardEdit(value);
                                },
                                display: AmountItem(
                                  title: AppStrings.numberPerPack,
                                  amount: (widget.ware.numberPerPack ?? 0)
                                      .toDouble(),
                                ),
                              ),
                            ),
                          ),

                        //قیمت خرید
                        if (showBuyPrice)
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppDimensions.small,
                              ),
                              child: Center(
                                child: _InlineCardEditor(
                                  editable: false,
                                  label: AppStrings.buyPrice,
                                  initialValue: '${widget.ware.buyPrice ?? 0}',
                                  width: 82,
                                  keyboardType: TextInputType.number,
                                  onEditStart: _beginCardEdit,
                                  onSave: (value) async {
                                    final parsed = int.tryParse(
                                      _normalizeDigits(value),
                                    );
                                    if (parsed == null) return false;
                                    widget.ware.buyPrice = parsed;
                                    return _saveCardEdit(value);
                                  },
                                  display: AmountItem(
                                    title: AppStrings.buyPrice,
                                    amount: (widget.ware.buyPrice ?? 0)
                                        .toDouble(),
                                  ),
                                ),
                              ),
                            ),
                          ),

                        //قیمت فروش
                        if (showSalePrice)
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppDimensions.small,
                              ),
                              child: Center(
                                child: _InlineCardEditor(
                                  editOnTap: false,
                                  label: AppStrings.salePrice,
                                  initialValue: '${widget.ware.salePrice ?? 0}',
                                  width: 82,
                                  keyboardType: TextInputType.number,
                                  onEditStart: _beginCardEdit,
                                  onSave: (value) async {
                                    final parsed = int.tryParse(
                                      _normalizeDigits(value),
                                    );
                                    if (parsed == null || parsed < 0)
                                      return false;
                                    final previousPrice = widget.ware.salePrice;
                                    widget.ware.salePrice = parsed;
                                    final saved = await _saveCardEdit(value);
                                    if (!saved)
                                      widget.ware.salePrice = previousPrice;
                                    return saved;
                                  },
                                  display: Column(
                                    children: [
                                      AmountItem(
                                        title: AppStrings.salePrice,
                                        amount: (widget.ware.salePrice ?? 0)
                                            .toDouble(),
                                      ),
                                      if (isMarketerBuild)
                                        const Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(Icons.edit_outlined, size: 14),
                                            SizedBox(width: 4),
                                            Text(
                                              'ویرایش قیمت',
                                              style: TextStyle(fontSize: 11),
                                            ),
                                          ],
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  if (isMarketerBuild)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(
                        widget.ware.salePriceUpdatedAt != null
                            ? 'به‌روزرسانی قیمت: ${AppDate.shortDate(widget.ware.salePriceUpdatedAt!.toLocal())}'
                            : widget.ware.updatedAt != null
                            ? 'آخرین ویرایش کالا: ${AppDate.shortDate(widget.ware.updatedAt!.toLocal())}'
                            : 'تاریخ به‌روزرسانی قیمت ثبت نشده',
                        style: AppTheme.bodySmall(context)
                            .copyWith(color: Colors.grey.shade500),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _cardTapTimer?.cancel();
    super.dispose();
  }

  _stock() {
    return Container(
      width: 82,
      alignment: Alignment.center,
      padding: EdgeInsets.symmetric(
        vertical: AppDimensions.verySmall,
        horizontal: AppDimensions.medium,
      ),
      child: Column(
        children: [
          Text(
            widget.stock!.qty.toFormattedString(),
            style: AppTheme.titleMedium(context).copyWith(
              color: Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _InlineCardEditor extends StatefulWidget {
  const _InlineCardEditor({
    this.editable = true,
    this.editOnTap = false,
    required this.label,
    required this.initialValue,
    required this.display,
    required this.onSave,
    required this.onEditStart,
    this.width,
    this.keyboardType = TextInputType.text,
  });

  final bool editable;
  final bool editOnTap;
  final String label;
  final String initialValue;
  final Widget display;
  final double? width;
  final TextInputType keyboardType;
  final Future<bool> Function(String value) onSave;
  final VoidCallback onEditStart;

  @override
  State<_InlineCardEditor> createState() => _InlineCardEditorState();
}

class _InlineCardEditorState extends State<_InlineCardEditor> {
  final TextEditingController _textController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _editing = false;
  bool _saving = false;

  void _startEditing() {
    widget.onEditStart();
    _textController.text = widget.initialValue;
    setState(() => _editing = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    final saved = await widget.onSave(_textController.text);
    if (!mounted) return;
    if (saved) {
      _focusNode.unfocus();
      setState(() {
        _editing = false;
        _saving = false;
      });
    } else {
      setState(() => _saving = false);
    }
  }

  void _cancel() {
    _focusNode.unfocus();
    setState(() => _editing = false);
  }

  @override
  Widget build(BuildContext context) {
    if (!_editing) {
      return widget.display;
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final editorWidth = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : (widget.width ?? 180);
        return SizedBox(
          width: editorWidth,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _textController,
                focusNode: _focusNode,
                autofocus: true,
                textAlign: TextAlign.center,
                keyboardType: widget.keyboardType,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _save(),
                decoration: InputDecoration(
                  hintText: widget.label,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 6,
                    horizontal: 3,
                  ),
                  border: const UnderlineInputBorder(),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    constraints: const BoxConstraints.tightFor(
                      width: 26,
                      height: 26,
                    ),
                    padding: EdgeInsets.zero,
                    tooltip: AppStrings.save,
                    onPressed: _saving ? null : _save,
                    icon: const Icon(
                      Icons.save_outlined,
                      color: AppColors.primaryColor,
                      size: 19,
                    ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    constraints: const BoxConstraints.tightFor(
                      width: 26,
                      height: 26,
                    ),
                    padding: EdgeInsets.zero,
                    tooltip: AppStrings.cancel,
                    onPressed: _saving ? null : _cancel,
                    icon: const Icon(
                      Icons.cancel,
                      color: Colors.grey,
                      size: 19,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _textController.dispose();
    _focusNode.dispose();
    super.dispose();
  }
}

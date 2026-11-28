import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/invoice_controller.dart';
import 'package:khesht/controllers/main_controller.dart';
import 'package:khesht/controllers/person_controller.dart';
import 'package:khesht/controllers/ware_controller.dart';
import 'package:khesht/models/category_color_model.dart';
import 'package:khesht/models/invoice_detail_model.dart';
import 'package:khesht/models/invoice_model.dart';
import 'package:khesht/models/ware_model.dart';
import 'package:khesht/ui/dialogs/ware_dialogs.dart';
import 'package:khesht/utils/constants.dart';
import 'package:khesht/utils/dimensions.dart';
import 'package:khesht/utils/jalali_date.dart';
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:khesht/utils/theme.dart';

class BuyHistoryListScreen extends StatefulWidget {
  const BuyHistoryListScreen({Key? key}) : super(key: key);

  @override
  State<BuyHistoryListScreen> createState() => _BuyHistoryListScreenState();
}

class _BuyHistoryListScreenState extends State<BuyHistoryListScreen> {
  final _invoiceController = Get.find<InvoiceController>();
  final _mainController = Get.find<MainController>();
  final _personController = Get.find<PersonController>();
  final _wareController = Get.find<WareController>();

  List<_PurchaseHistoryEntry> _latestHistory() {
    final invoices = _invoiceController.selectedCustomer.invoices.toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    final result = <_PurchaseHistoryEntry>[];
    final seenWareColors = <String>{};

    for (final invoice in invoices) {
      if (invoice.isTemp || invoice.syncStatus == SyncStatus.deleted) continue;
      for (final detail in invoice.details) {
        if (detail.ware == null || detail.qty <= 0) {
          continue;
        }
        final colorUuid = detail.colorUuid ?? detail.color?.uuid ?? '';
        if (!seenWareColors.add('${detail.wareUuid}|$colorUuid')) continue;
        result.add(_PurchaseHistoryEntry(invoice: invoice, detail: detail));
      }
    }
    return result;
  }

  void _openCatalog() {
    _wareController.changeSelectMode(true);
    _mainController.to(ScreenNames.factories);
  }

  Future<void> _openMiscellaneousWareForm() async {
    final result =
        await showDialog<
          ({String name, String unit, double qty, int price, int buyPrice})
        >(context: context, builder: (_) => const _MiscellaneousWareDialog());
    if (!mounted || result == null) return;

    Ware? ware;
    try {
      ware = await _wareController.createMiscellaneousWare(
        result.name,
        unit: result.unit,
        salePrice: result.price,
        buyPrice: result.buyPrice,
      );
    } catch (error) {
      debugPrint('miscellaneous ware save failed: $error');
      if (mounted) {
        Get.snackbar('کالای متفرقه', 'ذخیره کالا انجام نشد. دوباره تلاش کنید.');
      }
      return;
    }
    if (!mounted) return;
    if (ware == null) {
      Get.snackbar('کالای متفرقه', 'ذخیره کالای متفرقه انجام نشد.');
      return;
    }

    _invoiceController.addMiscellaneousWareToInvoice(
      ware,
      qty: result.qty,
      price: result.price,
      buyPrice: result.buyPrice,
    );
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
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
  }

  Widget _miscellaneousWareCard() {
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: AppDimensions.large,
        vertical: AppDimensions.small,
      ),
      child: ListTile(
        minVerticalPadding: AppDimensions.medium,
        leading: const CircleAvatar(
          backgroundColor: Color(0xFFFFF3DE),
          child: Icon(Icons.playlist_add_outlined, color: Color(0xFFB26A13)),
        ),
        title: Text('کالاهای متفرقه', style: AppTheme.titleMedium(context)),
        subtitle: const Text(
          'افزودن کالایی که در شرکت‌ها ثبت نشده است به فاکتور',
        ),
        trailing: const Icon(Icons.chevron_left),
        onTap: _openMiscellaneousWareForm,
      ),
    );
  }

  void _selectHistoryItem(_PurchaseHistoryEntry entry) {
    final detail = entry.detail;
    final ware = detail.ware!;
    final selectedWare = _wareController.selectWare(ware);
    _invoiceController.selectWare(selectedWare);

    WareDialogs.selectWareForInvoice(
      context,
      initialPrice: detail.price,
      previousQty: detail.qty,
      previousDate: AppDate.shortDate(entry.invoice.date),
      singleColor: detail.color == null
          ? null
          : CategoryColor(color: detail.color!),
      historySelection: true,
      then: (saved) {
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
  }

  @override
  void initState() {
    super.initState();
    _personController.loadWaresHistory();
    _personController.buyHistoryIsChecked(true);
  }

  @override
  Widget build(BuildContext context) {
    final history = _latestHistory();
    return ListView(
      padding: const EdgeInsets.only(bottom: AppDimensions.bottomList),
      children: [
        Card(
          margin: const EdgeInsets.symmetric(
            vertical: AppDimensions.medium,
            horizontal: AppDimensions.large,
          ),
          child: Column(
            children: [
              ListTile(
                minVerticalPadding: AppDimensions.medium,
                leading: const CircleAvatar(
                  child: Icon(Icons.inventory_2_outlined),
                ),
                title: Text(
                  'کارخانجات تولیدی',
                  style: AppTheme.titleMedium(context),
                ),
                subtitle: const Text('انتخاب کالا از فهرست کارخانجات'),
                trailing: const Icon(Icons.chevron_left),
                onTap: _openCatalog,
              ),
            ],
          ),
        ),
        Card(
          margin: const EdgeInsets.symmetric(
            horizontal: AppDimensions.large,
            vertical: AppDimensions.small,
          ),
          child: ListTile(
            minVerticalPadding: AppDimensions.medium,
            leading: const CircleAvatar(child: Icon(Icons.warehouse_outlined)),
            title: Text(
              AppStrings.wareHouseWares,
              style: AppTheme.titleMedium(context),
            ),
            subtitle: const Text('انتخاب کالا از موجودی انبار'),
            trailing: const Icon(Icons.chevron_left),
            onTap: () => _mainController.to(ScreenNames.wareStored),
          ),
        ),
        _miscellaneousWareCard(),
        if (history.isEmpty)
          Padding(
            padding: const EdgeInsets.all(AppDimensions.large),
            child: Center(
              child: Text(
                'برای این مشتری سابقه خریدی ثبت نشده است.',
                style: AppTheme.bodySmall(context),
              ),
            ),
          )
        else ...[
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.large,
              vertical: AppDimensions.small,
            ),
            child: Text(
              '${AppStrings.buyHistory} (${history.length})',
              style: AppTheme.titleSmall(context),
            ),
          ),
          ...history.map(
            (entry) => Card(
              margin: const EdgeInsets.symmetric(
                vertical: AppDimensions.small,
                horizontal: AppDimensions.large,
              ),
              child: ListTile(
                title: Text(
                  entry.detail.ware!.fullNameWithColor(entry.detail.color),
                  style: AppTheme.titleSmall(context),
                ),
                onTap: () => _selectHistoryItem(entry),
              ),
            ),
          ),
        ],
      ],
    );
  }

  static double? _parseMiscNumber(String value) {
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

  static int? _parseMiscInt(String value) {
    final number = _parseMiscNumber(value);
    if (number == null || number != number.roundToDouble()) return null;
    return number.toInt();
  }
}

class _MiscellaneousWareDialog extends StatefulWidget {
  const _MiscellaneousWareDialog();

  @override
  State<_MiscellaneousWareDialog> createState() =>
      _MiscellaneousWareDialogState();
}

class _MiscellaneousWareDialogState extends State<_MiscellaneousWareDialog> {
  final _nameController = TextEditingController();
  final _unitController = TextEditingController(text: 'عدد');
  final _nameFocusNode = FocusNode();
  final _qtyController = TextEditingController();
  final _priceController = TextEditingController();
  final _buyPriceController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _closed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _nameFocusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _unitController.dispose();
    _nameFocusNode.dispose();
    _qtyController.dispose();
    _priceController.dispose();
    _buyPriceController.dispose();
    super.dispose();
  }

  void _cancel() {
    if (_closed) return;
    _closed = true;
    Navigator.of(context).pop();
  }

  void _submit() {
    if (_closed || !_formKey.currentState!.validate()) return;
    final salePrice = _BuyHistoryListScreenState._parseMiscInt(
      _priceController.text,
    );
    if (salePrice == null || salePrice <= 0) return;

    var buyPrice = _BuyHistoryListScreenState._parseMiscInt(
      _buyPriceController.text,
    );
    if (_buyPriceController.text.trim().isEmpty) {
      buyPrice = (salePrice * 0.8).round();
      _buyPriceController.text = buyPrice.toString();
    }
    if (buyPrice == null || buyPrice < 0) return;

    _closed = true;
    Navigator.of(context).pop((
      name: _nameController.text.trim(),
      unit: _unitController.text.trim(),
      qty: _BuyHistoryListScreenState._parseMiscNumber(_qtyController.text)!,
      price: salePrice,
      buyPrice: buyPrice,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(
        'افزودن کالای متفرقه به فاکتور',
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        softWrap: true,
      ),
      content: Directionality(
        textDirection: TextDirection.rtl,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _nameController,
                  focusNode: _nameFocusNode,
                  autofocus: true,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(labelText: 'نام کالا'),
                  validator: (value) => value?.trim().isEmpty == true
                      ? 'نام کالا را وارد کنید.'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _unitController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(labelText: 'واحد کالا'),
                  validator: (value) => value?.trim().isEmpty == true
                      ? 'واحد کالا را وارد کنید.'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _qtyController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(labelText: 'تعداد کالا'),
                  validator: (value) {
                    final qty = _BuyHistoryListScreenState._parseMiscNumber(
                      value ?? '',
                    );
                    return qty == null || qty <= 0
                        ? 'تعداد معتبر وارد کنید.'
                        : null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _priceController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'قیمت فروش *'),
                  validator: (value) {
                    final price = _BuyHistoryListScreenState._parseMiscInt(
                      value ?? '',
                    );
                    return price == null || price <= 0
                        ? 'قیمت فروش الزامی است.'
                        : null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _buyPriceController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'قیمت خرید (اختیاری)',
                    helperText:
                        'اگر خالی باشد، ۲۰٪ کمتر از قیمت فروش ثبت می‌شود.',
                  ),
                  validator: (value) {
                    if (value?.trim().isEmpty == true) return null;
                    final price = _BuyHistoryListScreenState._parseMiscInt(
                      value ?? '',
                    );
                    return price == null || price < 0
                        ? 'قیمت خرید معتبر وارد کنید.'
                        : null;
                  },
                ),
                const SizedBox(height: 8),
                const Text(
                  'این کالا بدون شرکت و دسته‌بندی به فاکتور اضافه می‌شود.',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  softWrap: true,
                  textAlign: TextAlign.right,
                  style: TextStyle(color: Colors.black54, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: _cancel, child: const Text('انصراف')),
        FilledButton.icon(
          onPressed: _submit,
          icon: const Icon(Icons.add),
          label: const Text('ثبت در فاکتور'),
        ),
      ],
    );
  }
}

class _PurchaseHistoryEntry {
  const _PurchaseHistoryEntry({required this.invoice, required this.detail});

  final Invoice invoice;
  final InvoiceDetail detail;
}

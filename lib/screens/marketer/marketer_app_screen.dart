import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/invoice_controller.dart';
import 'package:khesht/controllers/main_controller.dart';
import 'package:khesht/controllers/person_controller.dart';
import 'package:khesht/controllers/ware_controller.dart';
import 'package:khesht/models/invoice_model.dart';
import 'package:khesht/models/person_model.dart';
import 'package:khesht/models/person_role_model.dart';
import 'package:khesht/models/marketer_document_policy.dart';
import 'package:khesht/repositories/marketer_repository.dart';
import 'package:khesht/screens/marketer/marketer_warehouse_screen.dart';
import 'package:khesht/screens/invoice/invoice_screen.dart';
import 'package:khesht/screens/ware/buy_history_list_screen.dart';
import 'package:khesht/screens/ware/category_list_screen.dart';
import 'package:khesht/screens/ware/factory_list_screen.dart';
import 'package:khesht/screens/ware/ware_list_screen.dart';
import 'package:khesht/screens/ware/ware_search_list_screen.dart';
import 'package:khesht/ui/dialogs/marketer_invoice_sms_dialog.dart';
import 'package:khesht/services/marketer_invoice_sms.dart';
import 'package:khesht/utils/constants.dart';
import 'package:khesht/utils/getx_id.dart';
import 'package:khesht/utils/jalali_date.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:khesht/utils/theme.dart';

class MarketerAppScreen extends StatefulWidget {
  const MarketerAppScreen({super.key});

  @override
  State<MarketerAppScreen> createState() => _MarketerAppScreenState();
}

class _MarketerAppScreenState extends State<MarketerAppScreen> {
  late final MainController _mainController;
  final _personController = Get.find<PersonController>();
  final _invoiceController = Get.find<InvoiceController>();
  final _wareController = Get.find<WareController>();
  final _marketer = Get.find<MarketerRepository>();
  final _searchController = TextEditingController();
  bool _openingInvoice = false;
  StreamSubscription<Person?>? _identitySubscription;

  static const _catalogRoutes = {
    ScreenNames.buyHistory,
    ScreenNames.factories,
    ScreenNames.categories,
    ScreenNames.wares,
    ScreenNames.waresSearch,
    ScreenNames.wareHouses,
  };

  @override
  void initState() {
    super.initState();
    _mainController = Get.isRegistered<MainController>()
        ? Get.find<MainController>()
        : Get.put(MainController());
    _identitySubscription = _marketer.watchLocalIdentity().listen((identity) {
      if (!mounted) return;
      setState(() => _marketer.localIdentity = identity);
    });
    unawaited(
      _personController.loadCustomers(
        force: true,
        includeActivityPriorities: false,
        marketerUuid: _marketer.localUuid,
      ),
    );
  }

  @override
  void dispose() {
    _identitySubscription?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Obx(() {
        final route = _allowedRoute(_mainController.selectedScreen.value);
        return WillPopScope(
          onWillPop: () async {
            return !_handleBack();
          },
          child: Scaffold(
            backgroundColor: const Color(0xFFF7F7F7),
            appBar: _appBar(context, route),
            body: _body(route),
            bottomNavigationBar:
                _marketer.isActive && route == ScreenNames.invoice
                ? _invoiceSaveBar()
                : null,
          ),
        );
      }),
    );
  }

  bool _handleBack() {
    final currentScreen = _mainController.selectedScreen.value;
    if (currentScreen == ScreenNames.customers &&
        _mainController.navHistory.isEmpty) {
      return false;
    }

    if (currentScreen == ScreenNames.invoice) {
      _invoiceController.removeTempDetails();
    }

    if (!_mainController.goBack()) {
      _mainController.to(ScreenNames.customers, rememberScreen: false);
    }
    return true;
  }

  String _allowedRoute(String route) {
    if (route == ScreenNames.customers ||
        route == ScreenNames.customer ||
        route == ScreenNames.invoice ||
        _catalogRoutes.contains(route)) {
      return route;
    }
    return ScreenNames.customers;
  }

  AppBar _appBar(BuildContext context, String route) {
    final isHome = route == ScreenNames.customers;
    final isInvoice = route == ScreenNames.invoice;
    final isCustomer = route == ScreenNames.customer;
    final isCatalog = _catalogRoutes.contains(route);
    return AppBar(
      title: Text(
        isHome
            ? 'مشتریان'
            : isInvoice
            ? 'فاکتور ${_invoiceController.selectedCustomer.name}'
            : isCustomer
            ? _invoiceController.selectedCustomer.name
            : route,
        style: AppTheme.titleLarge(context),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      leading: isHome
          ? null
          : IconButton(
              tooltip: 'بازگشت',
              onPressed: _handleBack,
              icon: const Icon(Icons.arrow_back),
            ),
      actions: !_marketer.isActive
          ? const []
          : [
              if (isHome)
                IconButton(
                  tooltip: 'مشخصات بازاریاب',
                  onPressed: _editIdentity,
                  icon: const Icon(Icons.badge_outlined),
                ),
              if (isCatalog && !_wareController.selectMode)
                IconButton(
                  tooltip: 'جستجوی کالا',
                  onPressed: () => _mainController.to(ScreenNames.waresSearch),
                  icon: const Icon(Icons.search),
                ),
              if (isCatalog && _wareController.selectMode)
                TextButton.icon(
                  onPressed: _finishProductSelection,
                  icon: const Icon(Icons.check),
                  label: const Text('پایان'),
                ),
              if (isInvoice)
                GetBuilder<InvoiceController>(
                  id: AppGetxId.invoiceSave,
                  builder: (controller) {
                    final canSave =
                        controller.selectedInvoice.syncStatus ==
                            SyncStatus.pending &&
                        controller.details.isNotEmpty &&
                        _marketer.canSave(controller.selectedInvoice) &&
                        !controller.isSavingInvoice;
                    return TextButton.icon(
                      onPressed: canSave ? _saveInvoice : null,
                      icon: controller.isSavingInvoice
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.check),
                      label: const Text('ثبت'),
                    );
                  },
                ),
            ],
    );
  }

  Widget _body(String route) {
    if (!_marketer.isActive) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.block_outlined, color: Colors.red, size: 48),
              SizedBox(height: 16),
              Text('حساب بازاریاب غیرفعال است', textAlign: TextAlign.center),
              SizedBox(height: 8),
              Text(
                'برای فعال‌سازی با مدیر تماس بگیرید.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }
    switch (route) {
      case ScreenNames.customer:
        return _customerProfile();
      case ScreenNames.invoice:
        return const InvoiceScreen(marketerMode: true);
      case ScreenNames.buyHistory:
        return const BuyHistoryListScreen();
      case ScreenNames.factories:
        return const FactoryListScreen();
      case ScreenNames.categories:
        return const CategoryListScreen();
      case ScreenNames.wares:
        return const WareListScreen();
      case ScreenNames.waresSearch:
        return const WareSearchListScreen();
      case ScreenNames.wareHouses:
        return const MarketerWarehouseScreen();
      default:
        return _customerPicker();
    }
  }

  Widget _customerPicker() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _openingInvoice ? null : _createCustomer,
              icon: const Icon(Icons.person_add_outlined),
              label: const Text('مشتری جدید'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            controller: _searchController,
            textInputAction: TextInputAction.search,
            onChanged: _personController.filterPersons,
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'پاک‌کردن جستجو',
                      onPressed: () {
                        _searchController.clear();
                        _personController.filterPersons('');
                        setState(() {});
                      },
                      icon: const Icon(Icons.close),
                    ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              filled: true,
              fillColor: Colors.white,
            ),
          ),
        ),
        Expanded(
          child: GetBuilder<PersonController>(
            id: AppGetxId.peopleList,
            builder: (controller) {
              final customers = controller.filteredPersons
                  .where(_marketer.ownsCustomer)
                  .toList();
              if (customers.isEmpty) {
                return const Center(
                  child: Text('برای شروع، مشتری جدید ثبت کنید.'),
                );
              }
              return ListView.builder(
                itemCount: customers.length,
                itemBuilder: (context, index) {
                  final customer = customers[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    child: ListTile(
                      leading: const CircleAvatar(
                        child: Icon(Icons.person_outline),
                      ),
                      title: Text(customer.name),
                      subtitle: customer.phone?.trim().isNotEmpty == true
                          ? Text(customer.phone!)
                          : null,
                      trailing: const Icon(Icons.chevron_left),
                      onTap: _openingInvoice
                          ? null
                          : () => _openCustomer(customer),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _customerProfile() => GetBuilder<InvoiceController>(
    id: AppGetxId.invoiceList,
    builder: (controller) {
      final invoices = controller.selectedCustomer.invoices
          .where(
            (invoice) =>
                invoice.syncStatus != SyncStatus.deleted &&
                _marketer.ownsInvoice(invoice),
          )
          .toList();
      final customer = controller.selectedCustomer;
      return Column(
        children: [
          Card(
            margin: const EdgeInsets.all(12),
            color: const Color(0xFFFFF9EF),
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const CircleAvatar(
                      child: Icon(Icons.person_outline),
                    ),
                    title: Text(customer.name),
                    subtitle: customer.phone?.trim().isNotEmpty == true
                        ? Text(
                            customer.phone!,
                            textDirection: TextDirection.ltr,
                          )
                        : null,
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: _openingInvoice
                        ? null
                        : () => _startInvoice(customer),
                    icon: const Icon(Icons.add),
                    label: Text(
                      _marketer.policy == MarketerDocumentPolicy.proforma
                          ? 'ثبت پیش‌فاکتور جدید'
                          : 'ثبت فاکتور جدید',
                    ),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: invoices.isEmpty
                ? const Center(
                    child: Text('هنوز فاکتوری برای این مشتری ثبت نشده است.'),
                  )
                : ListView.builder(
                    itemCount: invoices.length,
                    itemBuilder: (context, index) {
                      final invoice = invoices[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        child: ListTile(
                          title: Text(
                            '${invoice.isTemp ? 'پیش‌فاکتور' : 'فاکتور'} ${invoice.id ?? ''}',
                          ),
                          subtitle: Text(
                            '${AppDate.shortDate(invoice.date)}  •  ${invoice.total.toFormattedString()} ریال',
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: 'پیامک به مشتری و برنامه اصلی',
                                icon: const Icon(Icons.sms_outlined),
                                onPressed: () => showMarketerInvoiceSmsDialog(
                                  context,
                                  invoice,
                                  customer,
                                ),
                              ),
                              const Icon(Icons.chevron_left),
                            ],
                          ),
                          onTap: () async {
                            await controller.goToInvoice(invoice);
                            _mainController.to(ScreenNames.invoice);
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      );
    },
  );

  Future<void> _openCustomer(Person customer) async {
    if (!_marketer.ownsCustomer(customer)) return;
    setState(() => _openingInvoice = true);
    try {
      await _personController.selectPerson(person: customer);
      await _invoiceController.selectCustomer(_personController.selectedPerson);
      _invoiceController.selectedCustomer.invoices.removeWhere(
        (invoice) => !_marketer.ownsInvoice(invoice),
      );
      _mainController.to(ScreenNames.customer);
    } catch (_) {
      Get.snackbar('فاکتورهای مشتری', 'خواندن فاکتورها انجام نشد.');
    } finally {
      if (mounted) setState(() => _openingInvoice = false);
    }
  }

  Future<void> _createCustomer() async {
    if (!_marketer.isActive) return;
    final draft = await showDialog<Person>(
      context: context,
      builder: (_) => const _NewCustomerDialog(),
    );
    if (draft == null || !mounted || !_marketer.isActive) return;
    setState(() => _openingInvoice = true);
    try {
      var customer = draft.phone?.isNotEmpty == true
          ? await _personController.findCustomerByPhone(
              draft.phone!,
              marketerUuid: _marketer.localUuid,
            )
          : null;
      if (customer == null) {
        draft.marketerUuid = _marketer.localUuid;
        await _personController.selectPerson(
          person: draft,
          personRole: PersonRole(role: PersonRole.customer),
        );
        if (draft.phone?.isNotEmpty == true) {
          _personController.addPhone(draft.phone!);
        }
        if (!_marketer.isActive) return;
        if (!await _personController.savePerson(draft.name)) {
          throw StateError('Customer was not saved');
        }
        customer = _personController.selectedPerson;
      } else {
        Get.snackbar(
          'مشتری موجود است',
          'این شماره برای ${customer.name} ثبت شده است.',
        );
      }
      _searchController.clear();
      await _personController.filterPersons('');
      await _personController.loadCustomers(
        force: true,
        includeActivityPriorities: false,
        marketerUuid: _marketer.localUuid,
      );
      if (!mounted) return;
      await _openCustomer(customer);
    } catch (_) {
      Get.snackbar('ثبت مشتری', 'ذخیره انجام نشد؛ دوباره تلاش کنید.');
    } finally {
      if (mounted) setState(() => _openingInvoice = false);
    }
  }

  Future<void> _startInvoice(Person customer) async {
    if (!_marketer.isActive || !_marketer.ownsCustomer(customer)) return;
    setState(() => _openingInvoice = true);
    try {
      await _personController.selectPerson(person: customer);
      final selectedCustomer = _personController.selectedPerson;
      await _invoiceController.selectCustomer(selectedCustomer);
      selectedCustomer.invoices.removeWhere(
        (invoice) => !_marketer.ownsInvoice(invoice),
      );
      await _invoiceController.goToInvoice(
        Invoice(
          marketerUuid: _marketer.localUuid,
          isTemp: _marketer.policy == MarketerDocumentPolicy.proforma,
        ),
      );
      _mainController.to(ScreenNames.invoice);
    } catch (_) {
      Get.snackbar(
        'فاکتور جدید',
        'بازکردن فاکتور انجام نشد؛ دوباره تلاش کنید.',
      );
    } finally {
      if (mounted) setState(() => _openingInvoice = false);
    }
  }

  Future<void> _saveInvoice() async {
    if (!_marketer.canSave(_invoiceController.selectedInvoice)) {
      Get.snackbar('ثبت سند', 'ثبت این نوع سند برای این بازاریاب مجاز نیست.');
      return;
    }
    _invoiceController.saveInvoice(() {
      _wareController.changeSelectMode(false);
      _mainController.to(
        ScreenNames.customer,
        rememberScreen: false,
        forgetList: [ScreenNames.invoice, ..._catalogRoutes],
      );
      Get.snackbar(
        'فاکتور ثبت شد',
        'فاکتور روی همین دستگاه ذخیره شد و پس از اتصال سرور ارسال می‌شود.',
      );
      if (_invoiceController.selectedInvoice.smsAllow &&
          _invoiceController.selectedCustomer.smsAllow) {
        unawaited(
          showMarketerInvoiceSmsDialog(
            context,
            _invoiceController.selectedInvoice,
            _invoiceController.selectedCustomer,
          ),
        );
      }
    });
  }

  Widget _invoiceSaveBar() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: GetBuilder<InvoiceController>(
          id: AppGetxId.invoiceSave,
          builder: (controller) {
            final canSave =
                controller.selectedInvoice.syncStatus == SyncStatus.pending &&
                controller.details.any(
                  (detail) => detail.syncStatus != SyncStatus.deleted,
                ) &&
                _marketer.canSave(controller.selectedInvoice) &&
                !controller.isSavingInvoice;
            return FilledButton.icon(
              onPressed: canSave ? _saveInvoice : null,
              icon: controller.isSavingInvoice
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save_outlined),
              label: Text(
                controller.selectedInvoice.isTemp
                    ? 'ثبت پیش‌فاکتور'
                    : 'ثبت فاکتور',
              ),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
            );
          },
        ),
      ),
    );
  }

  void _finishProductSelection() {
    _wareController.changeSelectMode(false);
    _mainController.to(
      ScreenNames.invoice,
      forgetList: _catalogRoutes.toList(),
    );
  }

  Future<void> _editIdentity() async {
    if (!_marketer.isActive) return;
    final identity = _marketer.localIdentity!;
    final draft = await showDialog<Person>(
      context: context,
      builder: (_) => _NewCustomerDialog(
        title: 'مشخصات بازاریاب',
        initial: identity,
        phoneRequired: false,
      ),
    );
    if (draft == null || !_marketer.isActive) return;
    identity.name = draft.name;
    identity.phone = draft.phone;
    await _marketer.saveMarketer(identity);
    if (mounted) setState(() {});
  }
}

class _NewCustomerDialog extends StatefulWidget {
  const _NewCustomerDialog({
    this.title = 'مشتری جدید',
    this.initial,
    this.phoneRequired = true,
  });
  final String title;
  final Person? initial;
  final bool phoneRequired;

  @override
  State<_NewCustomerDialog> createState() => _NewCustomerDialogState();
}

class _NewCustomerDialogState extends State<_NewCustomerDialog> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();

  @override
  void initState() {
    super.initState();
    _name.text = widget.initial?.name ?? '';
    _phone.text = widget.initial?.phone ?? '';
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: AlertDialog(
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _name,
                autofocus: true,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(labelText: 'نام'),
                validator: (value) => value?.trim().isNotEmpty == true
                    ? null
                    : 'نام مشتری را وارد کنید.',
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                textDirection: TextDirection.ltr,
                decoration: InputDecoration(
                  labelText: widget.phoneRequired
                      ? 'شماره تماس'
                      : 'شماره تماس (اختیاری)',
                ),
                validator: (value) {
                  if (!widget.phoneRequired && (value?.trim().isEmpty ?? true))
                    return null;
                  if ((value?.trim().isEmpty ?? true))
                    return 'شماره تماس مشتری را وارد کنید.';
                  return MarketerInvoiceSms.validPhone(value!)
                      ? null
                      : 'شماره تماس معتبر وارد کنید.';
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('انصراف'),
        ),
        FilledButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            Navigator.pop(
              context,
              Person(
                name: _name.text.trim(),
                phone: MarketerInvoiceSms.normalizePhone(_phone.text),
              ),
            );
          },
          child: Text(widget.initial == null ? 'ثبت مشتری' : 'ذخیره'),
        ),
      ],
    ),
  );
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:khesht/controllers/invoice_controller.dart';
import 'package:khesht/controllers/main_controller.dart';
import 'package:khesht/controllers/person_controller.dart';
import 'package:khesht/controllers/supplier_controller.dart';
import 'package:khesht/controllers/ware_controller.dart';
import 'package:khesht/controllers/ware_house_controller.dart';
import 'package:khesht/models/invoice_model.dart';
import 'package:khesht/models/person_model.dart';
import 'package:khesht/models/person_role_model.dart';
import 'package:khesht/screens/customer/person_edit_screen.dart';
import 'package:khesht/screens/customer/customer_list_screen.dart';
import 'package:khesht/screens/customer/customer_screen.dart';
import 'package:khesht/screens/invoice/invoice_screen.dart';
import 'package:khesht/screens/pay/cheque_list_screen.dart';
import 'package:khesht/screens/report/monthly_report_screen.dart';
import 'package:khesht/screens/report/report_screen.dart';
import 'package:khesht/screens/setting_screen.dart';
import 'package:khesht/screens/marketer/marketer_profiles_screen.dart';
import 'package:khesht/screens/supplier/confirm_submit_screen.dart';
import 'package:khesht/screens/supplier/driver_list_screen.dart';
import 'package:khesht/screens/supplier/submit_details_select_screen.dart';
import 'package:khesht/screens/supplier/supplier_list_screen.dart';
import 'package:khesht/screens/supplier/supplier_screen.dart';
import 'package:khesht/screens/ware/buy_history_list_screen.dart';
import 'package:khesht/screens/ware/category_list_screen.dart';
import 'package:khesht/screens/ware/factory_list_screen.dart';
import 'package:khesht/screens/ware/ware_edit_screen.dart';
import 'package:khesht/screens/ware/ware_house_list_screen.dart';
import 'package:khesht/screens/ware/ware_house_screen.dart';
import 'package:khesht/screens/ware/ware_list_screen.dart';
import 'package:khesht/screens/ware/ware_search_list_screen.dart';
import 'package:khesht/screens/ware/ware_stored_list_screen.dart';
import 'package:khesht/ui/dialogs/pay_dialogs.dart';
import 'package:khesht/ui/dialogs/sync_status.dart';
import 'package:khesht/ui/dialogs/ware_dialogs.dart';
import 'package:khesht/ui/dialogs/ware_house_dialogs.dart';
import 'package:khesht/ui/dialogs/warehouse_order_dialog.dart';
import 'package:khesht/ui/widgets/app_bar_actions.dart';
import 'package:khesht/ui/widgets/bottom_bar.dart';
import 'package:khesht/ui/widgets/supplier_opening_view.dart';
import 'package:khesht/ui/widgets/drawer.dart';
import 'package:khesht/utils/colors.dart';
import 'package:khesht/utils/constants.dart';
import 'package:khesht/utils/dimensions.dart';
import 'package:khesht/utils/getx_id.dart';
import 'package:khesht/utils/jalali_date.dart';
import 'package:khesht/utils/responsive.dart';
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/theme.dart';

class MainScreen extends StatelessWidget {
  final MainController controller = Get.put(MainController());
  final PersonController _personController = Get.find();
  final SupplierController _supplierController = Get.find();
  final InvoiceController _invoiceController = Get.find();
  final WareController _wareController = Get.find();
  final WareHouseController _wareHouseController = Get.find();

  MainScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Obx(
        () => PopScope(
          canPop:
              controller.selectedScreen.value == controller.homeScreen &&
              controller.navHistory.isEmpty,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop) _handleBack();
          },
          child: Scaffold(
            backgroundColor:
                controller.selectedScreen.value == ScreenNames.customers
                ? const Color(0xFFF5F5F5)
                : null,
            appBar:
                controller.selectedScreen.value == ScreenNames.customers ||
                    (_wareController.warehouseInventorySelectionMode &&
                        const [
                          ScreenNames.factories,
                          ScreenNames.categories,
                          ScreenNames.wares,
                        ].contains(controller.selectedScreen.value))
                ? null
                : _buildAppBar(context, controller.selectedScreen.value),
            drawer: controller.selectedScreen.value == ScreenNames.customers
                ? AppDrawer()
                : null,
            body: Stack(
              children: [
                KeyedSubtree(
                  key: ValueKey(
                    '${controller.selectedScreen.value}:'
                    '${_personController.selectedRole.value.role}:'
                    '${_personController.selectedPerson.uuid ?? 'new'}',
                  ),
                  child: _bodyScreen(),
                ),
                Obx(
                  () => controller.syncBox.value
                      ? Positioned.fill(
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: controller.hideSyncBox,
                            child: const SizedBox.expand(),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
                Align(
                  alignment: Alignment.topLeft,
                  child: controller.syncBox.value
                      ? const SyncStatusDialog()
                      : Container(),
                ),
              ],
            ),
            floatingActionButton:
                controller.showFloatingButton &&
                    (controller.selectedScreen.value != ScreenNames.supplier ||
                        _supplierController.supplierDetailsReady) &&
                    controller.selectedScreen.value != ScreenNames.customers &&
                    controller.selectedScreen.value != ScreenNames.suppliers
                ? FloatingActionButton(
                    onPressed: () => _floatingOnTap(context),
                    shape:
                        controller.selectedScreen.value == ScreenNames.supplier
                        ? RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                            side: const BorderSide(color: Color(0xFFC9A35E)),
                          )
                        : const CircleBorder(),
                    backgroundColor:
                        controller.selectedScreen.value == ScreenNames.supplier
                        ? const Color(0xFF984924)
                        : null,
                    foregroundColor:
                        controller.selectedScreen.value == ScreenNames.supplier
                        ? const Color(0xFFF2D9A3)
                        : null,
                    elevation:
                        controller.selectedScreen.value == ScreenNames.supplier
                        ? 8
                        : null,
                    child: const Icon(Icons.add),
                  )
                : null,
            floatingActionButtonLocation:
                controller.selectedScreen.value == ScreenNames.customer
                ? FloatingActionButtonLocation.centerFloat
                : null,
            bottomNavigationBar: controller.showBottomAppBar
                ? AppBottomBar(
                    selectedIndex: controller.indexBottomAppBar,
                    onItemSelected: (index) {
                      if (controller.hasBottomAppBar[index] ==
                          ScreenNames.suppliers) {
                        _supplierController.changeSelectMode(false);
                      }
                      controller.to(controller.hasBottomAppBar[index]);
                    },
                    onHomeLongPress: _createCustomer,
                  )
                : null,
          ),
        ),
      ),
    );
  }

  bool _handleBack() {
    if (controller.handleNestedBack()) return true;

    final currentScreen = controller.selectedScreen.value;
    if (currentScreen == controller.homeScreen &&
        controller.navHistory.isEmpty) {
      return false;
    }

    if (currentScreen == ScreenNames.invoice) {
      _invoiceController.removeTempDetails();
    } else if (currentScreen == ScreenNames.suppliers) {
      _invoiceController.removeTempSubmits();
      _supplierController.changeSelectMode(false);
    } else if (currentScreen == ScreenNames.submitDetailSelect) {
      _invoiceController.removeSelectedSupplier();
    }

    if (currentScreen == ScreenNames.factories &&
        _wareController.warehouseInventorySelectionMode) {
      _wareController.changeSelectMode(false);
      _wareController.changeWarehouseInventorySelectionMode(false);
    }

    var navigated = controller.goBack();
    if (!navigated) {
      controller.to(controller.homeScreen, rememberScreen: false);
      navigated = true;
    }

    return true;
  }

  _bodyScreen() {
    switch (controller.selectedScreen.value) {
      case ScreenNames.marketers:
        return const MarketerListScreen();
      case ScreenNames.customers:
        return const CustomerListScreen();

      case ScreenNames.suppliers:
        return const SupplierListScreen();

      case ScreenNames.drivers:
        return const DriverListScreen();

      case ScreenNames.submitDetailSelect:
        return const SubmitDetailsSelectScreen();

      case ScreenNames.confirmSubmit:
        return const ConfirmSubmitScreen();

      case ScreenNames.customer:
        return const CustomerScreen();

      case ScreenNames.supplier:
        return SupplierOpeningView(
          loading: _supplierController.supplierSelection,
          onRetry: () => _supplierController.selectSupplier(
            _supplierController.selectedSupplier,
          ),
          builder: (_) => const SupplierScreen(),
        );

      case ScreenNames.personEdit:
        return const PersonEditScreen();

      case ScreenNames.invoice:
        return const InvoiceScreen();

      case ScreenNames.categories:
        return const CategoryListScreen();

      case ScreenNames.factories:
        return const FactoryListScreen();

      case ScreenNames.wares:
        return const WareListScreen();

      case ScreenNames.waresSearch:
        return const WareSearchListScreen();

      case ScreenNames.wareStored:
        return const WareStoredListScreen();

      case ScreenNames.buyHistory:
        return const BuyHistoryListScreen();

      case ScreenNames.waresEdit:
        return const WareEditScreen();

      case ScreenNames.cheques:
        return const ChequeListScreen();

      case ScreenNames.wareHouses:
        return const WareHouseListScreen();

      case ScreenNames.wareHouse:
        return const WareHouseScreen();

      case ScreenNames.report:
        return const ReportScreen();

      case ScreenNames.monthlyReport:
        return const MonthlyReportScreen();

      case ScreenNames.setting:
        return const SettingScreen();

      default:
        return Container();
    }
  }

  AppBar _buildAppBar(BuildContext context, String screen) {
    Widget title = Text(screen, style: AppTheme.titleLarge(context));
    List<Widget> actions = [];
    Widget? bottom;
    actions.clear();

    List<Widget> waresActions = [
      //جستجوی کالا
      InkWell(
        onTap: () => controller.to(ScreenNames.waresSearch),
        child: const Icon(Icons.search_rounded),
      ),

      const SizedBox(width: AppDimensions.medium),
    ];

    List<Widget> chequesActions = [
      //فیلتر
      InkWell(
        onTap: () {
          PayDialogs.chequesFilter(context);
        },
        child: const Icon(Icons.filter_list_alt),
      ),

      const SizedBox(width: AppDimensions.medium),
    ];

    Widget? wareBottom =
        _wareController.selectMode &&
            !_wareController.warehouseInventorySelectionMode
        ? Row(
            children: [
              const SizedBox(width: AppDimensions.medium),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    _wareController.changeSelectMode(false);
                    controller.to(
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
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryColor,
                    minimumSize: const Size.fromHeight(56),
                  ),
                  child: const Text(AppStrings.finish),
                ),
              ),
              const SizedBox(width: AppDimensions.medium),
            ],
          )
        : null;

    switch (screen) {
      case ScreenNames.customers:
        title = Text(AppStrings.appTitle, style: AppTheme.titleLarge(context));
        actions = CustomersActions.listActions;
        break;

      case ScreenNames.suppliers:
        title = Text(AppStrings.suppliers, style: AppTheme.titleLarge(context));
        actions = [
          if (!_supplierController.selectMode)
            Obx(
              () => Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _supplierController.activeOnly.value ? 'فعال' : 'غیرفعال',
                    style: const TextStyle(fontSize: 12),
                  ),
                  Switch(
                    value: _supplierController.activeOnly.value,
                    onChanged: _supplierController.setActiveSupplierFilter,
                    activeColor: const Color(0xFF55CDBA),
                  ),
                ],
              ),
            ),
          IconButton(
            tooltip: 'افزودن تأمین‌کننده',
            onPressed: () => _floatingOnTap(context),
            icon: const Icon(Icons.add),
          ),
        ];
        break;

      case ScreenNames.submitDetailSelect:
        title = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              ScreenNames.submitDetailSelect,
              style: AppTheme.titleLarge(context),
            ),
            Text(
              _invoiceController.selectedWareHouse.uuid != null
                  ? _invoiceController.selectedWareHouse.name
                  : _invoiceController.selectedSupplier.name,
              style: AppTheme.bodySmall(context),
            ),
          ],
        );
        break;

      case ScreenNames.confirmSubmit:
        title = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              ScreenNames.confirmSubmit,
              style: AppTheme.titleLarge(context),
            ),
          ],
        );
        break;

      case ScreenNames.customer:
        final selectedPhone = _personController.selectedPerson.selectedPhone;
        title = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    _personController.selectedPersonName,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.titleLarge(context),
                  ),
                ),
                IconButton(
                  tooltip: _personController.selectedPerson.isSelected
                      ? 'حذف مشتری ویژه'
                      : 'مشتری ویژه',
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 32),
                  onPressed: _personController.toggleCustomerStar,
                  icon: Icon(
                    _personController.selectedPerson.isSelected
                        ? Icons.star
                        : Icons.star_border,
                    color: _personController.selectedPerson.isSelected
                        ? const Color(0xFFFFB300)
                        : const Color(0xFF0C1B35),
                    size: 28,
                  ),
                ),
              ],
            ),
            if (selectedPhone != null)
              Text(
                'شماره تماس: $selectedPhone',
                style: AppTheme.titleSmall(context),
              ),
          ],
        );
        actions = CustomersActions.customerActions(context);
        break;

      case ScreenNames.supplier:
        final selectedSupplier = _supplierController.selectedSupplier;
        if (!_supplierController.supplierDetailsReady) {
          title = Text(
            selectedSupplier.name,
            style: AppTheme.titleLarge(context).copyWith(
              color: const Color(0xFF0C1B35),
              fontWeight: FontWeight.w900,
            ),
            overflow: TextOverflow.ellipsis,
          );
          actions = [];
          break;
        }
        final isSupplierAlsoCustomer =
            _supplierController.customerWithSharedPhone(selectedSupplier) !=
            null;
        title = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                _supplierController.selectedSupplierName,
                style: AppTheme.titleLarge(context).copyWith(
                  color: const Color(0xFF0C1B35),
                  fontWeight: FontWeight.w900,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (isSupplierAlsoCustomer) ...[
              const SizedBox(width: 8),
              const Text(
                'تأمین‌کننده/مشتری',
                style: TextStyle(
                  color: Color(0xFF2E7D32),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ],
        );
        actions = [
          IconButton(
            tooltip: 'ویرایش نام و شماره تماس یا حسابدار',
            onPressed: () async {
              await _personController.selectPerson(
                person: _supplierController.selectedSupplier,
                personRole: PersonRole(role: PersonRole.supplier),
              );
              controller.to(ScreenNames.personEdit);
            },
            style: IconButton.styleFrom(
              backgroundColor: const Color(0xFF984924),
              foregroundColor: const Color(0xFFF2D9A3),
              side: const BorderSide(color: Color(0xFFC9A35E)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.edit_outlined),
          ),
        ];
        break;

      case ScreenNames.personEdit:
        title = Text(
          "${AppStrings.add} ${PersonRole.roleNames[_personController.selectedRole.value.role] ?? ""}",
          style: AppTheme.titleLarge(context),
        );
        if (_personController.selectedRole.value.role == PersonRole.customer &&
            _personController.selectedPerson.uuid?.isNotEmpty == true) {
          actions = [
            IconButton(
              tooltip: 'حذف مشتری',
              onPressed: _personController.deleteSelectedCustomerIfEmpty,
              style: IconButton.styleFrom(
                foregroundColor: Colors.red,
                backgroundColor: const Color(0xFFFFE5E5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              icon: const Icon(Icons.delete_outline),
            ),
          ];
        }
        break;

      case ScreenNames.factories:
        title = const Text(
          'شرکت‌های تولیدکننده',
          style: TextStyle(fontSize: 17),
        );
        bottom = wareBottom;
        actions = waresActions;
        break;

      case ScreenNames.categories:
        title = const SizedBox.shrink();
        actions = waresActions;
        bottom = wareBottom;
        break;

      case ScreenNames.wares:
        title = const SizedBox.shrink();
        actions = waresActions;
        bottom = wareBottom;
        break;

      case ScreenNames.buyHistory:
        actions = waresActions;
        break;

      case ScreenNames.waresSearch:
        actions = waresActions;
        break;

      case ScreenNames.wareStored:
        title = const Text(
          'کالاهای انبار',
          style: TextStyle(
            color: Color(0xFFF2D9A3),
            fontSize: 20,
            fontWeight: FontWeight.w900,
          ),
        );
        actions = [
          if (_wareController.selectMode)
            TextButton.icon(
              onPressed: () {
                _wareController.changeSelectMode(false);
                controller.to(
                  ScreenNames.invoice,
                  forgetList: [
                    ScreenNames.factories,
                    ScreenNames.categories,
                    ScreenNames.wares,
                    ScreenNames.waresSearch,
                    ScreenNames.wareStored,
                    ScreenNames.buyHistory,
                  ],
                );
              },
              icon: const Icon(Icons.checklist_rounded),
              label: const Text('پایان و مشاهده فاکتور'),
            ),
          if (!_wareController.selectMode)
            IconButton(
              tooltip: 'افزودن کالا به انبار',
              onPressed: () => _addWareToWarehouse(context),
              icon: const Icon(Icons.add),
            ),
          const SizedBox(width: AppDimensions.medium),
        ];
        break;

      case ScreenNames.waresEdit:
        title = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(ScreenNames.waresEdit, style: AppTheme.titleLarge(context)),
            Text(
              _wareController.selectedCategory.name,
              style: AppTheme.bodySmall(context),
            ),
          ],
        );
        break;

      case ScreenNames.invoice:
        title = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "${ScreenNames.invoice} ${_invoiceController.selectedInvoice.id?.toString() ?? ""}",
              style: AppTheme.titleLarge(context),
            ),
            Text(
              _invoiceController.selectedCustomer.name,
              style: AppTheme.bodySmall(context),
            ),
          ],
        );
        actions = InvoiceActions.actions;
        break;

      case ScreenNames.wareHouse:
        title = const Text(
          'کالاهای انبار',
          style: TextStyle(
            color: Color(0xFFF2D9A3),
            fontSize: 20,
            fontWeight: FontWeight.w900,
          ),
        );
        actions = WareHouseActions.actions;
        break;

      case ScreenNames.report:
        title = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.view_in_ar_rounded,
              color: Color(0xFFFFB84A),
              size: 38,
            ),
            const SizedBox(width: AppDimensions.small),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'دنیای آجر',
                  style: AppTheme.titleLarge(context).copyWith(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  'نرم افزار حسابداری',
                  style: AppTheme.bodySmall(context).copyWith(
                    color: Colors.white.withOpacity(0.82),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ],
        );
        break;

      case ScreenNames.monthlyReport:
        actions = MonthlyReportActions.actions;
        break;

      case ScreenNames.cheques:
        actions = chequesActions;
        break;
    }

    final isWareCatalog = [
      ScreenNames.factories,
      ScreenNames.categories,
      ScreenNames.wares,
    ].contains(screen);
    final isSupplierDetail = screen == ScreenNames.supplier;
    final isWarehouseScreen =
        screen == ScreenNames.wareHouse || screen == ScreenNames.wareStored;
    if (isWareCatalog) {
      actions = [
        if (!_wareController.selectMode)
          Obx(
            () => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  screen == ScreenNames.factories
                      ? (_wareController.activeOnly.value ? 'فعال' : 'غیرفعال')
                      : 'فقط کالاهای فعال',
                  style: TextStyle(color: Colors.white, fontSize: 12),
                ),
                Switch(
                  value: _wareController.activeOnly.value,
                  onChanged: _wareController.setFactoryActiveFilter,
                  activeColor: const Color(0xFF55CDBA),
                ),
              ],
            ),
          ),
        ...actions,
      ];
    }

    return AppBar(
      title: title,
      centerTitle:
          screen == ScreenNames.report || isSupplierDetail || isWarehouseScreen,
      toolbarHeight: screen == ScreenNames.report ? 96 : null,
      backgroundColor: isWarehouseScreen || isSupplierDetail
          ? const Color(0xFFEAF0FF)
          : screen == ScreenNames.report
          ? const Color(0xFF0B2C76)
          : isWareCatalog
          ? const Color(0xFF222222)
          : AppColors.backgroundLight,
      foregroundColor: isWarehouseScreen || isSupplierDetail
          ? AppColors.textPrimary
          : screen == ScreenNames.report || isWareCatalog
          ? Colors.white
          : AppColors.textPrimary,
      titleTextStyle: isWarehouseScreen || isSupplierDetail
          ? const TextStyle(
              color: Color(0xFF0C1B35),
              fontSize: 20,
              fontWeight: FontWeight.w900,
            )
          : isWareCatalog
          ? const TextStyle(color: Colors.white, fontSize: 20)
          : null,
      iconTheme: IconThemeData(
        color: isWarehouseScreen || isSupplierDetail
            ? AppColors.textPrimary
            : screen == ScreenNames.report || isWareCatalog
            ? Colors.white
            : AppColors.textPrimary,
      ),
      elevation: 0,
      leading: screen != ScreenNames.customers
          ? Padding(
              padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 8),
              child: Material(
                color: isWarehouseScreen || isSupplierDetail
                    ? const Color(0xFFDCE8FA)
                    : Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: isWarehouseScreen || isSupplierDetail
                      ? const BorderSide(color: Color(0xFFB9CDEF))
                      : BorderSide.none,
                ),
                child: InkWell(
                  onTap: _handleBack,
                  borderRadius: BorderRadius.circular(12),
                  child: const Icon(Icons.arrow_back),
                ),
              ),
            )
          : null,
      actions: actions,
      bottom: bottom != null
          ? PreferredSize(
              child: bottom,
              preferredSize: Size(
                AppResponsive.screenWidth(context),
                AppDimensions.bottomList,
              ),
            )
          : null,
    );
  }

  Future<void> _floatingOnTap(BuildContext context) async {
    switch (controller.selectedScreen.value) {
      case ScreenNames.customers:
        _personController.selectPerson(person: Person());
        controller.to(ScreenNames.personEdit);
        break;

      case ScreenNames.drivers:
        _personController.selectPerson(
          person: Person(),
          personRole: PersonRole(role: PersonRole.driver),
        );
        controller.to(ScreenNames.personEdit);
        break;

      case ScreenNames.suppliers:
        _personController.selectPerson(
          person: Person(),
          personRole: PersonRole(role: PersonRole.supplier),
        );
        controller.to(ScreenNames.personEdit);
        break;

      case ScreenNames.factories:
        if (_wareController.isFactoryMenuOpen) {
          WareDialogs.addCategory(
            context,
            then: (category) async {
              await _wareController.saveCategory(category);
              _wareController.update([AppGetxId.factoryList]);
            },
          );
        } else {
          WareDialogs.addFactory(context, then: _wareController.saveFactory);
        }
        break;

      case ScreenNames.categories:
        WareDialogs.addCategory(context, then: _wareController.saveCategory);
        break;

      case ScreenNames.customer:
        if (_personController.isPaysTab) {
          PayDialogs.addPay(
            context,
            person: _personController.selectedPerson,
            isReceive: true,
            allowCustomerDiscount: true,
          ).then(
            (value) => _personController.selectPerson(
              person: _personController.selectedPerson,
            ),
          );
        } else {
          _personController.buyHistoryIsChecked(false);
          _personController.loadWaresHistory();
          await _invoiceController.goToInvoice(Invoice());
          if (!context.mounted) return;
          controller.to(ScreenNames.invoice);
        }
        break;

      case ScreenNames.supplier:
        final supplierBalance = _supplierController.unifiedRemainForSupplier(
          _supplierController.selectedSupplier,
        );
        PayDialogs.addPay(
          context,
          person: _supplierController.selectedSupplier,
          isReceive: supplierBalance >= 0,
          amount: supplierBalance,
          balanceOverride: supplierBalance,
          allowCustomerDiscount: true,
          isSupplierDiscount: true,
          isSupplier: true,
        ).then(
          (value) => _supplierController.selectSupplier(
            _supplierController.selectedSupplier,
          ),
        );
        break;

      case ScreenNames.invoice:
        _wareController.changeSelectMode(true);
        _personController.loadWaresHistory();
        _personController.buyHistoryIsChecked(false);
        controller.to(ScreenNames.buyHistory);
        break;

      case ScreenNames.wareHouses:
        WareHouseDialogs.addWareHouse(
          context,
          then: _wareHouseController.addWareHouse,
        );
        break;
    }
  }

  Future<void> _addWareToWarehouse(BuildContext context) async {
    await _wareHouseController.loadWarehouseInventory();
    if (_wareHouseController.warehouseInventory.isEmpty) {
      Get.snackbar(
        'افزودن کالا به انبار',
        'انبار فعالی برای انتخاب وجود ندارد.',
      );
      return;
    }
    await _wareHouseController.selectWareHouse(
      _wareHouseController.warehouseInventory.first,
    );
    if (!context.mounted) return;
    _wareController.changeSelectMode(false);
    _wareController.changeWarehouseInventorySelectionMode(false);
    await showDialog<bool>(
      context: context,
      builder: (_) => const WarehouseOrderDialog(),
    );
  }

  Future<void> _createCustomer() async {
    await _personController.selectPerson(
      person: Person(),
      personRole: PersonRole(role: PersonRole.customer),
    );
    controller.to(ScreenNames.personEdit);
  }
}

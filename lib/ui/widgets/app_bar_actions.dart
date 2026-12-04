import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:khesht/controllers/invoice_controller.dart';
import 'package:khesht/controllers/main_controller.dart';
import 'package:khesht/controllers/person_controller.dart';
import 'package:khesht/controllers/report_controller.dart';
import 'package:khesht/controllers/ware_controller.dart';
import 'package:khesht/controllers/ware_house_controller.dart';
import 'package:khesht/models/person_model.dart';
import 'package:khesht/models/ware_model.dart';
import 'package:khesht/services/android_service.dart';
import 'package:khesht/services/cheque_contract_drawer.dart';
import 'package:khesht/ui/dialogs/invoice_dialogs.dart';
import 'package:khesht/ui/dialogs/warehouse_order_dialog.dart';
import 'package:khesht/ui/items/amount_item.dart';
import 'package:khesht/utils/colors.dart';
import 'package:khesht/utils/constants.dart';
import 'package:khesht/utils/fonts.dart';
import 'package:khesht/utils/getx_id.dart';
import 'package:khesht/utils/jalali_date.dart';
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:khesht/utils/theme.dart';
import 'package:khesht/utils/dimensions.dart';

class InvoiceActions {
  static MainController mainController = Get.find();
  static InvoiceController invoiceController = Get.find();
  static PersonController personController = Get.find();

  static List<Widget> actions = [
    //دکمه ذخیره فاکتور
    GetBuilder<InvoiceController>(
      id: AppGetxId.invoiceSave,
      builder: (cont) {
        return cont.selectedInvoice.syncStatus == SyncStatus.pending
            ? Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: AppDimensions.small,
                ),
                child: TextButton.icon(
                  onPressed: cont.isSavingInvoice
                      ? null
                      : () {
                          invoiceController.saveInvoice(() {
                            final amountChanged =
                                invoiceController.lastSavedInvoiceAmountChanged;
                            final invoiceWasCreated =
                                invoiceController.lastSavedInvoiceWasCreated;
                            void leaveInvoice() {
                              mainController.to(
                                ScreenNames.customer,
                                forgetList: [
                                  ScreenNames.invoice,
                                  ScreenNames.suppliers,
                                  ScreenNames.drivers,
                                  ScreenNames.confirmSubmit,
                                  ScreenNames.submitDetailSelect,
                                ],
                              );
                            }

                            if (!amountChanged && !invoiceWasCreated) {
                              leaveInvoice();
                              return;
                            }

                            InvoiceDialogs.askForSendInvoiceSms(
                              Get.context!,
                              invoiceController.selectedInvoice,
                              invoiceAmountChanged: amountChanged,
                              then: leaveInvoice,
                            );
                          });
                        },
                  icon: const Icon(Icons.check),
                  label: Text(
                    cont.isSavingInvoice ? 'در حال ثبت…' : AppStrings.save,
                  ),
                ),
              )
            : const SizedBox();
      },
    ),

    const SizedBox(width: AppDimensions.medium),
  ];
}

class CustomersActions {
  static MainController mainController = Get.find();
  static InvoiceController invoiceController = Get.find();
  static PersonController personController = Get.find();

  static List<Widget> listActions = [
    PopupMenuButton<CustomerListFilter>(
      tooltip: 'فیلتر مشتریان',
      icon: GetBuilder<PersonController>(
        id: AppGetxId.peopleList,
        builder: (_) => Icon(
          Icons.filter_list_rounded,
          color: personController.activeCustomerFilter == CustomerListFilter.all
              ? Colors.white
              : const Color(0xFFFFC107),
        ),
      ),
      onSelected: personController.setCustomerListFilter,
      itemBuilder: (context) => [
        CheckedPopupMenuItem(
          value: CustomerListFilter.all,
          checked:
              personController.activeCustomerFilter == CustomerListFilter.all,
          child: const Text('همه مشتریان', style: TextStyle(fontSize: 14)),
        ),
        CheckedPopupMenuItem(
          value: CustomerListFilter.debtors,
          checked:
              personController.activeCustomerFilter ==
              CustomerListFilter.debtors,
          child: const Text('بدهکاران', style: TextStyle(fontSize: 14)),
        ),
        CheckedPopupMenuItem(
          value: CustomerListFilter.creditors,
          checked:
              personController.activeCustomerFilter ==
              CustomerListFilter.creditors,
          child: const Text('بستانکاران', style: TextStyle(fontSize: 14)),
        ),
        CheckedPopupMenuItem(
          value: CustomerListFilter.undelivered,
          checked:
              personController.activeCustomerFilter ==
              CustomerListFilter.undelivered,
          child: const Text(
            'بارهای ارسال‌نشده',
            style: TextStyle(fontSize: 14),
          ),
        ),
      ],
    ),
    const SizedBox(width: AppDimensions.medium),
  ];

  //صفحه مشتری
  static List<Widget> customerActions(BuildContext context) => [
    const SizedBox(width: AppDimensions.extraLarge),
    Obx(
      () => invoiceController.selectedInvoiceCount.value > 0
          ? Row(
              children: [
                InkWell(
                  onTap: () => InvoiceDialogs.deleteSelectedFactors(
                    context,
                    then: invoiceController.deleteAllSelectedInvoices,
                  ),
                  child: const Icon(Icons.delete, color: AppColors.errorLight),
                ),
              ],
            )
          : Row(
              children: [
                if (personController.waitCheque.isNotEmpty)
                  InkWell(
                    onTap: () async {
                      var path = await ChequeContractDrawer.generateAndOpenFile(
                        personController.selectedPerson,
                        personController.waitCheque,
                      );
                    },
                    child: Icon(Icons.assignment_rounded),
                  ),
                const SizedBox(width: AppDimensions.small),
                InkWell(
                  onTap: () => mainController.to(ScreenNames.personEdit),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.edit_outlined, size: 19),
                  ),
                ),
              ],
            ),
    ),
    const SizedBox(width: AppDimensions.medium),
  ];
}

class MonthlyReportActions {
  static MainController mainController = Get.find();
  static ReportController reportController = Get.find();

  static List<Widget> actions = [
    Padding(
      padding: const EdgeInsets.symmetric(vertical: AppDimensions.small),
      child: TextButton.icon(
        onPressed: () {
          reportController.calculateAllMonthlyReports();
        },
        icon: const Icon(Icons.refresh_rounded),
        label: const Text(AppStrings.reCalculate),
      ),
    ),

    const SizedBox(width: AppDimensions.medium),
  ];
}

class WareHouseActions {
  static List<Widget> actions = [
    IconButton(
      tooltip: 'افزودن کالا به انبار',
      onPressed: () async {
        final warehouseController = Get.find<WareHouseController>();
        await warehouseController.loadWarehouseInventory();
        if (warehouseController.warehouseInventory.isEmpty) {
          Get.snackbar(
            'افزودن کالا به انبار',
            'انبار فعالی برای انتخاب وجود ندارد.',
          );
          return;
        }
        final current = warehouseController.warehouseInventory.firstWhere(
          (warehouse) =>
              warehouse.uuid == warehouseController.selectedWareHouse.uuid,
          orElse: () => warehouseController.warehouseInventory.first,
        );
        await warehouseController.selectWareHouse(current);
        final context = Get.context;
        if (context == null) return;
        await showDialog<bool>(
          context: context,
          builder: (_) => const WarehouseOrderDialog(),
        );
      },
      icon: const Icon(Icons.add),
    ),

    const SizedBox(width: AppDimensions.medium),
  ];
}

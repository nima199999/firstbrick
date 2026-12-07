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
import 'package:khesht/models/factory_model.dart';
import 'package:khesht/models/person_model.dart';
import 'package:khesht/models/person_role_model.dart';
import 'package:khesht/models/invoice_detail_model.dart';
import 'package:khesht/models/invoice_model.dart';
import 'package:khesht/models/returned_model.dart';
import 'package:khesht/models/submit_detail_model.dart';
import 'package:khesht/services/android_service.dart';
import 'package:khesht/services/report_drawer.dart';
import 'package:khesht/services/sms_helper.dart';
import 'package:khesht/services/sms_message_generator.dart';
import 'package:khesht/services/supplier_payment_info_service.dart';
import 'package:khesht/ui/dialogs/customer_dialogs.dart';
import 'package:khesht/ui/dialogs/date_picker.dart';
import 'package:khesht/ui/dialogs/invoice_dialogs.dart';
import 'package:khesht/ui/dialogs/pay_dialogs.dart';
import 'package:khesht/ui/dialogs/statement_sms_dialog.dart';
import 'package:khesht/ui/dialogs/ware_dialogs.dart';
import 'package:khesht/ui/items/amount_item_horizontal.dart';
import 'package:khesht/ui/items/customer_list_item.dart';
import 'package:khesht/ui/items/invoice_list_item.dart';
import 'package:khesht/ui/items/pay_list_item.dart';
import 'package:khesht/ui/widgets/statement_preview_page.dart';
import 'package:khesht/utils/jalali_date.dart';
import 'package:khesht/ui/items/submit_detail_list_item.dart';
import 'package:khesht/ui/items/supplier_list_item.dart';
import 'package:khesht/ui/widgets/remain_status.dart';
import 'package:khesht/utils/colors.dart';
import 'package:khesht/utils/constants.dart';
import 'package:khesht/utils/dimensions.dart';
import 'package:khesht/utils/getx_id.dart';
import 'package:khesht/utils/jalali_date.dart';
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:khesht/utils/theme.dart';
import 'package:shamsi_date/shamsi_date.dart';

import '../../models/pay_model.dart';

String _englishDigits(String value) {
  const persian = '۰۱۲۳۴۵۶۷۸۹';
  const arabic = '٠١٢٣٤٥٦٧٨٩';
  return value.runes.map((rune) {
    final character = String.fromCharCode(rune);
    final persianIndex = persian.indexOf(character);
    if (persianIndex >= 0) return '0123456789'[persianIndex];
    final arabicIndex = arabic.indexOf(character);
    if (arabicIndex >= 0) return '0123456789'[arabicIndex];
    return character;
  }).join();
}

class _EnglishDigitsFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = _englishDigits(newValue.text);
    return newValue.copyWith(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

class _SupplierPalette {
  static const navy = Color(0xFF101D2B);
  static const navySoft = Color(0xFF1C2D40);
  static const gold = Color(0xFFC9A35E);
  static const goldLight = Color(0xFFF2D9A3);
  static const copper = Color(0xFF984924);
  static const copperDark = Color(0xFF703019);
  static const cream = Color(0xFFF8F4ED);
  static const ink = Color(0xFF15191F);
  static const muted = Color(0xFF78736D);
  static const receive = Color(0xFF258539);
  static const payment = Color(0xFFC62828);
}

class SupplierScreen extends StatefulWidget {
  const SupplierScreen({Key? key}) : super(key: key);

  @override
  State<SupplierScreen> createState() => _SupplierScreenState();
}

class _SupplierScreenState extends State<SupplierScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final SupplierController _supplierController = Get.find();
  final InvoiceController _invoiceController = Get.find();
  final MainController _mainController = Get.find();
  final PersonController _personController = Get.find();
  final WareController _wareController = Get.find();
  bool _statementBusy = false;
  bool _statementMenuOpen = false;
  Jalali? _supplierStatementFromDate;
  Jalali? _supplierStatementToDate;
  String? _supplierStatementStartReportKey;
  String? _supplierStatementStartReportTitle;
  bool _linkedItemsEditMode = false;
  bool _supplierFactoriesExpanded = false;
  String? _factoryListSupplierUuid;
  List<Factory> _supplierFactories = const [];
  String? _settlementPayKey;
  String? _settlementSupplierUuid;
  bool _settlementLoading = false;
  int _settlementLoadRevision = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 2,
      vsync: this,
      initialIndex: _supplierController.supplierTabIndex,
    );
    _tabController.addListener(_onSupplierTabChanged);
  }

  @override
  void dispose() {
    _tabController.removeListener(_onSupplierTabChanged);
    _tabController.dispose();
    super.dispose();
  }

  void _onSupplierTabChanged() {
    _supplierController.setSupplierTabIndex(_tabController.index);
    if (_tabController.index == 1) {
      unawaited(_loadSupplierSettlementPay());
    }
  }

  String _payReportGroupKey(Pay pay) =>
      'pay:${pay.uuid ?? '${pay.date.millisecondsSinceEpoch}:${pay.amount}:${pay.payMethod}'}';

  Future<void> _loadSupplierSettlementPay() async {
    if (_settlementLoading) return;
    final supplier = _supplierController.selectedSupplier;
    final uuid = supplier.uuid;
    if (uuid == null || uuid.isEmpty) return;
    _settlementLoading = true;
    final revision = ++_settlementLoadRevision;
    try {
      final through = Jalali.now();
      final reports = await _supplierStatementReports(
        supplier,
        toDate: through,
        fast: true,
      );
      final settlement = ReportDrawer.lastSettlement(reports, through: through);
      if (mounted &&
          revision == _settlementLoadRevision &&
          uuid == _supplierController.selectedSupplier.uuid) {
        setState(() {
          _settlementSupplierUuid = uuid;
          _settlementPayKey = settlement?.groupKey;
        });
      }
    } catch (_) {
      if (mounted && revision == _settlementLoadRevision) {
        setState(() {
          _settlementSupplierUuid = uuid;
          _settlementPayKey = null;
        });
      }
    } finally {
      _settlementLoading = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Stack(
        children: [
          Scaffold(
            backgroundColor: const Color(0xFFEAF0FF),
            body: CustomPaint(
              painter: _SupplierBackgroundPainter(),
              child: NestedScrollView(
                headerSliverBuilder:
                    (BuildContext context, bool innerBoxIsScrolled) {
                      return [
                        GetBuilder<SupplierController>(
                          id: _supplierController.selectedSupplier.uuid,
                          builder: (cont) => SliverAppBar(
                            expandedHeight: _supplierHeaderHeight(),
                            floating: false,
                            pinned: false,
                            backgroundColor: const Color(0xFFEAF0FF),
                            surfaceTintColor: Colors.transparent,
                            elevation: 0,
                            flexibleSpace: FlexibleSpaceBar(
                              background: SingleChildScrollView(
                                physics: const ClampingScrollPhysics(),
                                child: _supplierInfo(
                                  _supplierController.selectedSupplier,
                                ),
                              ),
                            ),
                          ),
                        ),
                        SliverPersistentHeader(
                          delegate: _SliverAppBarDelegate(
                            TabBar(
                              controller: _tabController,
                              labelColor: const Color(0xFF0C1B35),
                              unselectedLabelColor: const Color(0xFF52627A),
                              indicatorColor: const Color(0xFF2F6FB0),
                              indicatorWeight: 3,
                              indicatorSize: TabBarIndicatorSize.tab,
                              labelStyle: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                              ),
                              tabs: const [
                                Tab(text: AppStrings.invoices),
                                Tab(text: AppStrings.pays),
                              ],
                            ),
                          ),
                          pinned: true,
                        ),
                      ];
                    },
                body: TabBarView(
                  controller: _tabController,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    // محتوای تب اول - فاکتورها
                    GetBuilder<SupplierController>(
                      id: AppGetxId.payList,
                      builder: (cont) {
                        final months = cont.submits.entries
                            .where(
                              (entry) => entry.value.any(
                                (item) => item is SubmitDetail,
                              ),
                            )
                            .toList();

                        Widget monthCard(MapEntry<Jalali, List<Object>> e) {
                          final focusedSubmitUuid = cont.focusedSubmitUuid;
                          final monthHasFocusedSubmit =
                              focusedSubmitUuid != null &&
                              e.value.whereType<SubmitDetail>().any(
                                (detail) =>
                                    (detail.submitUuid ??
                                        detail.submit?.uuid) ==
                                    focusedSubmitUuid,
                              );
                          final isCustomerSupplier =
                              cont.linkedCustomerPurchases.isNotEmpty ||
                              cont.linkedCustomerReturns.isNotEmpty;
                          const monthReturnColor = Color(0xFFE57373);
                          final monthPurchases = e.value
                              .whereType<SubmitDetail>()
                              .where(
                                (detail) =>
                                    detail.syncStatus != SyncStatus.deleted &&
                                    detail.wareHouseType >= 0 &&
                                    detail.submit?.isTemp == false,
                              )
                              .fold<int>(0, (int total, SubmitDetail detail) {
                                return total + detail.totalPrice;
                              });
                          final monthSales = e.value
                              .whereType<
                                ({Invoice invoice, InvoiceDetail detail})
                              >()
                              .fold<int>(
                                0,
                                (total, entry) =>
                                    total + entry.detail.totalPrice,
                              );
                          final monthReturns =
                              e.value
                                  .whereType<
                                    ({SubmitDetail detail, Returned returned})
                                  >()
                                  .where(
                                    (entry) =>
                                        entry.returned.syncStatus !=
                                        SyncStatus.deleted,
                                  )
                                  .fold<int>(
                                    0,
                                    (total, entry) =>
                                        total +
                                        (entry.returned.qty *
                                                entry.returned.price)
                                            .toInt(),
                                  ) +
                              e.value
                                  .whereType<
                                    ({
                                      Invoice invoice,
                                      InvoiceDetail detail,
                                      Returned returned,
                                    })
                                  >()
                                  .fold<int>(
                                    0,
                                    (total, entry) =>
                                        total +
                                        (entry.returned.qty *
                                                entry.returned.price)
                                            .toInt(),
                                  );
                          final monthItems =
                              e.value
                                  .where(
                                    (item) =>
                                        item is SubmitDetail ||
                                        item
                                            is ({
                                              Invoice invoice,
                                              InvoiceDetail detail,
                                            }) ||
                                        item
                                            is ({
                                              SubmitDetail detail,
                                              Returned returned,
                                            }) ||
                                        item
                                            is ({
                                              Invoice invoice,
                                              InvoiceDetail detail,
                                              Returned returned,
                                            }),
                                  )
                                  .toList()
                                ..sort(
                                  (a, b) =>
                                      _supplierItemDate(b)
                                          .compareTo(_supplierItemDate(a)),
                                );
                          return Container(
                            margin: const EdgeInsets.symmetric(
                              vertical: AppDimensions.medium,
                              horizontal: AppDimensions.large,
                            ),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  _SupplierPalette.cream,
                                  Color(0xFFF4EEE4),
                                ],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: _SupplierPalette.gold,
                                width: 1.1,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x52000000),
                                  blurRadius: 14,
                                  spreadRadius: 0,
                                  offset: Offset(0, 3),
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: Stack(
                                children: [
                                  const Positioned(
                                    top: -34,
                                    right: -28,
                                    child: _SupplierCornerAccent(
                                      width: 118,
                                      height: 88,
                                    ),
                                  ),
                                  Material(
                                    color: Colors.transparent,
                                    child: ExpansionTile(
                                      initiallyExpanded: monthHasFocusedSubmit,
                                      trailing: const SizedBox.shrink(),
                                      tilePadding: const EdgeInsets.symmetric(
                                        horizontal: AppDimensions.medium,
                                        vertical: 10,
                                      ),
                                      title: isCustomerSupplier
                                          ? Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    Text(
                                                      '${AppStrings.months[e.key.month - 1]} ${e.key.year}',
                                                    ),
                                                  ],
                                                ),
                                                if (monthReturns > 0)
                                                  Align(
                                                    alignment:
                                                        Alignment.centerLeft,
                                                    child: Padding(
                                                      padding:
                                                          const EdgeInsets.only(
                                                            top: 4,
                                                          ),
                                                      child: Text(
                                                        'مرجوعی: ${_monthMoneyText(monthReturns)}',
                                                        style: const TextStyle(
                                                          color:
                                                              monthReturnColor,
                                                          fontSize: 13,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                const SizedBox(height: 6),
                                                Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.center,
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    SizedBox(
                                                      width: double.infinity,
                                                      child: Row(
                                                        mainAxisSize:
                                                            MainAxisSize.max,
                                                        children: [
                                                          Expanded(
                                                            child: _monthBadge(
                                                              'خرید',
                                                              monthPurchases,
                                                            ),
                                                          ),
                                                          const SizedBox(
                                                            width: 8,
                                                          ),
                                                          Expanded(
                                                            child: _monthBadge(
                                                              'فروش',
                                                              monthSales,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    if (monthPurchases > 0 &&
                                                        monthSales > 0)
                                                      Padding(
                                                        padding:
                                                            const EdgeInsets.only(
                                                              top: 6,
                                                            ),
                                                        child: _monthResultBadge(
                                                          monthSales -
                                                              monthPurchases,
                                                        ),
                                                      ),
                                                  ],
                                                ),
                                              ],
                                            )
                                          : Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    Text(
                                                      '${AppStrings.months[e.key.month - 1]} ${e.key.year}',
                                                    ),
                                                  ],
                                                ),
                                                if (monthReturns > 0)
                                                  Align(
                                                    alignment:
                                                        Alignment.centerLeft,
                                                    child: Padding(
                                                      padding:
                                                          const EdgeInsets.only(
                                                            top: 4,
                                                          ),
                                                      child: Text(
                                                        'مرجوعی: ${_monthMoneyText(monthReturns)}',
                                                        style: const TextStyle(
                                                          color:
                                                              monthReturnColor,
                                                          fontSize: 13,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                              ],
                                            ),
                                      subtitle:
                                          !isCustomerSupplier &&
                                              monthPurchases > 0
                                          ? Row(
                                              children: [
                                                Text(
                                                  'مبلغ کل: ',
                                                  style:
                                                      AppTheme.bodySmall(
                                                        context,
                                                      ).copyWith(
                                                        color: AppColors
                                                            .textSecondary,
                                                      ),
                                                ),
                                                const Spacer(),
                                                Column(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.end,
                                                  children: [
                                                    Text(
                                                      _monthMoneyText(
                                                        monthPurchases,
                                                      ),
                                                      style:
                                                          AppTheme.bodySmall(
                                                            context,
                                                          ).copyWith(
                                                            fontSize: 18,
                                                            fontWeight:
                                                                FontWeight.w800,
                                                            color: const Color(
                                                              0xFF999999,
                                                            ),
                                                          ),
                                                    ),
                                                    const Text(
                                                      'م ت',
                                                      style: TextStyle(
                                                        fontSize: 10,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            )
                                          : null,
                                      children: [
                                        for (final entry
                                            in monthItems.asMap().entries)
                                          entry.value is SubmitDetail
                                              ? SubmitDetailListItem(
                                                  detail:
                                                      entry.value
                                                          as SubmitDetail,
                                                  index: entry.key,
                                                  forSupplierScreen: true,
                                                  focused:
                                                      ((entry.value
                                                                  as SubmitDetail)
                                                              .submitUuid ??
                                                          (entry.value
                                                                  as SubmitDetail)
                                                              .submit
                                                              ?.uuid) ==
                                                      focusedSubmitUuid,
                                                )
                                              : entry.value
                                                    is ({
                                                      SubmitDetail detail,
                                                      Returned returned,
                                                    })
                                              ? _supplierReturnTile(
                                                  entry.value
                                                      as ({
                                                        SubmitDetail detail,
                                                        Returned returned,
                                                      }),
                                                )
                                              : entry.value
                                                    is ({
                                                      Invoice invoice,
                                                      InvoiceDetail detail,
                                                      Returned returned,
                                                    })
                                              ? _linkedReturnTile(
                                                  entry.value
                                                      as ({
                                                        Invoice invoice,
                                                        InvoiceDetail detail,
                                                        Returned returned,
                                                      }),
                                                )
                                              : _linkedPurchaseTile(
                                                  entry.value
                                                      as ({
                                                        Invoice invoice,
                                                        InvoiceDetail detail,
                                                      }),
                                                  editMode:
                                                      _linkedItemsEditMode,
                                                ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }

                        final grouped =
                            <String, MapEntry<Jalali, List<Object>>>{};
                        void addToMonth(Jalali month, Object item) {
                          final key = '${month.year}-${month.month}';
                          final group = grouped.putIfAbsent(
                            key,
                            () => MapEntry(month, <Object>[]),
                          );
                          group.value.add(item);
                        }

                        for (final month in months) {
                          for (final item in month.value) {
                            addToMonth(month.key, item);
                            if (item is SubmitDetail) {
                              for (final returned in item.returneds.where(
                                (returned) =>
                                    returned.syncStatus != SyncStatus.deleted,
                              )) {
                                final returnDate =
                                    AppDate.tryJalali(returned.date) ??
                                    Jalali.now();
                                addToMonth(
                                  Jalali(returnDate.year, returnDate.month),
                                  (detail: item, returned: returned),
                                );
                              }
                            }
                          }
                        }
                        for (final purchase in cont.linkedCustomerPurchases) {
                          final date = purchase.invoice.date;
                          final jalaliDate =
                              AppDate.tryJalali(date) ?? Jalali.now();
                          addToMonth(
                            Jalali(jalaliDate.year, jalaliDate.month),
                            purchase,
                          );
                        }
                        for (final returned in cont.linkedCustomerReturns) {
                          final date = returned.returned.date;
                          final jalaliDate =
                              AppDate.tryJalali(date) ?? Jalali.now();
                          addToMonth(
                            Jalali(jalaliDate.year, jalaliDate.month),
                            returned,
                          );
                        }
                        final mergedMonths = grouped.values.toList()
                          ..sort((a, b) => b.key.compareTo(a.key));

                        return ListView(
                          padding: EdgeInsets.only(
                            bottom: AppDimensions.bottomList,
                          ),
                          children: [
                            _supplierFactoriesCard(),
                            if (cont.linkedCustomerPurchases.isNotEmpty)
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton.icon(
                                  onPressed: () => setState(
                                    () => _linkedItemsEditMode =
                                        !_linkedItemsEditMode,
                                  ),
                                  icon: Icon(
                                    _linkedItemsEditMode
                                        ? Icons.check_circle_outline
                                        : Icons.edit_outlined,
                                  ),
                                  label: Text(
                                    _linkedItemsEditMode
                                        ? 'پایان ویرایش اقلام'
                                        : 'ویرایش اقلام',
                                  ),
                                ),
                              ),
                            ...mergedMonths.map(monthCard),
                          ],
                        );
                      },
                    ),

                    // محتوای تب دوم - پرداختی ها
                    GetBuilder<SupplierController>(
                      id: AppGetxId.payList,
                      builder: (cont) {
                        var list = cont.selectedSupplier.pays
                            .where(
                              (element) =>
                                  element.syncStatus != SyncStatus.deleted,
                            )
                            .toList();
                        return ListView(
                          padding: const EdgeInsets.only(bottom: 24),
                          children: [
                            _SupplierPaymentInfoCard(
                              key: ValueKey(cont.selectedSupplier.uuid),
                              supplierUuid: cont.selectedSupplier.uuid,
                              supplierName: cont.selectedSupplier.name,
                            ),
                            ...list.map(
                              (pay) => ListTile(
                                title: PayListItem(
                                  pay: pay,
                                  person: cont.selectedSupplier,
                                  isSupplier: true,
                                  isSettlement:
                                      _settlementSupplierUuid ==
                                          cont.selectedSupplier.uuid &&
                                      _settlementPayKey == _payReportGroupKey(pay),
                                  onDelete: () {
                                    _supplierController.reloadSupplier();
                                    unawaited(_loadSupplierSettlementPay());
                                  },
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: invoiceSelectedActions(),
          ),
        ],
      ),
    );
  }

  Widget _linkedPurchaseTile(
    ({Invoice invoice, InvoiceDetail detail}) entry, {
    required bool editMode,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(
        vertical: AppDimensions.small,
        horizontal: AppDimensions.large,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F5E9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF81C784)),
      ),
      child: ListTile(
        onTap: editMode
            ? () => _editLinkedCustomerItem(entry.invoice, entry.detail)
            : null,
        title: Text(
          entry.detail.ware?.fullNameWithColor(entry.detail.color) ?? 'کالا',
        ),
        subtitle: Text(
          'خرید مشتری • تعداد: ${entry.detail.qty} • قیمت: ${entry.detail.price.toFormattedString()} • فاکتور ${entry.invoice.id} • ${AppDate.shortDate(entry.invoice.date)}',
        ),
      ),
    );
  }

  Widget _linkedReturnTile(
    ({Invoice invoice, InvoiceDetail detail, Returned returned}) entry,
  ) {
    final itemName =
        entry.detail.ware?.fullNameWithColor(entry.detail.color) ?? 'کالا';
    return Container(
      margin: const EdgeInsets.symmetric(
        vertical: AppDimensions.small,
        horizontal: AppDimensions.large,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEBEE),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE57373)),
      ),
      child: Material(
        color: Colors.transparent,
        child: ListTile(
          onTap: () => _openReturnDestination(entry.returned),
          title: Text(
            'مرجوعی مشتری - $itemName',
            style: const TextStyle(
              color: Color(0xFFC62828),
              fontWeight: FontWeight.w700,
            ),
          ),
          subtitle: Text(
            'تعداد: ${entry.returned.qty} • مبلغ: ${(entry.returned.qty * entry.returned.price).toInt().toFormattedString()} • فاکتور ${entry.invoice.id} • ${AppDate.shortDate(entry.returned.date)}',
            style: const TextStyle(color: Color(0xFFC62828)),
          ),
        ),
      ),
    );
  }

  Widget _supplierReturnTile(({SubmitDetail detail, Returned returned}) entry) {
    final itemName =
        entry.detail.ware?.fullNameWithColor(entry.detail.color) ?? 'کالا';
    final qty = entry.returned.qty.toString().replaceAll(RegExp(r'\.0+$'), '');
    final destination = entry.returned.type == 1 ? 'انبار' : 'تأمین‌کننده';
    return Container(
      margin: const EdgeInsets.symmetric(
        vertical: AppDimensions.small,
        horizontal: AppDimensions.large,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEBEE),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE57373)),
      ),
      child: Material(
        color: Colors.transparent,
        child: ListTile(
          onTap: () => _openReturnDestination(entry.returned),
          title: Text(
            'مرجوعی • $itemName',
            style: const TextStyle(
              color: Color(0xFFC62828),
              fontWeight: FontWeight.w700,
            ),
          ),
          subtitle: Text(
            'تعداد $qty قالب به $destination مرجوع شد • ${AppDate.shortDate(entry.returned.date)}',
            style: const TextStyle(color: Color(0xFFC62828)),
          ),
        ),
      ),
    );
  }

  Future<void> _openReturnDestination(Returned returned) async {
    if (returned.type == 0 && returned.supplierUuid?.isNotEmpty == true) {
      await _supplierController.loadSuppliers();
      final supplier = _supplierController.person.firstWhereOrNull(
        (person) => person.uuid == returned.supplierUuid,
      );
      if (supplier == null) {
        Get.snackbar('مرجوعی', 'تأمین‌کننده این مرجوعی پیدا نشد.');
        return;
      }
      await _supplierController.selectSupplier(supplier);
      _mainController.to(ScreenNames.supplier);
      return;
    }

    if (returned.type == 1) {
      final warehouse = await _invoiceController.warehouseForInvoiceReturn(
        returned,
      );
      if (warehouse == null) {
        Get.snackbar('مرجوعی', 'انبار مقصد این مرجوعی پیدا نشد.');
        return;
      }
      final warehouseController = Get.find<WareHouseController>();
      await warehouseController.selectWareHouse(warehouse);
      _mainController.to(ScreenNames.wareHouse);
    }
  }

  DateTime _supplierItemDate(Object item) {
    if (item is SubmitDetail) {
      return item.submit?.date ?? DateTime.fromMillisecondsSinceEpoch(0);
    }
    if (item is ({Invoice invoice, InvoiceDetail detail})) {
      return item.invoice.date;
    }
    if (item is ({Invoice invoice, InvoiceDetail detail, Returned returned})) {
      return item.returned.date;
    }
    if (item is ({SubmitDetail detail, Returned returned})) {
      return item.returned.date;
    }
    return DateTime.fromMillisecondsSinceEpoch(0);
  }

  Widget _monthBadge(String title, int amount) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title, style: const TextStyle(fontSize: 11)),
          Text(
            _monthMoneyText(amount),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: Color(0xFF888888),
            ),
          ),
          const Text('م ت', style: TextStyle(fontSize: 10)),
        ],
      ),
    );
  }

  String _monthMoneyText(int amount) {
    return (amount / 10000000).round().toFormattedString();
  }

  Widget _monthResultBadge(int result) {
    final positive = result >= 0;
    final color = positive ? const Color(0xFF2E7D32) : const Color(0xFFE57373);
    final sign = result > 0 ? '+' : '';
    return Container(
      margin: const EdgeInsets.only(top: 2),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'نتیجه: $sign${_monthMoneyText(result)}',
            style: TextStyle(
              color: color,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (positive) const Text('م ت', style: TextStyle(fontSize: 10)),
        ],
      ),
    );
  }

  Future<void> _editLinkedCustomerItem(
    Invoice invoice,
    InvoiceDetail detail,
  ) async {
    final qtyController = TextEditingController(text: detail.qty.toString());
    final priceController = TextEditingController(
      text: detail.price.toFormattedString(),
    );
    final values = await showDialog<({double qty, int price})>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('ویرایش قلم مشتری'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: qtyController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              autofocus: true,
              decoration: const InputDecoration(labelText: 'تعداد / واحد'),
            ),
            TextField(
              controller: priceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'قیمت واحد'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('انصراف'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, (
              qty: qtyController.text.toDoubleFromFormatted(),
              price: priceController.text.toIntFromFormatted(),
            )),
            child: const Text('ذخیره'),
          ),
        ],
      ),
    );
    if (values == null || values.qty <= 0 || values.price < 0) return;
    final cachedDetail = invoice.details.firstWhere(
      (item) => item.uuid == detail.uuid,
      orElse: () => detail,
    );
    cachedDetail.qty = values.qty;
    cachedDetail.price = values.price;
    await _supplierController.updateLinkedCustomerPurchase(
      detail,
      values.qty,
      values.price,
    );
    if (mounted) setState(() {});
  }

  void _toggleSupplierStatementActions() {
    if (_statementBusy) return;
    final opening = !_statementMenuOpen;
    setState(() => _statementMenuOpen = opening);
    if (opening) {
      // Start loading statement rows as soon as the statement menu is opened;
      // the later SMS action can then reuse the same in-flight/local cache.
      unawaited(
        _supplierController.prepareStatementData(
          _supplierController.selectedSupplier,
          includeLinkedCustomer: true,
        ),
      );
    }
  }

  Future<void> _chooseSupplierStatementRange(Person supplier) async {
    if (_statementBusy) return;
    final selected = await showStatementRangePickerDialog(
      context: context,
      initialStartDate: _supplierStatementFromDate,
      initialEndDate: _supplierStatementToDate ?? Jalali.now(),
      initialStartReportKey: _supplierStatementStartReportKey,
      highlightPreviousSettlement: true,
      loadReports: (start, end, startReportKey) => _supplierStatementReports(
        supplier,
        fromDate: start,
        toDate: end,
        fast: true,
        startReportKey: startReportKey,
      ),
    );
    if (!mounted || selected == null) return;
    setState(() {
      _supplierStatementFromDate = selected.startDate;
      _supplierStatementToDate = selected.endDate;
      _supplierStatementStartReportKey = selected.startReportKey;
      _supplierStatementStartReportTitle = selected.startReportTitle;
      _statementMenuOpen = true;
    });
  }

  Future<List<Report>> _supplierStatementReports(
    Person supplier, {
    Jalali? fromDate,
    required Jalali toDate,
    bool fast = true,
    String? startReportKey,
  }) async {
    if (fast) {
      // Link generation only needs the transaction rows. Avoid the full
      // profile refresh, summary recalculation and UI regrouping.
      await _supplierController.prepareStatementData(
        supplier,
        includeLinkedCustomer: true,
      );
    } else {
      await _supplierController.selectSupplier(supplier);
    }
    final statementSupplier = fast
        ? supplier
        : _supplierController.selectedSupplier;
    final allReports = _supplierController.createSupplierStatement(
      statementSupplier,
      fullHistory: true,
    );
    if (fromDate == null && startReportKey == null) return allReports;
    return ReportDrawer.forDateRange(
      allReports,
      fromDate: fromDate ?? Jalali(1300, 1, 1),
      toDate: toDate,
      startReportKey: startReportKey,
    );
  }

  Future<
    ({
      List<Report> reports,
      Jalali? fromDate,
      Jalali toDate,
      String? startReportKey,
    })
  >
  _automaticSupplierStatementRange(
    Person supplier, {
    required Jalali toDate,
    Jalali? fallbackFromDate,
    String? fallbackStartReportKey,
  }) async {
    final allReports = await _supplierStatementReports(
      supplier,
      toDate: toDate,
    );
    final settlement = ReportDrawer.lastSettlement(allReports, through: toDate);
    if (settlement == null) {
      final reports = fallbackFromDate == null && fallbackStartReportKey == null
          ? allReports
          : ReportDrawer.forDateRange(
              allReports,
              fromDate: fallbackFromDate ?? Jalali(1300, 1, 1),
              toDate: toDate,
              startReportKey: fallbackStartReportKey,
            );
      return (
        reports: reports,
        fromDate: fallbackFromDate,
        toDate: toDate,
        startReportKey: fallbackStartReportKey,
      );
    }
    final fromDate = AppDate.tryJalali(settlement.date) ?? Jalali.now();
    final startReportKey = ReportDrawer.reportSelectionKey(settlement);
    return (
      reports: ReportDrawer.forDateRange(
        allReports,
        fromDate: fromDate,
        toDate: toDate,
        startReportKey: startReportKey,
      ),
      fromDate: fromDate,
      toDate: toDate,
      startReportKey: startReportKey,
    );
  }

  Future<void> _runSupplierStatementAction(
    Person supplier,
    String action,
  ) async {
    if (_statementBusy) return;
    setState(() {
      _statementBusy = true;
      _statementMenuOpen = false;
    });
    final requestedFromDate = _supplierStatementFromDate;
    final requestedToDate = _supplierStatementToDate ?? Jalali.now();
    final requestedStartReportKey = _supplierStatementStartReportKey;
    try {
      if (action == 'link') {
        // Open the SMS dialog immediately. The report data is prepared by the
        // dialog callbacks so the user does not wait before seeing the send
        // screen.
        final automaticRangeFuture = _automaticSupplierStatementRange(
          supplier,
          toDate: requestedToDate,
          fallbackFromDate: requestedFromDate,
          fallbackStartReportKey: requestedStartReportKey,
        );
        await _sendSupplierStatementLink(
          supplier,
          fromDate: requestedFromDate,
          toDate: requestedToDate,
          startReportKey: requestedStartReportKey,
          automaticRangeFuture: automaticRangeFuture,
        );
        return;
      }

      // انتخاب تأمین‌کننده از لیست به‌صورت غیرهمزمان انجام می‌شود؛ برای ساخت
      // صورتحساب باید دوباره صبر کنیم تا مشتری هم‌شماره و همه اقلامش کامل
      // بارگذاری شده باشند.
      final automaticRange = await _automaticSupplierStatementRange(
        supplier,
        toDate: requestedToDate,
        fallbackFromDate: requestedFromDate,
        fallbackStartReportKey: requestedStartReportKey,
      );
      final fromDate = automaticRange.fromDate;
      final toDate = automaticRange.toDate;
      final startReportKey = automaticRange.startReportKey;
      final reports = automaticRange.reports;
      final statementSupplier = supplier;
      if (reports.isEmpty) {
        if (mounted) {
          Get.snackbar(
            'صورت‌حساب معین',
            'برای بازه انتخاب‌شده تراکنشی وجود ندارد.',
          );
        }
        return;
      }
      final usePdf = ReportDrawer.requiresPdf(reports);
      final shareResult = action == 'share' && usePdf
          ? await ReportDrawer.drawReportForShare(
              reports,
              statementSupplier,
              fromDate: fromDate,
              toDate: toDate,
            )
          : null;
      final path =
          shareResult?.pdfPath ??
          (usePdf
              ? await ReportDrawer.drawReport(
                  reports,
                  statementSupplier,
                  openFile: false,
                  fromDate: fromDate,
                  toDate: toDate,
                )
              : await ReportDrawer.drawReportPng(
                  reports,
                  statementSupplier,
                  fromDate: fromDate,
                  toDate: toDate,
                ));
      if (action == 'share') {
        await _previewAndShareSupplierStatement(
          shareResult?.previewPaths ?? [path],
          path,
        );
      } else if (action == 'print') {
        await AndroidService.printInvoice(
          path,
          'صورت‌حساب ${statementSupplier.name}',
          a4Portrait: true,
        );
      }
    } catch (error, stackTrace) {
      debugPrint('Supplier statement generation failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (mounted) {
        Get.snackbar(
          'خطا در ساخت صورتحساب',
          error.toString(),
          duration: const Duration(seconds: 8),
        );
      }
    } finally {
      if (mounted) setState(() => _statementBusy = false);
    }
  }

  Future<void> _previewAndShareSupplierStatement(
    List<String> previewPaths,
    String sharePath,
  ) async {
    final shouldShare = await showDialog<bool>(
      context: context,
      barrierColor: Colors.black54,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: EdgeInsets.zero,
        child: SizedBox(
          width: MediaQuery.sizeOf(context).width,
          height: MediaQuery.sizeOf(context).height,
          child: Stack(
            children: [
              Positioned.fill(
                child: ListView.separated(
                  padding: EdgeInsets.zero,
                  itemCount: previewPaths.length,
                  itemBuilder: (context, index) {
                    // PdfPageFormat.a4: 595.28 x 841.89 points.
                    const pageAspect = 595.28 / 841.89;
                    final pageWidth = MediaQuery.sizeOf(context).width;
                    final pageHeight = pageWidth / pageAspect;
                    return StatementPreviewPage(
                      path: previewPaths[index],
                      width: pageWidth,
                      height: pageHeight,
                    );
                  },
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 20),
                ),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: IconButton(
                  tooltip: 'بستن',
                  onPressed: () => Navigator.pop(dialogContext),
                  icon: const Icon(Icons.close),
                ),
              ),
              Positioned(
                top: 12,
                left: 12,
                child: IconButton(
                  tooltip: 'باز کردن با نمایشگر اندروید',
                  onPressed: () async {
                    Navigator.pop(dialogContext);
                    try {
                      await AndroidService.openInvoicePreview(sharePath);
                    } catch (error) {
                      if (mounted) {
                        Get.snackbar(
                          'خطا',
                          'باز کردن پیش‌نمایش انجام نشد: $error',
                        );
                      }
                    }
                  },
                  icon: const Icon(Icons.open_in_new),
                ),
              ),
              Positioned(
                right: 16,
                bottom: 18,
                child: FloatingActionButton(
                  heroTag: 'share-statement-preview',
                  tooltip: 'اشتراک‌گذاری',
                  onPressed: () => Navigator.pop(dialogContext, true),
                  child: const Icon(Icons.share_outlined),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (shouldShare == true) {
      await AndroidService.shareInvoice(sharePath);
    }
  }

  Future<void> _sendSupplierStatementLink(
    Person supplier, {
    Jalali? fromDate,
    Jalali? toDate,
    String? startReportKey,
    List<Report>? preparedReports,
    Future<
      ({
        List<Report> reports,
        Jalali? fromDate,
        Jalali toDate,
        String? startReportKey,
      })
    >?
    automaticRangeFuture,
  }) async {
    final uuid = supplier.uuid;
    if (uuid == null || uuid.isEmpty) {
      throw StateError('شناسه تأمین‌کننده برای ساخت لینک موجود نیست.');
    }
    final phone = SmsHelper.mobileRecipient([
      ...supplier.phones
          .where((item) => item.syncStatus != SyncStatus.deleted)
          .map((item) => item.phone),
      supplier.phone,
    ]);
    final smsRemain = _supplierController.unifiedRemainForSupplier(supplier);
    final initialMessage = SmsMessageGenerator.supplierStatementLink(
      supplier,
      extension: 'pdf',
      fromDate: fromDate?.toDateTime(),
      toDate: toDate?.toDateTime(),
      remainOverride: smsRemain,
    );
    if (!mounted) return;
    Future<List<Report>>? preparedReportsFuture;
    var rangeFuture = automaticRangeFuture;
    var reportFromDate = fromDate;
    var reportToDate = toDate;
    Future<
      ({
        List<Report> reports,
        Jalali? fromDate,
        Jalali toDate,
        String? startReportKey,
      })
    >
    prepareAutomaticRange() async {
      final range = await (rangeFuture ??= _automaticSupplierStatementRange(
        supplier,
        toDate: toDate ?? Jalali.now(),
        fallbackFromDate: fromDate,
        fallbackStartReportKey: startReportKey,
      ));
      reportFromDate = range.fromDate;
      reportToDate = range.toDate;
      return range;
    }

    Future<List<Report>> prepareReports() {
      return preparedReportsFuture ??= preparedReports != null
          ? Future<List<Report>>.value(preparedReports)
          : prepareAutomaticRange().then((range) => range.reports);
    }

    Future<String> prepareMessage() async {
      final range = await prepareAutomaticRange();
      return SmsMessageGenerator.supplierStatementLink(
        supplier,
        extension: 'pdf',
        fromDate: range.fromDate?.toDateTime(),
        toDate: range.toDate.toDateTime(),
        remainOverride: _supplierController.unifiedRemainForSupplier(supplier),
      );
    }

    final sent = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => StatementSmsDialog(
        phone: phone,
        message: initialMessage,
        loadMessage: preparedReports == null ? prepareMessage : null,
        loadPageCount: () async {
          final reports = await prepareReports();
          if (reports.isEmpty) {
            throw StateError('برای بازهٔ انتخاب‌شده تراکنشی وجود ندارد.');
          }
          return ReportDrawer.pageCountForReports(reports);
        },
        uploadReport: () async {
          final reports = await prepareReports();
          if (reports.isEmpty) {
            throw StateError('برای بازهٔ انتخاب‌شده تراکنشی وجود ندارد.');
          }
          final path = await ReportDrawer.drawReport(
            reports,
            supplier,
            openFile: false,
            fromDate: reportFromDate,
            toDate: reportFromDate == null ? null : reportToDate,
          );
          return Get.find<PersonController>().uploadReport(uuid, path);
        },
      ),
    );
    if (mounted && sent == true) {
      Get.snackbar('ارسال شد', 'لینک صورت‌حساب ارسال شد.');
    }
  }

  double _supplierHeaderHeight() {
    final supplier = _supplierController.selectedSupplier;
    final hasMatchedCustomer =
        _supplierController.matchedCustomerForSupplier(supplier) != null;
    final isMerged = _supplierController.linkedCustomer != null;

    // The merged account shows two extra transaction rows. Independent
    // suppliers should not keep the same fixed empty space under the card.
    if (isMerged) return 470;
    if (hasMatchedCustomer) return 330;
    return 235;
  }

  _supplierInfo(Person person) {
    _requestSupplierFactories(person);
    final matchedCustomer = _supplierController.matchedCustomerForSupplier(
      person,
    );
    final accountCustomer =
        _supplierController.linkedCustomer ?? matchedCustomer;
    final independent = _supplierController.isSupplierCustomerIndependent(
      person,
    );
    // برای مانده عمومی و تسویه، حساب مشتریِ هم‌شماره با حساب تأمین‌کننده
    // تهاتر می‌شود؛ جزئیات تراکنش‌های دو حساب همچنان جدا باقی می‌ماند.
    final supplierRemain = _supplierController.unifiedRemainForSupplier(person);
    final unifiedReceive =
        person.summary.totalReceive +
        (_supplierController.linkedCustomer?.summary.totalReceive ?? 0);
    final unifiedPay =
        person.summary.totalPay +
        (_supplierController.linkedCustomer?.summary.totalPay ?? 0);
    return Container(
      margin: const EdgeInsets.symmetric(
        vertical: AppDimensions.medium,
        horizontal: AppDimensions.large,
      ),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_SupplierPalette.cream, Color(0xFFF1E8DB)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _SupplierPalette.gold, width: 1.1),
        boxShadow: const [
          BoxShadow(
            color: Color(0x60000000),
            blurRadius: 18,
            spreadRadius: 0,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          const Positioned(
            top: -48,
            right: -38,
            child: _SupplierCornerAccent(width: 150, height: 110),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              vertical: AppDimensions.medium,
              horizontal: AppDimensions.small,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Align(
                  alignment: Alignment.center,
                  child: TextButton(
                    onPressed: _statementBusy
                        ? null
                        : _toggleSupplierStatementActions,
                    onLongPress: _statementBusy
                        ? null
                        : () => _chooseSupplierStatementRange(person),
                    style: TextButton.styleFrom(
                      minimumSize: Size.zero,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimensions.small,
                        vertical: 2,
                      ),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: _statementBusy
                        ? const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                              SizedBox(width: 8),
                              Text(
                                'در حال آماده‌سازی صورتحساب…',
                                style: TextStyle(fontSize: 14),
                              ),
                            ],
                          )
                        : Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'صورت‌حساب معین',
                                style: TextStyle(
                                  color: _SupplierPalette.ink,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Container(
                                width: 88,
                                height: 2,
                                decoration: BoxDecoration(
                                  color: _SupplierPalette.gold,
                                  borderRadius: BorderRadius.circular(99),
                                ),
                              ),
                              if (_supplierStatementFromDate != null)
                                Text(
                                  'از ${_supplierStatementFromDate!.day}/${_supplierStatementFromDate!.month}/${_supplierStatementFromDate!.year} '
                                  'تا ${(_supplierStatementToDate ?? Jalali.now()).day}/'
                                  '${(_supplierStatementToDate ?? Jalali.now()).month}/'
                                  '${(_supplierStatementToDate ?? Jalali.now()).year}',
                                  style: const TextStyle(
                                    color: Color(0xFF3F51B5),
                                    fontSize: 11,
                                  ),
                                ),
                              if (_supplierStatementStartReportTitle != null)
                                Text(
                                  'شروع از: $_supplierStatementStartReportTitle',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Color(0xFF3F51B5),
                                    fontSize: 11,
                                  ),
                                ),
                            ],
                          ),
                  ),
                ),
                if (_statementMenuOpen) ...[
                  const SizedBox(height: AppDimensions.small),
                  Center(
                    child: TextButton.icon(
                      onPressed: _statementBusy
                          ? null
                          : () => _chooseSupplierStatementRange(person),
                      icon: const Icon(Icons.date_range_outlined, size: 20),
                      label: Text(
                        _supplierStatementFromDate == null
                            ? 'انتخاب تاریخ شروع؛ پایان: امروز'
                            : 'از ${_supplierStatementFromDate!.day}/${_supplierStatementFromDate!.month}/${_supplierStatementFromDate!.year} '
                                  'تا ${(_supplierStatementToDate ?? Jalali.now()).day}/${(_supplierStatementToDate ?? Jalali.now()).month}/${(_supplierStatementToDate ?? Jalali.now()).year}',
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.center,
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      spacing: AppDimensions.small,
                      children: [
                        TextButton.icon(
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          onPressed: _statementBusy
                              ? null
                              : () =>
                                    _runSupplierStatementAction(person, 'link'),
                          icon: const Icon(Icons.link, size: 20),
                          label: Text(
                            'لینک',
                            style: AppTheme.titleSmall(context).copyWith(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        TextButton.icon(
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          onPressed: _statementBusy
                              ? null
                              : () => _runSupplierStatementAction(
                                  person,
                                  'share',
                                ),
                          icon: const Icon(Icons.share_outlined, size: 20),
                          label: Text(
                            'اشتراک',
                            style: AppTheme.titleSmall(context).copyWith(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        TextButton.icon(
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          onPressed: _statementBusy
                              ? null
                              : () => _runSupplierStatementAction(
                                  person,
                                  'print',
                                ),
                          icon: const Icon(Icons.print_outlined, size: 20),
                          label: Text(
                            'چاپ',
                            style: AppTheme.titleSmall(context).copyWith(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: AppDimensions.large),
                if (accountCustomer != null) ...[
                  _supplierCustomerAccountMode(
                    person,
                    accountCustomer,
                    independent: independent,
                  ),
                  const SizedBox(height: AppDimensions.medium),
                ],
                if (_supplierController.linkedCustomer != null) ...[
                  _linkedProfileRow(
                    title: 'فروش (از طریق فاکتور)',
                    amount: _monthMoneyText(
                      _supplierController.linkedCustomer!.summary.totalSell,
                    ),
                    onTap: _openLinkedCustomer,
                  ),
                  _linkedProfileRow(
                    title: 'باقیمانده فروش فاکتورها',
                    amount: _monthMoneyText(
                      _supplierController.linkedCustomer!.summary.remain,
                    ),
                    onTap: _openLinkedCustomer,
                  ),
                ],
                AmountItemHorizontal(
                  title: 'کل خرید',
                  amount: _monthMoneyText(person.summary.totalBuy),
                  titleColor: _SupplierPalette.navy,
                  amountColor: _SupplierPalette.navy,
                ),
                AmountItemHorizontal(
                  title: 'کل دریافت',
                  amount: _monthMoneyText(unifiedReceive),
                  titleColor: _SupplierPalette.receive,
                  amountColor: _SupplierPalette.receive,
                ),
                AmountItemHorizontal(
                  title: 'کل پرداخت',
                  amount: _monthMoneyText(unifiedPay),
                  titleColor: _SupplierPalette.payment,
                  amountColor: _SupplierPalette.payment,
                ),
                const Divider(color: Color(0x40A88756), height: 18),
                const SizedBox(height: AppDimensions.small),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Text(
                            'مانده قابل پرداخت',
                            style: AppTheme.titleSmall(context).copyWith(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: AppDimensions.small),
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerRight,
                              child: RemainStatus(
                                remain: supplierRemain,
                                statusReverse: true,
                                fontSize: 13,
                                showStatus: true,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppDimensions.small),
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        backgroundColor: _SupplierPalette.copper,
                        foregroundColor: Colors.white,
                        side: const BorderSide(
                          color: _SupplierPalette.gold,
                          width: 1,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () {
                        // در تسویه‌ی مشترک، مانده‌ی مشتریِ هم‌شماره باید با مانده‌ی
                        // تأمین‌کننده تهاتر شود؛ اما این مقدار نباید مانده‌ی مستقل
                        // حساب تأمین‌کننده یا صورتحساب او را تغییر دهد.
                        final settlementRemain = supplierRemain;
                        if (settlementRemain == 0) {
                          Get.snackbar('تسویه', 'مانده خالص این حساب صفر است.');
                          return;
                        }
                        final keepFinancialTab = _tabController.index == 1;
                        PayDialogs.addPay(
                          context,
                          person: _supplierController.selectedSupplier,
                          isReceive: false,
                          amount: settlementRemain,
                          balanceOverride: settlementRemain,
                          allowCustomerDiscount: true,
                          isSupplierDiscount: true,
                          isSupplier: true,
                        ).then((value) async {
                          await _supplierController.selectSupplier(
                            _supplierController.selectedSupplier,
                          );
                          if (mounted &&
                              keepFinancialTab &&
                              _tabController.index != 1) {
                            _tabController.animateTo(1);
                          }
                        });
                      },
                      icon: const Icon(Icons.clear_all, size: 20),
                      label: Text(
                        'تسویه',
                        style: AppTheme.titleSmall(
                          context,
                        ).copyWith(fontSize: 13, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _supplierFactoriesCard() {
    if (_supplierFactories.isEmpty) return const SizedBox.shrink();

    final visibleFactories = _supplierFactoriesExpanded
        ? _supplierFactories
        : _supplierFactories.take(1);

    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: AppDimensions.large,
        vertical: AppDimensions.medium,
      ),
      elevation: 5,
      shadowColor: const Color(0x55000000),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.business_outlined,
                  color: _SupplierPalette.copper,
                ),
                const SizedBox(width: 6),
                Text(
                  'شرکت‌های این تأمین‌کننده',
                  style: AppTheme.titleSmall(context).copyWith(
                    color: _SupplierPalette.ink,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ...visibleFactories.map(
              (factory) => ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.factory_outlined, size: 20),
                title: Text(
                  factory.name,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: factory.address?.trim().isNotEmpty == true
                    ? Text(
                        factory.address!.trim(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      )
                    : const Text('آدرس ثبت نشده است'),
                onTap: factory.address?.trim().isNotEmpty == true
                    ? () async {
                        await Clipboard.setData(
                          ClipboardData(text: factory.address!.trim()),
                        );
                        Get.snackbar(
                          'آدرس',
                          'آدرس در کلیپ‌بورد کپی شد.',
                          snackPosition: SnackPosition.BOTTOM,
                        );
                      }
                    : null,
              ),
            ),
            if (_supplierFactories.length > 1)
              Align(
                alignment: Alignment.center,
                child: TextButton.icon(
                  onPressed: () => setState(
                    () => _supplierFactoriesExpanded =
                        !_supplierFactoriesExpanded,
                  ),
                  icon: Icon(
                    _supplierFactoriesExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                  ),
                  label: Text(
                    _supplierFactoriesExpanded
                        ? 'نمایش کمتر'
                        : 'نمایش همه شرکت‌ها',
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _supplierCustomerAccountMode(
    Person supplier,
    Person customer, {
    required bool independent,
  }) {
    final supplierRemain = supplier.summary.remain;
    final customerRemain = customer.summary.remain;
    final combinedRemain = supplierRemain + customerRemain;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: independent ? const Color(0xFFFFF8E8) : const Color(0xFFEAF7EC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: independent
              ? const Color(0xFFD6A94A)
              : const Color(0xFF74B57A),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      independent ? 'حساب‌های مستقل' : 'تأمین‌کننده/مشتری',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      independent
                          ? 'مانده و صورتحساب دو حساب جدا محاسبه می‌شود.'
                          : 'مانده دو حساب با هم محاسبه می‌شود.',
                      style: const TextStyle(fontSize: 10),
                    ),
                  ],
                ),
              ),
              Text(
                independent ? 'مستقل' : 'ادغام',
                style: const TextStyle(fontSize: 11),
              ),
              Switch(
                value: independent,
                onChanged: (value) async {
                  await _supplierController.setSupplierCustomerIndependent(
                    supplier,
                    value,
                  );
                  if (mounted) setState(() {});
                },
              ),
            ],
          ),
          const Divider(height: 12),
          _accountRemainRow(
            'مانده مستقل تأمین‌کننده',
            supplierRemain,
            statusReverse: true,
          ),
          _accountRemainRow(
            'مانده مستقل مشتری',
            customerRemain,
            color: AppColors.link,
          ),
          const SizedBox(height: 4),
          if (independent)
            const Align(
              alignment: Alignment.centerRight,
              child: Text(
                'نتیجه: هر حساب مستقل است و با دیگری تهاتر نمی‌شود.',
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
              ),
            )
          else
            _accountRemainRow(
              'نتیجه مشترک',
              combinedRemain,
              statusReverse: true,
              bold: true,
            ),
        ],
      ),
    );
  }

  Widget _accountRemainRow(
    String title,
    int remain, {
    bool statusReverse = false,
    bool bold = false,
    Color? color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 10,
                fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ),
          RemainStatus(
            remain: remain,
            statusReverse: statusReverse,
            fontSize: 11,
            color: color,
            showStatus: false,
          ),
        ],
      ),
    );
  }

  Widget _linkedProfileRow({
    required String title,
    required String amount,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.zero,
          child: Row(
            children: [
              Expanded(
                child: AmountItemHorizontal(
                  title: title,
                  amount: amount,
                  titleColor: AppColors.link,
                  amountColor: AppColors.link,
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_left, size: 20, color: AppColors.link),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openLinkedCustomer() async {
    final customer = _supplierController.linkedCustomer;
    if (customer == null) return;
    await _personController.selectPerson(person: customer);
    await _invoiceController.selectCustomer(customer);
    if (!mounted) return;
    _mainController.to(ScreenNames.customer);
  }

  void _requestSupplierFactories(Person person) {
    final supplierUuid = person.uuid;
    if (supplierUuid == null || supplierUuid.isEmpty) return;
    if (_factoryListSupplierUuid == supplierUuid) return;
    _factoryListSupplierUuid = supplierUuid;
    _supplierFactories = const [];
    _supplierFactoriesExpanded = false;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadSupplierFactories(person);
    });
  }

  Future<void> _loadSupplierFactories(Person person) async {
    final supplierUuid = person.uuid;
    if (supplierUuid == null || supplierUuid.isEmpty) return;
    await Future.wait([
      _wareController.loadFactorySupplierPreferences(),
      _wareController.loadFactories(),
    ]);
    final factoryUuids = await _wareController.factoriesForSupplier(
      supplierUuid,
    );
    if (!mounted || _factoryListSupplierUuid != supplierUuid) return;
    setState(() {
      _supplierFactories = _wareController.factories
          .where((factory) => factoryUuids.contains(factory.uuid))
          .toList();
    });
  }

  void _editSupplierFactory(Factory factory) {
    WareDialogs.addFactory(
      context,
      factory: factory,
      then: (updatedFactory) async {
        await _wareController.saveFactory(updatedFactory);
        await _loadSupplierFactories(_supplierController.selectedSupplier);
      },
    );
  }

  Future<void> _editSupplier(Person person) async {
    await Get.find<PersonController>().selectPerson(
      person: person,
      personRole: PersonRole(role: PersonRole.supplier),
    );
    if (!mounted) return;
    _mainController.to(ScreenNames.personEdit);
  }

  invoiceSelectedActions() {
    return Obx(
      () => (_invoiceController.selectedInvoiceCount.value > 0)
          ? Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppDimensions.extraLarge),
                color: AppColors.primaryColor,
                border: Border.all(color: AppColors.primaryColor, width: 3),
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.medium,
              ),
              margin: const EdgeInsets.symmetric(
                vertical: AppDimensions.extraLarge,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_invoiceController.selectedInvoiceCount.value > 0)
                        InkWell(
                          onTap: () => InvoiceDialogs.deleteSelectedFactors(
                            context,
                            then: _invoiceController.deleteAllSelectedInvoices,
                          ),
                          child: const Icon(Icons.delete),
                        ),
                      if (_invoiceController.selectedInvoiceCount.value > 0)
                        Checkbox(
                          value: _invoiceController.allInvoicesIsSelected,
                          onChanged: (v) =>
                              _invoiceController.selectAllInvoice(),
                        ),
                    ],
                  ),
                  Text(
                    "${_invoiceController.selectedInvoiceCount.value} ${AppStrings.invoiceIsSelected}",
                  ),
                ],
              ),
            )
          : Container(),
    );
  }
}

class _SupplierPaymentInfoCard extends StatefulWidget {
  const _SupplierPaymentInfoCard({
    super.key,
    required this.supplierUuid,
    required this.supplierName,
  });

  final String? supplierUuid;
  final String supplierName;

  @override
  State<_SupplierPaymentInfoCard> createState() =>
      _SupplierPaymentInfoCardState();
}

class _SupplierPaymentInfoCardState extends State<_SupplierPaymentInfoCard> {
  final _fullNameLabelController = TextEditingController();
  final _cardLabelController = TextEditingController(text: 'شماره کارت');
  final _shebaLabelController = TextEditingController(text: 'شماره شبا');
  final _nationalIdLabelController = TextEditingController(text: 'شماره ملی');
  final _cardController = TextEditingController();
  final _shebaController = TextEditingController();
  final _nationalIdController = TextEditingController();
  final _fullNameController = TextEditingController();
  bool _loading = true;
  bool _saving = false;
  bool _locked = false;
  bool _showDefaultRow = false;
  final List<_ExtraPaymentRow> _extraRows = [];
  final Map<TextEditingController, FocusNode> _focusNodes = {};
  Timer? _saveAfterFocusLossTimer;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    if (!_loading) {
      unawaited(_persistCurrentInfo());
    }
    _fullNameLabelController.dispose();
    _cardLabelController.dispose();
    _shebaLabelController.dispose();
    _nationalIdLabelController.dispose();
    _cardController.dispose();
    _shebaController.dispose();
    _nationalIdController.dispose();
    _fullNameController.dispose();
    for (final row in _extraRows) {
      row.dispose();
    }
    _saveAfterFocusLossTimer?.cancel();
    for (final node in _focusNodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    final uuid = widget.supplierUuid;
    if (uuid == null || uuid.isEmpty) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    final info = await SupplierPaymentInfoService.load(uuid);
    if (!mounted || uuid != widget.supplierUuid) return;
    _fullNameLabelController.text = info.fullNameLabel;
    _cardLabelController.text = info.cardNumberLabel;
    _shebaLabelController.text = info.shebaNumberLabel;
    _nationalIdLabelController.text = info.nationalIdLabel;
    _cardController.text = _englishDigits(info.cardNumber);
    _shebaController.text = _englishDigits(info.shebaNumber);
    _nationalIdController.text = _englishDigits(info.nationalId);
    _fullNameController.text = _englishDigits(info.fullName);
    _extraRows
      ..clear()
      ..addAll(
        info.extraRows.map(
          (row) => _ExtraPaymentRow(
            name: row.name,
            label: row.label,
            value: _englishDigits(row.value),
          ),
        ),
      );
    for (final legacy in [
      (label: info.cardNumberLabel, value: info.cardNumber),
      (label: info.shebaNumberLabel, value: info.shebaNumber),
      (label: info.nationalIdLabel, value: info.nationalId),
    ]) {
      if (legacy.value.trim().isNotEmpty &&
          !_extraRows.any(
            (row) =>
                row.label.text.trim() == legacy.label.trim() &&
                row.value.text.trim() == legacy.value.trim(),
          )) {
        _extraRows.add(
          _ExtraPaymentRow(label: legacy.label, value: legacy.value),
        );
      }
    }
    setState(() {
      _loading = false;
      _locked = _hasNumericValues;
    });
  }

  bool get _hasNumericValues =>
      _extraRows.any((row) => row.value.text.trim().isNotEmpty);

  Future<void> _addExtraRow() async {
    final name = TextEditingController();
    final title = TextEditingController();
    final number = TextEditingController();
    final formKey = GlobalKey<FormState>();
    try {
      final result = await showDialog<({String name, String title, String number})>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Center(
            child: Text('ثبت اطلاعات بانکی', textAlign: TextAlign.center),
          ),
          content: Directionality(
            textDirection: TextDirection.rtl,
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                TextFormField(
                  controller: name,
                  textAlign: TextAlign.right,
                  textDirection: TextDirection.rtl,
                  decoration: const InputDecoration(labelText: 'نام'),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'نام را وارد کنید'
                      : null,
                ),
                Autocomplete<String>(
                  initialValue: TextEditingValue(text: title.text),
                  optionsBuilder: (textEditingValue) {
                    const suggestions = <String>[
                      'کدملی',
                      'شماره شبا',
                      'شماره کارت',
                    ];
                    final query = textEditingValue.text.trim();
                    if (query.isEmpty) return suggestions;
                    return suggestions.where(
                      (suggestion) => suggestion.contains(query),
                    );
                  },
                  onSelected: (value) => title.text = value,
                  fieldViewBuilder: (
                    context,
                    textEditingController,
                    focusNode,
                    onFieldSubmitted,
                  ) {
                    return TextFormField(
                      controller: textEditingController,
                      focusNode: focusNode,
                      textAlign: TextAlign.right,
                      textDirection: TextDirection.rtl,
                      decoration: const InputDecoration(labelText: 'عنوان'),
                      onChanged: (value) => title.text = value,
                      onFieldSubmitted: (_) => onFieldSubmitted(),
                      validator: (value) =>
                          value == null || value.trim().isEmpty
                              ? 'عنوان را وارد کنید'
                              : null,
                    );
                  },
                ),
                TextFormField(
                  controller: number,
                  textAlign: TextAlign.right,
                  textDirection: TextDirection.rtl,
                  decoration: const InputDecoration(labelText: 'شماره'),
                  keyboardType: TextInputType.number,
                  inputFormatters: [_EnglishDigitsFormatter()],
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'شماره را وارد کنید'
                      : null,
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
            TextButton(
              onPressed: () {
                final form = formKey.currentState;
                if (form == null || !form.validate()) return;
                Navigator.pop(context, (
                  name: name.text.trim(),
                  title: title.text.trim(),
                  number: number.text.trim(),
                ));
              },
              child: const Text('ذخیره'),
            ),
          ],
        ),
      );
      if (result == null || !mounted) return;
      setState(() {
        _extraRows.add(_ExtraPaymentRow(
          name: result.name,
          label: result.title,
          value: result.number,
        ));
      });
      await _save();
    } finally {
      name.dispose();
      title.dispose();
      number.dispose();
    }
  }

  Future<void> _removeExtraRow(_ExtraPaymentRow row) async {
    if (_locked) return;
    setState(() {
      _extraRows.remove(row);
      row.dispose();
    });
    await _save();
  }

  FocusNode _focusNodeFor(TextEditingController controller) {
    final existing = _focusNodes[controller];
    if (existing != null) return existing;
    final node = FocusNode();
    node.addListener(_scheduleSaveAfterFocusLoss);
    _focusNodes[controller] = node;
    return node;
  }

  void _scheduleSaveAfterFocusLoss() {
    _saveAfterFocusLossTimer?.cancel();
    _saveAfterFocusLossTimer = Timer(const Duration(milliseconds: 250), () {
      if (!mounted || _loading || _locked || _saving) return;
      if (_focusNodes.values.any((node) => node.hasFocus)) return;
      unawaited(_save());
    });
  }

  Future<void> _save() async {
    final uuid = widget.supplierUuid;
    if (uuid == null || uuid.isEmpty) return;
    if (_showDefaultRow &&
        _fullNameLabelController.text.trim().isEmpty &&
        _fullNameController.text.trim().isEmpty) {
      setState(() => _showDefaultRow = false);
    }
    final emptyRows = _extraRows
        .where(
          (row) =>
              row.name.text.trim().isEmpty &&
              row.label.text.trim().isEmpty &&
              row.value.text.trim().isEmpty,
        )
        .toList();
    for (final row in emptyRows) {
      row.dispose();
    }
    _extraRows.removeWhere(emptyRows.contains);
    setState(() => _saving = true);
    try {
      await _persistCurrentInfo();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(content: Text('ذخیره اطلاعات انجام نشد')),
          );
      }
    }
    if (!mounted) return;
    setState(() {
      _saving = false;
      _locked = _hasNumericValues;
    });
  }

  Future<void> _persistCurrentInfo() async {
    final uuid = widget.supplierUuid;
    if (uuid == null || uuid.isEmpty) return;
    await SupplierPaymentInfoService.save(
      uuid,
      SupplierPaymentInfo(
        fullNameLabel: _fullNameLabelController.text,
        cardNumberLabel: _cardLabelController.text,
        shebaNumberLabel: _shebaLabelController.text,
        nationalIdLabel: _nationalIdLabelController.text,
        cardNumber: _cardController.text,
        shebaNumber: _shebaController.text,
        nationalId: _nationalIdController.text,
        fullName: _fullNameController.text,
        extraRows: _extraRows
            .map(
              (row) => SupplierPaymentExtraRow(
                name: row.name.text,
                label: row.label.text,
                value: row.value.text,
              ),
            )
            .toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: _loading
          ? const SizedBox(
              height: 80,
              child: Center(child: CircularProgressIndicator()),
            )
          : ExpansionTile(
              initiallyExpanded: false,
              tilePadding: const EdgeInsets.symmetric(horizontal: 16),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              title: const Text(
                'اطلاعات تامین کننده',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              subtitle: const FittedBox(
                alignment: Alignment.centerRight,
                fit: BoxFit.scaleDown,
                child: Text(
                  'اطلاعات مورد نیاز جهت واریز وجه و ثبت چک',
                  maxLines: 1,
                  softWrap: false,
                  style: TextStyle(color: Colors.black54, fontSize: 10),
                ),
              ),
              controlAffinity: ListTileControlAffinity.leading,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'افزودن آیتم',
                    icon: const Icon(Icons.add),
                    onPressed: _addExtraRow,
                  ),
                  const SizedBox(width: 4),
                  IconButton(
                    tooltip: _locked ? 'باز کردن قفل برای ویرایش' : 'قفل کردن اطلاعات',
                    icon: Icon(_locked ? Icons.lock_outline : Icons.lock_open_outlined),
                    onPressed: () => setState(() => _locked = !_locked),
                  ),
                ],
              ),
              children: [
                const SizedBox(height: 14),
                ..._extraRows.map(
                  (row) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: _stackedField(
                            row.value,
                            row.name,
                            Icons.person_outline,
                            ltr: true,
                            numeric: true,
                            copyable: true,
                            copyTitle: row.label,
                            bottomLabel: row.label,
                          ),
                        ),
                        if (!_locked)
                          IconButton(
                            tooltip: 'حذف اطلاعات',
                            icon: const Icon(Icons.delete_outline),
                            color: Colors.redAccent,
                            onPressed: () => _removeExtraRow(row),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
      );
  }

  Widget _field(
    TextEditingController controller,
    IconData icon, {
    bool ltr = false,
    String? hint,
    bool copyable = false,
    bool numeric = false,
    bool outlined = true,
    TextEditingController? copyTitle,
  }) {
    Future<void> copyValue() async {
      final value = _englishDigits(controller.text.trim());
      if (value.isEmpty) return;
      await Clipboard.setData(ClipboardData(text: value));
      if (!mounted) return;
      final title = copyTitle?.text.trim() ?? '';
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('${title.isEmpty ? 'شماره' : title} کپی شد'),
            duration: const Duration(seconds: 2),
          ),
        );
    }

    return TextField(
      controller: controller,
      focusNode: _focusNodeFor(controller),
      readOnly: _locked,
      keyboardType: numeric ? TextInputType.number : TextInputType.text,
      inputFormatters: numeric ? [_EnglishDigitsFormatter()] : null,
      style: numeric ? const TextStyle(fontFamily: 'Roboto') : null,
      textDirection: ltr ? TextDirection.ltr : TextDirection.rtl,
      textAlign: ltr ? TextAlign.left : TextAlign.right,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon),
        suffixIcon: copyable
            ? IconButton(
                tooltip: 'کپی',
                icon: const Icon(Icons.copy_outlined),
                onPressed: copyValue,
              )
            : null,
        isDense: true,
        border: outlined ? const OutlineInputBorder() : InputBorder.none,
      ),
      onTap: copyable ? copyValue : null,
    );
  }

  Widget _stackedField(
    TextEditingController controller,
    TextEditingController labelController,
    IconData icon, {
    bool ltr = false,
    String? hint,
    bool copyable = false,
    bool numeric = false,
    TextEditingController? copyTitle,
    TextEditingController? bottomLabel,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(8, 4, 8, 2),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.black26),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: _field(
                      controller,
                      icon,
                      ltr: ltr,
                      hint: hint,
                      copyable: copyable,
                      numeric: numeric,
                      outlined: false,
                      copyTitle: copyTitle,
                    ),
                  ),
                  Positioned(
                    top: -13,
                    right: 10,
                    child: Container(
                      color: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      width: 170,
                      child: TextField(
                        controller: labelController,
                        focusNode: _focusNodeFor(labelController),
                        readOnly: _locked,
                        keyboardType: TextInputType.text,
                        textAlign: TextAlign.right,
                        decoration: const InputDecoration(
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(horizontal: 4),
                          border: InputBorder.none,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (bottomLabel != null)
                TextField(
                  controller: bottomLabel,
                  focusNode: _focusNodeFor(bottomLabel),
                  readOnly: _locked,
                  textAlign: TextAlign.right,
                  decoration: const InputDecoration(
                    isDense: true,
                    hintText: 'عنوان',
                    contentPadding: EdgeInsets.symmetric(horizontal: 4),
                    border: InputBorder.none,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ExtraPaymentRow {
  _ExtraPaymentRow({String name = '', String label = '', String value = ''})
      : name = TextEditingController(text: name),
        label = TextEditingController(text: label),
        value = TextEditingController(text: value);

  final TextEditingController name;
  final TextEditingController label;
  final TextEditingController value;

  void dispose() {
    name.dispose();
    label.dispose();
    value.dispose();
  }
}

class _SupplierBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final background = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFEAF0FF), Color(0xFFF6F9FF)],
      ).createShader(rect);
    canvas.drawRect(rect, background);

    final path = Path()
      ..moveTo(size.width * .98, 0)
      ..cubicTo(
        size.width * .78,
        size.height * .12,
        size.width * .72,
        size.height * .32,
        size.width * .34,
        size.height * .48,
      );
    final line = Paint()
      ..color = const Color(0x402F6FB0)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawPath(path, line);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _SupplierCornerAccent extends StatelessWidget {
  final double width;
  final double height;

  const _SupplierCornerAccent({required this.width, required this.height});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(painter: _SupplierCornerPainter()),
    );
  }
}

class _SupplierCornerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint()..color = const Color(0x26984924);
    final shape = Path()
      ..moveTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..cubicTo(
        size.width * .66,
        size.height * .74,
        size.width * .36,
        size.height * .36,
        0,
        0,
      )
      ..close();
    canvas.drawPath(shape, fill);

    final curve = Paint()
      ..color = const Color(0xB8C9A35E)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final accent = Path()
      ..moveTo(size.width, size.height * .14)
      ..cubicTo(
        size.width * .72,
        size.height * .22,
        size.width * .48,
        size.height * .54,
        size.width * .16,
        size.height,
      );
    canvas.drawPath(accent, curve);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// کلاس کمکی برای ثابت نگه داشتن TabBar
class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar _tabBar;

  _SliverAppBarDelegate(this._tabBar);

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      color: const Color(0xFFDCE8FA),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xFFF7FAFF),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFB9CDEF), width: .8),
        ),
        child: _tabBar,
      ),
    );
  }

  @override
  double get maxExtent => _tabBar.preferredSize.height + 16;

  @override
  double get minExtent => _tabBar.preferredSize.height + 16;

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return false;
  }
}

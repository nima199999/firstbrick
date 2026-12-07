import 'dart:math' as math;

import 'package:get/get.dart' as getx;
import 'package:khesht/local/dao/invoice_dao.dart';
import 'package:khesht/local/dao/invoice_detail_dao.dart';
import 'package:khesht/local/dao/person_dao.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/local/models/person.dart';
import 'package:khesht/models/address_model.dart';
import 'package:khesht/models/category_model.dart';
import 'package:khesht/models/color_model.dart';
import 'package:khesht/models/factory_model.dart';
import 'package:khesht/models/invoice_detail_model.dart';
import 'package:khesht/models/person_model.dart';
import 'package:khesht/models/phone_model.dart';
import 'package:khesht/models/submit_model.dart';
import 'package:khesht/models/ware_model.dart';
import 'package:khesht/services/basic_api_service.dart';
import 'package:khesht/services/invoice_drawer.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:khesht/utils/build_mode.dart';

import '../models/invoice_model.dart';

import 'package:khesht/models/daily_sales_summary.dart';

class InvoiceRepository {
  late BasicApiService<Invoice> _invoiceService;
  late BasicApiService<InvoiceDetail> _invoiceDetailService;
  final InvoiceDao _invoiceDao;
  final PersonDao _personDao;
  final InvoiceDetailDao _invoiceDetailDao;
  int? _lastReservedInvoiceId;
  Future<void>? _invoiceIdInitialization;

  InvoiceRepository(this._invoiceDao, this._invoiceDetailDao, this._personDao) {
    _invoiceService = BasicApiService<Invoice>("invoice", Invoice.fromJson);
    _invoiceDetailService = BasicApiService<InvoiceDetail>(
      "invoice_detail",
      InvoiceDetail.fromJson,
    );
  }

  /// Invoice details are unique by invoice, ware and color. Older server
  /// responses can contain the same line more than once with different UUIDs;
  /// keep one line and combine its quantity before it reaches the UI.
  static List<InvoiceDetail> mergeDuplicateDetails(
    Iterable<InvoiceDetail> details,
  ) {
    final merged = <String, InvoiceDetail>{};
    final result = <InvoiceDetail>[];

    for (final detail in details) {
      final invoiceUuid = detail.invoiceUuid.trim();
      final wareUuid = detail.wareUuid.trim();
      final colorUuid = (detail.colorUuid ?? detail.color?.uuid ?? '').trim();

      // Keep malformed rows untouched. They cannot be safely matched to a
      // different line and should remain visible for later repair/sync.
      if (invoiceUuid.isEmpty || wareUuid.isEmpty) {
        result.add(detail);
        continue;
      }

      // Deleted rows are retained for sync and must not be merged with a new
      // active row that reuses the same product/color.
      if (detail.syncStatus == SyncStatus.deleted ||
          detail.syncStatus == SyncStatus.deletedSynced) {
        result.add(detail);
        continue;
      }

      final key = '$invoiceUuid|$wareUuid|$colorUuid';
      final existing = merged[key];
      if (existing == null) {
        merged[key] = detail;
        result.add(detail);
        continue;
      }

      existing.qty += detail.qty;
      existing.submittedQty += detail.submittedQty;
      existing.row = math.min(existing.row, detail.row);
      if (detail.syncStatus == SyncStatus.pending) {
        existing.syncStatus = SyncStatus.pending;
      }
      for (final submit in detail.submits) {
        if (existing.submits.every((item) => item.uuid != submit.uuid)) {
          existing.submits.add(submit);
        }
      }

      final detailIsNewer = detail.updatedAt != null &&
          (existing.updatedAt == null ||
              detail.updatedAt!.isAfter(existing.updatedAt!));
      if (detailIsNewer) {
        existing.price = detail.price;
        existing.buyPriceSnapshot = detail.buyPriceSnapshot;
        existing.salePriceSnapshot = detail.salePriceSnapshot;
        existing.wareNameSnapshot = detail.wareNameSnapshot;
        existing.wareUnitSnapshot = detail.wareUnitSnapshot;
        existing.wareUnitWeightSnapshot = detail.wareUnitWeightSnapshot;
        existing.wareNumberPerPackSnapshot = detail.wareNumberPerPackSnapshot;
        existing.wareNumberPerMeterSnapshot =
            detail.wareNumberPerMeterSnapshot;
        existing.wareLengthSnapshot = detail.wareLengthSnapshot;
        existing.wareWidthSnapshot = detail.wareWidthSnapshot;
        existing.wareThicknessSnapshot = detail.wareThicknessSnapshot;
        existing.updatedAt = detail.updatedAt;
        existing.ware = detail.ware ?? existing.ware;
        existing.color = detail.color ?? existing.color;
      }
    }

    return result;
  }

  Future<T> transaction<T>(Future<T> Function() action) =>
      _invoiceDao.db.transaction(action);

  ///*******************            توابع دیتابیس               *******************///

  //<editor-fold desc="Invoice">

  Future<List<DailySalesCustomer>> dailyInvoiceCustomers(
    DateTime start,
    DateTime end,
  ) async {
    final rows = await _invoiceDao.dailyInvoiceCustomers(start, end);
    return [
      for (final row in rows)
        DailySalesCustomer(
          uuid: row.uuid,
          name: row.name,
          sales: row.sales,
          profit: 0,
        ),
    ];
  }

  Future<List<DailySalesCustomer>> topCustomersBySales(
    DateTime start,
    DateTime end, {
    int limit = 10,
  }) async {
    final rows = await _invoiceDao.customersBySales(start, end, limit: limit);
    return [
      for (final row in rows)
        DailySalesCustomer(
          uuid: row.uuid,
          name: row.name,
          sales: row.sales,
          profit: 0,
        ),
    ];
  }

  Future<MonthlySalesSummary> salesSummary(DateTime start, DateTime end) async {
    final summary = await _invoiceDao.salesSummary(start, end);
    return MonthlySalesSummary(
      sales: summary.sales,
      invoiceCount: summary.invoiceCount,
    );
  }

  // دریافت یک invoice
  Future<Invoice?> getinvoice(String? uuid) async {
    final invoice = await _invoiceDao.getInvoice(uuid ?? "");
    return invoice != null ? Invoice.fromData(invoice) : null;
  }

  // دریافت لیست invoices
  Future<List<Invoice>> allInvoices() async {
    final allInvoices = await _invoiceDao.getAllInvoice();
    return allInvoices
        .toList()
        .map((record) => Invoice.fromData(record))
        .toList();
  }

  // دریافت لیست invoices
  Future<List<Invoice>> allCompleteInvoices({
    String? marketerUuid,
    List<String>? uuidFilter,
    DateTime? startDate,
    DateTime? endDate,
    bool includeDeliveryQuantities = true,
  }) async {
    final allInvoicesData = await _invoiceDao.allCompleteInvoices(
      marketerUuid: marketerUuid,
      uuidFilter: uuidFilter,
      startDate: startDate,
      endDate: endDate,
    );

    List<Invoice> invoices = [];

    for (var value in allInvoicesData) {
      var invoice = Invoice.fromData(value.invoice);
      value.details.forEach((element) {
        var invoiceDetail = InvoiceDetail.fromData(element.invoiceDetail);
        invoiceDetail.ware = Ware.fromData(element.ware.ware);
        invoiceDetail.ware!.category = Category.fromData(
          element.ware.category.category,
        );
        invoiceDetail.ware!.category!.factory = Factory.fromData(
          element.ware.category.factory,
        );
        invoiceDetail.applyWareSnapshot();
        invoiceDetail.color = element.color == null
            ? null
            : Color.fromData(element.color!);

        invoice.details.add(invoiceDetail);
      });
      if (includeDeliveryQuantities) {
        final storedDelivery = await _invoiceDao.db.submitDao
            .quantitiesByInvoiceLine(invoice.uuid ?? '');
        final deliveryByProduct = await _invoiceDao.db.submitDao
            .invoiceDeliveryQuantities(invoice.uuid ?? '');
        final allocatedByProduct = <(String, String), double>{};
        for (final detail in invoice.details) {
          final storedQty = storedDelivery[detail.uuid] ?? 0;
          final productKey = (
            detail.wareUuid,
            (detail.colorUuid ?? '').trim(),
          );
          final productTotal = deliveryByProduct[productKey] ?? 0;
          final alreadyAllocated = allocatedByProduct[productKey] ?? 0;
          final fallbackQty = (productTotal - alreadyAllocated)
              .clamp(0.0, detail.qty)
              .toDouble();
          detail.submittedQty = storedQty > fallbackQty
              ? storedQty
              : fallbackQty;
          allocatedByProduct[productKey] =
              alreadyAllocated + detail.submittedQty;
        }
      }
      invoice.details = mergeDuplicateDetails(invoice.details);
      invoices.add(invoice);
    }
    invoices.sort((a, b) => b.date.compareTo(a.date));

    return invoices;
  }

  // دریافت لیست invoices
  Future<List<Invoice>> allCustomerInvoices(String customerUuid) async {
    final allInvoicesData = await _invoiceDao.getCompleteInvoicesForCustomer(
      customerUuid,
    );

    List<Invoice> invoices = [];

    for (var value in allInvoicesData) {
      var invoice = Invoice.fromData(value.invoice);
      value.details.forEach((element) {
        var invoiceDetail = InvoiceDetail.fromData(element.invoiceDetail);
        invoiceDetail.ware = Ware.fromData(element.ware.ware);
        invoiceDetail.ware!.category = Category.fromData(
          element.ware.category.category,
        );
        invoiceDetail.ware!.category!.factory = Factory.fromData(
          element.ware.category.factory,
        );
        invoiceDetail.applyWareSnapshot();
        invoiceDetail.color = element.color == null
            ? null
            : Color.fromData(element.color!);

        invoice.details.add(invoiceDetail);
      });
      final storedDelivery = await _invoiceDao.db.submitDao
          .quantitiesByInvoiceLine(invoice.uuid ?? '');
      for (final detail in invoice.details) {
        detail.submittedQty =
            storedDelivery[detail.uuid] ?? 0;
      }
      invoice.details = mergeDuplicateDetails(invoice.details);
      invoices.add(invoice);
    }
    invoices.sort((a, b) => b.date.compareTo(a.date));

    return invoices;
  }

  // دریافت بزرگترین مقدار updated_at از دیتابیس محلی
  Future<DateTime?> getLatestInvoiceUpdatedAt() async {
    return await _invoiceDao.getLatestUpdatedAt();
  }

  // دریافت بزرگترین مقدار updated_at از دیتابیس محلی
  Future<int?> getLatestLocalInvoiceId() async {
    return await _invoiceDao.getLatestId();
  }

  // دریافت رکوردهای نیازمند همگام‌سازی
  Future<List<Invoice>> getInvoicePendingRecords() async {
    final pendingRecords = await _invoiceDao.getPendingRecords();
    return pendingRecords.toList().map((record) {
      print('getInvoicePendingRecords');
      print(record.smsSent);
      return Invoice.fromData(record);
    }).toList();
  }

  //دریافت رکورد های حذف شده
  Future<List<String>> getInvoiceDeletedRecords() async {
    final pendingRecords = await _invoiceDao.getDeletedRecords();
    return pendingRecords.toList().map((record) => record.uuid).toList();
  }

  // تعداد رکوردهای نیازمند همگام‌سازی
  Future<int> getInvoicePendingCount() async {
    var r = await _invoiceDao.getPendingCount();
    return r;
  }

  //گوش دادن به تغییرات بصورت دائمی
  Stream<List<String?>> watchInvoicePendingCount() {
    return _invoiceDao.watchPendingCount();
  }

  // ثبت لیست در دیتابیس
  Future<List<Invoice>> insertInvoices(List<dynamic> invoiceList) async {
    List<InvoiceCompanion> insertInvoice = [];

    for (var invoice in invoiceList) {
      insertInvoice.add(Invoice.toCompanion(invoice));
    }
    if (insertInvoice.isNotEmpty) {
      await _invoiceDao.insertInvoices(insertInvoice);
    }

    return insertInvoice.map((p) => Invoice.fromCompanion(p)).toList();
  }

  //حذف فاکتور
  deleteInvoice(Invoice element) async {
    var result = await _invoiceDao.deleteInvoice(element.uuid ?? "");
    if (result > 0) {
      for (final element in element.details) {
        await deleteInvoiceDetail(element);
      }
    }
  }

  //</editor-fold>

  //<editor-fold desc="InvoiceDetail">

  // دریافت لیست invoiceDetails
  Future<List<InvoiceDetail>> allInvoiceDetails() async {
    final allInvoiceDetails = await _invoiceDetailDao.getAllInvoiceDetail();
    return allInvoiceDetails
        .toList()
        .map((record) => InvoiceDetail.fromData(record))
        .toList();
  }

  //جزئیات یک فاکتور
  Future<List<InvoiceDetail>> getInvoiceDetails(String invoiceUuid) async {
    final allInvoiceDetails = await _invoiceDetailDao.getInvoiceDetails(
      invoiceUuid,
    );
    return mergeDuplicateDetails(allInvoiceDetails
        .toList()
        .map((record) => InvoiceDetail.fromData(record)));
  }

  // دریافت بزرگترین مقدار updated_at از دیتابیس محلی
  Future<DateTime?> getLatestInvoiceDetailUpdatedAt() async {
    return await _invoiceDetailDao.getLatestUpdatedAt();
  }

  // دریافت رکوردهای نیازمند همگام‌سازی
  Future<List<InvoiceDetail>> getInvoiceDetailPendingRecords() async {
    final pendingRecords = await _invoiceDetailDao.getPendingRecords();
    return pendingRecords
        .toList()
        .map((record) => InvoiceDetail.fromData(record))
        .toList();
  }

  //دریافت رکورد های حذف شده
  Future<List<String>> getInvoiceDetailDeletedRecords() async {
    final pendingRecords = await _invoiceDetailDao.getDeletedRecords();
    return pendingRecords.toList().map((record) => record.uuid).toList();
  }

  // تعداد رکوردهای نیازمند همگام‌سازی
  Future<int> getInvoiceDetailPendingCount() async {
    var r = await _invoiceDetailDao.getPendingCount();
    return r;
  }

  //گوش دادن به تغییرات بصورت دائمی
  Stream<int> watchInvoiceDetailPendingCount() {
    return _invoiceDetailDao.watchPendingCount();
  }

  // ثبت لیست در دیتابیس
  Future<List<InvoiceDetail>> insertInvoiceDetails(
    List<dynamic> invoiceDetailList,
  ) async {
    final normalizedDetails = mergeDuplicateDetails(
      invoiceDetailList.cast<InvoiceDetail>(),
    );
    return insertFetchedInvoiceDetails(normalizedDetails);
  }

  /// Keep each server row by UUID so equivalent lines on different pages
  /// are handled consistently by the existing read-side merge.
  Future<List<InvoiceDetail>> insertFetchedInvoiceDetails(
    List<dynamic> invoiceDetailList,
  ) async {
    List<InvoiceDetailCompanion> insertInvoiceDetail = [];

    for (final invoiceDetail in invoiceDetailList.cast<InvoiceDetail>()) {
      insertInvoiceDetail.add(InvoiceDetail.toCompanion(invoiceDetail));
    }
    if (insertInvoiceDetail.isNotEmpty) {
      await _invoiceDetailDao.insertInvoiceDetails(insertInvoiceDetail);
    }

    return insertInvoiceDetail
        .map((p) => InvoiceDetail.fromCompanion(p))
        .toList();
  }

  //حذف جزئیات فاکتور
  Future<int> deleteInvoiceDetail(InvoiceDetail element) =>
      _invoiceDetailDao.deleteInvoiceDetail(element.uuid ?? "");

  //</editor-fold>

  ///*******************            توابع سرور               *******************///
  //<editor-fold desc="Invoice">
  // دریافت لیست جدیدترین تغییرات از سرور و ثبت در دیتابیس
  Future<List<Invoice>> fetchInvoiceObjects(DateTime? latestUpdatedAt) async {
    final remoteInvoice = await _invoiceService.fetchData(
      latestUpdatedAt: latestUpdatedAt,
    );

    final insertedList = await insertInvoices(remoteInvoice);
    return insertedList;
  }

  // ارسال اطلاعات به سرور
  Future<List<Invoice>> syncInvoiceChanges(List<Invoice> pendingRecords) async {
    try {
      // ارسال تغییرات به سرور
      List<Invoice> synced = await _invoiceService.syncWithServer(
        pendingRecords,
        (i) => i.toJson(),
      );

      // به‌روزرسانی وضعیت رکوردها به "synced"
      for (var record in synced) {
        record.syncStatus = SyncStatus.synced;
        record.updatedAt = record.updatedAt ?? DateTime.now();
        record.createdAt = record.createdAt ?? DateTime.now();
        record.syncStatus = SyncStatus.synced;

        // در صورتی که پیامک ارسال شده باشد، تصویر فاکتور باید قبل از اعلام
        // موفقیت همگام‌سازی روی سرور قرار گرفته باشد.
        if (record.smsSent) {
          final uploaded = await _uploadInvoiceImage(record);
          if (!uploaded) {
            throw StateError('تصویر فاکتور روی سرور بارگذاری نشد.');
          }
        }
      }
      await insertInvoices(synced);
      return synced;
    } catch (e) {
      print('Failed to sync changes: $e');
      return [];
    }
  }

  /// Registers the invoice on the server and uploads its printable image.
  ///
  /// This is intentionally separate from the background sync flow because a
  /// customer SMS contains a live URL. The caller must await this method
  /// before sending that SMS.
  Future<bool> prepareInvoiceImageForSms(Invoice invoice) async {
    if (invoice.uuid == null || invoice.uuid!.isEmpty) return false;

    try {
      final synced = await _invoiceService.syncWithServer([
        invoice,
      ], (item) => item.toJson());
      if (synced.isEmpty) return false;

      final record = synced.firstWhere(
        (item) => item.uuid == invoice.uuid,
        orElse: () => synced.first,
      );
      // Keep the in-memory invoice in sync with the server-assigned identity
      // so a later share preview shows the same invoice number as the link.
      invoice.id = record.id;
      invoice.uuid = record.uuid;
      final uploaded = await _uploadInvoiceImage(
        record,
        customerOverride: invoice.customer,
        detailsOverride: invoice.details,
        addressOverride: invoice.address,
        submitsOverride: invoice.submits,
      );
      if (!uploaded) return false;

      record.syncStatus = SyncStatus.synced;
      await insertInvoices([record]);
      return true;
    } catch (error) {
      print('Failed to prepare invoice image for SMS: $error');
      return false;
    }
  }

  Future<bool> _uploadInvoiceImage(
    Invoice record, {
    Person? customerOverride,
    List<InvoiceDetail>? detailsOverride,
    Address? addressOverride,
    List<Submit>? submitsOverride,
  }) async {
    if (record.uuid == null || record.uuid!.isEmpty) return false;

    final useOverrides = customerOverride != null && detailsOverride != null;
    if (useOverrides) {
      record.customer = customerOverride;
      record.address = addressOverride;
      record.details = detailsOverride!
          .where((detail) => detail.syncStatus != SyncStatus.deleted)
          .toList();
      record.submits = submitsOverride != null
          ? List<Submit>.from(submitsOverride)
          : record.submits;
    } else {
      final results = await Future.wait<dynamic>([
        _personDao.personWithPhones(record.customerUuid),
        allCompleteInvoices(uuidFilter: [record.uuid!]),
      ]);
      final personData = results[0] as PersonModel?;
      final detailsData = results[1] as List<Invoice>;
      if (personData?.person == null || detailsData.isEmpty) return false;

      record.customer = Person.fromData(personData!.person!);
      record.customer!.phones.addAll(
        personData.phones.map((item) => Phone.fromData(item)),
      );
      if (record.addressUuid?.isNotEmpty == true) {
        final addressData = await _invoiceDao.addressByUuid(
          record.addressUuid!,
        );
        if (addressData != null) {
          record.address = Address.fromData(addressData);
        }
      }
      record.details = detailsData.first.details
          .where((detail) => detail.syncStatus != SyncStatus.deleted)
          .toList();
    }

    if (record.submits.isEmpty && record.uuid?.isNotEmpty == true) {
      final submitRows = await _invoiceDao.db.submitDao.invoiceSubmits(
        record.uuid!,
      );
      record.submits = [
        for (final row in submitRows)
          if (row.submit != null) Submit.fromData(row.submit!),
      ];
    }

    final path = await InvoiceDrawer.drawTextOnImage(
      record,
      record.customer!,
      openFile: false,
      forPrint: true,
      optimizedForUpload: true,
      allowMultiPagePdf: false,
    );
    return _invoiceService.uploadInvoiceImage(record.uuid!, path);
  }

  // ارسال موارد حذف شده به سرور
  Future<List<String>> syncInvoiceDeleted(List<String> deletedRecords) async {
    try {
      List<String> synced = await _invoiceService.syncDeletedWithServer(
        deletedRecords,
      );

      // در صورتی که حذف در سرور با موفقیت باشد، رکورد کاملا در لوکال هم حذف می شود
      for (var record in synced) {
        await _invoiceDao.deleteInvoice(record);
      }
      return synced;
    } catch (e) {
      getx.Get.snackbar('Error', 'Failed to sync delete: $e');
      return [];
    }
  }

  // ساخت آیدی جدید فاکتور
  Future<int> reserveNextInvoiceId() async {
    _invoiceIdInitialization ??= _initializeInvoiceIdCounter();
    await _invoiceIdInitialization;
    _lastReservedInvoiceId = (_lastReservedInvoiceId ?? 0) + 1;
    return _lastReservedInvoiceId!;
  }

  Future<void> _initializeInvoiceIdCounter() async {
    final localLastId = await getLatestLocalInvoiceId() ?? 0;
    if (isMarketerBuild) {
      _lastReservedInvoiceId = localLastId;
      return;
    }
    var latestId = localLastId;
    try {
      latestId =
          (await _invoiceService.lastInvoiceId().timeout(
                    const Duration(seconds: 2),
                  ) ??
                  localLastId)
              .clamp(localLastId, 0x7fffffff);
    } catch (_) {
      // Keep invoice creation available offline using the highest local ID.
    }
    _lastReservedInvoiceId = latestId;
  }

  //</editor-fold>

  //<editor-fold desc="InvoiceDetail">
  // دریافت لیست جدیدترین تغییرات از سرور و ثبت در دیتابیس
  Future<List<InvoiceDetail>> fetchInvoiceDetailObjects(
    DateTime? latestUpdatedAt,
  ) async {
    final remoteInvoiceDetail = await _invoiceDetailService.fetchData(
      latestUpdatedAt: latestUpdatedAt,
    );

    final insertedList = await insertInvoiceDetails(remoteInvoiceDetail);
    return insertedList;
  }

  // ارسال اطلاعات به سرور
  Future<List<InvoiceDetail>> syncInvoiceDetailChanges(
    List<InvoiceDetail> pendingRecords,
  ) async {
    try {
      // ارسال تغییرات به سرور
      List<InvoiceDetail> synced = await _invoiceDetailService.syncWithServer(
        pendingRecords,
        (i) => i.toJson(),
      );

      // به‌روزرسانی وضعیت رکوردها به "synced"
      for (var record in synced) {
        await _invoiceDetailDao.updateSyncStatus(
          record.uuid ?? "",
          SyncStatus.synced,
          record.updatedAt ?? DateTime.now(),
        );
      }
      return synced;
    } catch (e) {
      print('Failed to sync changes: $e');
      return [];
    }
  }

  // ارسال موارد حذف شده به سرور
  Future<List<String>> syncInvoiceDetailDeleted(
    List<String> deletedRecords,
  ) async {
    try {
      List<String> synced = await _invoiceDetailService.syncDeletedWithServer(
        deletedRecords,
      );

      // در صورتی که حذف در سرور با موفقیت باشد، رکورد کاملا در لوکال هم حذف می شود
      for (var record in synced) {
        await _invoiceDetailDao.deleteInvoiceDetail(record);
      }
      return synced;
    } catch (e) {
      getx.Get.snackbar('Error', 'Failed to sync delete: $e');
      return [];
    }
  }
  //</editor-fold>
}

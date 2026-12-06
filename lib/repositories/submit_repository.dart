import 'package:get/get.dart' as getx;
import 'package:khesht/local/dao/message_dao.dart';
import 'package:khesht/local/dao/returned_dao.dart';
import 'package:khesht/local/dao/submit_dao.dart';
import 'package:khesht/local/dao/submit_detail_dao.dart';
import 'package:khesht/local/dao/ware_house_dao.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/local/models/submit_detail.dart';
import 'package:khesht/models/address_model.dart';
import 'package:khesht/models/category_model.dart';
import 'package:khesht/models/color_model.dart';
import 'package:khesht/models/factory_model.dart';
import 'package:khesht/models/invoice_model.dart';
import 'package:khesht/models/message_model.dart';
import 'package:khesht/models/person_model.dart';
import 'package:khesht/models/phone_model.dart';
import 'package:khesht/models/returned_model.dart';
import 'package:khesht/models/stock_model.dart';
import 'package:khesht/models/submit_detail_model.dart';
import 'package:khesht/models/ware_house_model.dart';
import 'package:khesht/models/ware_model.dart';
import 'package:khesht/services/basic_api_service.dart';
import 'package:khesht/utils/sync_status.dart';

import '../models/submit_model.dart';

class SubmitRepository {
  late BasicApiService<Submit> _submitService;
  late BasicApiService<SubmitDetail> _submitDetailService;
  late BasicApiService<Returned> _returnedService;
  late BasicApiService<Message> _messageService;
  late BasicApiService<WareHouse> _wareHouseService;
  final SubmitDao _submitDao;
  final SubmitDetailDao _submitDetailDao;
  final ReturnedDao _returnedDao;
  final MessageDao _messageDao;
  final WareHouseDao _wareHouseDao;

  SubmitRepository(
    this._submitDao,
    this._submitDetailDao,
    this._returnedDao,
    this._messageDao,
    this._wareHouseDao,
  ) {
    _submitService = BasicApiService<Submit>("submit", Submit.fromJson);
    _submitDetailService = BasicApiService<SubmitDetail>(
      "submit_detail",
      SubmitDetail.fromJson,
    );
    _returnedService = BasicApiService<Returned>("returned", Returned.fromJson);
    _messageService = BasicApiService<Message>("message", Message.fromJson);
    _wareHouseService = BasicApiService<WareHouse>(
      "ware_house",
      WareHouse.fromJson,
    );
  }

  ///*******************            توابع دیتابیس               *******************///

  Future<T> transaction<T>(Future<T> Function() action) =>
      _submitDao.db.transaction(action);

  Future<void> priceWarehouseDelivery(Submit submit) async {
    final movements = submit.details.where((d) => d.wareHouseType < 0 &&
      d.wareHouseUuid?.isNotEmpty == true && d.syncStatus != SyncStatus.deleted).toList();
    for (final detail in movements) {
      if (detail.warehouseCostFinal == true) continue;
      final qty = movements.where((other) => other.wareHouseUuid == detail.wareHouseUuid &&
        other.wareUuid == detail.wareUuid &&
        (other.colorUuid ?? '') == (detail.colorUuid ?? ''))
        .fold<double>(0, (sum, other) => sum + other.qty);
      final basis = await _submitDetailDao.warehouseCostBasis(
        warehouseUuid: detail.wareHouseUuid!, wareUuid: detail.wareUuid,
        colorUuid: detail.colorUuid, at: submit.date, excludingSubmitUuid: submit.uuid,
      );
      detail.warehouseCostFinal = basis.canPrice(qty);
      // Preserve the explicitly provisional snapshot when the source is unknown.
      if (basis.unitCost != null) detail.price = basis.unitCost!.round();
      detail.syncStatus = SyncStatus.pending;
    }
    if (movements.isNotEmpty) await insertSubmitDetails(movements);
  }

  //<editor-fold desc="Submit">

  Future<List<({Person person, String role})>> pendingLoadCallContacts(
    String customerUuid,
  ) async {
    final rows = await _submitDao.pendingLoadCallContacts(customerUuid);
    return [
      for (final row in rows)
        (
          person: row.person == null
              ? Person()
              : (Person.fromData(row.person!)
                  ..phones = row.phones.map(Phone.fromData).toList()),
          role: row.role,
        ),
    ];
  }

  Future<List<({Person person, String role})>>
  invoiceItemSupplierCallContacts(String customerUuid) async {
    final rows = await _submitDao.invoiceItemSupplierCallContacts(customerUuid);
    return [
      for (final row in rows)
        (
          person: Person.fromData(row.person!)
            ..phones = row.phones.map(Phone.fromData).toList(),
          role: row.role,
        ),
    ];
  }

  // دریافت یک submit
  Future<Submit?> getsubmit(String? uuid) async {
    final submit = await _submitDao.getSubmit(uuid ?? "");
    return submit != null ? Submit.fromData(submit) : null;
  }

  // دریافت لیست submits
  Future<List<Submit>> allSubmits() async {
    final allSubmits = await _submitDao.getAllSubmit();
    return allSubmits
        .toList()
        .map((record) => Submit.fromData(record))
        .toList();
  }

  Future<void> reconcileLegacyPendingLoads() =>
      _submitDao.reconcileLegacyPendingLoads();

  /// Applies the one-time delivery-state repair while keeping the explicitly
  /// listed customer loads open.
  Future<int> reconcilePendingLoadsExceptCustomers(
    List<String> excludedCustomerNames,
  ) => _submitDao.reconcilePendingLoadsExceptCustomers(excludedCustomerNames);

  Future<int> clearWarehouseSupplierLinks() =>
      _submitDetailDao.clearWarehouseSupplierLinks();

  Future<int> linkUnassignedSupplierDetailsFromSameLoad() =>
      _submitDetailDao.linkUnassignedSupplierDetailsFromSameLoad();

  Future<int> assignInvoiceBrickDetailsToSupplier(
    List<int> invoiceNumbers,
    String supplierUuid,
  ) => _submitDetailDao.assignInvoiceBrickDetailsToSupplier(
    invoiceNumbers,
    supplierUuid,
  );

  Future<Map<String, double>> pendingLoadWeightsByCustomer({
    bool confirmableOnly = false,
    bool assignedDriverOnly = false,
  }) => _submitDao.pendingLoadWeightsByCustomer(
    confirmableOnly: confirmableOnly,
    assignedDriverOnly: assignedDriverOnly,
  );

  // دریافت لیست submits
  Future<List<Submit>> invoiceSubmits(String invoiceUuid) async {
    final allSubmits = await _submitDao.invoiceSubmits(invoiceUuid);
    return await Future.wait(
      allSubmits.toList().map((record) async {
        var s = Submit.fromData(record.submit!);

        if (record.driver != null) {
          s.driver = Person.fromData(record.driver!);
        }

        if (record.address != null) {
          s.address = Address.fromData(record.address!);
        }

        for (SubmitDetailModel d in record.details ?? []) {
          // A deleted load item also removes its supplier association from the
          // driver's visible load profile. Keep the row locally for sync, but
          // do not expose it as an active item.
          if (d.submitDetail.syncStatus == SyncStatus.deleted) continue;
          var detail = SubmitDetail.fromData(d.submitDetail);
          detail.returneds = await allSubmitDetailReturneds(detail.uuid ?? '');
          if (d.supplier != null) {
            detail.supplier = Person.fromData(d.supplier!);
          }
          detail.submit = s;
          s.details.add(detail);
        }

        for (MessageData m in record.messages ?? []) {
          s.messages.add(Message.fromData(m));
        }
        return s;
      }).toList(),
    );
  }

  Future<Map<(String, String), double>> invoiceDeliveryQuantities(
    String invoiceUuid,
  ) => _submitDao.invoiceDeliveryQuantities(invoiceUuid);

  // دریافت بزرگترین مقدار updated_at از دیتابیس محلی
  Future<DateTime?> getLatestSubmitUpdatedAt() async {
    return await _submitDao.getLatestUpdatedAt();
  }

  // دریافت رکوردهای نیازمند همگام‌سازی
  Future<List<Submit>> getSubmitPendingRecords() async {
    final pendingRecords = await _submitDao.getPendingRecords();
    var r = pendingRecords
        .toList()
        .map((record) => Submit.fromData(record))
        .toList();
    return r;
  }

  //دریافت رکورد های حذف شده
  Future<List<String>> getSubmitDeletedRecords() async {
    final pendingRecords = await _submitDao.getDeletedRecords();
    return pendingRecords.toList().map((record) => record.uuid).toList();
  }

  // تعداد رکوردهای نیازمند همگام‌سازی
  Future<int> getSubmitPendingCount() async {
    var r = await _submitDao.getPendingCount();
    return r;
  }

  //گوش دادن به تغییرات بصورت دائمی
  Stream<int> watchSubmitPendingCount() {
    return _submitDao.watchPendingCount();
  }

  // ثبت لیست در دیتابیس
  Future<List<Submit>> insertSubmits(List<dynamic> submitList) async {
    List<SubmitCompanion> insertSubmit = [];

    for (var submit in submitList) {
      insertSubmit.add(Submit.toCompanion(submit));
    }
    if (insertSubmit.isNotEmpty) {
      await _submitDao.insertSubmits(insertSubmit);
    }

    return insertSubmit.map((p) => Submit.fromCompanion(p)).toList();
  }

  /// A stale server row must not overwrite a local submit that is still
  /// pending upload (for example, a delivery just confirmed on this device).
  Future<List<Submit>> insertFetchedSubmits(List<dynamic> submitList) async {
    final remote = submitList
        .map((value) => value is Submit ? value : Submit.fromJson(value))
        .toList();
    if (remote.isEmpty) return const <Submit>[];

    final pending = await _submitDao.getPendingRecords();
    final pendingByUuid = {
      for (final record in pending)
        if (record.uuid.isNotEmpty) record.uuid: Submit.fromData(record),
    };
    final merged = remote
        .map((record) => pendingByUuid[record.uuid] ?? record)
        .toList();
    return insertSubmits(merged);
  }

  /// A repaired or locally edited submit detail must not be replaced by an
  /// older server copy during the next incremental fetch. The detail sync
  /// endpoint is the source of truth for these pending local changes.
  Future<List<SubmitDetail>> insertFetchedSubmitDetails(
    List<dynamic> detailList,
  ) async {
    final remote = detailList
        .map(
          (value) =>
              value is SubmitDetail ? value : SubmitDetail.fromJson(value),
        )
        .toList();
    if (remote.isEmpty) return const <SubmitDetail>[];

    final pending = await _submitDetailDao.getPendingRecords();
    final pendingByUuid = {
      for (final record in pending)
        if (record.uuid.isNotEmpty) record.uuid: SubmitDetail.fromData(record),
    };
    final merged = remote
        .map((record) => pendingByUuid[record.uuid] ?? record)
        .toList();
    final companions = merged
        .map(SubmitDetail.toCompanion)
        .toList(growable: false);
    final skipped = await _submitDetailDao.insertFetchedSubmitDetails(
      companions,
    );
    if (skipped > 0) {
      print('[SYNC_FETCH] preserved $skipped locally dispatched submit_detail rows');
    }
    // Return the full remote page so an all-legacy page is still checkpointed.
    return merged;
  }

  //حذف ارسال
  deleteSubmit(Submit element) async {
    var result = await _submitDao.deleteSubmit(element.uuid ?? "");
    if (result > 0) {
      for (var element in element.details) {
        await deleteSubmitDetail(element);
      }
    }
  }

  //</editor-fold>

  //<editor-fold desc="SubmitDetail">

  // دریافت لیست submitDetails
  Future<List<SubmitDetail>> allSubmitDetails() async {
    final allSubmitDetails = await _submitDetailDao.getAllSubmitDetail();
    return await Future.wait(
      allSubmitDetails.toList().map((record) async {
        final submitDetail = SubmitDetail.fromData(record);
        submitDetail.returneds = await allSubmitDetailReturneds(
          submitDetail.uuid ?? '',
        );

        return submitDetail;
      }).toList(),
    );
  }

  // دریافت بزرگترین مقدار updated_at از دیتابیس محلی
  Future<DateTime?> getLatestSubmitDetailUpdatedAt() async {
    return await _submitDetailDao.getLatestUpdatedAt();
  }

  // دریافت رکوردهای نیازمند همگام‌سازی
  Future<List<SubmitDetail>> getSubmitDetailPendingRecords() async {
    final pendingRecords = await _submitDetailDao.getPendingRecords();
    return pendingRecords
        .toList()
        .map((record) => SubmitDetail.fromData(record))
        .toList();
  }

  //دریافت رکورد های حذف شده
  Future<List<String>> getSubmitDetailDeletedRecords() async {
    final pendingRecords = await _submitDetailDao.getDeletedRecords();
    return pendingRecords.toList().map((record) => record.uuid).toList();
  }

  // تعداد رکوردهای نیازمند همگام‌سازی
  Future<int> getSubmitDetailPendingCount() async {
    var r = await _submitDetailDao.getPendingCount();
    return r;
  }

  //گوش دادن به تغییرات بصورت دائمی
  Stream<List<String?>> watchSubmitDetailPendingCount() {
    return _submitDetailDao.watchPendingCount();
  }

  // ثبت لیست در دیتابیس
  Future<List<SubmitDetail>> insertSubmitDetails(
    List<dynamic> submitDetailList,
  ) async {
    List<SubmitDetailCompanion> insertSubmitDetail = [];

    for (var submitDetail in submitDetailList) {
      insertSubmitDetail.add(SubmitDetail.toCompanion(submitDetail));
    }
    if (insertSubmitDetail.isNotEmpty) {
      await _submitDetailDao.insertSubmitDetails(insertSubmitDetail);
    }

    return insertSubmitDetail
        .map((p) => SubmitDetail.fromCompanion(p))
        .toList();
  }

  //حذف جزئیات فاکتور
  Future<int> deleteSubmitDetail(SubmitDetail element) =>
      _submitDetailDao.deleteSubmitDetail(element.uuid ?? "");

  // دریافت لیست جزئیات ارسال برای تامین کننده
  Future<List<SubmitDetail>> allSupplierSubmitDetails(
    String customerUuid,
  ) async {
    final allSubmitDetailsData = await _submitDetailDao
        .getSubmitDetailsForSupplier(customerUuid);

    return _supplierDetailsFromRows(allSubmitDetailsData);
  }

  /// Loads list-card statistics in batches instead of querying each supplier.
  Future<Map<String, List<SubmitDetail>>> supplierSubmitDetailsBySupplier(
    List<String> supplierUuids,
  ) async {
    final result = <String, List<SubmitDetail>>{
      for (final uuid in supplierUuids) uuid: <SubmitDetail>[],
    };
    final uuids = result.keys.toList();
    // Keep IN parameters bounded, including installations with many suppliers.
    for (var start = 0; start < uuids.length; start += 400) {
      final end = start + 400 < uuids.length ? start + 400 : uuids.length;
      final rows = await _submitDetailDao.getSubmitDetailsForSuppliers(
        uuids.sublist(start, end),
      );
      final details = await _supplierDetailsFromRows(rows);
      for (final detail in details) {
        result[detail.supplierUuid]?.add(detail);
      }
    }
    return result;
  }

  Future<List<SubmitDetail>> _supplierDetailsFromRows(
    List<SubmitDetailModel> allSubmitDetailsData,
  ) async {
    List<SubmitDetail> submitDetails = [];
    final detailUuids = allSubmitDetailsData
        .map((value) => value.submitDetail.uuid)
        .where((uuid) => uuid.isNotEmpty)
        .toList();
    final returnedsByDetail = <String, List<Returned>>{};
    for (var start = 0; start < detailUuids.length; start += 400) {
      final end = start + 400 < detailUuids.length
          ? start + 400
          : detailUuids.length;
      final returnedData = await _returnedDao
          .allSubmitDetailReturnedsForDetails(detailUuids.sublist(start, end));
      for (final record in returnedData) {
        final returned = Returned.fromData(record);
        final detailUuid = returned.submitDetailsUuid;
        if (detailUuid == null || detailUuid.isEmpty) continue;
        returnedsByDetail
            .putIfAbsent(detailUuid, () => <Returned>[])
            .add(returned);
      }
    }

    for (var value in allSubmitDetailsData) {
      var submitDetail = SubmitDetail.fromData(value.submitDetail);

      if (value.submit?.submit != null) {
        submitDetail.submit = Submit.fromData(value.submit!.submit!);
        if (value.submit?.invoice != null) {
          submitDetail.submit!.invoice = Invoice.fromData(
            value.submit!.invoice!.invoice,
          );
          if (value.submit?.invoice!.customer != null) {
            submitDetail.submit!.invoice!.customer = Person.fromData(
              value.submit!.invoice!.customer!,
            );
          }
        }
      }

      if (value.ware?.ware != null) {
        submitDetail.ware = Ware.fromData(value.ware!.ware);
        if (value.ware?.category != null) {
          submitDetail.ware!.category = Category.fromData(
            value.ware!.category.category,
          );
          submitDetail.ware!.category!.factory = Factory.fromData(
            value.ware!.category.factory,
          );
        }
        submitDetail.applyWareSnapshot();
      }

      if (value.wareHouse != null) {
        submitDetail.wareHouse = WareHouse.fromData(value.wareHouse!);
      }

      if (value.color != null) {
        submitDetail.color = Color.fromData(value.color!);
      }

      submitDetail.returneds = returnedsByDetail[submitDetail.uuid] ?? [];

      submitDetails.add(submitDetail);
    }
    submitDetails.sort(
      (a, b) =>
          b.submit?.date.compareTo(a.submit?.date ?? DateTime.now()) ?? -1,
    );

    return submitDetails;
  }

  // دریافت کاردکس انبار
  Future<List<SubmitDetail>> getWareHouseCardex(
    String WareHouseUuid,
    String wareUuid,
    String colorUuid, [
    bool ignoreColor = false,
  ]) async {
    final submitDetailsData = await _submitDetailDao.getWareHouseCardex(
      WareHouseUuid,
      wareUuid,
      colorUuid,
      ignoreColor,
    );

    final List<SubmitDetail> result = [];

    for (var element in submitDetailsData) {
      var sd = SubmitDetail.fromData(element.submitDetail);
      if (element.supplier != null) {
        sd.supplier = Person.fromData(element.supplier!);
      }
      if (element.submit != null) {
        sd.submit = Submit.fromData(element.submit!.submit!);
        if (element.submit?.invoice != null) {
          sd.submit?.invoice = Invoice.fromData(
            element.submit!.invoice!.invoice,
          );
        }
        if (element.submit?.invoice?.customer != null) {
          sd.submit?.invoice?.customer = Person.fromData(
            element.submit!.invoice!.customer!,
          );
        }
      }

      sd.returneds = await allSubmitDetailReturneds(sd.uuid ?? '');

      result.add(sd);
    }

    return result;
  }

  Future<int?> invoiceSalePrice(
    String invoiceUuid,
    String wareUuid,
    String colorUuid,
  ) {
    return _submitDetailDao.invoiceSalePrice(invoiceUuid, wareUuid, colorUuid);
  }

  //</editor-fold>

  //<editor-fold desc="Returned">

  // دریافت یک returned
  Future<Returned?> getreturned(String? uuid) async {
    final returned = await _returnedDao.getReturned(uuid ?? "");
    return returned != null ? Returned.fromData(returned) : null;
  }

  // دریافت لیست returneds
  Future<List<Returned>> allReturneds() async {
    final allReturneds = await _returnedDao.getAllReturned();
    return allReturneds
        .toList()
        .map((record) => Returned.fromData(record))
        .toList();
  }

  // دریافت لیست returneds
  Future<List<Returned>> allSubmitDetailReturneds(
    String submitDetailUuid,
  ) async {
    final allReturneds = await _returnedDao.allSubmitDetailReturneds(
      submitDetailUuid,
    );
    return allReturneds
        .toList()
        .map((record) => Returned.fromData(record))
        .toList();
  }

  Future<int?> latestWarehousePurchasePrice(
    String supplierUuid,
    String wareUuid,
  ) => _submitDetailDao.latestWarehousePurchasePrice(supplierUuid, wareUuid);

  Future<Map<String, int>> latestWarehouseStockPurchasePrices(
    String warehouseUuid,
  ) => _submitDetailDao.latestWarehouseStockPurchasePrices(warehouseUuid);

  // دریافت بزرگترین مقدار updated_at از دیتابیس محلی
  Future<DateTime?> getLatestReturnedUpdatedAt() async {
    return await _returnedDao.getLatestUpdatedAt();
  }

  // دریافت رکوردهای نیازمند همگام‌سازی
  Future<List<Returned>> getReturnedPendingRecords() async {
    final pendingRecords = await _returnedDao.getPendingRecords();
    var r = pendingRecords
        .toList()
        .map((record) => Returned.fromData(record))
        .toList();
    return r;
  }

  //دریافت رکورد های حذف شده
  Future<List<String>> getReturnedDeletedRecords() async {
    final pendingRecords = await _returnedDao.getDeletedRecords();
    return pendingRecords.toList().map((record) => record.uuid).toList();
  }

  // تعداد رکوردهای نیازمند همگام‌سازی
  Future<int> getReturnedPendingCount() async {
    var r = await _returnedDao.getPendingCount();
    return r;
  }

  //گوش دادن به تغییرات بصورت دائمی
  Stream<List<String?>> watchReturnedPendingCount() {
    return _returnedDao.watchPendingCount();
  }

  // ثبت لیست در دیتابیس
  Future<List<Returned>> insertReturneds(List<dynamic> returnedList) async {
    List<ReturnedCompanion> insertReturned = [];

    for (var returned in returnedList) {
      insertReturned.add(Returned.toCompanion(returned));
    }
    if (insertReturned.isNotEmpty) {
      await _returnedDao.insertReturneds(insertReturned);
    }

    return insertReturned.map((p) => Returned.fromCompanion(p)).toList();
  }

  //حذف فاکتور
  deleteReturned(Returned element) async {
    var result = await _returnedDao.deleteReturned(element.uuid ?? "");
  }

  // ذخیره ویرایش یا لغو مرجوعی بدون حذف فوری رکورد؛ وضعیت deleted برای
  // همگام‌سازی حذف در سرور حفظ می‌شود.
  Future<void> updateReturned(Returned element) async {
    await _returnedDao.replaceReturned(Returned.toCompanion(element));
  }

  //</editor-fold>

  //<editor-fold desc="Message">

  // دریافت یک message

  // دریافت لیست messages
  Future<List<Message>> allMessages() async {
    final allMessages = await _messageDao.getAllMessage();
    return allMessages
        .toList()
        .map((record) => Message.fromData(record))
        .toList();
  }

  // دریافت بزرگترین مقدار updated_at از دیتابیس محلی
  Future<DateTime?> getLatestMessageUpdatedAt() async {
    return await _messageDao.getLatestUpdatedAt();
  }

  // دریافت رکوردهای نیازمند همگام‌سازی
  Future<List<Message>> getMessagePendingRecords() async {
    final pendingRecords = await _messageDao.getPendingRecords();
    var r = pendingRecords
        .toList()
        .map((record) => Message.fromData(record))
        .toList();
    return r;
  }

  //دریافت رکورد های حذف شده
  Future<List<String>> getMessageDeletedRecords() async {
    final pendingRecords = await _messageDao.getDeletedRecords();
    return pendingRecords.toList().map((record) => record.uuid).toList();
  }

  // تعداد رکوردهای نیازمند همگام‌سازی
  Future<int> getMessagePendingCount() async {
    var r = await _messageDao.getPendingCount();
    return r;
  }

  //گوش دادن به تغییرات بصورت دائمی
  Stream<int> watchMessagePendingCount() {
    return _messageDao.watchPendingCount();
  }

  // ثبت لیست در دیتابیس
  Future<List<Message>> insertMessages(List<dynamic> messageList) async {
    List<MessageCompanion> insertMessage = [];

    for (var message in messageList) {
      insertMessage.add(Message.toCompanion(message));
    }
    if (insertMessage.isNotEmpty) {
      await _messageDao.insertMessages(insertMessage);
    }

    return insertMessage.map((p) => Message.fromCompanion(p)).toList();
  }

  //حذف پیام
  deleteMessage(Message element) async {
    var result = await _messageDao.deleteMessage(element.uuid ?? "");
  }

  Future<int> deleteSyncedMessagesForSubmit(String submitUuid) {
    return _messageDao.deleteSyncedMessagesForSubmit(submitUuid);
  }

  Future<int> deleteSyncedMessagesForDeliveredSubmits() {
    return _messageDao.deleteSyncedMessagesForDeliveredSubmits();
  }

  //</editor-fold>

  //<editor-fold desc="WareHouse">

  // دریافت یک wareHouse

  // دریافت یک wareHouses
  Future<WareHouse?> getWareHouse(String uuid) async {
    final wareHouseData = await _wareHouseDao.getWareHouse(uuid);

    if (wareHouseData == null) {
      return null;
    }

    WareHouse result = WareHouse.fromData(wareHouseData.wareHouse);

    // Colors describe history; each product has one shared warehouse balance.
    final stockRows = wareHouseData.stocks.toList()
      ..sort((a, b) => (b.wareHouseStock.qty ?? 0)
          .compareTo(a.wareHouseStock.qty ?? 0));
    final byWare = <String, Stock>{};
    for (var element in stockRows) {
      final wareUuid = element.ware.ware.uuid;
      final qty = (element.wareHouseStock.qty ?? 0).toDouble();
      final existing = byWare[wareUuid];
      if (existing != null) {
        existing.qty += qty;
        continue;
      }
      var w = Ware.fromData(element.ware.ware);
      w.category = Category.fromData(element.ware.category.category);
      w.category?.factory = Factory.fromData(element.ware.category.factory);

      final colorModel = element.color == null
          ? null
          : Color.fromData(element.color!);
      final stock = Stock(
          ware: w,
          color: colorModel,
          qty: qty,
        );
      byWare[wareUuid] = stock;
      result.stocks.add(stock);
    }

    return result;
  }

  // دریافت لیست wareHouses
  Future<List<WareHouse>> allWareHouses() async {
    final allWareHouses = await _wareHouseDao.getAllWareHouse();
    return allWareHouses
        .toList()
        .map((record) => WareHouse.fromData(record))
        .toList();
  }

  // دریافت بزرگترین مقدار updated_at از دیتابیس محلی
  Future<DateTime?> getLatestWareHouseUpdatedAt() async {
    return await _wareHouseDao.getLatestUpdatedAt();
  }

  // دریافت رکوردهای نیازمند همگام‌سازی
  Future<List<WareHouse>> getWareHousePendingRecords() async {
    final pendingRecords = await _wareHouseDao.getPendingRecords();
    var r = pendingRecords
        .toList()
        .map((record) => WareHouse.fromData(record))
        .toList();
    return r;
  }

  //دریافت رکورد های حذف شده
  Future<List<String>> getWareHouseDeletedRecords() async {
    final pendingRecords = await _wareHouseDao.getDeletedRecords();
    return pendingRecords.toList().map((record) => record.uuid).toList();
  }

  // تعداد رکوردهای نیازمند همگام‌سازی
  Future<int> getWareHousePendingCount() async {
    var r = await _wareHouseDao.getPendingCount();
    return r;
  }

  //گوش دادن به تغییرات بصورت دائمی
  Stream<int> watchWareHousePendingCount() {
    return _wareHouseDao.watchPendingCount();
  }

  // ثبت لیست در دیتابیس
  Future<List<WareHouse>> insertWareHouses(List<dynamic> wareHouseList) async {
    List<WareHouseCompanion> insertWareHouse = [];

    for (var wareHouse in wareHouseList) {
      insertWareHouse.add(WareHouse.toCompanion(wareHouse));
    }
    if (insertWareHouse.isNotEmpty) {
      await _wareHouseDao.insertWareHouses(insertWareHouse);
    }

    return insertWareHouse.map((p) => WareHouse.fromCompanion(p)).toList();
  }

  Future<void> updateWareHouse(WareHouse wareHouse) async {
    await _wareHouseDao.updateWareHouse(WareHouse.toCompanion(wareHouse));
  }

  //حذف انبار
  deleteWareHouse(WareHouse element) async {
    var result = await _wareHouseDao.deleteWareHouse(element.uuid ?? "");
  }

  //</editor-fold>

  ///*******************            توابع سرور               *******************///
  //<editor-fold desc="Submit">
  // دریافت لیست جدیدترین تغییرات از سرور و ثبت در دیتابیس
  Future<List<Submit>> fetchSubmitObjects(DateTime? latestUpdatedAt) async {
    final remoteSubmit = await _submitService.fetchData(
      latestUpdatedAt: latestUpdatedAt,
    );

    final insertedList = await insertSubmits(remoteSubmit);
    return insertedList;
  }

  // ارسال اطلاعات به سرور
  Future<List<Submit>> syncSubmitChanges(List<Submit> pendingRecords) async {
    try {
      // ارسال تغییرات به سرور
      List<Submit> synced = await _submitService.syncWithServer(
        pendingRecords,
        (i) => i.toJson(),
      );

      // به‌روزرسانی وضعیت رکوردها به "synced"
      for (var record in synced) {
        record.syncStatus = SyncStatus.synced;
        record.updatedAt = record.updatedAt ?? DateTime.now();
        record.createdAt = record.createdAt ?? DateTime.now();
        record.syncStatus = SyncStatus.synced;
      }
      await insertSubmits(synced);
      return synced;
    } catch (e) {
      print('Failed to sync changes: $e');
      return [];
    }
  }

  // ارسال موارد حذف شده به سرور
  Future<List<String>> syncSubmitDeleted(List<String> deletedRecords) async {
    try {
      List<String> synced = await _submitService.syncDeletedWithServer(
        deletedRecords,
      );

      // در صورتی که حذف در سرور با موفقیت باشد، رکورد کاملا در لوکال هم حذف می شود
      for (var record in synced) {
        await _submitDao.deleteSubmit(record);
      }
      return synced;
    } catch (e) {
      getx.Get.snackbar('Error', 'Failed to sync delete: $e');
      return [];
    }
  }

  //</editor-fold>

  //<editor-fold desc="SubmitDetail">
  // دریافت لیست جدیدترین تغییرات از سرور و ثبت در دیتابیس
  Future<List<SubmitDetail>> fetchSubmitDetailObjects(
    DateTime? latestUpdatedAt,
  ) async {
    final remoteSubmitDetail = await _submitDetailService.fetchData(
      latestUpdatedAt: latestUpdatedAt,
    );

    final insertedList = await insertSubmitDetails(remoteSubmitDetail);
    return insertedList;
  }

  // ارسال اطلاعات به سرور
  Future<List<SubmitDetail>> syncSubmitDetailChanges(
    List<SubmitDetail> pendingRecords,
  ) async {
    try {
      // ارسال تغییرات به سرور
      List<SubmitDetail> synced = await _submitDetailService.syncWithServer(
        pendingRecords,
        (i) => i.toJson(),
      );

      // به‌روزرسانی وضعیت رکوردها به "synced"
      for (var record in synced) {
        await _submitDetailDao.updateSyncStatus(
          record.uuid ?? "",
          SyncStatus.synced,
          record.updatedAt ?? DateTime.now(),
        );
      }
      return synced;
    } catch (e) {
      print(e);
      print('Failed to sync changes: $e');
      return [];
    }
  }

  // ارسال موارد حذف شده به سرور
  Future<List<String>> syncSubmitDetailDeleted(
    List<String> deletedRecords,
  ) async {
    try {
      List<String> synced = await _submitDetailService.syncDeletedWithServer(
        deletedRecords,
      );

      // در صورتی که حذف در سرور با موفقیت باشد، رکورد کاملا در لوکال هم حذف می شود
      for (var record in synced) {
        await _submitDetailDao.deleteSubmitDetail(record);
      }
      return synced;
    } catch (e) {
      getx.Get.snackbar('Error', 'Failed to sync delete: $e');
      return [];
    }
  }
  //</editor-fold>

  //<editor-fold desc="Returned">
  // دریافت لیست جدیدترین تغییرات از سرور و ثبت در دیتابیس
  Future<List<Returned>> fetchReturnedObjects(DateTime? latestUpdatedAt) async {
    final remoteReturned = await _returnedService.fetchData(
      latestUpdatedAt: latestUpdatedAt,
    );

    final insertedList = await insertReturneds(remoteReturned);
    return insertedList;
  }

  // ارسال اطلاعات به سرور
  Future<List<Returned>> syncReturnedChanges(
    List<Returned> pendingRecords,
  ) async {
    try {
      // ارسال تغییرات به سرور
      List<Returned> synced = await _returnedService.syncWithServer(
        pendingRecords,
        (i) => i.toJson(),
      );

      // به‌روزرسانی وضعیت رکوردها به "synced"
      for (var record in synced) {
        record.syncStatus = SyncStatus.synced;
        record.updatedAt = record.updatedAt ?? DateTime.now();
        record.createdAt = record.createdAt ?? DateTime.now();
        record.syncStatus = SyncStatus.synced;
      }
      await insertReturneds(synced);
      return synced;
    } catch (e) {
      print('Failed to sync changes: $e');
      return [];
    }
  }

  // ارسال موارد حذف شده به سرور
  Future<List<String>> syncReturnedDeleted(List<String> deletedRecords) async {
    try {
      List<String> synced = await _returnedService.syncDeletedWithServer(
        deletedRecords,
      );

      // در صورتی که حذف در سرور با موفقیت باشد، رکورد کاملا در لوکال هم حذف می شود
      for (var record in synced) {
        await _returnedDao.deleteReturned(record);
      }
      return synced;
    } catch (e) {
      getx.Get.snackbar('Error', 'Failed to sync delete: $e');
      return [];
    }
  }

  //</editor-fold>

  //<editor-fold desc="Message">
  // دریافت لیست جدیدترین تغییرات از سرور و ثبت در دیتابیس
  Future<List<Message>> fetchMessageObjects(DateTime? latestUpdatedAt) async {
    final remoteMessage = await _messageService.fetchData(
      latestUpdatedAt: latestUpdatedAt,
    );

    final insertedList = await insertMessages(remoteMessage);
    return insertedList;
  }

  // ارسال اطلاعات به سرور
  Future<List<Message>> syncMessageChanges(List<Message> pendingRecords) async {
    try {
      // ارسال تغییرات به سرور
      List<Message> synced = await _messageService.syncWithServer(
        pendingRecords,
        (i) => i.toJson(),
      );

      // به‌روزرسانی وضعیت رکوردها به "synced"
      for (var record in synced) {
        record.syncStatus = SyncStatus.synced;
        record.updatedAt = record.updatedAt ?? DateTime.now();
        record.createdAt = record.createdAt ?? DateTime.now();
        record.syncStatus = SyncStatus.synced;
      }
      await insertMessages(synced);
      await deleteSyncedMessagesForDeliveredSubmits();
      return synced;
    } catch (e) {
      print('Failed to sync changes: $e');
      return [];
    }
  }

  // ارسال موارد حذف شده به سرور
  Future<List<String>> syncMessageDeleted(List<String> deletedRecords) async {
    try {
      List<String> synced = await _messageService.syncDeletedWithServer(
        deletedRecords,
      );

      // در صورتی که حذف در سرور با موفقیت باشد، رکورد کاملا در لوکال هم حذف می شود
      for (var record in synced) {
        await _messageDao.deleteMessage(record);
      }
      return synced;
    } catch (e) {
      getx.Get.snackbar('Error', 'Failed to sync delete: $e');
      return [];
    }
  }

  //</editor-fold>

  //<editor-fold desc="WareHouse">
  // دریافت لیست جدیدترین تغییرات از سرور و ثبت در دیتابیس
  Future<List<WareHouse>> fetchWareHouseObjects(
    DateTime? latestUpdatedAt,
  ) async {
    final remoteWareHouse = await _wareHouseService.fetchData(
      latestUpdatedAt: latestUpdatedAt,
    );

    final insertedList = await insertWareHouses(remoteWareHouse);
    return insertedList;
  }

  // ارسال اطلاعات به سرور
  Future<List<WareHouse>> syncWareHouseChanges(
    List<WareHouse> pendingRecords,
  ) async {
    try {
      // ارسال تغییرات به سرور
      List<WareHouse> synced = await _wareHouseService.syncWithServer(
        pendingRecords,
        (i) => i.toJson(),
      );

      // به‌روزرسانی وضعیت رکوردها به "synced"
      for (var record in synced) {
        record.syncStatus = SyncStatus.synced;
        record.updatedAt = record.updatedAt ?? DateTime.now();
        record.createdAt = record.createdAt ?? DateTime.now();
        record.syncStatus = SyncStatus.synced;
      }
      await insertWareHouses(synced);
      return synced;
    } catch (e) {
      print('Failed to sync changes: $e');
      return [];
    }
  }

  // ارسال موارد حذف شده به سرور
  Future<List<String>> syncWareHouseDeleted(List<String> deletedRecords) async {
    try {
      List<String> synced = await _wareHouseService.syncDeletedWithServer(
        deletedRecords,
      );

      // در صورتی که حذف در سرور با موفقیت باشد، رکورد کاملا در لوکال هم حذف می شود
      for (var record in synced) {
        await _wareHouseDao.deleteWareHouse(record);
      }
      return synced;
    } catch (e) {
      getx.Get.snackbar('Error', 'Failed to sync delete: $e');
      return [];
    }
  }

  //</editor-fold>
}

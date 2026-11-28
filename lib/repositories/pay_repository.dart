import 'package:get/get.dart' as getx;
import 'package:khesht/local/dao/cheque_dao.dart';
import 'package:khesht/local/dao/pay_dao.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/models/category_model.dart';
import 'package:khesht/models/cheque_model.dart';
import 'package:khesht/models/color_model.dart';
import 'package:khesht/models/factory_model.dart';
import 'package:khesht/models/person_model.dart';
import 'package:khesht/models/submit_detail_model.dart';
import 'package:khesht/models/submit_model.dart';
import 'package:khesht/models/ware_model.dart';
import 'package:khesht/services/basic_api_service.dart';
import 'package:khesht/utils/sync_status.dart';

import '../models/pay_model.dart';

class PayRepository {
  late BasicApiService<Pay> _payService;
  final PayDao _payDao;
  late BasicApiService<Cheque> _chequeService;
  final ChequeDao _chequeDao;

  PayRepository(this._payDao, this._chequeDao) {
    _payService = BasicApiService<Pay>("pay", Pay.fromJson);
    _chequeService = BasicApiService<Cheque>("cheque", Cheque.fromJson);
  }

  ///*******************            توابع دیتابیس               *******************///

  //<editor-fold desc="Pay">

  // دریافت لیست pays
  Future<List<Pay>> allPays() async {
    final allPaysData = await _payDao.getAllPay();

    List<Pay> pays = [];

    for (var value in allPaysData) {
      var pay = Pay.fromData(value.pay);
      if (value.cheque != null) {
        pay.cheque = Cheque.fromData(value.cheque!);
      }
      pays.add(pay);
    }
    pays.sort((a, b) => b.date.compareTo(a.date));

    return pays;
  }

  // دریافت لیست pays
  Future<List<Pay>> allPersonPays(String customerUuid) async {
    final allPaysData = await _payDao.getPaysForPerson(customerUuid);

    List<Pay> pays = [];

    for (var value in allPaysData) {
      var pay = Pay.fromData(value.pay);
      if (value.cheque != null) {
        pay.cheque = Cheque.fromData(value.cheque!);
      }
      pays.add(pay);
    }
    pays.sort((a, b) => b.date.compareTo(a.date));

    return pays;
  }

  Future<int> correctSupplierDiscounts(
    String supplierUuid, {
    String targetType = 'PAY',
  }) =>
      _payDao.correctSupplierDiscounts(
        supplierUuid,
        targetType: targetType,
      );

  // دریافت لیست pays
  Future<Pay?> lastPay(String customerUuid) async {
    final payData = await _payDao.lastPaysForPerson(customerUuid);

    if (payData == null) {
      return null;
    }

    var pay = Pay.fromData(payData.pay);
    if (payData.cheque != null) {
      pay.cheque = Cheque.fromData(payData.cheque!);
    }

    return pay;
  }

  // دریافت بزرگترین مقدار updated_at از دیتابیس محلی
  Future<DateTime?> getLatestPayUpdatedAt() async {
    return await _payDao.getLatestUpdatedAt();
  }

  // دریافت رکوردهای نیازمند همگام‌سازی
  Future<List<Pay>> getPayPendingRecords() async {
    final pendingRecords = await _payDao.getPendingRecords();
    return pendingRecords
        .toList()
        .map((record) => Pay.fromData(record))
        .toList();
  }

  //دریافت رکورد های حذف شده
  Future<List<String>> getPayDeletedRecords() async {
    final pendingRecords = await _payDao.getDeletedRecords();
    return pendingRecords.toList().map((record) => record.uuid).toList();
  }

  // تعداد رکوردهای نیازمند همگام‌سازی
  Future<int> getPayPendingCount() async {
    var r = await _payDao.getPendingCount();
    return r;
  }

  //گوش دادن به تغییرات بصورت دائمی
  Stream<List<String?>> watchPayPendingCount() {
    return _payDao.watchPendingCount();
  }

  // ثبت لیست در دیتابیس
  Future<List<Pay>> insertPays(List<dynamic> payList) async {
    List<PayCompanion> insertPay = [];

    for (var pay in payList) {
      insertPay.add(Pay.toCompanion(pay));
    }
    if (insertPay.isNotEmpty) {
      await _payDao.insertPays(insertPay);
    }

    return insertPay.map((p) => Pay.fromCompanion(p)).toList();
  }

  /// A user-entered cheque and its payment either both commit or both roll back.
  Future<List<Pay>> savePayment(Pay payment) =>
      _payDao.db.transaction(() async {
        final personUuid = payment.personUuid;
        if (personUuid == null ||
            personUuid.isEmpty ||
            await _payDao.db.personDao.getPerson(personUuid) == null) {
          throw ArgumentError('Payment requires an existing person');
        }
        final cheque = payment.cheque;
        if (payment.isCheque) {
          if (cheque == null || cheque.amount <= 0) {
            throw ArgumentError('Payment requires a valid cheque');
          }
          final saved = await insertCheques([cheque]);
          if (saved.isEmpty) throw StateError('Cheque was not saved');
          payment.cheque = saved.first;
          payment.chequeUuid = saved.first.uuid;
          payment.amount = saved.first.amount;
        }
        if (payment.amount <= 0) throw ArgumentError('Amount must be positive');
        final saved = await insertPays([payment]);
        if (saved.isEmpty) throw StateError('Payment was not saved');
        return saved;
      });

  //حذف فاکتور
  deletePay(Pay element) async {
    var result = await _payDao.deletePay(element.uuid ?? "");
  }

  //</editor-fold>

  //<editor-fold desc="Cheque">

  // دریافت لیست cheques
  Future<List<Cheque>> allCheques() async {
    final allCheques = await _chequeDao.getAllCheque();
    List<Cheque> result = [];
    allCheques.forEach((element) {
      var c = Cheque.fromData(element.cheque);
      element.pays?.forEach((p) {
        var pay = Pay.fromData(p.pay);
        if (p.person != null) {
          pay.person = Person.fromData(p.person!);
        }
        c.pays.add(pay);
      });
      result.add(c);
    });

    return result;
  }

  // دریافت لیست چک ها با توجه به وضعیت
  Future<List<Cheque>> allChequesByStatus(String status) async {
    final allCheques = await _chequeDao.allChequesByStatus(status);
    List<Cheque> result = [];
    allCheques.forEach((element) {
      var c = Cheque.fromData(element.cheque);
      element.pays?.forEach((p) {
        var pay = Pay.fromData(p.pay);
        if (p.person != null) {
          pay.person = Person.fromData(p.person!);
        }
        c.pays.add(pay);
      });
      result.add(c);
    });

    return result;
  }

  // دریافت بزرگترین مقدار updated_at از دیتابیس محلی
  Future<DateTime?> getLatestChequeUpdatedAt() async {
    return await _chequeDao.getLatestUpdatedAt();
  }

  // دریافت رکوردهای نیازمند همگام‌سازی
  Future<List<Cheque>> getChequePendingRecords() async {
    final pendingRecords = await _chequeDao.getPendingRecords();
    return pendingRecords
        .toList()
        .map((record) => Cheque.fromData(record))
        .toList();
  }

  //دریافت رکورد های حذف شده
  Future<List<String>> getChequeDeletedRecords() async {
    final pendingRecords = await _chequeDao.getDeletedRecords();
    return pendingRecords.toList().map((record) => record.uuid).toList();
  }

  // تعداد رکوردهای نیازمند همگام‌سازی
  Future<int> getChequePendingCount() async {
    var r = await _chequeDao.getPendingCount();
    return r;
  }

  //گوش دادن به تغییرات بصورت دائمی
  Stream<int> watchChequePendingCount() {
    return _chequeDao.watchPendingCount();
  }

  // ثبت لیست در دیتابیس
  Future<List<Cheque>> insertCheques(List<dynamic> chequeList) async {
    List<ChequeCompanion> insertCheque = [];

    for (var cheque in chequeList) {
      insertCheque.add(Cheque.toCompanion(cheque));
    }
    if (insertCheque.isNotEmpty) {
      await _chequeDao.insertCheques(insertCheque);
    }

    return insertCheque.map((p) => Cheque.fromCompanion(p)).toList();
  }

  //حذف چک
  deleteCheque(Cheque element) async {
    var result = await _chequeDao.deleteCheque(element.uuid ?? "");
  }

  //حذف چک با آی دی
  updateSyncStatus(String uuid, String status, DateTime updatedAt) async {
    var result = await _chequeDao.updateSyncStatus(uuid, status, updatedAt);
  }

  //</editor-fold>

  ///*******************            توابع سرور               *******************///
  //<editor-fold desc="Pay">
  // دریافت لیست جدیدترین تغییرات از سرور و ثبت در دیتابیس
  Future<List<Pay>> fetchPayObjects(DateTime? latestUpdatedAt) async {
    final remotePay = await _payService.fetchData(
      latestUpdatedAt: latestUpdatedAt,
    );

    final insertedList = await insertPays(remotePay);
    return insertedList;
  }

  // ارسال اطلاعات به سرور
  Future<List<Pay>> syncPayChanges(List<Pay> pendingRecords) async {
    try {
      // ارسال تغییرات به سرور
      List<Pay> synced = await _payService.syncWithServer(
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
      await insertPays(synced);
      return synced;
    } catch (e) {
      print('Failed to sync changes: $e');
      return [];
    }
  }

  // ارسال موارد حذف شده به سرور
  Future<List<String>> syncPayDeleted(List<String> deletedRecords) async {
    try {
      List<String> synced = await _payService.syncDeletedWithServer(
        deletedRecords,
      );

      // در صورتی که حذف در سرور با موفقیت باشد، رکورد کاملا در لوکال هم حذف می شود
      for (var record in synced) {
        await _payDao.deletePay(record);
      }
      return synced;
    } catch (e) {
      getx.Get.snackbar('Error', 'Failed to sync delete: $e');
      return [];
    }
  }

  //</editor-fold>

  //<editor-fold desc="Cheque">
  // دریافت لیست جدیدترین تغییرات از سرور و ثبت در دیتابیس
  Future<List<Cheque>> fetchChequeObjects(DateTime? latestUpdatedAt) async {
    final remoteCheque = await _chequeService.fetchData(
      latestUpdatedAt: latestUpdatedAt,
    );

    final insertedList = await insertCheques(remoteCheque);
    return insertedList;
  }

  // ارسال اطلاعات به سرور
  Future<List<Cheque>> syncChequeChanges(List<Cheque> pendingRecords) async {
    try {
      // ارسال تغییرات به سرور
      List<Cheque> synced = await _chequeService.syncWithServer(
        pendingRecords,
        (i) => i.toJson(),
      );

      // API ممکن است پاسخ موفق را با data خالی برگرداند؛ در این حالت نیز
      // رکوردهای ارسالی نباید محلی در حالت pending باقی بمانند.
      if (synced.isEmpty && pendingRecords.isNotEmpty) {
        synced = pendingRecords;
      }

      // به‌روزرسانی وضعیت رکوردها به "synced"
      for (var record in synced) {
        record.syncStatus = SyncStatus.synced;
        record.updatedAt = record.updatedAt ?? DateTime.now();
        record.createdAt = record.createdAt ?? DateTime.now();
        record.syncStatus = SyncStatus.synced;
      }
      await insertCheques(synced);
      return synced;
    } catch (e) {
      print('Failed to sync changes: $e');
      return [];
    }
  }

  // ارسال موارد حذف شده به سرور
  Future<List<String>> syncChequeDeleted(List<String> deletedRecords) async {
    try {
      List<String> synced = await _chequeService.syncDeletedWithServer(
        deletedRecords,
      );

      // در صورتی که حذف در سرور با موفقیت باشد، رکورد کاملا در لوکال هم حذف می شود
      for (var record in synced) {
        await _chequeDao.deleteCheque(record);
      }
      return synced;
    } catch (e) {
      getx.Get.snackbar('Error', 'Failed to sync delete: $e');
      return [];
    }
  }

  //</editor-fold>
}

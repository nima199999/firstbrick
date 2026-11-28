import 'package:get/get.dart' as getx;
import 'package:khesht/local/dao/phone_dao.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/services/basic_api_service.dart';
import 'package:khesht/utils/sync_status.dart';

import '../models/phone_model.dart';

class PhoneRepository {
  late BasicApiService<Phone> _basicService;
  final PhoneDao _phoneDao;

  PhoneRepository(this._phoneDao) {
    _basicService = BasicApiService<Phone>("phone", Phone.fromJson);
  }

  //<editor-fold desc="دیتابیس">

  // دریافت لیست phones
  Future<List<Phone>> allPhones() async {
    final allPhones = await _phoneDao.getAllPhone();
    return allPhones.toList().map((record) => Phone.fromData(record)).toList();
  }

  Future<int> countPhones() => _phoneDao.countPhones();

  // دریافت بزرگترین مقدار updated_at از دیتابیس محلی
  Future<DateTime?> getLatestUpdatedAt() async {
    return await _phoneDao.getLatestUpdatedAt();
  }

  // دریافت رکوردهای نیازمند همگام‌سازی
  Future<List<Phone>> getPendingRecords() async {
    final pendingRecords = await _phoneDao.getPendingRecords();
    return pendingRecords
        .toList()
        .map((record) => Phone.fromData(record))
        .toList();
  }

  //دریافت رکورد های حذف شده
  Future<List<String>> getDeletedRecords() async {
    final pendingRecords = await _phoneDao.getDeletedRecords();
    return pendingRecords.toList().map((record) => record.uuid).toList();
  }

  // تعداد رکوردهای نیازمند همگام‌سازی
  Future<int> getPendingCount() async {
    var r = await _phoneDao.getPendingCount();
    return r;
  }

  //گوش دادن به تغییرات بصورت دائمی
  Stream<int> watchPendingCount() {
    return _phoneDao.watchPendingCount();
  }

  //دریافت لیست تلفن های یک مشتری
  Future<List<Phone>> getPhonesForCustomer(String personUuid) async {
    var resultData = await _phoneDao.getPhonesForCustomer(personUuid);
    List<Phone> result = [];
    resultData.forEach((element) {
      result.add(Phone.fromData(element));
    });
    return result;
  }

  // ثبت لیست در دیتابیس
  Future<List<Phone>> insertPhones(
    List<dynamic> phoneList, {
    void Function(int processed, int total)? onProgress,
  }) async {
    print('[PHONE_SYNC] preparing ${phoneList.length} records for local insert');
    List<PhoneCompanion> insertPhone = [];

    for (var phone in phoneList) {
      var f = Phone.toCompanion(phone);
      insertPhone.add(f);
    }
    if (insertPhone.isNotEmpty) {
      try {
        const chunkSize = 100;
        onProgress?.call(0, insertPhone.length);
        for (var start = 0; start < insertPhone.length; start += chunkSize) {
          final end = start + chunkSize < insertPhone.length
              ? start + chunkSize
              : insertPhone.length;
          await _phoneDao.insertPhones(insertPhone.sublist(start, end));
          onProgress?.call(end, insertPhone.length);
          print(
            '[PHONE_SYNC] local insert progress: '
            '$end/${insertPhone.length} '
            'remaining=${insertPhone.length - end}',
          );
        }
        final localCount = await _phoneDao.countPhones();
        print(
          '[PHONE_SYNC] local insert completed: batch=${insertPhone.length}, '
          'localCount=$localCount',
        );
      } catch (e) {
        print('[PHONE_SYNC] local insert failed: $e');
        rethrow;
      }
    } else {
      print('[PHONE_SYNC] local insert skipped because the batch is empty');
    }

    return insertPhone.map((p) => Phone.fromCompanion(p)).toList();
  }

  //چک کردن تکراری نبودن تلفن
  Future<List<Phone>> checkPhoneExists(
    String phone, {
    bool similar = false,
  }) async {
    var result = await _phoneDao.checkPhoneExists(phone, similar: similar);
    return result.map((e) => Phone.fromData(e)).toList();
  }

  //</editor-fold>

  //<editor-fold desc="سرور">
  // دریافت لیست جدیدترین تغییرات از سرور و ثبت در دیتابیس
  Future<List<Phone>> fetchObjects(
    DateTime? latestUpdatedAt, {
    void Function(int processed, int total)? onInsertProgress,
  }) async {
    print(
      '[PHONE_SYNC] requesting server records with '
      'lastUpdatedAt=$latestUpdatedAt',
    );
    try {
      final remotePhone = await _basicService.fetchData(
        latestUpdatedAt: latestUpdatedAt,
      );
      print('[PHONE_SYNC] server response count=${remotePhone.length}');
      if (remotePhone.isNotEmpty) {
        final first = remotePhone.first;
        print(
          '[PHONE_SYNC] first server record uuid=${first.uuid}, '
          'personUuid=${first.personUuid}, phone=${first.phone}',
        );
      }

      final insertedList = await insertPhones(
        remotePhone,
        onProgress: onInsertProgress,
      );
      print('[PHONE_SYNC] fetchObjects finished inserted=${insertedList.length}');
      return insertedList;
    } catch (error, stackTrace) {
      print('[PHONE_SYNC] fetchObjects failed: $error');
      print(stackTrace);
      rethrow;
    }
  }

  // ارسال اطلاعات به سرور
  Future<List<Phone>> syncChanges(List<Phone> pendingRecords) async {
    try {
      // ارسال تغییرات به سرور
      List<Phone> synced = await _basicService.syncWithServer(
        pendingRecords,
        (p) => p.toJson(),
      );

      // به‌روزرسانی وضعیت رکوردها به "synced"
      for (var record in synced) {
        await _phoneDao.updateSyncStatus(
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
  Future<List<String>> syncDeleted(List<String> deletedRecords) async {
    try {
      List<String> synced = await _basicService.syncDeletedWithServer(
        deletedRecords,
      );

      // در صورتی که حذف در سرور با موفقیت باشد، رکورد کاملا در لوکال هم حذف می شود
      for (var record in synced) {
        await _phoneDao.deletePhone(record);
      }
      return synced;
    } catch (e) {
      getx.Get.snackbar('Error', 'Failed to sync delete: $e');
      return [];
    }
  }
  //</editor-fold>
}

import 'package:get/get.dart' as getx;
import 'package:khesht/local/dao/address_dao.dart';
import 'package:khesht/local/dao/person_dao.dart';
import 'package:khesht/local/dao/person_role_dao.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/models/address_model.dart';
import 'package:khesht/models/activity_times_cache.dart';
import 'package:khesht/models/invoice_model.dart';
import 'package:khesht/models/person_role_model.dart';
import 'package:khesht/local/tables/person_role_table.dart' as tbl;
import 'package:khesht/models/phone_model.dart';
import 'package:khesht/models/submit_model.dart';
import 'package:khesht/models/summary_model.dart';
import 'package:khesht/services/basic_api_service.dart';
import 'package:khesht/services/supplier_payment_info_service.dart';
import 'package:khesht/utils/sync_status.dart';

import '../models/person_model.dart';

class PersonRepository {
  late final BasicApiService<Person> _personService;
  late final BasicApiService<PersonRole> _personRoleService;
  late final BasicApiService<Address> _addressService;
  final PersonDao _personDao;
  final PersonRoleDao _personRoleDao;
  final AddressDao _addressDao;

  PersonRepository(this._personDao, this._personRoleDao, this._addressDao) {
    _personService = BasicApiService<Person>("person", Person.fromJson);
    _personRoleService = BasicApiService<PersonRole>(
      "person_role",
      PersonRole.fromJson,
    );
    _addressService = BasicApiService<Address>("address", Address.fromJson);
  }

  Future<ActivityTimesCache> incomingActivityCache(String kind) async {
    final cached = await _personDao.readIncomingActivityCache(kind);
    return ActivityTimesCache(
      times: Map<String, int>.from(cached['times'] as Map),
      fetchedAt: cached['fetchedAt'] as int?,
    );
  }

  Future<void> saveIncomingActivityCache(String kind, Map<String, int> times) =>
      _personDao.writeIncomingActivityCache(kind, times);

  //<editor-fold desc="person">

  // دریافت لیست persons
  Future<List<Person>> getAllPeopleByRole(
    String role, {
    bool includePhones = true,
    bool includeAddresses = true,
    bool includeLatestAddresses = true,
    bool includeLatestInvoiceType = false,
  }) => _getAllPeopleByRole(
    role,
    includePhones: includePhones,
    includeAddresses: includeAddresses,
    includeLatestAddresses: includeLatestAddresses,
    includeLatestInvoiceType: includeLatestInvoiceType,
    rethrowOnError: false,
  );

  /// Reads all people without converting a database failure into an empty
  /// result. Incoming-call matching uses this to avoid false "new customer"
  /// prompts when the local database is temporarily unavailable.
  Future<List<Person>> getAllPeopleByRoleStrict(
    String role, {
    bool includePhones = true,
    bool includeAddresses = true,
    bool includeLatestAddresses = true,
    bool includeLatestInvoiceType = false,
  }) => _getAllPeopleByRole(
    role,
    includePhones: includePhones,
    includeAddresses: includeAddresses,
    includeLatestAddresses: includeLatestAddresses,
    includeLatestInvoiceType: includeLatestInvoiceType,
    rethrowOnError: true,
  );

  Future<List<Person>> _getAllPeopleByRole(
    String role, {
    required bool includePhones,
    required bool includeAddresses,
    required bool includeLatestAddresses,
    required bool includeLatestInvoiceType,
    required bool rethrowOnError,
  }) async {
    final allPersons = await _personDao.getAllPeopleByRole(
      role,
      includePhones: includePhones,
      includeAddresses: includeAddresses,
      rethrowOnError: rethrowOnError,
    );
    final invoiceAddresses =
        includeLatestAddresses && role == PersonRole.customer
        ? await _personDao.getLatestInvoiceAddressByCustomer()
        : const <String, String>{};
    final submitAddresses =
        includeLatestAddresses && role == PersonRole.customer
        ? await _personDao.getLatestSubmitAddressByCustomer()
        : const <String, String>{};
    final latestInvoices =
        includeLatestInvoiceType && role == PersonRole.customer
        ? await _personDao.latestInvoiceByCustomer(
            allPersons.map((record) => record.person?.uuid).whereType<String>(),
          )
        : const <String, InvoiceData>{};
    return allPersons.toList().map((record) {
      if (record.person == null) {
        return Person();
      }
      var item = Person.fromData(record.person!);
      item.latestInvoiceAddress =
          submitAddresses[item.uuid] ?? invoiceAddresses[item.uuid];
      final latestInvoice = latestInvoices[item.uuid];
      item.latestInvoiceIsTemp = latestInvoice?.isTemp;
      item.latestInvoiceAmount = latestInvoice?.total.toInt();
      item.phones = record.phones.map(Phone.fromData).toList();
      item.addresses = record.addresses.map(Address.fromData).toList();
      if (record.summary != null) {
        if (record.summary!.personUuid == item.uuid) {
          item.summary = Summary.fromData(record.summary!);
        }
      }

      return item;
    }).toList();
  }

  Future<List<Person>> getPeopleByRolePage(
    String role, {
    required int limit,
    required int offset,
    bool includePhones = false,
    bool includeLatestAddresses = false,
    bool includeLatestInvoiceType = false,
    String queryText = '',
    int? remainSign,
    bool undeliveredOnly = false,
  }) async {
    final people = await _personDao.getPeopleByRolePage(
      role,
      limit: limit,
      offset: offset,
      includePhones: includePhones,
      queryText: queryText,
      remainSign: remainSign,
      undeliveredOnly: undeliveredOnly,
    );
    final invoiceAddresses =
        includeLatestAddresses && role == PersonRole.customer
        ? await _personDao.getLatestInvoiceAddressByCustomer()
        : const <String, String>{};
    final submitAddresses =
        includeLatestAddresses && role == PersonRole.customer
        ? await _personDao.getLatestSubmitAddressByCustomer()
        : const <String, String>{};
    final latestInvoices =
        includeLatestInvoiceType && role == PersonRole.customer
        ? await _personDao.latestInvoiceByCustomer(
            people.map((record) => record.person!.uuid),
          )
        : const <String, InvoiceData>{};
    return people.map((record) {
      final item = Person.fromData(record.person!);
      final latestInvoice = latestInvoices[item.uuid];
      item.latestInvoiceIsTemp = latestInvoice?.isTemp;
      item.latestInvoiceAmount = latestInvoice?.total.toInt();
      item.latestInvoiceAddress =
          submitAddresses[item.uuid] ?? invoiceAddresses[item.uuid];
      item.phones = record.phones.map(Phone.fromData).toList();
      item.addresses = record.addresses.map(Address.fromData).toList();
      if (record.summary != null && record.summary!.personUuid == item.uuid) {
        item.summary = Summary.fromData(record.summary!);
      }
      return item;
    }).toList();
  }

  Future<Map<String, String>> latestCustomerAddresses({
    Iterable<String>? customerUuids,
  }) async {
    final results = await Future.wait([
      _personDao.getLatestInvoiceAddressByCustomer(
        customerUuids: customerUuids,
      ),
      _personDao.getLatestSubmitAddressByCustomer(customerUuids: customerUuids),
    ]);
    final invoiceAddresses = results[0];
    final submitAddresses = results[1];
    return {...invoiceAddresses, ...submitAddresses};
  }

  Future<Set<String>> customersWithInvoices() =>
      _personDao.getCustomersWithInvoices();

  Future<Map<String, DateTime>> latestCustomerInvoiceDates() =>
      _personDao.getLatestInvoiceDateByCustomer();

  // دریافت یک مشتری
  Future<Person?> customerWithInvoice(String uuid) async {
    final person = await _personDao.customerWithInvoices(uuid);
    if (person?.person == null) {
      return null;
    }
    var item = Person.fromData(person!.person!);
    if (person.summary != null) {
      item.summary = Summary.fromData(person.summary!);
    }

    for (var element in person.invoices) {
      var j = Invoice.fromData(element.invoice);
      for (var s in element.submits) {
        if (s.submit != null) {
          var submit = Submit.fromData(s.submit!);
          if (s.address != null) {
            submit.address = Address.fromData(s.address!);
          }
          j.submits.add(submit);
        }
      }
      item.invoices.add(j);
    }
    return item;
  }

  /// Loads the customer profile without joining every invoice and submission.
  Future<Person?> personProfile(String uuid) async {
    final result = await Future.wait([
      _personDao.getPerson(uuid),
      _personDao.getPersonSummary(uuid),
    ]);
    final personData = result[0] as PersonData?;
    if (personData == null) return null;

    final person = Person.fromData(personData);
    final summaryData = result[1] as SummaryData?;
    if (summaryData != null) {
      person.summary = Summary.fromData(summaryData);
    }
    return person;
  }

  // دریافت بزرگترین مقدار updated_at از دیتابیس محلی
  Future<DateTime?> getLatestPersonUpdatedAt() async {
    return await _personDao.getLatestUpdatedAt();
  }

  // دریافت رکوردهای نیازمند همگام‌سازی
  Future<List<Person>> getPersonPendingRecords() async {
    final pendingRecords = await _personDao.getPendingRecords();
    return pendingRecords
        .toList()
        .map((record) => Person.fromData(record))
        .toList();
  }

  // تعداد رکوردهای نیازمند همگام‌سازی
  Future<int> getPersonPendingCount() async {
    return await _personDao.getPendingCount();
  }

  //گوش دادن به تغییرات بصورت دائمی
  Stream<int> watchPersonPendingCount() {
    return _personDao.watchPendingCount();
  }

  // ثبت لیست در دیتابیس
  Future<List<Person>> insertPersons(List<dynamic> personList) async {
    List<PersonCompanion> insertPerson = [];
    // Downloads run before uploads. Preserve a locally edited supplier until
    // its payment information has actually reached the server.
    final pendingSupplierUuids = <String>{};
    for (final local in await _personDao.getPendingRecords()) {
      if (await SupplierPaymentInfoService.loadStored(local.uuid) != null) {
        pendingSupplierUuids.add(local.uuid);
      }
    }

    for (var person in personList) {
      if (person is Person && pendingSupplierUuids.contains(person.uuid)) {
        continue;
      }
      insertPerson.add(Person.toCompanion(person));
    }
    if (insertPerson.isNotEmpty) {
      try {
        await _personDao.insertPersons(insertPerson);
        for (final person in personList.whereType<Person>()) {
          final info = person.supplierPaymentInfo;
          final uuid = person.uuid;
          if (info != null && uuid != null && !pendingSupplierUuids.contains(uuid)) {
            await SupplierPaymentInfoService.save(uuid, info, fromServer: true);
          }
        }
      } catch (e) {
        return [];
      }
    }

    return personList.whereType<Person>().toList();
  }

  Future<int> deletePerson(String uuid) => _personDao.deletePerson(uuid);

  //</editor-fold>

  //<editor-fold desc="person role">

  // دریافت لیست personRoles
  Future<List<PersonRole>> allPersonRoles() async {
    final allPersonRoles = await _personRoleDao.getAllPersonRole();
    return allPersonRoles
        .toList()
        .map((record) => PersonRole.fromData(record))
        .toList();
  }

  // دریافت بزرگترین مقدار updated_at از دیتابیس محلی
  Future<DateTime?> getPersonRoleLatestUpdatedAt() async {
    return await _personRoleDao.getLatestUpdatedAt();
  }

  // دریافت رکوردهای نیازمند همگام‌سازی
  Future<List<PersonRole>> getPersonRolePendingRecords() async {
    await _personRoleDao.deleteInvalidPendingRecords();
    final pendingRecords = await _personRoleDao.getPendingRecords();
    return pendingRecords
        .toList()
        .map((record) => PersonRole.fromData(record))
        .toList();
  }

  // تعداد رکوردهای نیازمند همگام‌سازی
  Future<int> getPersonRolePendingCount() async {
    return await _personRoleDao.getPendingCount();
  }

  //گوش دادن به تغییرات بصورت دائمی
  Stream<int> watchPersonRolePendingCount() {
    return _personRoleDao.watchPendingCount();
  }

  // ثبت لیست در دیتابیس
  Future<List<PersonRole>> insertPersonRoles(
    List<dynamic> personRoleList,
  ) async {
    List<PersonRoleCompanion> insertPersonRole = [];

    for (var personRole in personRoleList) {
      if (personRole is PersonRole &&
          (personRole.personUuid == null ||
              personRole.personUuid!.trim().isEmpty)) {
        continue;
      }
      insertPersonRole.add(PersonRole.toCompanion(personRole));
    }
    if (insertPersonRole.isNotEmpty) {
      try {
        await _personRoleDao.insertPersonRoles(insertPersonRole);
      } catch (e) {
        return [];
      }
    }

    return insertPersonRole.map((p) => PersonRole.fromCompanion(p)).toList();
  }

  //</editor-fold>

  //<editor-fold desc="address">

  // دریافت لیست addresss
  Future<List<Address>> allAddresss() async {
    final allAddresss = await _addressDao.getAllAddress();
    return allAddresss
        .toList()
        .map((record) => Address.fromData(record))
        .toList();
  }

  // دریافت بزرگترین مقدار updated_at از دیتابیس محلی
  Future<DateTime?> getLatestAddressUpdatedAt() async {
    return await _addressDao.getLatestUpdatedAt();
  }

  // دریافت رکوردهای نیازمند همگام‌سازی
  Future<List<Address>> getPendingAddressRecords() async {
    final pendingRecords = await _addressDao.getPendingRecords();
    return pendingRecords
        .toList()
        .map((record) => Address.fromData(record))
        .toList();
  }

  //دریافت رکورد های حذف شده
  Future<List<String>> getDeletedAddressRecords() async {
    final pendingRecords = await _addressDao.getDeletedRecords();
    return pendingRecords.toList().map((record) => record.uuid).toList();
  }

  // تعداد رکوردهای نیازمند همگام‌سازی
  Future<int> getPendingAddressCount() async {
    var r = await _addressDao.getPendingCount();
    return r;
  }

  //گوش دادن به تغییرات بصورت دائمی
  Stream<int> watchPendingAddressCount() {
    return _addressDao.watchPendingCount();
  }

  //دریافت لیست آدرس های یک مشتری
  Future<List<Address>> getAddressesForCustomer(String personUuid) async {
    var resultData = await _addressDao.getAddressesForCustomer(personUuid);
    List<Address> result = [];
    resultData.forEach((element) {
      result.add(Address.fromData(element));
    });
    return result;
  }

  // ثبت لیست در دیتابیس
  Future<List<Address>> insertAddresss(List<dynamic> addressList) async {
    List<AddressCompanion> insertAddress = [];

    for (var address in addressList) {
      insertAddress.add(Address.toCompanion(address));
    }
    if (insertAddress.isNotEmpty) {
      await _addressDao.insertAddresss(insertAddress);
    }

    return insertAddress.map((p) => Address.fromCompanion(p)).toList();
  }

  //</editor-fold>

  //<editor-fold desc="Person">
  // دریافت لیست جدیدترین تغییرات از سرور و ثبت در دیتابیس
  Future<List<Person>> fetchPersonObjects(DateTime? latestUpdatedAt) async {
    final remotePerson = await _personService.fetchData(
      latestUpdatedAt: latestUpdatedAt,
    );

    final insertedList = await insertPersons(remotePerson);
    return insertedList;
  }

  // ارسال اطلاعات به سرور
  Future<List<Person>> syncPersonChanges(List<Person> pendingRecords) async {
    try {
      final paymentInfo = <String, SupplierPaymentInfo?>{};
      for (final person in pendingRecords) {
        final uuid = person.uuid;
        if (uuid != null) {
          paymentInfo[uuid] = await SupplierPaymentInfoService.loadStored(uuid);
        }
      }
      // ارسال تغییرات به سرور
      List<Person> synced = await _personService.syncWithServer(
        pendingRecords,
        (p) {
          final json = p.toJson();
          json['desc'] = SupplierPaymentInfoService.packDescription(
            p.desc,
            paymentInfo[p.uuid],
          );
          return json;
        },
      );

      // به‌روزرسانی وضعیت رکوردها به "synced"
      for (var record in synced) {
        if (record.uuid != null) {
          await SupplierPaymentInfoService.markSynced(record.uuid!);
        }
        await _personDao.updateSyncStatus(
          record.uuid ?? "",
          SyncStatus.synced,
          record.updatedAt ?? DateTime.now(),
        );
      }
      return synced;
    } catch (e) {
      print('Failed to sync changes: $e');
      rethrow;
    }
  }

  // آپلود فایل گزارش
  Future<bool> uploadReportFile(String uuid, String path) async {
    return _personService.uploadInvoiceImage(uuid, path);
  }

  Future<bool> uploadDbBackup(String path) async {
    try {
      // ارسال تغییرات به سرور
      bool result = await _personService.uploadInvoiceImage(
        '',
        path,
        pathEndPoint: 'db',
      );

      return result;
    } catch (e) {
      return false;
    }
  }
  //</editor-fold>

  //<editor-fold desc="Person Role">
  // دریافت لیست جدیدترین تغییرات از سرور و ثبت در دیتابیس
  Future<List<PersonRole>> fetchPersonRoleObjects(
    DateTime? latestUpdatedAt,
  ) async {
    final remotePersonRole = await _personRoleService.fetchData(
      latestUpdatedAt: latestUpdatedAt,
    );

    final insertedList = await insertPersonRoles(remotePersonRole);
    return insertedList;
  }

  // ارسال اطلاعات به سرور
  Future<List<PersonRole>> syncPersonRoleChanges(
    List<PersonRole> pendingRecords,
  ) async {
    try {
      final validRecords = pendingRecords
          .where((record) => record.personUuid?.trim().isNotEmpty == true)
          .toList();
      if (validRecords.isEmpty) return [];
      // ارسال تغییرات به سرور
      List<PersonRole> synced = await _personRoleService.syncWithServer(
        validRecords,
        (p) => p.toJson(),
      );

      // به‌روزرسانی وضعیت رکوردها به "synced"
      for (var record in synced) {
        await _personRoleDao.updateSyncStatus(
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
  //</editor-fold>

  //<editor-fold desc="address">
  // دریافت لیست جدیدترین تغییرات از سرور و ثبت در دیتابیس
  Future<List<Address>> fetchAddressObjects(DateTime? latestUpdatedAt) async {
    final remoteAddress = await _addressService.fetchData(
      latestUpdatedAt: latestUpdatedAt,
    );

    final insertedList = await insertAddresss(remoteAddress);
    return insertedList;
  }

  // ارسال اطلاعات به سرور
  Future<List<Address>> syncAddressChanges(List<Address> pendingRecords) async {
    try {
      // ارسال تغییرات به سرور
      List<Address> synced = await _addressService.syncWithServer(
        pendingRecords,
        (a) => a.toJson(),
      );

      // به‌روزرسانی وضعیت رکوردها به "synced"
      for (var record in synced) {
        await _addressDao.updateSyncStatus(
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
  Future<List<String>> syncAddressDeleted(List<String> deletedRecords) async {
    try {
      List<String> synced = await _addressService.syncDeletedWithServer(
        deletedRecords,
      );

      // در صورتی که حذف در سرور با موفقیت باشد، رکورد کاملا در لوکال هم حذف می شود
      for (var record in synced) {
        await _addressDao.deleteAddress(record);
      }
      return synced;
    } catch (e) {
      getx.Get.snackbar('Error', 'Failed to sync delete: $e');
      return [];
    }
  }
  //</editor-fold>
}

import 'package:drift/drift.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/local/models/invoice.dart';
import 'package:khesht/local/models/person.dart';
import 'package:khesht/local/models/submit.dart';
import 'package:khesht/local/tables/address_table.dart';
import 'package:khesht/local/tables/invoice_table.dart';
import 'package:khesht/local/tables/person_role_table.dart';
import 'package:khesht/local/tables/phone_table.dart';
import 'package:khesht/local/tables/submit_table.dart';
import 'package:khesht/local/tables/summary_table.dart';
import 'package:khesht/models/person_role_model.dart' as m;
import 'package:khesht/utils/sync_status.dart';

import '../tables/person_table.dart';

part 'person_dao.g.dart';

@DriftAccessor(
  tables: [Person, Invoice, Submit, Address, PersonRole, Phone, Summary],
)
class PersonDao extends DatabaseAccessor<AppDatabase> with _$PersonDaoMixin {
  final AppDatabase db;
  bool _activityCacheTableReady = false;

  PersonDao(this.db) : super(db);

  //دریافت تامین کنندگان
  Future<PersonData?> getPerson(String uuid) =>
      (select(person)..where((tbl) => tbl.uuid.equals(uuid))).getSingleOrNull();

  Future<SummaryData?> getPersonSummary(String uuid) => (select(
    summary,
  )..where((tbl) => tbl.personUuid.equals(uuid))).getSingleOrNull();

  Future<Set<String>> getCustomersWithInvoices() async {
    final rows = await (select(
      invoice,
    )..where((tbl) => tbl.syncStatus.isNotIn([SyncStatus.deleted]))).get();
    return rows
        .map((row) => row.customerUuid.trim())
        .where((uuid) => uuid.isNotEmpty)
        .toSet();
  }

  Future<Map<String, InvoiceData>> latestInvoiceByCustomer(
    Iterable<String> customerUuids,
  ) async {
    final uuids = customerUuids.where((uuid) => uuid.isNotEmpty).toSet();
    if (uuids.isEmpty) return {};

    final invoices = await (select(invoice)..where(
          (row) =>
              row.customerUuid.isIn(uuids) &
              row.syncStatus.isNotIn([SyncStatus.deleted]),
        ))
        .get();
    final latest = <String, InvoiceData>{};
    for (final current in invoices) {
      final previous = latest[current.customerUuid];
      if (previous == null ||
          current.date.isAfter(previous.date) ||
          (current.date == previous.date &&
              (current.id > previous.id ||
                  (current.id == previous.id &&
                      current.uuid.compareTo(previous.uuid) > 0)))) {
        latest[current.customerUuid] = current;
      }
    }
    return latest;
  }

  /// Returns the date of the latest active, non-proforma invoice per customer.
  ///
  /// The summary table is recalculated during sync, so it can briefly lag
  /// behind a locally saved invoice. Reading the invoice table directly keeps
  /// customer-list ordering correct while that summary catches up.
  Future<Map<String, DateTime>> getLatestInvoiceDateByCustomer() async {
    final latestDate = invoice.date.max();
    final query = selectOnly(invoice)
      ..addColumns([invoice.customerUuid, latestDate])
      ..where(
        invoice.isTemp.equals(false) &
            invoice.syncStatus.isNotIn([SyncStatus.deleted]),
      )
      ..groupBy([invoice.customerUuid]);

    final rows = await query.get();
    final result = <String, DateTime>{};
    for (final row in rows) {
      final customerUuid = row.read(invoice.customerUuid)?.trim() ?? '';
      final date = row.read(latestDate);
      if (customerUuid.isNotEmpty && date != null) {
        result[customerUuid] = date;
      }
    }
    return result;
  }

  //دریافت تامین کنندگان
  Future<List<PersonModel>> getAllPeopleByRole(
    String role, {
    bool includePhones = true,
    bool includeAddresses = true,
    bool rethrowOnError = false,
  }) async {
    try {
      final query = select(person).join([
        leftOuterJoin(summary, summary.personUuid.equalsExp(person.uuid)),
        leftOuterJoin(personRole, personRole.personUuid.equalsExp(person.uuid)),
      ])..where(personRole.role.equals(role));

      final rows = await query.get();
      final peopleByUuid = <String, PersonModel>{};
      for (var row in rows) {
        final customer = row.readTable(person);
        final summaryData = row.readTableOrNull(summary);
        peopleByUuid.putIfAbsent(
          customer.uuid,
          () => PersonModel(
            person: customer,
            summary: summaryData,
            phones: <PhoneData>[],
            addresses: <AddressData>[],
          ),
        );
      }

      if (peopleByUuid.isEmpty) return [];
      if (includeAddresses) {
        final addressUuids = peopleByUuid.values
            .where(
              (item) => (item.summary?.notDeliveredWeight ?? 0) > 0,
            )
            .map((item) => item.person?.uuid)
            .whereType<String>()
            .toList(growable: false);
        if (addressUuids.isNotEmpty) {
          final addressRows = await (select(address)
                ..where((row) => row.personUuid.isIn(addressUuids)))
              .get();
          for (final row in addressRows) {
            peopleByUuid[row.personUuid]?.addresses.add(row);
          }
        }
      }
      if (includePhones && peopleByUuid.isNotEmpty) {
        final phoneRows = await (select(phone)
              ..where((row) => row.personUuid.isIn(peopleByUuid.keys)))
            .get();
        for (final row in phoneRows) {
          peopleByUuid[row.personUuid]?.phones.add(row);
        }
      }

      return peopleByUuid.values.toList(growable: false);
    } catch (e) {
      if (rethrowOnError) rethrow;
      return [];
    }
  }

  /// Loads one ordered page of people without reading the rest of the table.
  /// The customer list uses this method so the first screenful does not have
  /// to materialize every customer, phone and address before scrolling.
  Future<List<PersonModel>> getPeopleByRolePage(
    String role, {
    required int limit,
    required int offset,
    bool includePhones = false,
    String queryText = '',
    int? remainSign,
    bool undeliveredOnly = false,
  }) async {
    try {
      final latestInvoiceDate = invoice.date.max();
      final query = select(person).join([
        leftOuterJoin(summary, summary.personUuid.equalsExp(person.uuid)),
        leftOuterJoin(personRole, personRole.personUuid.equalsExp(person.uuid)),
        leftOuterJoin(
          invoice,
          invoice.customerUuid.equalsExp(person.uuid) &
              invoice.isTemp.equals(false) &
              invoice.syncStatus.isNotIn([SyncStatus.deleted]),
        ),
      ])..where(personRole.role.equals(role));

      final trimmedQuery = queryText.trim();
      if (trimmedQuery.isNotEmpty) {
        query.where(person.name.like('%$trimmedQuery%'));
      }
      if (remainSign == 1) {
        query.where(summary.remain.isBiggerThanValue(0));
      } else if (remainSign == -1) {
        query.where(summary.remain.isSmallerThanValue(0));
      }
      if (undeliveredOnly) {
        query.where(
          summary.notDeliveredAmount.isBiggerThanValue(0) |
              summary.notDeliveredWeight.isBiggerThanValue(0),
        );
      }

      query
        ..groupBy([person.uuid])
        ..orderBy([
          OrderingTerm(
            expression: latestInvoiceDate,
            mode: OrderingMode.desc,
          ),
          OrderingTerm(expression: person.name),
        ])
        ..limit(limit, offset: offset);

      final rows = await query.get();
      final peopleByUuid = <String, PersonModel>{};
      for (final row in rows) {
        final customer = row.readTable(person);
        peopleByUuid.putIfAbsent(
          customer.uuid,
          () => PersonModel(
            person: customer,
            summary: row.readTableOrNull(summary),
            phones: <PhoneData>[],
            addresses: <AddressData>[],
          ),
        );
      }
      if (peopleByUuid.isEmpty) return [];

      final addressUuids = peopleByUuid.values
          .where(
            (item) => (item.summary?.notDeliveredWeight ?? 0) > 0,
          )
          .map((item) => item.person?.uuid)
          .whereType<String>()
          .toList(growable: false);
      if (addressUuids.isNotEmpty) {
        final addressRows = await (select(address)
              ..where((row) => row.personUuid.isIn(addressUuids)))
            .get();
        for (final row in addressRows) {
          peopleByUuid[row.personUuid]?.addresses.add(row);
        }
      }
      if (includePhones) {
        final phoneRows = await (select(phone)
              ..where((row) => row.personUuid.isIn(peopleByUuid.keys)))
            .get();
        for (final row in phoneRows) {
          peopleByUuid[row.personUuid]?.phones.add(row);
        }
      }
      return peopleByUuid.values.toList(growable: false);
    } catch (_) {
      return [];
    }
  }

  Future<void> _ensureActivityCacheTable() async {
    if (_activityCacheTableReady) return;
    await customStatement('''
      CREATE TABLE IF NOT EXISTS incoming_activity_cache (
        kind TEXT NOT NULL,
        phone TEXT NOT NULL,
        timestamp INTEGER NOT NULL,
        PRIMARY KEY (kind, phone)
      )
    ''');
    _activityCacheTableReady = true;
  }

  Future<Map<String, Object?>> readIncomingActivityCache(String kind) async {
    await _ensureActivityCacheTable();
    final rows = await customSelect(
      'SELECT phone, timestamp FROM incoming_activity_cache WHERE kind = ?',
      variables: [Variable<String>(kind)],
    ).get();
    final times = <String, int>{};
    int? fetchedAt;
    for (final row in rows) {
      final phone = row.read<String>('phone');
      final timestamp = row.read<int>('timestamp');
      if (phone.isEmpty) {
        fetchedAt = timestamp;
      } else {
        times[phone] = timestamp;
      }
    }
    return {'times': times, 'fetchedAt': fetchedAt};
  }

  Future<void> writeIncomingActivityCache(
    String kind,
    Map<String, int> times,
  ) async {
    await _ensureActivityCacheTable();
    final fetchedAt = DateTime.now().millisecondsSinceEpoch;
    await transaction(() async {
      await customStatement(
        'DELETE FROM incoming_activity_cache WHERE kind = ?',
        [kind],
      );
      await customStatement(
        'INSERT INTO incoming_activity_cache (kind, phone, timestamp) VALUES (?, ?, ?)',
        [kind, '', fetchedAt],
      );
      for (final entry in times.entries) {
        await customStatement(
          'INSERT INTO incoming_activity_cache (kind, phone, timestamp) VALUES (?, ?, ?)',
          [kind, entry.key, entry.value],
        );
      }
    });
  }

  Future<Map<String, String>> getLatestInvoiceAddressByCustomer({
    Iterable<String>? customerUuids,
  }) async {
    final uuids = customerUuids?.where((uuid) => uuid.isNotEmpty).toSet();
    final query =
        select(invoice).join([
            innerJoin(address, address.uuid.equalsExp(invoice.addressUuid)),
          ])
          ..where(
            invoice.isTemp.equals(false) &
                invoice.syncStatus.isNotIn([SyncStatus.deleted]),
          )
          ..orderBy([
            OrderingTerm(expression: invoice.date, mode: OrderingMode.desc),
          ]);
    if (uuids?.isNotEmpty == true) {
      query.where(invoice.customerUuid.isIn(uuids!));
    }

    final rows = await query.get();
    final result = <String, String>{};
    for (final row in rows) {
      final invoiceData = row.readTable(invoice);
      final addressData = row.readTable(address);
      final value = addressData.address?.trim();
      if (value != null && value.isNotEmpty) {
        result.putIfAbsent(invoiceData.customerUuid, () => value);
      }
    }
    return result;
  }

  Future<Map<String, String>> getLatestSubmitAddressByCustomer({
    Iterable<String>? customerUuids,
  }) async {
    final uuids = customerUuids?.where((uuid) => uuid.isNotEmpty).toSet();
    final query =
        select(submit).join([
            innerJoin(invoice, invoice.uuid.equalsExp(submit.invoiceUuid)),
            innerJoin(address, address.uuid.equalsExp(submit.addressUuid)),
          ])
          ..where(
            submit.isTemp.equals(false) &
                submit.syncStatus.isNotIn([SyncStatus.deleted]) &
                invoice.syncStatus.isNotIn([SyncStatus.deleted]),
          )
          ..orderBy([
            OrderingTerm(expression: invoice.date, mode: OrderingMode.desc),
            OrderingTerm(expression: submit.createdAt, mode: OrderingMode.desc),
          ]);
    if (uuids?.isNotEmpty == true) {
      query.where(invoice.customerUuid.isIn(uuids!));
    }

    final rows = await query.get();
    final result = <String, String>{};
    for (final row in rows) {
      final invoiceData = row.readTable(invoice);
      final addressData = row.readTable(address);
      final value = addressData.address?.trim();
      if (value != null && value.isNotEmpty) {
        result.putIfAbsent(invoiceData.customerUuid, () => value);
      }
    }
    return result;
  }

  // دریافت رکوردهایی که نیاز به همگام‌سازی دارند
  Future<List<PersonData>> getPendingRecords() async {
    return await (select(
      person,
    )..where((tbl) => tbl.syncStatus.equals(SyncStatus.pending))).get();
  }

  // افزودن رکورد جدید
  Future<int> insertPerson(PersonCompanion item) async {
    return await into(person).insert(item);
  }

  // افزودن لیستی از رکوردهای جدید
  Future<void> insertPersons(List<PersonCompanion> personList) async {
    await batch((batch) {
      batch.insertAllOnConflictUpdate(person, personList);
    });
  }

  // آپدیت لیستی از رکوردهای جدید
  Future<void> updatePersons(List<PersonCompanion> personList) async {
    await batch((batch) {
      for (final p in personList) {
        batch.update(person, p);
      }
    });
  }

  // به‌روزرسانی رکورد
  Future<bool> updatePerson(PersonCompanion item) async {
    return await update(person)
        .replace(item.copyWith(syncStatus: const Value(SyncStatus.pending)));
  }

  // حذف رکورد
  Future<int> deletePerson(String uuid) async {
    return await (delete(person)..where((tbl) => tbl.uuid.equals(uuid))).go();
  }

  // به‌روزرسانی وضعیت همگام‌سازی
  Future<void> updateSyncStatus(
    String uuid,
    String status,
    DateTime updatedAt,
  ) async {
    await (update(person)..where((tbl) => tbl.uuid.equals(uuid))).write(
      PersonCompanion(syncStatus: Value(status), updatedAt: Value(updatedAt)),
    );
  }

  //  دریافت بزرگترین مقدار updated_at
  Future<DateTime?> getLatestUpdatedAt() async {
    // استفاده از کوئری سفارشی برای دریافت بزرگترین مقدار updated_at
    final query = selectOnly(person)
      ..addColumns([person.updatedAt])
      ..orderBy([
        OrderingTerm(expression: person.updatedAt, mode: OrderingMode.desc),
      ])
      ..limit(1);

    final result = await query.getSingleOrNull();

    return result?.read(person.updatedAt);
  }

  // تعداد ردیف های در انتظار ارسال به سرور
  Future<int> getPendingCount() async {
    final query = selectOnly(person)
      ..addColumns([countAll()])
      ..where(person.syncStatus.equals(SyncStatus.pending));

    final result = await query.getSingle();
    return result.read<int>(countAll()) ?? 0;
  }

  //گوش دادن به تغییرات بصورت دائمی
  Stream<int> watchPendingCount() {
    final query = selectOnly(person)
      ..addColumns([countAll()])
      ..where(person.syncStatus.isIn([SyncStatus.pending, SyncStatus.deleted]));

    return query.watchSingle().map((row) => row.read<int>(countAll()) ?? 0);
  }

  Future<PersonModel?> customerWithInvoices(String uuid) async {
    try {
      final query = select(person).join([
        innerJoin(personRole, personRole.personUuid.equalsExp(person.uuid)),
        leftOuterJoin(invoice, invoice.customerUuid.equalsExp(person.uuid)),
        leftOuterJoin(submit, submit.invoiceUuid.equalsExp(invoice.uuid)),
        leftOuterJoin(address, address.uuid.equalsExp(submit.addressUuid)),
      ])..where(person.uuid.equals(uuid));

      final rows = await query.get();
      List<PersonModel> result = [];

      for (var row in rows) {
        final customerObject = row.readTable(person);
        final invoiceObject = row.readTableOrNull(invoice);
        final submitObject = row.readTableOrNull(submit);
        final submitModel = submitObject != null
            ? SubmitModel(
                submit: submitObject,
                address: row.readTableOrNull(address),
              )
            : null;

        int i = result.indexWhere(
          (element) => element.person?.uuid == customerObject.uuid,
        );

        if (i >= 0) {
          if (invoiceObject != null) {
            int j = result[i].invoices.indexWhere(
              (element) => element.invoice.uuid == invoiceObject.uuid,
            );
            if (j >= 0) {
              if (submitModel != null) {
                result[i].invoices[j].submits.add(submitModel);
              }
            } else {
              result[i].invoices.add(
                InvoiceModel(
                  invoice: invoiceObject,
                  details: [],
                  submits: submitModel != null ? [submitModel] : [],
                ),
              );
            }
          }
        } else {
          var summaryData = await (select(
            summary,
          )..where((tbl) => tbl.personUuid.equals(uuid))).getSingleOrNull();

          result.add(
            PersonModel(
              person: customerObject,
              summary: summaryData,
              invoices: invoiceObject != null
                  ? [
                      InvoiceModel(
                        invoice: invoiceObject,
                        details: [],
                        submits: submitModel != null ? [submitModel] : [],
                      ),
                    ]
                  : [],
            ),
          );
        }
      }

      // مرتب‌سازی لیست مشتری‌ها بر اساس جدیدترین فاکتور
      result.sort((a, b) {
        DateTime? latestA = a.invoices.isNotEmpty
            ? a.invoices
                  .map((i) => i.invoice.date)
                  .reduce((a, b) => a.isAfter(b) ? a : b)
            : DateTime.fromMillisecondsSinceEpoch(0);

        DateTime? latestB = b.invoices.isNotEmpty
            ? b.invoices
                  .map((i) => i.invoice.date)
                  .reduce((a, b) => a.isAfter(b) ? a : b)
            : DateTime.fromMillisecondsSinceEpoch(0);

        return latestB.compareTo(latestA); // مرتب‌سازی نزولی
      });

      return result.isNotEmpty ? result.first : null;
    } catch (e) {
      return null;
    }
  }

  Future<PersonModel?> personWithPhones(String uuid) async {
    try {
      final query = select(person).join([
        innerJoin(personRole, personRole.personUuid.equalsExp(person.uuid)),
        leftOuterJoin(phone, phone.personUuid.equalsExp(person.uuid)),
      ])..where(person.uuid.equals(uuid));

      final rows = await query.get();
      List<PersonModel> result = [];

      for (var row in rows) {
        final customer = row.readTable(person);
        final phones = row.readTableOrNull(phone);

        int i = result.indexWhere(
          (element) => element.person?.uuid == customer.uuid,
        );

        if (i >= 0) {
          if (phones != null) {
            result[i].phones.add(phones);
          }
        } else {
          result.add(
            PersonModel(
              person: customer,
              phones: phones != null ? [phones] : [],
            ),
          );
        }
      }

      return result.isNotEmpty ? result.first : null;
    } catch (e) {
      return null;
    }
  }
}

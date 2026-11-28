import 'package:drift/drift.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/models/invoice_model.dart';
import 'package:khesht/models/marketer_document_policy.dart';
import 'package:khesht/models/person_model.dart';
import 'package:khesht/models/person_role_model.dart';
import 'package:khesht/repositories/person_repository.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:khesht/utils/build_mode.dart';
import 'package:uuid/uuid.dart';

class MarketerRepository {
  MarketerRepository(this.database, this.people);
  final AppDatabase database;
  final PersonRepository people;
  Person? localIdentity;
  String mainSmsPhone = initialMainAppSmsPhone;

  String get localUuid => localIdentity!.uuid!;
  bool get isActive => localIdentity?.isActive ?? false;
  MarketerDocumentPolicy get policy =>
      MarketerDocumentPolicy.parse(localIdentity?.marketerDocumentMode);

  Future<void> initializeSettings() async {
    await database.customStatement(
      'CREATE TABLE IF NOT EXISTS marketer_app_setting (setting_key TEXT PRIMARY KEY, setting_value TEXT NOT NULL)',
    );
    final setting = await database
        .customSelect(
          "SELECT setting_value FROM marketer_app_setting WHERE setting_key = 'sms_copy_phone'",
        )
        .getSingleOrNull();
    if (setting != null)
      mainSmsPhone = setting.read<String>('setting_value');
    else if (mainSmsPhone.isNotEmpty)
      await setMainSmsPhone(mainSmsPhone);
  }

  Future<void> setMainSmsPhone(String phone) async {
    if (!RegExp(r'^\+?[0-9]{7,15}$').hasMatch(phone))
      throw ArgumentError('Invalid phone');
    await database.transaction(() async {
      await database.customStatement(
        "INSERT OR REPLACE INTO marketer_app_setting (setting_key, setting_value) VALUES ('sms_copy_phone', ?)",
        [phone],
      );
      await database.customStatement(
        '''
        UPDATE person SET marketer_sms_copy_phone = ?, sync_status = 'pending'
        WHERE uuid IN (SELECT person_uuid FROM person_role WHERE role = 'marketer')
      ''',
        [phone],
      );
    });
    mainSmsPhone = phone;
    localIdentity?.marketerSmsCopyPhone = phone;
  }

  Future<void> initializeLocalIdentity() async {
    await database.customStatement(
      'CREATE TABLE IF NOT EXISTS marketer_local_identity (id INTEGER PRIMARY KEY, person_uuid TEXT NOT NULL)',
    );
    final saved = await database
        .customSelect(
          'SELECT person_uuid FROM marketer_local_identity WHERE id = 1',
        )
        .getSingleOrNull();
    if (saved != null) {
      final person = await database.personDao.getPerson(
        saved.read<String>('person_uuid'),
      );
      if (person != null) {
        localIdentity = Person.fromData(person);
        if (localIdentity!.marketerSmsCopyPhone?.isNotEmpty != true &&
            mainSmsPhone.isNotEmpty) {
          localIdentity!.marketerSmsCopyPhone = mainSmsPhone;
          await saveMarketer(localIdentity!);
        }
        return;
      }
    }
    await database.transaction(() async {
      final identity = Person(
        uuid: const Uuid().v4(),
        name: 'بازاریاب',
        marketerDocumentMode: MarketerDocumentPolicy.invoice.value,
        marketerSmsCopyPhone: mainSmsPhone.isNotEmpty ? mainSmsPhone : null,
        createdAt: DateTime.now(),
      );
      identity.marketerUuid = identity.uuid;
      await saveMarketer(identity, isNew: true);
      await database.customStatement(
        'INSERT OR REPLACE INTO marketer_local_identity (id, person_uuid) VALUES (1, ?)',
        [identity.uuid],
      );
      localIdentity = identity;
      // Only pending records from older, local marketer builds are adopted.
      // Server records (synced) and records owned by someone else stay excluded.
      await database.customStatement(
        '''
        UPDATE person SET marketer_uuid = ?
        WHERE marketer_uuid IS NULL AND sync_status = 'pending'
          AND uuid IN (SELECT person_uuid FROM person_role WHERE role = 'customer')
      ''',
        [identity.uuid],
      );
      await database.customStatement(
        '''
        UPDATE invoice SET marketer_uuid = ?
        WHERE marketer_uuid IS NULL AND sync_status = 'pending'
          AND customer_uuid IN (SELECT uuid FROM person WHERE marketer_uuid = ?)
      ''',
        [identity.uuid, identity.uuid],
      );
    });
  }

  bool ownsCustomer(Person customer) => customer.marketerUuid == localUuid;
  bool ownsInvoice(Invoice invoice) => invoice.marketerUuid == localUuid;
  bool canSave(Invoice invoice) =>
      isActive && ownsInvoice(invoice) && policy.allows(invoice.isTemp);

  Stream<Person?> watchLocalIdentity() =>
      (database.select(database.person)
            ..where((row) => row.uuid.equals(localUuid)))
          .watchSingleOrNull()
          .map((row) => row == null ? null : Person.fromData(row));

  Future<void> setMarketerActive(Person marketer, bool active) async {
    final uuid = marketer.uuid;
    if (uuid == null) throw ArgumentError('Marketer has no identifier');
    final role =
        await (database.select(database.personRole)
              ..where(
                (row) =>
                    row.personUuid.equals(uuid) &
                    row.role.equals(PersonRole.marketer),
              )
              ..limit(1))
            .getSingleOrNull();
    if (role == null) throw StateError('Person is not a marketer');
    final count =
        await (database.update(
          database.person,
        )..where((row) => row.uuid.equals(uuid))).write(
          PersonCompanion(
            isActive: Value(active),
            updatedAt: Value(DateTime.now()),
            syncStatus: const Value(SyncStatus.pending),
          ),
        );
    if (count != 1) throw StateError('Marketer status was not saved');
    marketer.isActive = active;
    if (localIdentity?.uuid == uuid) localIdentity!.isActive = active;
  }

  Future<List<Person>> allMarketers() =>
      people.getAllPeopleByRole(PersonRole.marketer);

  Future<void> saveMarketer(Person person, {bool isNew = false}) async {
    person.uuid ??= const Uuid().v4();
    person.marketerUuid = person.uuid;
    if (!isMarketerBuild && mainSmsPhone.isNotEmpty)
      person.marketerSmsCopyPhone = mainSmsPhone;
    person.syncStatus = SyncStatus.pending;
    person.updatedAt = DateTime.now();
    final saved = await people.insertPersons([person]);
    if (saved.isEmpty) throw StateError('Marketer profile was not saved');
    if (isNew) {
      await people.insertPersonRoles([
        PersonRole(personUuid: person.uuid, role: PersonRole.marketer),
      ]);
    }
    if (localIdentity?.uuid == person.uuid) localIdentity = person;
  }

  Future<List<Invoice>> invoicesFor(String marketerUuid) async =>
      (await (database.select(
            database.invoice,
          )..where((row) => row.marketerUuid.equals(marketerUuid))).get())
          .map(Invoice.fromData)
          .where((invoice) => invoice.syncStatus != SyncStatus.deleted)
          .toList();
}


import 'package:drift/drift.dart';
import 'package:intl/intl.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:khesht/utils/server_date.dart';
import 'package:uuid/uuid.dart';

class Phone {
  String? uuid;
  String? personUuid;
  String? phone;
  String? tag;
  DateTime? createdAt;
  DateTime? updatedAt;
  String syncStatus;

  Phone({
    this.uuid,
    this.personUuid,
    this.phone,
    this.tag,
    this.createdAt,
    this.updatedAt,
    this.syncStatus = SyncStatus.pending,
  });

  factory Phone.fromJson(Map<String, dynamic> json) {
    return Phone(
      uuid: json['uuid'],
      personUuid: json['person_uuid'],
      phone: json['phone'],
      tag: json['tag'],
      createdAt: parseServerDate(json['created_at']),
      updatedAt: parseServerDate(json['updated_at']),
        syncStatus: SyncStatus.synced
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uuid': uuid,
      'person_uuid': personUuid,
      'phone': phone,
      'tag': tag,
    };
  }



  //<editor-fold desc="توابع کمکی">

  // تبدیل تیبل به مدل
  static Phone fromData(PhoneData phoneData) {
    return Phone(
      uuid: phoneData.uuid,
      personUuid: phoneData.personUuid,
      phone: phoneData.phone,
      tag: phoneData.tag,
      createdAt: phoneData.createdAt,
      updatedAt: phoneData.updatedAt,
      syncStatus: phoneData.syncStatus,
    );
  }

  // تبدیل تیبل به مدل از کامپنین
  static Phone fromCompanion(PhoneCompanion phoneData) {
    return Phone(
      uuid: phoneData.uuid.value,
      personUuid: phoneData.personUuid.value,
      phone: phoneData.phone.value,
      tag: phoneData.tag.value,
      createdAt: phoneData.createdAt.value,
      updatedAt: phoneData.updatedAt.value,
      syncStatus: phoneData.syncStatus.value,
    );
  }

  // تبدیل مدل به تیبل
  static PhoneCompanion toCompanion(Phone phone) {
    return PhoneCompanion.insert(
      uuid: phone.uuid ?? const Uuid().v4(),
      personUuid: phone.personUuid??"",
      phone: Value(phone.phone),
      tag: Value(phone.tag),
      createdAt: Value(phone.createdAt),
      updatedAt: Value(phone.updatedAt),
        syncStatus: Value(phone.syncStatus)
    );
  }

//</editor-fold>
}

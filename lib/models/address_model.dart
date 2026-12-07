
import 'package:drift/drift.dart';
import 'package:intl/intl.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:khesht/utils/server_date.dart';
import 'package:uuid/uuid.dart';

const String contactOnlyAddressTag = 'invoice_contact_only';
const String warehouseAddressTagPrefix = 'warehouse_address:';

bool isCustomerOwnedAddress(Address address) {
  final value = address.address?.trim() ?? '';
  final tag = address.tag?.trim() ?? '';
  return address.syncStatus != SyncStatus.deleted &&
      value.isNotEmpty &&
      tag != contactOnlyAddressTag &&
      !tag.startsWith(warehouseAddressTagPrefix);
}

class Address {
  String? uuid;
  String? personUuid;
  String? address;
  String? tag;
  DateTime? createdAt;
  DateTime? updatedAt;
  String syncStatus;

  Address({
    this.uuid,
    this.personUuid,
    this.address,
    this.tag,
    this.createdAt,
    this.updatedAt,
    this.syncStatus = SyncStatus.pending,
  });

  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      uuid: json['uuid'],
      personUuid: json['person_uuid'],
      address: json['address'],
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
      'address': address,
      'tag': tag,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }



  //<editor-fold desc="توابع کمکی">

  // تبدیل تیبل به مدل
  static Address fromData(AddressData addressData) {
    return Address(
      uuid: addressData.uuid,
      personUuid: addressData.personUuid,
      address: addressData.address,
      tag: addressData.tag,
      createdAt: addressData.createdAt,
      updatedAt: addressData.updatedAt,
      syncStatus: addressData.syncStatus,
    );
  }

  // تبدیل تیبل به مدل از کامپنین
  static Address fromCompanion(AddressCompanion addressData) {
    return Address(
      uuid: addressData.uuid.value,
      personUuid: addressData.personUuid.value,
      address: addressData.address.value,
      tag: addressData.tag.value,
      createdAt: addressData.createdAt.value,
      updatedAt: addressData.updatedAt.value,
      syncStatus: addressData.syncStatus.value,
    );
  }

  // تبدیل مدل به تیبل
  static AddressCompanion toCompanion(Address address) {
    return AddressCompanion.insert(
      uuid: address.uuid ?? const Uuid().v4(),
      personUuid: address.personUuid??"",
      address: Value(address.address),
      tag: Value(address.tag),
      createdAt: Value(address.createdAt),
      updatedAt: Value(address.updatedAt),
        syncStatus: Value(address.syncStatus)
    );
  }

//</editor-fold>
}

import 'package:drift/drift.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:khesht/utils/server_date.dart';
import 'package:uuid/uuid.dart';

class PersonRole {
  String? uuid;
  String? personUuid;
  final String role;
  DateTime? createdAt;
  DateTime? updatedAt;
  String syncStatus;

  PersonRole({
    this.uuid,
    this.personUuid,
    required this.role,
    this.createdAt,
    this.updatedAt,
    this.syncStatus = SyncStatus.pending,
  });

  factory PersonRole.fromJson(Map<String, dynamic> json) {
    return PersonRole(
      uuid: json['uuid'],
      personUuid: json['person_uuid'],
      role: json['role'],
      createdAt: parseServerDate(json['created_at']),
      updatedAt: parseServerDate(json['updated_at']),
      syncStatus: SyncStatus.synced,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uuid': uuid,
      'person_uuid': personUuid,
      'role': role,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  //<editor-fold desc="توابع کمکی">

  // تبدیل تیبل به مدل
  static PersonRole fromData(PersonRoleData personRoleData) {
    return PersonRole(
      uuid: personRoleData.uuid,
      personUuid: personRoleData.personUuid,
      role: personRoleData.role ?? PersonRole.customer,
      createdAt: personRoleData.createdAt,
      updatedAt: personRoleData.updatedAt,
      syncStatus: personRoleData.syncStatus,
    );
  }

  // تبدیل تیبل به مدل از کامپنین
  static PersonRole fromCompanion(PersonRoleCompanion personRoleData) {
    return PersonRole(
      uuid: personRoleData.uuid.value,
      personUuid: personRoleData.personUuid.value,
      role: personRoleData.role.value ?? PersonRole.customer,
      createdAt: personRoleData.createdAt.value,
      updatedAt: personRoleData.updatedAt.value,
      syncStatus: personRoleData.syncStatus.value,
    );
  }

  // تبدیل مدل به تیبل
  static PersonRoleCompanion toCompanion(PersonRole personRole) {
    return PersonRoleCompanion.insert(
      uuid: personRole.uuid ?? const Uuid().v4(),
      personUuid: personRole.personUuid ?? "",
      role: Value(personRole.role),
      createdAt: Value(personRole.createdAt),
      updatedAt: Value(personRole.updatedAt),
      syncStatus: Value(personRole.syncStatus),
    );
  }

  //</editor-fold>

  static const String customer = 'customer';
  static const String supplier = 'supplier';
  static const String driver = 'driver';
  static const String marketer = 'marketer';

  static const Map<String, String> roleNames = {
    customer: "مشتری",
    supplier: "تامین کننده",
    driver: "راننده",
    marketer: "بازاریاب",
  };
}

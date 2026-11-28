
import 'package:drift/drift.dart';
import 'package:intl/intl.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/models/category_model.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:uuid/uuid.dart';

import 'package:drift/drift.dart';
import 'package:intl/intl.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:uuid/uuid.dart';

class Factory {
  String? uuid;
  String name;
  String? address;
  double? discount;
  bool isActive;
  DateTime? createdAt;
  DateTime? updatedAt;
  String syncStatus;

  Factory({
    this.uuid,
    this.name="",
    this.address,
    this.discount,
    this.isActive=true,
    this.createdAt,
    this.updatedAt,
    this.syncStatus = SyncStatus.pending,
  });

  List<Category> categories=[];

  factory Factory.fromJson(Map<String, dynamic> json) {
      return Factory(
            uuid: json['uuid'],
            name: json['name'],
            address: json['address'],
            discount: double.tryParse(json['discount'].toString())??0,
            isActive: json['is_active']==1,
            createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
            updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
          syncStatus: SyncStatus.synced
          );

  }

  Map<String, dynamic> toJson() {
    return {
      'uuid': uuid,
      'name': name,
      'address': address,
      'discount': discount,
      'is_active': isActive?1:0,
      'sync_status': syncStatus,
    };
  }

  // تبدیل Data به Model
  static Factory fromData(FactoryData data) {
    return Factory(
      uuid: data.uuid,
      name: data.name,
      address: data.address,
      discount: data.discount,
      isActive: data.isActive,
      createdAt: data.createdAt,
      updatedAt: data.updatedAt,
      syncStatus: data.syncStatus,
    );
  }

  // تبدیل Companion به Model
  static Factory fromCompanion(FactoryCompanion companion) {
    return Factory(
      uuid: companion.uuid.value,
      name: companion.name.value,
      address: companion.address.value,
      discount: companion.discount.value,
      isActive: companion.isActive.value,
      createdAt: companion.createdAt.value,
      updatedAt: companion.updatedAt.value,
      syncStatus: companion.syncStatus.value,
    );
  }

  // تبدیل Model به Companion
  static FactoryCompanion toCompanion(Factory model) {
    return FactoryCompanion.insert(
      uuid: model.uuid ?? const Uuid().v4(),
      name: model.name,
      address: Value(model.address),
      discount: Value(model.discount),
      isActive: model.isActive,
      createdAt: Value(model.createdAt),
      updatedAt: Value(model.updatedAt),
      syncStatus: Value(model.syncStatus),
    );
  }
}
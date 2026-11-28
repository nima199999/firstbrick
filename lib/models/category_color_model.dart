
import 'package:drift/drift.dart';
import 'package:intl/intl.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/models/category_model.dart';
import 'package:khesht/models/color_model.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:uuid/uuid.dart';

import 'package:drift/drift.dart';
import 'package:intl/intl.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:uuid/uuid.dart';

class CategoryColor {
  String? uuid;
  String categoryUuid;
  String colorUuid;
  DateTime? createdAt;
  DateTime? updatedAt;
  String syncStatus;

  CategoryColor({
    this.uuid,
    this.categoryUuid="",
    this.colorUuid="",
    this.createdAt,
    this.updatedAt,
    this.color,
    this.syncStatus = SyncStatus.pending,
  });

  Color? color;

  factory CategoryColor.fromJson(Map<String, dynamic> json) {
    return CategoryColor(
      uuid: json['uuid'],
      categoryUuid: json['category_uuid'],
      colorUuid: json['color_uuid'],
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
        syncStatus: SyncStatus.synced
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uuid': uuid,
      'category_uuid': categoryUuid,
      'color_uuid': colorUuid,
    };
  }

  // تبدیل Data به Model
  static CategoryColor fromData(CategoryColorData data) {
    return CategoryColor(
      uuid: data.uuid,
      categoryUuid: data.categoryUuid,
      colorUuid: data.colorUuid,
      createdAt: data.createdAt,
      updatedAt: data.updatedAt,
      syncStatus: data.syncStatus,
    );
  }

  // تبدیل Companion به Model
  static CategoryColor fromCompanion(CategoryColorCompanion companion) {
    return CategoryColor(
      uuid: companion.uuid.value,
      categoryUuid: companion.categoryUuid.value,
      colorUuid: companion.colorUuid.value,
      createdAt: companion.createdAt.value,
      updatedAt: companion.updatedAt.value,
      syncStatus: companion.syncStatus.value,
    );
  }

  // تبدیل Model به Companion
  static CategoryColorCompanion toCompanion(CategoryColor model) {
    return CategoryColorCompanion.insert(
      uuid: model.uuid ?? const Uuid().v4(),
      categoryUuid: model.categoryUuid,
      colorUuid: model.colorUuid,
      createdAt: Value(model.createdAt),
      updatedAt: Value(model.updatedAt),
      syncStatus: Value(model.syncStatus),
    );
  }
}
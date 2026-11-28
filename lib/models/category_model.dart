
import 'package:drift/drift.dart';
import 'package:intl/intl.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/models/category_color_model.dart';
import 'package:khesht/models/color_model.dart';
import 'package:khesht/models/factory_model.dart';
import 'package:khesht/models/ware_model.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:uuid/uuid.dart';

import 'package:drift/drift.dart';
import 'package:intl/intl.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:uuid/uuid.dart';

class Category {
  String? uuid;
  String factoryUuid;
  String name;
  bool isActive;
  DateTime? createdAt;
  DateTime? updatedAt;
  String syncStatus;

  Factory? factory;

  Category({
    this.uuid,
    this.factoryUuid="",
    this.name="",
    this.isActive=true,
    this.createdAt,
    this.updatedAt,
    this.syncStatus = SyncStatus.pending,
  });

  List<Ware> wares=[];
  List<CategoryColor> colors=[];

  factory Category.fromJson(Map<String, dynamic> json) {
      var result= Category(
            uuid: json['uuid'],
            factoryUuid: json['factory_uuid'],
            name: json['name'],
            isActive: json['is_active']==1,
            createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
            updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
          syncStatus: SyncStatus.synced
          );
      return result;
  }

  String get  fullName => "${factory?.name??""} ، $name";

  Map<String, dynamic> toJson() {
    return {
      'uuid': uuid,
      'factory_uuid': factoryUuid,
      'name': name,
      'is_active': isActive?1:0,
    };
  }

  // تبدیل Data به Model
  static Category fromData(CategoryData categoryData) {
    return Category(
      uuid: categoryData.uuid,
      factoryUuid: categoryData.factoryUuid,
      name: categoryData.name,
      isActive: categoryData.isActive,
      createdAt: categoryData.createdAt,
      updatedAt: categoryData.updatedAt,
      syncStatus: categoryData.syncStatus,
    );
  }

  // تبدیل Companion به Model
  static Category fromCompanion(CategoryCompanion categoryCompanion) {
    return Category(
      uuid: categoryCompanion.uuid.value,
      factoryUuid: categoryCompanion.factoryUuid.value,
      name: categoryCompanion.name.value,
      isActive: categoryCompanion.isActive.value,
      createdAt: categoryCompanion.createdAt.value,
      updatedAt: categoryCompanion.updatedAt.value,
      syncStatus: categoryCompanion.syncStatus.value,
    );
  }

  // تبدیل Model به Companion
  static CategoryCompanion toCompanion(Category category) {
    return CategoryCompanion.insert(
      uuid: category.uuid ?? const Uuid().v4(),
      factoryUuid: category.factoryUuid,
      name: category.name,
      isActive: category.isActive,
      createdAt: Value(category.createdAt),
      updatedAt: Value(category.updatedAt),
      syncStatus: Value(category.syncStatus),
    );
  }
}
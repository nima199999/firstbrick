import 'package:drift/drift.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:khesht/utils/server_date.dart';
import 'package:khesht/utils/strings.dart';
import 'package:uuid/uuid.dart';

class Color {
  String? uuid;
  String name;
  DateTime? createdAt;
  DateTime? updatedAt;
  String syncStatus;

  String get displayName => name == AppStrings.noColor ? '' : name;

  Color({
    this.uuid,
    this.name = "",
    this.createdAt,
    this.updatedAt,
    this.syncStatus = SyncStatus.pending,
  });

  factory Color.fromJson(Map<String, dynamic> json) {
    return Color(
      uuid: json['uuid'],
      name: json['name'],
      createdAt: json['created_at'] != null
          ? parseServerDate(json['created_at'])
          : null,
      updatedAt: json['updated_at'] != null
          ? parseServerDate(json['updated_at'])
          : null,
      syncStatus: SyncStatus.synced,
    );
  }

  Map<String, dynamic> toJson() {
    return {'uuid': uuid, 'name': name, 'sync_status': syncStatus};
  }

  static Color fromData(ColorData colorData) {
    return Color(
      uuid: colorData.uuid,
      name: colorData.name,
      createdAt: colorData.createdAt,
      updatedAt: colorData.updatedAt,
      syncStatus: colorData.syncStatus,
    );
  }

  // تبدیل تیبل به مدل از کامپنین
  static Color fromCompanion(ColorCompanion colorData) {
    return Color(
      uuid: colorData.uuid.value,
      name: colorData.name.value,
      createdAt: colorData.createdAt.value,
      updatedAt: colorData.updatedAt.value,
      syncStatus: colorData.syncStatus.value,
    );
  }

  static ColorCompanion toCompanion(Color color) {
    return ColorCompanion.insert(
      uuid: color.uuid ?? const Uuid().v4(),
      name: color.name,
      createdAt: Value(color.createdAt),
      updatedAt: Value(color.updatedAt),
      syncStatus: Value(color.syncStatus),
    );
  }
}

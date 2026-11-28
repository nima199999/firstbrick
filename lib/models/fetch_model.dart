
import 'package:drift/drift.dart';
import 'package:intl/intl.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:uuid/uuid.dart';

class Fetch {
  String? uuid;
  String table;
  int count;
  DateTime fetchedAt;

  Fetch({
    this.uuid,
    this.table="",
    this.count=0,
    DateTime? fetchedAt,
  }) : fetchedAt = fetchedAt ?? DateTime.now();


  //<editor-fold desc="توابع کمکی">

  // تبدیل تیبل به مدل
  static Fetch fromData(FetchData tableData) {
    return Fetch(
      uuid: tableData.uuid,
      table: tableData.table,
      count: tableData.count,
      fetchedAt: tableData.fetchedAt,
    );
  }

  // تبدیل تیبل به مدل از کامپنین
  static Fetch fromCompanion(FetchCompanion tableData) {
    return Fetch(
      uuid: tableData.uuid.value,
      table: tableData.table.value,
      count: tableData.count.value,
      fetchedAt: tableData.fetchedAt.value,
    );
  }

  // تبدیل مدل به تیبل
  static FetchCompanion toCompanion(Fetch table) {
    return FetchCompanion.insert(
      uuid: table.uuid ?? const Uuid().v4(),
      table: table.table,
      count: table.count,
      fetchedAt: table.fetchedAt,
    );
  }

//</editor-fold>
}
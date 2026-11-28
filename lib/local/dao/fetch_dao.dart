import 'package:drift/drift.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/local/tables/fetch_table.dart';
import 'package:khesht/local/tables/fetch_table.dart';
import 'package:khesht/utils/sync_status.dart';

part 'fetch_dao.g.dart';

@DriftAccessor(tables: [Fetch])
class FetchDao extends DatabaseAccessor<AppDatabase> with _$FetchDaoMixin {
  final AppDatabase db;

  FetchDao(this.db) : super(db);

  //دریافت همه
  Future<List<FetchData>> getAllFetch() => select(fetch).get();


  // افزودن رکورد جدید
  Future<int> insertFetch(FetchCompanion item) async {
    return await into(fetch).insert(item);
  }

  // افزودن لیستی از رکوردهای جدید
  Future<void> insertFetchs(List<FetchCompanion> fetchList) async {
    await batch((batch) {
      batch.insertAllOnConflictUpdate(fetch, fetchList);
    });
  }


  // حذف رکورد
  Future<int> deleteFetch(String uuid) async {
    return await (delete(fetch)..where((tbl) => tbl.uuid.equals(uuid))).go();
  }

  // به‌روزرسانی وضعیت همگام‌سازی


  //  دریافت بزرگترین مقدار updated_at
  Future<DateTime?> getLatestFetch() async {
    // استفاده از کوئری سفارشی برای دریافت بزرگترین مقدار updated_at
    final query = selectOnly(fetch)
      ..addColumns([fetch.fetchedAt])
      ..orderBy([OrderingTerm(expression: fetch.fetchedAt, mode: OrderingMode.desc)])
      ..limit(1);

    final result = await query.getSingleOrNull();

    return result?.read(fetch.fetchedAt);
  }



}
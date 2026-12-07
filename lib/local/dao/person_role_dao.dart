import 'package:drift/drift.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/local/tables/person_role_table.dart';
import 'package:khesht/utils/sync_status.dart';

part 'person_role_dao.g.dart';

@DriftAccessor(tables: [PersonRole])
class PersonRoleDao extends DatabaseAccessor<AppDatabase> with _$PersonRoleDaoMixin {
  final AppDatabase db;

  PersonRoleDao(this.db) : super(db);

  //دریافت همه
  Future<List<PersonRoleData>> getAllPersonRole() => select(personRole).get();


  // دریافت رکوردهایی که نیاز به همگام‌سازی دارند
  Future<List<PersonRoleData>> getPendingRecords() async {
    return await (select(personRole)..where((tbl) => tbl.syncStatus.equals(SyncStatus.pending))).get();
  }

  Future<void> deleteInvalidPendingRecords() async {
    await customStatement(
      "DELETE FROM person_role WHERE sync_status = ? AND (person_uuid IS NULL OR trim(person_uuid) = '')",
      [SyncStatus.pending],
    );
  }

  // دریافت رکوردهایی که حذف شده اند
  Future<List<PersonRoleData>> getDeletedRecords() async {
    return await (select(personRole)..where((tbl) => tbl.syncStatus.equals(SyncStatus.deleted))).get();
  }

  // افزودن رکورد جدید
  Future<int> insertPersonRole(PersonRoleCompanion item) async {
    return await into(personRole).insert(item);
  }

  // افزودن لیستی از رکوردهای جدید
  Future<void> insertPersonRoles(List<PersonRoleCompanion> personRoleList) async {
    await batch((batch) {
      batch.insertAllOnConflictUpdate(personRole, personRoleList);
    });
  }

  // آپدیت لیستی از رکوردهای جدید
  Future<void> updatePersonRoles(List<PersonRoleCompanion> personRoleList) async {
    await batch((batch) {
      for(final p in personRoleList){
        batch.update(personRole, p,);
      }
    });
  }

  // به‌روزرسانی رکورد
  Future<bool> updatePersonRole(PersonRoleCompanion item) async {
    return await update(personRole).replace(item.copyWith(syncStatus: const Value(SyncStatus.pending)));
  }

  // حذف رکورد
  Future<int> deletePersonRole(String uuid) async {
    return await (delete(personRole)..where((tbl) => tbl.uuid.equals(uuid))).go();
  }

  // به‌روزرسانی وضعیت همگام‌سازی
  Future<void> updateSyncStatus(String uuid, String status, DateTime updatedAt) async {
    await (update(personRole)..where((tbl) => tbl.uuid.equals(uuid))).write(PersonRoleCompanion(syncStatus: Value(status),updatedAt: Value(updatedAt)));
  }


  //  دریافت بزرگترین مقدار updated_at
  Future<DateTime?> getLatestUpdatedAt() async {
    // استفاده از کوئری سفارشی برای دریافت بزرگترین مقدار updated_at
    final query = selectOnly(personRole)
      ..addColumns([personRole.updatedAt])
      ..orderBy([OrderingTerm(expression: personRole.updatedAt, mode: OrderingMode.desc)])
      ..limit(1);

    final result = await query.getSingleOrNull();

    return result?.read(personRole.updatedAt);
  }


  // تعداد ردیف های در انتظار ارسال به سرور
  Future<int> getPendingCount() async {
    final query = selectOnly(personRole)
      ..addColumns([countAll()])
      ..where(personRole.syncStatus.equals(SyncStatus.pending));

    final result = await query.getSingle();
    return result.read<int>(countAll()) ?? 0;
  }

  //گوش دادن به تغییرات بصورت دائمی
  Stream<int> watchPendingCount() {
    final query = selectOnly(personRole)
      ..addColumns([countAll()])
      ..where(personRole.syncStatus.isIn([SyncStatus.pending,SyncStatus.deleted]));

    return query.watchSingle().map((row) => row.read<int>(countAll()) ?? 0);
  }


  //دریافت لیست آدرس های یک مشتری
  Future<List<PersonRoleData>> getPersonRoleesForCustomer(String personUuid) {
    return (select(personRole)..where((tbl) => tbl.personUuid.equals(personUuid))).get();
  }

}

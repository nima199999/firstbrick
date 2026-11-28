import 'package:drift/drift.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/local/tables/user_table.dart';


part 'user_dao.g.dart';

@DriftAccessor(tables: [User])
class UserDao extends DatabaseAccessor<AppDatabase> with _$UserDaoMixin {
  final AppDatabase db;

  UserDao(this.db) : super(db);

  //دریافت همه
  Future<List<UserData>> getAllUser() => select(user).get();


  // افزودن رکورد جدید
  Future<int> insertUser(UserCompanion item) async {
    return await into(user).insert(item);
  }

  // افزودن لیستی از رکوردهای جدید
  Future<void> insertUsers(List<UserCompanion> userList) async {
    await batch((batch) {
      batch.insertAllOnConflictUpdate(user, userList);
    });
  }


  // حذف رکورد
  Future<int> deleteUser(String uuid) async {
    return await (delete(user)..where((tbl) => tbl.uuid.equals(uuid))).go();
  }





}
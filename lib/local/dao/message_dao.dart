import 'package:drift/drift.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/local/tables/message_table.dart';
import 'package:khesht/utils/sync_status.dart';

part 'message_dao.g.dart';

@DriftAccessor(tables: [Message])
class MessageDao extends DatabaseAccessor<AppDatabase> with _$MessageDaoMixin {
  final AppDatabase db;

  MessageDao(this.db) : super(db);

  //دریافت همه
  Future<List<MessageData>> getAllMessage() => select(message).get();


  // دریافت رکوردهایی که نیاز به همگام‌سازی دارند
  Future<List<MessageData>> getPendingRecords() async {
    return await (select(message)..where((tbl) => tbl.syncStatus.equals(SyncStatus.pending))).get();
  }

  // دریافت رکوردهایی که حذف شده اند
  Future<List<MessageData>> getDeletedRecords() async {
    return await (select(message)..where((tbl) => tbl.syncStatus.equals(SyncStatus.deleted))).get();
  }

  // افزودن رکورد جدید
  Future<int> insertMessage(MessageCompanion item) async {
    return await into(message).insert(item);
  }

  // افزودن لیستی از رکوردهای جدید
  Future<void> insertMessages(List<MessageCompanion> messageList) async {
    await batch((batch) {
      batch.insertAllOnConflictUpdate(message, messageList);
    });
  }

  // آپدیت لیستی از رکوردهای جدید
  Future<void> updateMessages(List<MessageCompanion> messageList) async {
    await batch((batch) {
      for(final p in messageList){
        batch.update(message, p,);
      }
    });
  }

  // به‌روزرسانی رکورد
  Future<bool> updateMessage(MessageCompanion item) async {
    return await update(message).replace(item.copyWith(syncStatus: const Value(SyncStatus.pending)));
  }

  // حذف رکورد
  Future<int> deleteMessage(String uuid) async {
    return await (delete(message)..where((tbl) => tbl.uuid.equals(uuid))).go();
  }

  Future<int> deleteSyncedMessagesForSubmit(String submitUuid) async {
    return await (delete(message)
          ..where(
            (tbl) =>
                tbl.submitUuid.equals(submitUuid) &
                tbl.syncStatus.equals(SyncStatus.synced),
          ))
        .go();
  }

  Future<int> deleteSyncedMessagesForDeliveredSubmits() async {
    return await db.customUpdate(
      '''
      DELETE FROM message
      WHERE sync_status = ?
        AND submit_uuid IS NOT NULL
        AND EXISTS (
          SELECT 1
          FROM submit
          WHERE submit.uuid = message.submit_uuid
            AND submit.is_temp = 0
        )
      ''',
      variables: [Variable.withString(SyncStatus.synced)],
      updates: {message},
    );
  }

  // به‌روزرسانی وضعیت همگام‌سازی
  Future<void> updateSyncStatus(String uuid, String status, DateTime updatedAt) async {
    await (update(message)..where((tbl) => tbl.uuid.equals(uuid))).write(MessageCompanion(syncStatus: Value(status),updatedAt: Value(updatedAt)));
  }


  //  دریافت بزرگترین مقدار updated_at
  Future<DateTime?> getLatestUpdatedAt() async {
    // استفاده از کوئری سفارشی برای دریافت بزرگترین مقدار updated_at
    final query = selectOnly(message)
      ..addColumns([message.updatedAt])
      ..orderBy([OrderingTerm(expression: message.updatedAt, mode: OrderingMode.desc)])
      ..limit(1);

    final result = await query.getSingleOrNull();

    return result?.read(message.updatedAt);
  }


  // تعداد ردیف های در انتظار ارسال به سرور
  Future<int> getPendingCount() async {
    final query = selectOnly(message)
      ..addColumns([countAll()])
      ..where(message.syncStatus.equals(SyncStatus.pending));

    final result = await query.getSingle();
    return result.read<int>(countAll()) ?? 0;
  }

  //گوش دادن به تغییرات بصورت دائمی
  Stream<int> watchPendingCount() {
    final query = selectOnly(message)
      ..addColumns([countAll()])
      ..where(message.syncStatus.isIn([SyncStatus.pending,SyncStatus.deleted]));

    return query.watchSingle().map((row) => row.read<int>(countAll()) ?? 0);
  }


  Future<List<MessageData>> getMessagesForCustomer(String personUuid) {
    return (select(message)..where((tbl) => tbl.personUuid.equals(personUuid))).get();
  }

  //بررسی وجود شماره تماس
  Future<bool> checkMessageExists(String messageNumber) async {
    final query = await (select(message)..where((tbl) => tbl.message.equals(messageNumber))).get();
    return query.isNotEmpty; // اگر شماره در دیتابیس باشد مقدار true برمی‌گرداند
  }

}

import 'package:drift/drift.dart';
import 'package:khesht/utils/sync_status.dart';

class Message extends Table {
  TextColumn get uuid => text().withLength(min: 36, max: 36)(); // کلید اصلی
  TextColumn get personUuid => text().withLength(min: 36, max: 36).customConstraint('REFERENCES person(uuid) ON DELETE CASCADE')(); // NOT NULL
  TextColumn get submitUuid => text().withLength(min: 36, max: 36).nullable().customConstraint('REFERENCES submit(uuid) ON DELETE CASCADE')(); // DEFAULT NULL
  TextColumn get invoiceUuid => text().withLength(min: 36, max: 36).nullable().customConstraint('REFERENCES invoice(uuid) ON DELETE CASCADE')(); // DEFAULT NULL
  TextColumn get phone => text().withLength(min: 11, max: 20).nullable()(); // DEFAULT NULL
  TextColumn get type => text()(); // ENUM
  TextColumn get message => text()(); // TEXT NOT NULL
  DateTimeColumn get createdAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();

  TextColumn get syncStatus => text().withDefault(const Constant(SyncStatus.pending))();

  @override
  Set<Column> get primaryKey => {uuid};
}

import 'package:drift/drift.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:khesht/local/tables/person_table.dart';

class CategoryColor extends Table {
  TextColumn get uuid => text().withLength(min: 36, max: 36)();
  TextColumn get categoryUuid => text().customConstraint('REFERENCES category(uuid) ON DELETE CASCADE NOT NULL')();
  TextColumn get colorUuid => text().customConstraint('REFERENCES color(uuid) ON DELETE CASCADE NOT NULL')();
  DateTimeColumn get createdAt => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().nullable()();


  TextColumn get syncStatus => text().withDefault(const Constant(SyncStatus.pending))();

  @override
  Set<Column> get primaryKey => {uuid};


  @override
  List<String> get customConstraints => [
    'UNIQUE(category_uuid, color_uuid)',
  ];
}
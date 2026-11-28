import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khesht/local/database.dart';

void main() {
  test('warehouse cardex accepts movements without a parent submit', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    try {
      await db.customStatement('''
        INSERT INTO submit_detail
          (uuid, submit_uuid, ware_uuid, ware_house_uuid, ware_house_type,
           qty, price, costs)
        VALUES ('movement', 'missing-submit', 'ware', 'warehouse', 1, 10, 20, 0)
      ''');
      final rows = await db.submitDetailDao.getWareHouseCardex(
        'warehouse', 'ware', '', true,
      );
      expect(rows, hasLength(1));
      expect(rows.single.submit, isNull);
      expect(rows.single.submitDetail.qty, 10);
    } finally {
      await db.close();
    }
  });
}

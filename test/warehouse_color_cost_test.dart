import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/models/submit_model.dart';
import 'package:khesht/models/submit_detail_model.dart';
import 'package:khesht/repositories/submit_repository.dart';

void main() {
  test('warehouse purchase cost is isolated by color', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    try {
      await db.customStatement(
        "INSERT INTO ware_house(uuid,name,description,costs) VALUES ('warehouse','انبار','',0)",
      );
      await db.customStatement(
        "INSERT INTO submit(uuid,date,is_temp) VALUES ('purchase-a',0,0),('purchase-b',1,0)",
      );
      await db.customStatement('''
        INSERT INTO submit_detail
          (uuid,submit_uuid,ware_uuid,ware_house_uuid,color_uuid,ware_house_type,qty,price,costs)
        VALUES ('a','purchase-a','ware','warehouse','dark',1,100,10,0),
               ('b','purchase-b','ware','warehouse','light',1,100,20,0)
      ''');

      final repository = SubmitRepository(
        db.submitDao,
        db.submitDetailDao,
        db.returnedDao,
        db.messageDao,
        db.wareHouseDao,
      );
      final delivery =
          Submit(
              uuid: 'delivery',
              date: DateTime.fromMillisecondsSinceEpoch(2000),
            )
            ..details = [
              SubmitDetail(
                uuid: '00000000-0000-0000-0000-000000000003',
                wareUuid: 'ware',
                colorUuid: 'light',
                wareHouseUuid: 'warehouse',
                wareHouseType: -1,
                qty: 10,
                price: 0,
              ),
            ];

      await repository.priceWarehouseDelivery(delivery);
      expect(delivery.details.single.price, 20);
      expect(delivery.details.single.warehouseCostFinal, isTrue);
    } finally {
      await db.close();
    }
  });
}

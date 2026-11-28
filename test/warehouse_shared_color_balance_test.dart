import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/repositories/submit_repository.dart';

void main() {
  test('confirmed exits share the product balance across colors', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    try {
      await db.customStatement(
        "INSERT INTO factory (uuid,name,is_active) VALUES ('factory','factory',1)",
      );
      await db.customStatement(
        "INSERT INTO category (uuid,factory_uuid,name,is_active) VALUES ('category','factory','category',1)",
      );
      await db.customStatement(
        "INSERT INTO ware (uuid,category_uuid,name,unit,is_service,is_active) VALUES ('ware','category','ware','unit',0,1)",
      );
      await db.customStatement(
        "INSERT INTO ware_house (uuid,name,description,costs) VALUES ('warehouse','warehouse','',0)",
      );
      await db.customStatement(
        "INSERT INTO submit (uuid,date,is_temp) VALUES ('receipt',0,0),('delivery',1,1)",
      );
      await db.customStatement(
        "INSERT INTO submit_detail (uuid,submit_uuid,ware_uuid,ware_house_uuid,color_uuid,ware_house_type,qty,price,costs) VALUES ('in','receipt','ware','warehouse','color-a',1,100,20,0),('out','delivery','ware','warehouse','color-b',-1,10,20,0)",
      );
      final repository = SubmitRepository(
        db.submitDao,
        db.submitDetailDao,
        db.returnedDao,
        db.messageDao,
        db.wareHouseDao,
      );
      expect(
        (await repository.getWareHouse('warehouse'))!.stocks.single.qty,
        100,
      );
      await db.customStatement(
        "UPDATE submit SET is_temp=0 WHERE uuid='delivery'",
      );
      expect(
        (await repository.getWareHouse('warehouse'))!.stocks.single.qty,
        90,
      );
      await db.customStatement(
        "UPDATE submit_detail SET color_uuid=NULL WHERE uuid='out'",
      );
      expect(
        (await repository.getWareHouse('warehouse'))!.stocks.single.qty,
        90,
      );
      await db.customStatement(
        "UPDATE submit SET is_temp=1 WHERE uuid='delivery'",
      );
      expect(
        (await repository.getWareHouse('warehouse'))!.stocks.single.qty,
        100,
      );
    } finally {
      await db.close();
    }
  });
}

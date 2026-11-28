import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/models/person_model.dart';

void main() {
  test(
    'supplier account keeps confirmed details when color is missing',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      try {
        const supplier = '00000000-0000-0000-0000-000000000001';

        await db.personDao.insertPersons([
          Person.toCompanion(Person(id: 1, uuid: supplier, name: 'supplier')),
        ]);
        await db.customStatement(
          "INSERT INTO factory (uuid,name,is_active) VALUES ('factory','factory',1)",
        );
        await db.customStatement(
          "INSERT INTO category (uuid,factory_uuid,name,is_active) VALUES ('category','factory','category',1)",
        );
        await db.customStatement(
          "INSERT INTO ware (uuid,name,category_uuid,unit,is_service,is_active) VALUES ('ware','ware','category','عدد',0,1)",
        );
        await db.customStatement(
          "INSERT INTO submit (uuid,date,is_temp) VALUES ('submit',0,0)",
        );
        await db.customStatement(
          '''INSERT INTO submit_detail
          (uuid,submit_uuid,ware_uuid,color_uuid,supplier_uuid,ware_house_type,qty,price,costs)
          VALUES ('detail','submit','ware',NULL,?,0,10,100,0)''',
          [supplier],
        );

        final details = await db.submitDetailDao.getSubmitDetailsForSupplier(
          supplier,
        );

        expect(details, hasLength(1));
        expect(details.single.submitDetail.uuid, 'detail');
        expect(details.single.color, isNull);
        expect(
          (details.single.submitDetail.qty * details.single.submitDetail.price)
              .toInt(),
          1000,
        );
      } finally {
        await db.close();
      }
    },
  );
}

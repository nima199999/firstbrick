import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khesht/local/database.dart';

void main() {
  test(
    'source repair separates brick, supplier and warehouse details',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      try {
        await db.customStatement(
          "INSERT INTO person (id,uuid,name) VALUES (1,'mohammadi','آقای محمدی (نوین)'),(2,'moradi','مرادی')",
        );
        await db.customStatement(
          "INSERT INTO ware_house (uuid,name) VALUES ('warehouse','انبار آجر')",
        );
        await db.customStatement(
          "INSERT INTO factory (uuid,name,is_active) VALUES ('f','نوین',1),('nano-f','دنیای آجر',1)",
        );
        await db.customStatement(
          "INSERT INTO category (uuid,factory_uuid,name,is_active) VALUES ('brick-c','f','آجر سمیرم',1),('nano-c','nano-f','نانو',1)",
        );
        await db.customStatement(
          "INSERT INTO ware (uuid,name,category_uuid,unit,is_service,is_active) VALUES ('brick','7×33','brick-c','کیلو',0,1),('nano','Z560','nano-c','کیلو',0,1)",
        );
        await db.customStatement(
          "INSERT INTO invoice (id,uuid,date,customer_uuid,total) VALUES (3711,'invoice',0,'customer',0)",
        );
        await db.customStatement(
          "INSERT INTO submit (uuid,date,invoice_uuid,is_temp) VALUES ('load',0,'invoice',0)",
        );
        await db.customStatement('''
        INSERT INTO submit_detail
          (uuid,submit_uuid,ware_uuid,supplier_uuid,ware_house_uuid,ware_house_type,qty,price,costs)
        VALUES
          ('brick-detail','load','brick',NULL,NULL,0,100,1,0),
          ('moradi-detail','load','nano','moradi',NULL,0,2,1,0),
          ('warehouse-detail','load','nano','warehouse','warehouse',-1,2,1,0),
          ('same-load-detail','load','brick',NULL,NULL,0,1,1,0)
      ''');

        expect(await db.submitDetailDao.clearWarehouseSupplierLinks(), 1);
        expect(
          await db.submitDetailDao.assignInvoiceBrickDetailsToSupplier([
            3711,
          ], 'mohammadi'),
          2,
        );
        expect(
          await db.submitDetailDao.linkUnassignedSupplierDetailsFromSameLoad(),
          0,
        );

        final rows = await db
            .customSelect(
              'SELECT uuid,supplier_uuid,ware_house_uuid FROM submit_detail ORDER BY uuid',
            )
            .get();
        final byUuid = {for (final row in rows) row.read<String>('uuid'): row};
        expect(
          byUuid['brick-detail']!.read<String?>('supplier_uuid'),
          'mohammadi',
        );
        expect(
          byUuid['same-load-detail']!.read<String?>('supplier_uuid'),
          'mohammadi',
        );
        expect(
          byUuid['moradi-detail']!.read<String?>('supplier_uuid'),
          'moradi',
        );
        expect(
          byUuid['warehouse-detail']!.read<String?>('supplier_uuid'),
          isNull,
        );
        expect(
          byUuid['warehouse-detail']!.read<String?>('ware_house_uuid'),
          'warehouse',
        );
      } finally {
        await db.close();
      }
    },
  );
}

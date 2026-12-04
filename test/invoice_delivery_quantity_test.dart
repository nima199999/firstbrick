import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/models/invoice_detail_model.dart' as models;
import 'package:khesht/models/invoice_model.dart' as models;
import 'package:khesht/utils/resolved_pending_loads.dart';
import 'package:khesht/models/ware_model.dart' as models;
import 'package:khesht/models/submit_model.dart' as models;
import 'package:khesht/models/submit_detail_model.dart' as models;
import 'package:khesht/utils/sync_status.dart';

void main() {
  test(
    'summary weight and remaining quantity use the same stored delivery',
    () {
      final detail = models.InvoiceDetail(wareUuid: 'ware', qty: 20)
        ..ware = models.Ware(unitWeight: 2)
        ..submittedQty = 20;
      final invoice = models.Invoice()..details = [detail];
      expect(invoice.remainingLoadWeight, 0);
      detail.submittedQty = 12;
      expect(invoice.remainingLoadWeight, 16);
      detail.submittedQty = 22;
      expect(invoice.remainingLoadWeight, 0);
    },
  );
  test(
    'fully delivered invoice has no remaining weight after unit weight changes',
    () {
      final detail = models.InvoiceDetail(wareUuid: 'ware', qty: 20)
        ..ware = models.Ware(unitWeight: 2);
      final sent = models.SubmitDetail(wareUuid: 'ware', qty: 20, weight: 10);
      final load = models.Submit(isTemp: false)..details = [sent];
      final invoice = models.Invoice()
        ..details = [detail]
        ..submits = [load];
      expect(invoice.pendingSupplierWeight, 0);
      sent.qty = 12;
      expect(invoice.pendingSupplierWeight, 16);
      load.isTemp = true;
      expect(invoice.pendingSupplierWeight, 40);
    },
  );
  test(
    'legacy colorless duplicate supplies are allocated once and close invoice',
    () {
      final first = models.InvoiceDetail(
        uuid: 'line-a',
        wareUuid: 'ware',
        colorUuid: 'red',
        qty: 10,
      )..ware = models.Ware(unitWeight: 1);
      final second = models.InvoiceDetail(
        uuid: 'line-b',
        wareUuid: 'ware',
        colorUuid: 'blue',
        qty: 10,
      )..ware = models.Ware(unitWeight: 1);
      final load = models.Submit(isTemp: false)
        ..details = [
          models.SubmitDetail(wareUuid: 'ware', qty: 10),
          models.SubmitDetail(wareUuid: 'ware', qty: 10),
        ];
      final invoice = models.Invoice()
        ..details = [first, second]
        ..submits = [load];

      expect(invoice.deliveredQtyFor(first), 10);
      expect(invoice.deliveredQtyFor(second), 10);
      expect(invoice.hasRemainingLoad, isFalse);
      expect(invoice.pendingSupplierWeight, 0);
    },
  );
  test(
    'legacy same-product supply is allocated once across duplicate invoice lines',
    () {
      final first = models.InvoiceDetail(
        uuid: 'line-a',
        wareUuid: 'n-fix',
        colorUuid: 'gray',
        qty: 15,
      );
      final duplicate = models.InvoiceDetail(
        uuid: 'line-b',
        wareUuid: 'n-fix',
        colorUuid: 'gray',
        qty: 15,
      );
      final load = models.Submit(isTemp: false)
        ..details = [
          models.SubmitDetail(
            wareUuid: 'n-fix',
            colorUuid: 'gray',
            qty: 15,
          ),
        ];
      final invoice = models.Invoice()
        ..details = [first, duplicate]
        ..submits = [load];

      expect(invoice.deliveredQtyFor(first), 15);
      expect(invoice.deliveredQtyFor(duplicate), 0);
      expect(invoice.hasRemainingLoad, isTrue);
    },
  );
  test('deleted-synced invoice lines do not affect active invoice totals', () {
    final deleted = models.InvoiceDetail(
      wareUuid: 'deleted-ware',
      qty: 10,
      price: 100,
      syncStatus: SyncStatus.deletedSynced,
    )..ware = models.Ware(unitWeight: 2);
    final invoice = models.Invoice()
      ..details = [deleted]
      ..total = 0
      ..syncStatus = SyncStatus.synced;

    expect(invoice.pendingSupplierWeight, 0);
    expect(invoice.remainingLoadWeight, 0);
    expect(invoice.voidInvoice, isTrue);
  });
  test('confirmed supply can be retired with its deleted invoice', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    try {
      await db.customStatement(
        "INSERT INTO person (id,uuid,name,organization,kind) VALUES (1,'customer','customer',0,0)",
      );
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
        "INSERT INTO invoice (id,uuid,date,customer_uuid,total) VALUES (1,'invoice',0,'customer',100)",
      );
      await db.customStatement(
        "INSERT INTO invoice_detail (uuid,invoice_uuid,ware_uuid,row,qty,price) VALUES ('line','invoice','ware',0,1,100)",
      );
      await db.customStatement(
        "INSERT INTO submit (uuid,date,invoice_uuid,is_temp,weight) VALUES ('load',0,'invoice',0,1)",
      );
      await db.customStatement(
        "INSERT INTO submit_detail (uuid,submit_uuid,invoice_detail_uuid,ware_uuid,ware_house_type,qty,price,costs) VALUES ('load-line','load','line','ware',0,1,50,0)",
      );

      await db.customStatement(
        "UPDATE invoice SET sync_status='deleted' WHERE uuid='invoice'",
      );
      await db.customStatement(
        "UPDATE invoice_detail SET sync_status='deleted' WHERE uuid='line'",
      );
      await db.customStatement(
        "UPDATE submit_detail SET sync_status='deleted' WHERE uuid='load-line'",
      );
      await db.customStatement(
        "UPDATE submit SET sync_status='deleted' WHERE uuid='load'",
      );

      expect(
        (await db.customSelect(
          "SELECT sync_status FROM submit_detail WHERE uuid='load-line'",
        ).getSingle())
            .read<String>('sync_status'),
        'deleted',
      );
    } finally {
      await db.close();
    }
  });
  test('resolved legacy load does not hide a new pending load', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    try {
      await db.customStatement(
        "INSERT INTO invoice (id,uuid,date,customer_uuid,total) VALUES (1,'invoice',0,'customer',0)",
      );
      await db.customStatement(
        'INSERT INTO submit (uuid,date,invoice_uuid,is_temp,weight) VALUES (?,0,?,1,10)',
        [resolvedPendingLoadUuids.single, 'invoice'],
      );
      await db.customStatement(
        '''
        INSERT INTO submit_detail (uuid,submit_uuid,ware_uuid,ware_house_type,qty,price,costs)
        VALUES ('old-item',?,'ware',0,10,0,0)
      ''',
        [resolvedPendingLoadUuids.single],
      );
      expect(await db.submitDao.pendingLoadWeightsByCustomer(), isEmpty);
      await db.customStatement(
        "INSERT INTO submit (uuid,date,invoice_uuid,is_temp,weight) VALUES ('new-load',0,'invoice',1,5)",
      );
      await db.customStatement('''
        INSERT INTO submit_detail (uuid,submit_uuid,ware_uuid,ware_house_type,qty,price,costs)
        VALUES ('new-item','new-load','ware',0,5,0,0)
      ''');
      expect(
        (await db.submitDao.pendingLoadWeightsByCustomer())['customer'],
        5,
      );
    } finally {
      await db.close();
    }
  });
  test(
    'copying an invoice preserves delivered quantity and remaining quantity',
    () {
      final detail = models.InvoiceDetail(qty: 20)..submittedQty = 12;
      final invoice = models.Invoice()..details = [detail];
      final copy = invoice.copyWith();
      expect(copy.details.single.submittedQty, 12);
      expect(copy.details.single.qtyRemain, 8);
      expect(identical(copy.details.single, detail), isFalse);
    },
  );
  test(
    'delivery quantities persist and follow edits, deletion and sync',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'khesht-delivery-',
      );
      final file = File('${directory.path}/test.sqlite');
      var db = AppDatabase.forTesting(NativeDatabase(file));
      Future<double> quantity() async =>
          (await db.submitDao.invoiceDeliveryQuantities('invoice'))[(
            'ware',
            '',
          )] ??
          0;
      try {
        await db.customStatement(
          'INSERT INTO submit (uuid, date, invoice_uuid) VALUES (?, 0, ?)',
          ['load', 'invoice'],
        );
        await db.customStatement('''
        INSERT INTO submit_detail
          (uuid, submit_uuid, ware_uuid, ware_house_type, qty, price, costs)
        VALUES ('item', 'load', 'ware', 0, 12, 0, 0)
      ''');
        expect(await quantity(), 12);
        // Recreate a version-8 database to verify existing deliveries backfill.
        for (final table in ['submit', 'submit_detail']) {
          for (final event in ['insert', 'update', 'delete']) {
            await db.customStatement('DROP TRIGGER delivery_${table}_$event');
          }
        }
        await db.customStatement('DROP TABLE invoice_delivery_quantity');
        await db.customStatement('PRAGMA user_version = 8');
        await db.close();
        db = AppDatabase.forTesting(NativeDatabase(file));
        expect(await quantity(), 12);
        await db.close();
        db = AppDatabase.forTesting(NativeDatabase(file));
        expect(await quantity(), 12);
        await db.customStatement(
          "UPDATE submit_detail SET qty = 7 WHERE uuid = 'item'",
        );
        expect(await quantity(), 7);
        await db.customStatement(
          "UPDATE submit_detail SET sync_status = 'deleted'",
        );
        expect(await quantity(), 0);
        await db.customStatement(
          "UPDATE submit_detail SET sync_status = 'synced'",
        );
        expect(await quantity(), 7);
        await db.customStatement("UPDATE submit SET sync_status = 'deleted'");
        expect(await quantity(), 0);
        await db.customStatement("UPDATE submit SET sync_status = 'synced'");
        expect(await quantity(), 7);
        await db.customStatement('DELETE FROM submit_detail');
        expect(await quantity(), 0);
      } finally {
        await db.close();
        await directory.delete(recursive: true);
      }
    },
  );
  test('direct warehouse delivery remains a delivered invoice item', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    try {
      await db.customStatement(
        "INSERT INTO invoice (id,uuid,date,customer_uuid,total) VALUES (1,'invoice',0,'customer',0)",
      );
      await db.customStatement(
        "INSERT INTO submit (uuid,date,invoice_uuid,is_temp) VALUES ('warehouse-load',0,'invoice',0)",
      );
      await db.customStatement('''
          INSERT INTO submit_detail
            (uuid,submit_uuid,ware_uuid,ware_house_uuid,ware_house_type,qty,price,costs)
          VALUES ('warehouse-item','warehouse-load','ware','warehouse',-1,10,0,0)
        ''');

      final submits = await db.submitDao.invoiceSubmits('invoice');
      expect(submits.single.details, hasLength(1));
      expect(
        submits.single.details!.single.submitDetail.wareHouseUuid,
        'warehouse',
      );
    } finally {
      await db.close();
    }
  });
}

import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/services.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/models/category_color_model.dart';
import 'package:khesht/models/category_model.dart';
import 'package:khesht/models/color_model.dart';
import 'package:khesht/models/factory_model.dart';
import 'package:khesht/models/submit_detail_model.dart';
import 'package:khesht/models/submit_model.dart';
import 'package:khesht/models/ware_model.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:uuid/uuid.dart';

/// Makes the bundled catalog available locally when a restored database is
/// missing part of the catalog. Existing local/server records are never
/// replaced on app restart.
Future<void> seedMarketerCatalog(AppDatabase database) async {
  final source = jsonDecode(
    await rootBundle.loadString('assets/marketer_catalog.json'),
  ) as Map<String, dynamic>;
  List<Map<String, dynamic>> rows(String table) => (source[table] as List)
      .map((row) => Map<String, dynamic>.from(row as Map))
      .toList();

  // The local database can already contain part of the catalog (for example
  // after an older build or a restored backup). Add only missing rows so the
  // warehouse view can resolve every item in warehouse_stock without
  // overwriting local/server changes.
  final existingFactories = await database.factoryDao.getAllFactory();
  final existingCategories = await database.categoryDao.getAllCategory();
  final existingColors = await database.colorDao.getAllColor();
  final existingCategoryColors = await database.categoryColorDao
      .getAllCategoryColor();
  final existingWares = await database.wareDao.getAllWare();

  final factoryIds = existingFactories.map((row) => row.uuid).toSet();
  final categoryIds = existingCategories.map((row) => row.uuid).toSet();
  final existingCategoriesById = {
    for (final row in existingCategories) row.uuid: row,
  };
  final colorIds = existingColors.map((row) => row.uuid).toSet();
  final categoryColorIds = existingCategoryColors
      .map((row) => row.uuid)
      .toSet();
  final wareIds = existingWares.map((row) => row.uuid).toSet();

  final missingFactories = rows('factory')
      .map((row) => Factory.fromJson(row))
      .where((item) => !factoryIds.contains(item.uuid))
      .map(Factory.toCompanion)
      .toList();
  final missingCategories = rows('category')
      .map((row) => Category.fromJson(row))
      .where((item) => !categoryIds.contains(item.uuid))
      .map(Category.toCompanion)
      .toList();
  final repairedCategoryLinks = rows('category')
      .map((row) => Category.fromJson(row))
      .where((expected) {
        final existing = existingCategoriesById[expected.uuid];
        return existing != null &&
            existing.factoryUuid != expected.factoryUuid;
      })
      .map(
        (expected) => CategoryCompanion(
          uuid: Value(expected.uuid!),
          factoryUuid: Value(expected.factoryUuid),
        ),
      )
      .toList();
  final missingColors = rows('color')
      .map((row) => Color.fromJson(row))
      .where((item) => !colorIds.contains(item.uuid))
      .map(Color.toCompanion)
      .toList();
  final missingCategoryColors = rows('category_color')
      .map((row) => CategoryColor.fromJson(row))
      .where((item) => !categoryColorIds.contains(item.uuid))
      .map(CategoryColor.toCompanion)
      .toList();
  final missingWares = rows('ware')
      .map((row) => Ware.fromJson(row))
      .where((item) => !wareIds.contains(item.uuid))
      .map(Ware.toCompanion)
      .toList();

  await database.transaction(() async {
    if (missingFactories.isNotEmpty)
      await database.factoryDao.insertFactories(missingFactories);
    if (missingCategories.isNotEmpty)
      await database.categoryDao.insertCategories(missingCategories);
    for (final repair in repairedCategoryLinks) {
      await database.categoryDao.updateFactoryUuid(
        repair.uuid.value,
        repair.factoryUuid.value,
      );
    }
    if (missingColors.isNotEmpty)
      await database.colorDao.insertColors(missingColors);
    if (missingCategoryColors.isNotEmpty)
      await database.categoryColorDao.insertCategoryColors(
        missingCategoryColors,
      );
    if (missingWares.isNotEmpty)
      await database.wareDao.insertWares(missingWares);
  });

  // Older marketer builds imported prices without their available dates.
  // Enrich missing metadata only when the imported price still matches.
  final byUuid = {for (final ware in existingWares) ware.uuid: ware};
  await database.batch((batch) {
    for (final row in rows('ware')) {
      final imported = Ware.fromJson(row);
      final current = byUuid[imported.uuid];
      if (current == null || current.salePrice != imported.salePrice) continue;
      final addRecordDate =
          current.updatedAt == null && imported.updatedAt != null;
      final addPriceDate =
          current.salePriceUpdatedAt == null &&
          imported.salePriceUpdatedAt != null;
      if (!addRecordDate && !addPriceDate) continue;
      batch.update(
        database.ware,
        WareCompanion(
          updatedAt: addRecordDate
              ? Value(imported.updatedAt)
              : const Value.absent(),
          salePriceUpdatedAt: addPriceDate
              ? Value(imported.salePriceUpdatedAt)
              : const Value.absent(),
        ),
        where: (table) => table.uuid.equals(current.uuid),
      );
    }
  });

  // Keep the warehouse screen backed by the same persistent stock view as all
  // other warehouse operations. Previously these rows were added only as a
  // UI overlay, so a different loading path could show only the four rows
  // already present in the local database.
  await _seedMissingWarehouseStocks(
    database,
    rows('warehouse_stock'),
    rows('ware'),
  );
  await _applyTurquoiseGroutWarehouseCorrection(database);
  await _reconcilePrimaryWarehouseStockBalances(database);
}

/// Reconciles the six primary warehouse balances supplied by the user.
/// These catalog rows were only being displayed as a fallback because the
/// corresponding local ledgers were negative, so later additions looked like
/// they had not changed the displayed quantity. Corrections have stable IDs,
/// no supplier, and only apply when the audited starting balances still match.
Future<void> _reconcilePrimaryWarehouseStockBalances(
  AppDatabase database,
) async {
  const warehouseUuid = '12295993-cd25-11f1-9200-000c29914d50';
  await _reconcilePrimaryWarehouseStock(
    database,
    warehouseUuid: warehouseUuid,
    wareUuid: '124dcfe6-cd25-11f1-9200-000c29914d50',
    colorUuid: 'c78f6182-cd24-11f1-9200-000c29914d50',
    expectedQty: -147,
    targetQty: 19,
    submitUuid: '92784064-31a6-4c10-90d2-7a0d0d35cf11',
    detailUuid: '6da0f67b-86ec-4849-87eb-cbd37670767b',
    wareName: 'چسب پودری N-FIX',
  );
  await _reconcilePrimaryWarehouseStock(
    database,
    warehouseUuid: warehouseUuid,
    wareUuid: '12a16856-cd25-11f1-9200-000c29914d50',
    colorUuid: 'c7d959ef-cd24-11f1-9200-000c29914d50',
    expectedQty: -902,
    targetQty: 55,
    submitUuid: 'bff5962f-770c-4661-87b5-83a74683e7d1',
    detailUuid: '12b91542-4875-4444-a9a1-622e73a78e9a',
    wareName: 'پودر بندکشی سفید نورالکس',
  );
  await _reconcilePrimaryWarehouseStock(
    database,
    warehouseUuid: warehouseUuid,
    wareUuid: '12a17005-cd25-11f1-9200-000c29914d50',
    colorUuid: 'c7d959ef-cd24-11f1-9200-000c29914d50',
    expectedQty: -1077,
    targetQty: 94,
    submitUuid: '8a0199a9-9a9f-4ca0-974f-4e297a4f0c7e',
    detailUuid: 'efac9110-2479-4cb2-8de5-3e414c1eec6d',
    wareName: 'پودر بندکشی مشکی نورالکس',
  );
  await _reconcilePrimaryWarehouseStock(
    database,
    warehouseUuid: warehouseUuid,
    wareUuid: '12a17a05-cd25-11f1-9200-000c29914d50',
    colorUuid: 'c7d959ef-cd24-11f1-9200-000c29914d50',
    expectedQty: -114,
    targetQty: 25,
    submitUuid: 'e0a2d798-924d-44ca-8b66-27977e57f519',
    detailUuid: 'bb46c2d9-80b4-4d2c-bc35-9d3f16180496',
    wareName: 'پودر بندکشی کرم نورالکس',
  );
  await _reconcilePrimaryWarehouseStock(
    database,
    warehouseUuid: warehouseUuid,
    wareUuid: '12a46cf6-cd25-11f1-9200-000c29914d50',
    colorUuid: 'c78f6182-cd24-11f1-9200-000c29914d50',
    expectedQty: -194,
    targetQty: 27,
    submitUuid: '207ae228-768d-4204-b542-33782bebc527',
    detailUuid: 'b78b7ab3-4fa2-45ba-91a9-d69ae6505902',
    wareName: 'نانو ۲۰ لیتر Z560',
  );
  await _reconcilePrimaryWarehouseStock(
    database,
    warehouseUuid: warehouseUuid,
    wareUuid: '12a57b8c-cd25-11f1-9200-000c29914d50',
    colorUuid: 'c78f6182-cd24-11f1-9200-000c29914d50',
    expectedQty: -9,
    targetQty: 7,
    submitUuid: '0cc88e48-e767-42dc-871a-83a40e7c28ef',
    detailUuid: '2492a4f4-fb22-4ef7-a52a-651d1cf4e4bf',
    wareName: 'پاک‌کننده ۱۰ لیتری ۴۰۰',
  );
}

Future<void> _reconcilePrimaryWarehouseStock(
  AppDatabase database, {
  required String warehouseUuid,
  required String wareUuid,
  required String colorUuid,
  required double expectedQty,
  required double targetQty,
  required String submitUuid,
  required String detailUuid,
  required String wareName,
}) async {
  final existingCorrection = await (database.select(
    database.submitDetail,
  )..where((row) => row.uuid.equals(detailUuid))).getSingleOrNull();
  if (existingCorrection != null) return;

  final balanceRows = await database
      .customSelect(
        '''
        SELECT CAST(COALESCE(SUM(sd.qty * sd.ware_house_type), 0) AS REAL) AS qty
        FROM submit_detail sd
        LEFT JOIN submit s ON s.uuid = sd.submit_uuid
        WHERE sd.ware_house_uuid = ?
          AND sd.ware_uuid = ?
          AND COALESCE(sd.color_uuid, '') = ?
          AND sd.sync_status != 'deleted'
          AND (sd.submit_uuid IS NULL OR s.is_temp = 0)
        ''',
        variables: [
          Variable<String>(warehouseUuid),
          Variable<String>(wareUuid),
          Variable<String>(colorUuid),
        ],
        readsFrom: {database.submitDetail, database.submit},
      )
      .get();
  if (balanceRows.isEmpty) return;
  final currentQty = balanceRows.first.read<double>('qty');
  if ((currentQty - expectedQty).abs() > 0.000001) return;

  final correctionQty = targetQty - currentQty;
  if (correctionQty <= 0) return;
  final wareData = await (database.select(
    database.ware,
  )..where((row) => row.uuid.equals(wareUuid))).getSingleOrNull();
  final submit = Submit(
    uuid: submitUuid,
    desc: 'اصلاح مانده انبار اصلی طبق فهرست موجودی تأییدشده: $wareName',
    isTemp: false,
    syncStatus: SyncStatus.pending,
  );
  final detail = SubmitDetail(
    uuid: detailUuid,
    submitUuid: submitUuid,
    wareHouseUuid: warehouseUuid,
    wareHouseType: 1,
    wareUuid: wareUuid,
    colorUuid: colorUuid,
    qty: correctionQty,
    price: 0,
    weight: 0,
    supplierUuid: null,
    warehouseCostFinal: true,
    syncStatus: SyncStatus.pending,
    ware: wareData == null ? null : Ware.fromData(wareData),
  );

  await database.transaction(() async {
    await database.submitDao.insertSubmits([Submit.toCompanion(submit)]);
    await database.submitDetailDao.insertSubmitDetails([
      SubmitDetail.toCompanion(detail),
    ]);
  });
}

/// Reverses two verified erroneous stock exits for turquoise grout in the
/// permanent brick warehouse. Stable IDs make this correction idempotent and
/// allow the normal sync flow to propagate it without changing supplier debt.
Future<void> _applyTurquoiseGroutWarehouseCorrection(
  AppDatabase database,
) async {
  const warehouseUuid = '12295993-cd25-11f1-9200-000c29914d50';
  const wareUuid = '12a5f7a7-cd25-11f1-9200-000c29914d50';
  const colorUuid = 'c78f6182-cd24-11f1-9200-000c29914d50';
  const correctionSubmitUuid = 'bca0e515-e75e-4a0e-9395-91cb46866c7f';
  const correctionDetailUuid = 'bb7f66fa-8dad-4cf4-bb55-eaf755bcc85e';
  const firstExitUuid = '11f902dc-cd25-11f1-9200-000c29914d50';
  const secondExitUuid = '11f904a9-cd25-11f1-9200-000c29914d50';
  const correctionQty = 29994.0;

  final existingCorrection = await (database.select(
    database.submitDetail,
  )..where((row) => row.uuid.equals(correctionDetailUuid))).getSingleOrNull();
  if (existingCorrection != null) return;

  final exits = await (database.select(
    database.submitDetail,
  )..where((row) => row.uuid.isIn([firstExitUuid, secondExitUuid]))).get();
  final first = exits.where((row) => row.uuid == firstExitUuid).toList();
  final second = exits.where((row) => row.uuid == secondExitUuid).toList();
  bool isExpectedExit(SubmitDetailData? exit, double qty) =>
      exit != null &&
      exit.wareHouseUuid == warehouseUuid &&
      exit.wareUuid == wareUuid &&
      exit.colorUuid == colorUuid &&
      exit.wareHouseType == -1 &&
      exit.qty == qty &&
      exit.syncStatus != SyncStatus.deleted;
  if (first.isEmpty ||
      second.isEmpty ||
      !isExpectedExit(first.first, 10000) ||
      !isExpectedExit(second.first, 19994)) {
    return;
  }

  final wareData = await (database.select(
    database.ware,
  )..where((row) => row.uuid.equals(wareUuid))).getSingleOrNull();
  final submit = Submit(
    uuid: correctionSubmitUuid,
    desc: 'اصلاح موجودی انبار؛ خنثی‌سازی دو خروج اشتباه پودر بندکشی فیروزه‌ای',
    isTemp: false,
    syncStatus: SyncStatus.pending,
  );
  final detail = SubmitDetail(
    uuid: correctionDetailUuid,
    submitUuid: correctionSubmitUuid,
    wareHouseUuid: warehouseUuid,
    wareHouseType: 1,
    wareUuid: wareUuid,
    colorUuid: colorUuid,
    qty: correctionQty,
    price: 0,
    weight: 0,
    warehouseCostFinal: true,
    syncStatus: SyncStatus.pending,
    ware: wareData == null ? null : Ware.fromData(wareData),
  );

  await database.transaction(() async {
    await database.submitDao.insertSubmits([Submit.toCompanion(submit)]);
    await database.submitDetailDao.insertSubmitDetails([
      SubmitDetail.toCompanion(detail),
    ]);
  });
}

Future<void> _seedMissingWarehouseStocks(
  AppDatabase database,
  List<Map<String, dynamic>> stockRows,
  List<Map<String, dynamic>> wareRows,
) async {
  final warehouses = await database.wareHouseDao.getAllWareHouse();
  final warehouseIds = warehouses.map((warehouse) => warehouse.uuid).toSet();
  if (warehouseIds.isEmpty) return;

  final existingStocks = await database.select(database.wareHouseStock).get();
  final existingKeys = existingStocks
      .map(
        (stock) =>
            '${stock.wareHouseUuid}|${stock.wareUuid}|${stock.colorUuid ?? ''}',
      )
      .toSet();
  final wares = <String, Ware>{};
  for (final row in wareRows) {
    final ware = Ware.fromJson(row);
    if (ware.uuid != null) wares[ware.uuid!] = ware;
  }

  final submits = <Submit>[];
  final details = <SubmitDetail>[];
  for (final row in stockRows) {
    final warehouseUuid = row['warehouse_uuid']?.toString();
    final wareUuid = row['ware_uuid']?.toString();
    final colorUuid = row['color_uuid']?.toString();
    final qty = double.tryParse(row['qty'].toString()) ?? 0;
    final ware = wareUuid == null ? null : wares[wareUuid];
    if (warehouseUuid == null ||
        wareUuid == null ||
        !warehouseIds.contains(warehouseUuid) ||
        ware == null ||
        qty <= 0) {
      continue;
    }

    final key = '$warehouseUuid|$wareUuid|${colorUuid ?? ''}';
    if (!existingKeys.add(key)) continue;

    final submitUuid = const Uuid().v4();
    final submit = Submit(
      uuid: submitUuid,
      isTemp: false,
      desc: 'موجودی اولیه انبار',
      syncStatus: SyncStatus.synced,
    );
    final detail = SubmitDetail(
      uuid: const Uuid().v4(),
      submitUuid: submitUuid,
      wareHouseUuid: warehouseUuid,
      wareHouseType: 1,
      wareUuid: wareUuid,
      colorUuid: colorUuid?.isEmpty == true ? null : colorUuid,
      qty: qty,
      price: ware.buyPrice ?? 0,
      weight: qty * (ware.unitWeight ?? 0),
      warehouseCostFinal: true,
      ware: ware,
      syncStatus: SyncStatus.synced,
    )..applyWareSnapshot();
    submits.add(submit);
    details.add(detail);
  }

  if (submits.isEmpty) return;
  await database.transaction(() async {
    await database.submitDao.insertSubmits(
      submits.map(Submit.toCompanion).toList(),
    );
    await database.submitDetailDao.insertSubmitDetails(
      details.map(SubmitDetail.toCompanion).toList(),
    );
  });
}

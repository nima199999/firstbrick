// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $SubmitDetailTable extends SubmitDetail
    with TableInfo<$SubmitDetailTable, SubmitDetailData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SubmitDetailTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 36,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _invoiceDetailUuidMeta = const VerificationMeta(
    'invoiceDetailUuid',
  );
  @override
  late final GeneratedColumn<String> invoiceDetailUuid =
      GeneratedColumn<String>(
        'invoice_detail_uuid',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _submitUuidMeta = const VerificationMeta(
    'submitUuid',
  );
  @override
  late final GeneratedColumn<String> submitUuid = GeneratedColumn<String>(
    'submit_uuid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'REFERENCES submit(uuid) ON DELETE CASCADE',
  );
  static const VerificationMeta _wareUuidMeta = const VerificationMeta(
    'wareUuid',
  );
  @override
  late final GeneratedColumn<String> wareUuid = GeneratedColumn<String>(
    'ware_uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'REFERENCES ware(uuid) ON DELETE CASCADE NOT NULL',
  );
  static const VerificationMeta _colorUuidMeta = const VerificationMeta(
    'colorUuid',
  );
  @override
  late final GeneratedColumn<String> colorUuid = GeneratedColumn<String>(
    'color_uuid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'REFERENCES color(uuid) ON DELETE CASCADE',
  );
  static const VerificationMeta _supplierUuidMeta = const VerificationMeta(
    'supplierUuid',
  );
  @override
  late final GeneratedColumn<String> supplierUuid = GeneratedColumn<String>(
    'supplier_uuid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'REFERENCES person(uuid) ON DELETE CASCADE',
  );
  static const VerificationMeta _wareHouseUuidMeta = const VerificationMeta(
    'wareHouseUuid',
  );
  @override
  late final GeneratedColumn<String> wareHouseUuid = GeneratedColumn<String>(
    'ware_house_uuid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'REFERENCES wareHouse(uuid) ON DELETE CASCADE',
  );
  static const VerificationMeta _wareHouseTypeMeta = const VerificationMeta(
    'wareHouseType',
  );
  @override
  late final GeneratedColumn<int> wareHouseType = GeneratedColumn<int>(
    'ware_house_type',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _qtyMeta = const VerificationMeta('qty');
  @override
  late final GeneratedColumn<double> qty = GeneratedColumn<double>(
    'qty',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _priceMeta = const VerificationMeta('price');
  @override
  late final GeneratedColumn<int> price = GeneratedColumn<int>(
    'price',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _warehouseCostFinalMeta =
      const VerificationMeta('warehouseCostFinal');
  @override
  late final GeneratedColumn<bool> warehouseCostFinal = GeneratedColumn<bool>(
    'warehouse_cost_final',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("warehouse_cost_final" IN (0, 1))',
    ),
  );
  static const VerificationMeta _wareNameSnapshotMeta = const VerificationMeta(
    'wareNameSnapshot',
  );
  @override
  late final GeneratedColumn<String> wareNameSnapshot = GeneratedColumn<String>(
    'ware_name_snapshot',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _wareUnitSnapshotMeta = const VerificationMeta(
    'wareUnitSnapshot',
  );
  @override
  late final GeneratedColumn<String> wareUnitSnapshot = GeneratedColumn<String>(
    'ware_unit_snapshot',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _wareUnitWeightSnapshotMeta =
      const VerificationMeta('wareUnitWeightSnapshot');
  @override
  late final GeneratedColumn<double> wareUnitWeightSnapshot =
      GeneratedColumn<double>(
        'ware_unit_weight_snapshot',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _wareNumberPerPackSnapshotMeta =
      const VerificationMeta('wareNumberPerPackSnapshot');
  @override
  late final GeneratedColumn<int> wareNumberPerPackSnapshot =
      GeneratedColumn<int>(
        'ware_number_per_pack_snapshot',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _wareNumberPerMeterSnapshotMeta =
      const VerificationMeta('wareNumberPerMeterSnapshot');
  @override
  late final GeneratedColumn<double> wareNumberPerMeterSnapshot =
      GeneratedColumn<double>(
        'ware_number_per_meter_snapshot',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _wareLengthSnapshotMeta =
      const VerificationMeta('wareLengthSnapshot');
  @override
  late final GeneratedColumn<double> wareLengthSnapshot =
      GeneratedColumn<double>(
        'ware_length_snapshot',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _wareWidthSnapshotMeta = const VerificationMeta(
    'wareWidthSnapshot',
  );
  @override
  late final GeneratedColumn<double> wareWidthSnapshot =
      GeneratedColumn<double>(
        'ware_width_snapshot',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _wareThicknessSnapshotMeta =
      const VerificationMeta('wareThicknessSnapshot');
  @override
  late final GeneratedColumn<double> wareThicknessSnapshot =
      GeneratedColumn<double>(
        'ware_thickness_snapshot',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _weightMeta = const VerificationMeta('weight');
  @override
  late final GeneratedColumn<double> weight = GeneratedColumn<double>(
    'weight',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: Constant(0),
  );
  static const VerificationMeta _costsMeta = const VerificationMeta('costs');
  @override
  late final GeneratedColumn<int> costs = GeneratedColumn<int>(
    'costs',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fromLendingMeta = const VerificationMeta(
    'fromLending',
  );
  @override
  late final GeneratedColumn<bool> fromLending = GeneratedColumn<bool>(
    'from_lending',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("from_lending" IN (0, 1))',
    ),
    defaultValue: Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(SyncStatus.pending),
  );
  @override
  List<GeneratedColumn> get $columns => [
    uuid,
    invoiceDetailUuid,
    submitUuid,
    wareUuid,
    colorUuid,
    supplierUuid,
    wareHouseUuid,
    wareHouseType,
    qty,
    price,
    warehouseCostFinal,
    wareNameSnapshot,
    wareUnitSnapshot,
    wareUnitWeightSnapshot,
    wareNumberPerPackSnapshot,
    wareNumberPerMeterSnapshot,
    wareLengthSnapshot,
    wareWidthSnapshot,
    wareThicknessSnapshot,
    weight,
    costs,
    fromLending,
    createdAt,
    updatedAt,
    syncStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'submit_detail';
  @override
  VerificationContext validateIntegrity(
    Insertable<SubmitDetailData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    } else if (isInserting) {
      context.missing(_uuidMeta);
    }
    if (data.containsKey('invoice_detail_uuid')) {
      context.handle(
        _invoiceDetailUuidMeta,
        invoiceDetailUuid.isAcceptableOrUnknown(
          data['invoice_detail_uuid']!,
          _invoiceDetailUuidMeta,
        ),
      );
    }
    if (data.containsKey('submit_uuid')) {
      context.handle(
        _submitUuidMeta,
        submitUuid.isAcceptableOrUnknown(data['submit_uuid']!, _submitUuidMeta),
      );
    }
    if (data.containsKey('ware_uuid')) {
      context.handle(
        _wareUuidMeta,
        wareUuid.isAcceptableOrUnknown(data['ware_uuid']!, _wareUuidMeta),
      );
    } else if (isInserting) {
      context.missing(_wareUuidMeta);
    }
    if (data.containsKey('color_uuid')) {
      context.handle(
        _colorUuidMeta,
        colorUuid.isAcceptableOrUnknown(data['color_uuid']!, _colorUuidMeta),
      );
    }
    if (data.containsKey('supplier_uuid')) {
      context.handle(
        _supplierUuidMeta,
        supplierUuid.isAcceptableOrUnknown(
          data['supplier_uuid']!,
          _supplierUuidMeta,
        ),
      );
    }
    if (data.containsKey('ware_house_uuid')) {
      context.handle(
        _wareHouseUuidMeta,
        wareHouseUuid.isAcceptableOrUnknown(
          data['ware_house_uuid']!,
          _wareHouseUuidMeta,
        ),
      );
    }
    if (data.containsKey('ware_house_type')) {
      context.handle(
        _wareHouseTypeMeta,
        wareHouseType.isAcceptableOrUnknown(
          data['ware_house_type']!,
          _wareHouseTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_wareHouseTypeMeta);
    }
    if (data.containsKey('qty')) {
      context.handle(
        _qtyMeta,
        qty.isAcceptableOrUnknown(data['qty']!, _qtyMeta),
      );
    } else if (isInserting) {
      context.missing(_qtyMeta);
    }
    if (data.containsKey('price')) {
      context.handle(
        _priceMeta,
        price.isAcceptableOrUnknown(data['price']!, _priceMeta),
      );
    } else if (isInserting) {
      context.missing(_priceMeta);
    }
    if (data.containsKey('warehouse_cost_final')) {
      context.handle(
        _warehouseCostFinalMeta,
        warehouseCostFinal.isAcceptableOrUnknown(
          data['warehouse_cost_final']!,
          _warehouseCostFinalMeta,
        ),
      );
    }
    if (data.containsKey('ware_name_snapshot')) {
      context.handle(
        _wareNameSnapshotMeta,
        wareNameSnapshot.isAcceptableOrUnknown(
          data['ware_name_snapshot']!,
          _wareNameSnapshotMeta,
        ),
      );
    }
    if (data.containsKey('ware_unit_snapshot')) {
      context.handle(
        _wareUnitSnapshotMeta,
        wareUnitSnapshot.isAcceptableOrUnknown(
          data['ware_unit_snapshot']!,
          _wareUnitSnapshotMeta,
        ),
      );
    }
    if (data.containsKey('ware_unit_weight_snapshot')) {
      context.handle(
        _wareUnitWeightSnapshotMeta,
        wareUnitWeightSnapshot.isAcceptableOrUnknown(
          data['ware_unit_weight_snapshot']!,
          _wareUnitWeightSnapshotMeta,
        ),
      );
    }
    if (data.containsKey('ware_number_per_pack_snapshot')) {
      context.handle(
        _wareNumberPerPackSnapshotMeta,
        wareNumberPerPackSnapshot.isAcceptableOrUnknown(
          data['ware_number_per_pack_snapshot']!,
          _wareNumberPerPackSnapshotMeta,
        ),
      );
    }
    if (data.containsKey('ware_number_per_meter_snapshot')) {
      context.handle(
        _wareNumberPerMeterSnapshotMeta,
        wareNumberPerMeterSnapshot.isAcceptableOrUnknown(
          data['ware_number_per_meter_snapshot']!,
          _wareNumberPerMeterSnapshotMeta,
        ),
      );
    }
    if (data.containsKey('ware_length_snapshot')) {
      context.handle(
        _wareLengthSnapshotMeta,
        wareLengthSnapshot.isAcceptableOrUnknown(
          data['ware_length_snapshot']!,
          _wareLengthSnapshotMeta,
        ),
      );
    }
    if (data.containsKey('ware_width_snapshot')) {
      context.handle(
        _wareWidthSnapshotMeta,
        wareWidthSnapshot.isAcceptableOrUnknown(
          data['ware_width_snapshot']!,
          _wareWidthSnapshotMeta,
        ),
      );
    }
    if (data.containsKey('ware_thickness_snapshot')) {
      context.handle(
        _wareThicknessSnapshotMeta,
        wareThicknessSnapshot.isAcceptableOrUnknown(
          data['ware_thickness_snapshot']!,
          _wareThicknessSnapshotMeta,
        ),
      );
    }
    if (data.containsKey('weight')) {
      context.handle(
        _weightMeta,
        weight.isAcceptableOrUnknown(data['weight']!, _weightMeta),
      );
    }
    if (data.containsKey('costs')) {
      context.handle(
        _costsMeta,
        costs.isAcceptableOrUnknown(data['costs']!, _costsMeta),
      );
    } else if (isInserting) {
      context.missing(_costsMeta);
    }
    if (data.containsKey('from_lending')) {
      context.handle(
        _fromLendingMeta,
        fromLending.isAcceptableOrUnknown(
          data['from_lending']!,
          _fromLendingMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {uuid};
  @override
  SubmitDetailData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SubmitDetailData(
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      invoiceDetailUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}invoice_detail_uuid'],
      ),
      submitUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}submit_uuid'],
      ),
      wareUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ware_uuid'],
      )!,
      colorUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color_uuid'],
      ),
      supplierUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}supplier_uuid'],
      ),
      wareHouseUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ware_house_uuid'],
      ),
      wareHouseType: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ware_house_type'],
      )!,
      qty: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}qty'],
      )!,
      price: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}price'],
      )!,
      warehouseCostFinal: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}warehouse_cost_final'],
      ),
      wareNameSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ware_name_snapshot'],
      ),
      wareUnitSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ware_unit_snapshot'],
      ),
      wareUnitWeightSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}ware_unit_weight_snapshot'],
      ),
      wareNumberPerPackSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ware_number_per_pack_snapshot'],
      ),
      wareNumberPerMeterSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}ware_number_per_meter_snapshot'],
      ),
      wareLengthSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}ware_length_snapshot'],
      ),
      wareWidthSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}ware_width_snapshot'],
      ),
      wareThicknessSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}ware_thickness_snapshot'],
      ),
      weight: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight'],
      )!,
      costs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}costs'],
      )!,
      fromLending: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}from_lending'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
    );
  }

  @override
  $SubmitDetailTable createAlias(String alias) {
    return $SubmitDetailTable(attachedDatabase, alias);
  }
}

class SubmitDetailData extends DataClass
    implements Insertable<SubmitDetailData> {
  final String uuid;
  final String? invoiceDetailUuid;
  final String? submitUuid;
  final String wareUuid;
  final String? colorUuid;
  final String? supplierUuid;
  final String? wareHouseUuid;
  final int wareHouseType;
  final double qty;
  final int price;
  final bool? warehouseCostFinal;
  final String? wareNameSnapshot;
  final String? wareUnitSnapshot;
  final double? wareUnitWeightSnapshot;
  final int? wareNumberPerPackSnapshot;
  final double? wareNumberPerMeterSnapshot;
  final double? wareLengthSnapshot;
  final double? wareWidthSnapshot;
  final double? wareThicknessSnapshot;
  final double weight;
  final int costs;
  final bool fromLending;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String syncStatus;
  const SubmitDetailData({
    required this.uuid,
    this.invoiceDetailUuid,
    this.submitUuid,
    required this.wareUuid,
    this.colorUuid,
    this.supplierUuid,
    this.wareHouseUuid,
    required this.wareHouseType,
    required this.qty,
    required this.price,
    this.warehouseCostFinal,
    this.wareNameSnapshot,
    this.wareUnitSnapshot,
    this.wareUnitWeightSnapshot,
    this.wareNumberPerPackSnapshot,
    this.wareNumberPerMeterSnapshot,
    this.wareLengthSnapshot,
    this.wareWidthSnapshot,
    this.wareThicknessSnapshot,
    required this.weight,
    required this.costs,
    required this.fromLending,
    this.createdAt,
    this.updatedAt,
    required this.syncStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uuid'] = Variable<String>(uuid);
    if (!nullToAbsent || invoiceDetailUuid != null) {
      map['invoice_detail_uuid'] = Variable<String>(invoiceDetailUuid);
    }
    if (!nullToAbsent || submitUuid != null) {
      map['submit_uuid'] = Variable<String>(submitUuid);
    }
    map['ware_uuid'] = Variable<String>(wareUuid);
    if (!nullToAbsent || colorUuid != null) {
      map['color_uuid'] = Variable<String>(colorUuid);
    }
    if (!nullToAbsent || supplierUuid != null) {
      map['supplier_uuid'] = Variable<String>(supplierUuid);
    }
    if (!nullToAbsent || wareHouseUuid != null) {
      map['ware_house_uuid'] = Variable<String>(wareHouseUuid);
    }
    map['ware_house_type'] = Variable<int>(wareHouseType);
    map['qty'] = Variable<double>(qty);
    map['price'] = Variable<int>(price);
    if (!nullToAbsent || warehouseCostFinal != null) {
      map['warehouse_cost_final'] = Variable<bool>(warehouseCostFinal);
    }
    if (!nullToAbsent || wareNameSnapshot != null) {
      map['ware_name_snapshot'] = Variable<String>(wareNameSnapshot);
    }
    if (!nullToAbsent || wareUnitSnapshot != null) {
      map['ware_unit_snapshot'] = Variable<String>(wareUnitSnapshot);
    }
    if (!nullToAbsent || wareUnitWeightSnapshot != null) {
      map['ware_unit_weight_snapshot'] = Variable<double>(
        wareUnitWeightSnapshot,
      );
    }
    if (!nullToAbsent || wareNumberPerPackSnapshot != null) {
      map['ware_number_per_pack_snapshot'] = Variable<int>(
        wareNumberPerPackSnapshot,
      );
    }
    if (!nullToAbsent || wareNumberPerMeterSnapshot != null) {
      map['ware_number_per_meter_snapshot'] = Variable<double>(
        wareNumberPerMeterSnapshot,
      );
    }
    if (!nullToAbsent || wareLengthSnapshot != null) {
      map['ware_length_snapshot'] = Variable<double>(wareLengthSnapshot);
    }
    if (!nullToAbsent || wareWidthSnapshot != null) {
      map['ware_width_snapshot'] = Variable<double>(wareWidthSnapshot);
    }
    if (!nullToAbsent || wareThicknessSnapshot != null) {
      map['ware_thickness_snapshot'] = Variable<double>(wareThicknessSnapshot);
    }
    map['weight'] = Variable<double>(weight);
    map['costs'] = Variable<int>(costs);
    map['from_lending'] = Variable<bool>(fromLending);
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<DateTime>(createdAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  SubmitDetailCompanion toCompanion(bool nullToAbsent) {
    return SubmitDetailCompanion(
      uuid: Value(uuid),
      invoiceDetailUuid: invoiceDetailUuid == null && nullToAbsent
          ? const Value.absent()
          : Value(invoiceDetailUuid),
      submitUuid: submitUuid == null && nullToAbsent
          ? const Value.absent()
          : Value(submitUuid),
      wareUuid: Value(wareUuid),
      colorUuid: colorUuid == null && nullToAbsent
          ? const Value.absent()
          : Value(colorUuid),
      supplierUuid: supplierUuid == null && nullToAbsent
          ? const Value.absent()
          : Value(supplierUuid),
      wareHouseUuid: wareHouseUuid == null && nullToAbsent
          ? const Value.absent()
          : Value(wareHouseUuid),
      wareHouseType: Value(wareHouseType),
      qty: Value(qty),
      price: Value(price),
      warehouseCostFinal: warehouseCostFinal == null && nullToAbsent
          ? const Value.absent()
          : Value(warehouseCostFinal),
      wareNameSnapshot: wareNameSnapshot == null && nullToAbsent
          ? const Value.absent()
          : Value(wareNameSnapshot),
      wareUnitSnapshot: wareUnitSnapshot == null && nullToAbsent
          ? const Value.absent()
          : Value(wareUnitSnapshot),
      wareUnitWeightSnapshot: wareUnitWeightSnapshot == null && nullToAbsent
          ? const Value.absent()
          : Value(wareUnitWeightSnapshot),
      wareNumberPerPackSnapshot:
          wareNumberPerPackSnapshot == null && nullToAbsent
          ? const Value.absent()
          : Value(wareNumberPerPackSnapshot),
      wareNumberPerMeterSnapshot:
          wareNumberPerMeterSnapshot == null && nullToAbsent
          ? const Value.absent()
          : Value(wareNumberPerMeterSnapshot),
      wareLengthSnapshot: wareLengthSnapshot == null && nullToAbsent
          ? const Value.absent()
          : Value(wareLengthSnapshot),
      wareWidthSnapshot: wareWidthSnapshot == null && nullToAbsent
          ? const Value.absent()
          : Value(wareWidthSnapshot),
      wareThicknessSnapshot: wareThicknessSnapshot == null && nullToAbsent
          ? const Value.absent()
          : Value(wareThicknessSnapshot),
      weight: Value(weight),
      costs: Value(costs),
      fromLending: Value(fromLending),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory SubmitDetailData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SubmitDetailData(
      uuid: serializer.fromJson<String>(json['uuid']),
      invoiceDetailUuid: serializer.fromJson<String?>(
        json['invoiceDetailUuid'],
      ),
      submitUuid: serializer.fromJson<String?>(json['submitUuid']),
      wareUuid: serializer.fromJson<String>(json['wareUuid']),
      colorUuid: serializer.fromJson<String?>(json['colorUuid']),
      supplierUuid: serializer.fromJson<String?>(json['supplierUuid']),
      wareHouseUuid: serializer.fromJson<String?>(json['wareHouseUuid']),
      wareHouseType: serializer.fromJson<int>(json['wareHouseType']),
      qty: serializer.fromJson<double>(json['qty']),
      price: serializer.fromJson<int>(json['price']),
      warehouseCostFinal: serializer.fromJson<bool?>(
        json['warehouseCostFinal'],
      ),
      wareNameSnapshot: serializer.fromJson<String?>(json['wareNameSnapshot']),
      wareUnitSnapshot: serializer.fromJson<String?>(json['wareUnitSnapshot']),
      wareUnitWeightSnapshot: serializer.fromJson<double?>(
        json['wareUnitWeightSnapshot'],
      ),
      wareNumberPerPackSnapshot: serializer.fromJson<int?>(
        json['wareNumberPerPackSnapshot'],
      ),
      wareNumberPerMeterSnapshot: serializer.fromJson<double?>(
        json['wareNumberPerMeterSnapshot'],
      ),
      wareLengthSnapshot: serializer.fromJson<double?>(
        json['wareLengthSnapshot'],
      ),
      wareWidthSnapshot: serializer.fromJson<double?>(
        json['wareWidthSnapshot'],
      ),
      wareThicknessSnapshot: serializer.fromJson<double?>(
        json['wareThicknessSnapshot'],
      ),
      weight: serializer.fromJson<double>(json['weight']),
      costs: serializer.fromJson<int>(json['costs']),
      fromLending: serializer.fromJson<bool>(json['fromLending']),
      createdAt: serializer.fromJson<DateTime?>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uuid': serializer.toJson<String>(uuid),
      'invoiceDetailUuid': serializer.toJson<String?>(invoiceDetailUuid),
      'submitUuid': serializer.toJson<String?>(submitUuid),
      'wareUuid': serializer.toJson<String>(wareUuid),
      'colorUuid': serializer.toJson<String?>(colorUuid),
      'supplierUuid': serializer.toJson<String?>(supplierUuid),
      'wareHouseUuid': serializer.toJson<String?>(wareHouseUuid),
      'wareHouseType': serializer.toJson<int>(wareHouseType),
      'qty': serializer.toJson<double>(qty),
      'price': serializer.toJson<int>(price),
      'warehouseCostFinal': serializer.toJson<bool?>(warehouseCostFinal),
      'wareNameSnapshot': serializer.toJson<String?>(wareNameSnapshot),
      'wareUnitSnapshot': serializer.toJson<String?>(wareUnitSnapshot),
      'wareUnitWeightSnapshot': serializer.toJson<double?>(
        wareUnitWeightSnapshot,
      ),
      'wareNumberPerPackSnapshot': serializer.toJson<int?>(
        wareNumberPerPackSnapshot,
      ),
      'wareNumberPerMeterSnapshot': serializer.toJson<double?>(
        wareNumberPerMeterSnapshot,
      ),
      'wareLengthSnapshot': serializer.toJson<double?>(wareLengthSnapshot),
      'wareWidthSnapshot': serializer.toJson<double?>(wareWidthSnapshot),
      'wareThicknessSnapshot': serializer.toJson<double?>(
        wareThicknessSnapshot,
      ),
      'weight': serializer.toJson<double>(weight),
      'costs': serializer.toJson<int>(costs),
      'fromLending': serializer.toJson<bool>(fromLending),
      'createdAt': serializer.toJson<DateTime?>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  SubmitDetailData copyWith({
    String? uuid,
    Value<String?> invoiceDetailUuid = const Value.absent(),
    Value<String?> submitUuid = const Value.absent(),
    String? wareUuid,
    Value<String?> colorUuid = const Value.absent(),
    Value<String?> supplierUuid = const Value.absent(),
    Value<String?> wareHouseUuid = const Value.absent(),
    int? wareHouseType,
    double? qty,
    int? price,
    Value<bool?> warehouseCostFinal = const Value.absent(),
    Value<String?> wareNameSnapshot = const Value.absent(),
    Value<String?> wareUnitSnapshot = const Value.absent(),
    Value<double?> wareUnitWeightSnapshot = const Value.absent(),
    Value<int?> wareNumberPerPackSnapshot = const Value.absent(),
    Value<double?> wareNumberPerMeterSnapshot = const Value.absent(),
    Value<double?> wareLengthSnapshot = const Value.absent(),
    Value<double?> wareWidthSnapshot = const Value.absent(),
    Value<double?> wareThicknessSnapshot = const Value.absent(),
    double? weight,
    int? costs,
    bool? fromLending,
    Value<DateTime?> createdAt = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
    String? syncStatus,
  }) => SubmitDetailData(
    uuid: uuid ?? this.uuid,
    invoiceDetailUuid: invoiceDetailUuid.present
        ? invoiceDetailUuid.value
        : this.invoiceDetailUuid,
    submitUuid: submitUuid.present ? submitUuid.value : this.submitUuid,
    wareUuid: wareUuid ?? this.wareUuid,
    colorUuid: colorUuid.present ? colorUuid.value : this.colorUuid,
    supplierUuid: supplierUuid.present ? supplierUuid.value : this.supplierUuid,
    wareHouseUuid: wareHouseUuid.present
        ? wareHouseUuid.value
        : this.wareHouseUuid,
    wareHouseType: wareHouseType ?? this.wareHouseType,
    qty: qty ?? this.qty,
    price: price ?? this.price,
    warehouseCostFinal: warehouseCostFinal.present
        ? warehouseCostFinal.value
        : this.warehouseCostFinal,
    wareNameSnapshot: wareNameSnapshot.present
        ? wareNameSnapshot.value
        : this.wareNameSnapshot,
    wareUnitSnapshot: wareUnitSnapshot.present
        ? wareUnitSnapshot.value
        : this.wareUnitSnapshot,
    wareUnitWeightSnapshot: wareUnitWeightSnapshot.present
        ? wareUnitWeightSnapshot.value
        : this.wareUnitWeightSnapshot,
    wareNumberPerPackSnapshot: wareNumberPerPackSnapshot.present
        ? wareNumberPerPackSnapshot.value
        : this.wareNumberPerPackSnapshot,
    wareNumberPerMeterSnapshot: wareNumberPerMeterSnapshot.present
        ? wareNumberPerMeterSnapshot.value
        : this.wareNumberPerMeterSnapshot,
    wareLengthSnapshot: wareLengthSnapshot.present
        ? wareLengthSnapshot.value
        : this.wareLengthSnapshot,
    wareWidthSnapshot: wareWidthSnapshot.present
        ? wareWidthSnapshot.value
        : this.wareWidthSnapshot,
    wareThicknessSnapshot: wareThicknessSnapshot.present
        ? wareThicknessSnapshot.value
        : this.wareThicknessSnapshot,
    weight: weight ?? this.weight,
    costs: costs ?? this.costs,
    fromLending: fromLending ?? this.fromLending,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    syncStatus: syncStatus ?? this.syncStatus,
  );
  SubmitDetailData copyWithCompanion(SubmitDetailCompanion data) {
    return SubmitDetailData(
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      invoiceDetailUuid: data.invoiceDetailUuid.present
          ? data.invoiceDetailUuid.value
          : this.invoiceDetailUuid,
      submitUuid: data.submitUuid.present
          ? data.submitUuid.value
          : this.submitUuid,
      wareUuid: data.wareUuid.present ? data.wareUuid.value : this.wareUuid,
      colorUuid: data.colorUuid.present ? data.colorUuid.value : this.colorUuid,
      supplierUuid: data.supplierUuid.present
          ? data.supplierUuid.value
          : this.supplierUuid,
      wareHouseUuid: data.wareHouseUuid.present
          ? data.wareHouseUuid.value
          : this.wareHouseUuid,
      wareHouseType: data.wareHouseType.present
          ? data.wareHouseType.value
          : this.wareHouseType,
      qty: data.qty.present ? data.qty.value : this.qty,
      price: data.price.present ? data.price.value : this.price,
      warehouseCostFinal: data.warehouseCostFinal.present
          ? data.warehouseCostFinal.value
          : this.warehouseCostFinal,
      wareNameSnapshot: data.wareNameSnapshot.present
          ? data.wareNameSnapshot.value
          : this.wareNameSnapshot,
      wareUnitSnapshot: data.wareUnitSnapshot.present
          ? data.wareUnitSnapshot.value
          : this.wareUnitSnapshot,
      wareUnitWeightSnapshot: data.wareUnitWeightSnapshot.present
          ? data.wareUnitWeightSnapshot.value
          : this.wareUnitWeightSnapshot,
      wareNumberPerPackSnapshot: data.wareNumberPerPackSnapshot.present
          ? data.wareNumberPerPackSnapshot.value
          : this.wareNumberPerPackSnapshot,
      wareNumberPerMeterSnapshot: data.wareNumberPerMeterSnapshot.present
          ? data.wareNumberPerMeterSnapshot.value
          : this.wareNumberPerMeterSnapshot,
      wareLengthSnapshot: data.wareLengthSnapshot.present
          ? data.wareLengthSnapshot.value
          : this.wareLengthSnapshot,
      wareWidthSnapshot: data.wareWidthSnapshot.present
          ? data.wareWidthSnapshot.value
          : this.wareWidthSnapshot,
      wareThicknessSnapshot: data.wareThicknessSnapshot.present
          ? data.wareThicknessSnapshot.value
          : this.wareThicknessSnapshot,
      weight: data.weight.present ? data.weight.value : this.weight,
      costs: data.costs.present ? data.costs.value : this.costs,
      fromLending: data.fromLending.present
          ? data.fromLending.value
          : this.fromLending,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SubmitDetailData(')
          ..write('uuid: $uuid, ')
          ..write('invoiceDetailUuid: $invoiceDetailUuid, ')
          ..write('submitUuid: $submitUuid, ')
          ..write('wareUuid: $wareUuid, ')
          ..write('colorUuid: $colorUuid, ')
          ..write('supplierUuid: $supplierUuid, ')
          ..write('wareHouseUuid: $wareHouseUuid, ')
          ..write('wareHouseType: $wareHouseType, ')
          ..write('qty: $qty, ')
          ..write('price: $price, ')
          ..write('warehouseCostFinal: $warehouseCostFinal, ')
          ..write('wareNameSnapshot: $wareNameSnapshot, ')
          ..write('wareUnitSnapshot: $wareUnitSnapshot, ')
          ..write('wareUnitWeightSnapshot: $wareUnitWeightSnapshot, ')
          ..write('wareNumberPerPackSnapshot: $wareNumberPerPackSnapshot, ')
          ..write('wareNumberPerMeterSnapshot: $wareNumberPerMeterSnapshot, ')
          ..write('wareLengthSnapshot: $wareLengthSnapshot, ')
          ..write('wareWidthSnapshot: $wareWidthSnapshot, ')
          ..write('wareThicknessSnapshot: $wareThicknessSnapshot, ')
          ..write('weight: $weight, ')
          ..write('costs: $costs, ')
          ..write('fromLending: $fromLending, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    uuid,
    invoiceDetailUuid,
    submitUuid,
    wareUuid,
    colorUuid,
    supplierUuid,
    wareHouseUuid,
    wareHouseType,
    qty,
    price,
    warehouseCostFinal,
    wareNameSnapshot,
    wareUnitSnapshot,
    wareUnitWeightSnapshot,
    wareNumberPerPackSnapshot,
    wareNumberPerMeterSnapshot,
    wareLengthSnapshot,
    wareWidthSnapshot,
    wareThicknessSnapshot,
    weight,
    costs,
    fromLending,
    createdAt,
    updatedAt,
    syncStatus,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SubmitDetailData &&
          other.uuid == this.uuid &&
          other.invoiceDetailUuid == this.invoiceDetailUuid &&
          other.submitUuid == this.submitUuid &&
          other.wareUuid == this.wareUuid &&
          other.colorUuid == this.colorUuid &&
          other.supplierUuid == this.supplierUuid &&
          other.wareHouseUuid == this.wareHouseUuid &&
          other.wareHouseType == this.wareHouseType &&
          other.qty == this.qty &&
          other.price == this.price &&
          other.warehouseCostFinal == this.warehouseCostFinal &&
          other.wareNameSnapshot == this.wareNameSnapshot &&
          other.wareUnitSnapshot == this.wareUnitSnapshot &&
          other.wareUnitWeightSnapshot == this.wareUnitWeightSnapshot &&
          other.wareNumberPerPackSnapshot == this.wareNumberPerPackSnapshot &&
          other.wareNumberPerMeterSnapshot == this.wareNumberPerMeterSnapshot &&
          other.wareLengthSnapshot == this.wareLengthSnapshot &&
          other.wareWidthSnapshot == this.wareWidthSnapshot &&
          other.wareThicknessSnapshot == this.wareThicknessSnapshot &&
          other.weight == this.weight &&
          other.costs == this.costs &&
          other.fromLending == this.fromLending &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.syncStatus == this.syncStatus);
}

class SubmitDetailCompanion extends UpdateCompanion<SubmitDetailData> {
  final Value<String> uuid;
  final Value<String?> invoiceDetailUuid;
  final Value<String?> submitUuid;
  final Value<String> wareUuid;
  final Value<String?> colorUuid;
  final Value<String?> supplierUuid;
  final Value<String?> wareHouseUuid;
  final Value<int> wareHouseType;
  final Value<double> qty;
  final Value<int> price;
  final Value<bool?> warehouseCostFinal;
  final Value<String?> wareNameSnapshot;
  final Value<String?> wareUnitSnapshot;
  final Value<double?> wareUnitWeightSnapshot;
  final Value<int?> wareNumberPerPackSnapshot;
  final Value<double?> wareNumberPerMeterSnapshot;
  final Value<double?> wareLengthSnapshot;
  final Value<double?> wareWidthSnapshot;
  final Value<double?> wareThicknessSnapshot;
  final Value<double> weight;
  final Value<int> costs;
  final Value<bool> fromLending;
  final Value<DateTime?> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const SubmitDetailCompanion({
    this.uuid = const Value.absent(),
    this.invoiceDetailUuid = const Value.absent(),
    this.submitUuid = const Value.absent(),
    this.wareUuid = const Value.absent(),
    this.colorUuid = const Value.absent(),
    this.supplierUuid = const Value.absent(),
    this.wareHouseUuid = const Value.absent(),
    this.wareHouseType = const Value.absent(),
    this.qty = const Value.absent(),
    this.price = const Value.absent(),
    this.warehouseCostFinal = const Value.absent(),
    this.wareNameSnapshot = const Value.absent(),
    this.wareUnitSnapshot = const Value.absent(),
    this.wareUnitWeightSnapshot = const Value.absent(),
    this.wareNumberPerPackSnapshot = const Value.absent(),
    this.wareNumberPerMeterSnapshot = const Value.absent(),
    this.wareLengthSnapshot = const Value.absent(),
    this.wareWidthSnapshot = const Value.absent(),
    this.wareThicknessSnapshot = const Value.absent(),
    this.weight = const Value.absent(),
    this.costs = const Value.absent(),
    this.fromLending = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SubmitDetailCompanion.insert({
    required String uuid,
    this.invoiceDetailUuid = const Value.absent(),
    this.submitUuid = const Value.absent(),
    required String wareUuid,
    this.colorUuid = const Value.absent(),
    this.supplierUuid = const Value.absent(),
    this.wareHouseUuid = const Value.absent(),
    required int wareHouseType,
    required double qty,
    required int price,
    this.warehouseCostFinal = const Value.absent(),
    this.wareNameSnapshot = const Value.absent(),
    this.wareUnitSnapshot = const Value.absent(),
    this.wareUnitWeightSnapshot = const Value.absent(),
    this.wareNumberPerPackSnapshot = const Value.absent(),
    this.wareNumberPerMeterSnapshot = const Value.absent(),
    this.wareLengthSnapshot = const Value.absent(),
    this.wareWidthSnapshot = const Value.absent(),
    this.wareThicknessSnapshot = const Value.absent(),
    this.weight = const Value.absent(),
    required int costs,
    this.fromLending = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : uuid = Value(uuid),
       wareUuid = Value(wareUuid),
       wareHouseType = Value(wareHouseType),
       qty = Value(qty),
       price = Value(price),
       costs = Value(costs);
  static Insertable<SubmitDetailData> custom({
    Expression<String>? uuid,
    Expression<String>? invoiceDetailUuid,
    Expression<String>? submitUuid,
    Expression<String>? wareUuid,
    Expression<String>? colorUuid,
    Expression<String>? supplierUuid,
    Expression<String>? wareHouseUuid,
    Expression<int>? wareHouseType,
    Expression<double>? qty,
    Expression<int>? price,
    Expression<bool>? warehouseCostFinal,
    Expression<String>? wareNameSnapshot,
    Expression<String>? wareUnitSnapshot,
    Expression<double>? wareUnitWeightSnapshot,
    Expression<int>? wareNumberPerPackSnapshot,
    Expression<double>? wareNumberPerMeterSnapshot,
    Expression<double>? wareLengthSnapshot,
    Expression<double>? wareWidthSnapshot,
    Expression<double>? wareThicknessSnapshot,
    Expression<double>? weight,
    Expression<int>? costs,
    Expression<bool>? fromLending,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (uuid != null) 'uuid': uuid,
      if (invoiceDetailUuid != null) 'invoice_detail_uuid': invoiceDetailUuid,
      if (submitUuid != null) 'submit_uuid': submitUuid,
      if (wareUuid != null) 'ware_uuid': wareUuid,
      if (colorUuid != null) 'color_uuid': colorUuid,
      if (supplierUuid != null) 'supplier_uuid': supplierUuid,
      if (wareHouseUuid != null) 'ware_house_uuid': wareHouseUuid,
      if (wareHouseType != null) 'ware_house_type': wareHouseType,
      if (qty != null) 'qty': qty,
      if (price != null) 'price': price,
      if (warehouseCostFinal != null)
        'warehouse_cost_final': warehouseCostFinal,
      if (wareNameSnapshot != null) 'ware_name_snapshot': wareNameSnapshot,
      if (wareUnitSnapshot != null) 'ware_unit_snapshot': wareUnitSnapshot,
      if (wareUnitWeightSnapshot != null)
        'ware_unit_weight_snapshot': wareUnitWeightSnapshot,
      if (wareNumberPerPackSnapshot != null)
        'ware_number_per_pack_snapshot': wareNumberPerPackSnapshot,
      if (wareNumberPerMeterSnapshot != null)
        'ware_number_per_meter_snapshot': wareNumberPerMeterSnapshot,
      if (wareLengthSnapshot != null)
        'ware_length_snapshot': wareLengthSnapshot,
      if (wareWidthSnapshot != null) 'ware_width_snapshot': wareWidthSnapshot,
      if (wareThicknessSnapshot != null)
        'ware_thickness_snapshot': wareThicknessSnapshot,
      if (weight != null) 'weight': weight,
      if (costs != null) 'costs': costs,
      if (fromLending != null) 'from_lending': fromLending,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SubmitDetailCompanion copyWith({
    Value<String>? uuid,
    Value<String?>? invoiceDetailUuid,
    Value<String?>? submitUuid,
    Value<String>? wareUuid,
    Value<String?>? colorUuid,
    Value<String?>? supplierUuid,
    Value<String?>? wareHouseUuid,
    Value<int>? wareHouseType,
    Value<double>? qty,
    Value<int>? price,
    Value<bool?>? warehouseCostFinal,
    Value<String?>? wareNameSnapshot,
    Value<String?>? wareUnitSnapshot,
    Value<double?>? wareUnitWeightSnapshot,
    Value<int?>? wareNumberPerPackSnapshot,
    Value<double?>? wareNumberPerMeterSnapshot,
    Value<double?>? wareLengthSnapshot,
    Value<double?>? wareWidthSnapshot,
    Value<double?>? wareThicknessSnapshot,
    Value<double>? weight,
    Value<int>? costs,
    Value<bool>? fromLending,
    Value<DateTime?>? createdAt,
    Value<DateTime?>? updatedAt,
    Value<String>? syncStatus,
    Value<int>? rowid,
  }) {
    return SubmitDetailCompanion(
      uuid: uuid ?? this.uuid,
      invoiceDetailUuid: invoiceDetailUuid ?? this.invoiceDetailUuid,
      submitUuid: submitUuid ?? this.submitUuid,
      wareUuid: wareUuid ?? this.wareUuid,
      colorUuid: colorUuid ?? this.colorUuid,
      supplierUuid: supplierUuid ?? this.supplierUuid,
      wareHouseUuid: wareHouseUuid ?? this.wareHouseUuid,
      wareHouseType: wareHouseType ?? this.wareHouseType,
      qty: qty ?? this.qty,
      price: price ?? this.price,
      warehouseCostFinal: warehouseCostFinal ?? this.warehouseCostFinal,
      wareNameSnapshot: wareNameSnapshot ?? this.wareNameSnapshot,
      wareUnitSnapshot: wareUnitSnapshot ?? this.wareUnitSnapshot,
      wareUnitWeightSnapshot:
          wareUnitWeightSnapshot ?? this.wareUnitWeightSnapshot,
      wareNumberPerPackSnapshot:
          wareNumberPerPackSnapshot ?? this.wareNumberPerPackSnapshot,
      wareNumberPerMeterSnapshot:
          wareNumberPerMeterSnapshot ?? this.wareNumberPerMeterSnapshot,
      wareLengthSnapshot: wareLengthSnapshot ?? this.wareLengthSnapshot,
      wareWidthSnapshot: wareWidthSnapshot ?? this.wareWidthSnapshot,
      wareThicknessSnapshot:
          wareThicknessSnapshot ?? this.wareThicknessSnapshot,
      weight: weight ?? this.weight,
      costs: costs ?? this.costs,
      fromLending: fromLending ?? this.fromLending,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (invoiceDetailUuid.present) {
      map['invoice_detail_uuid'] = Variable<String>(invoiceDetailUuid.value);
    }
    if (submitUuid.present) {
      map['submit_uuid'] = Variable<String>(submitUuid.value);
    }
    if (wareUuid.present) {
      map['ware_uuid'] = Variable<String>(wareUuid.value);
    }
    if (colorUuid.present) {
      map['color_uuid'] = Variable<String>(colorUuid.value);
    }
    if (supplierUuid.present) {
      map['supplier_uuid'] = Variable<String>(supplierUuid.value);
    }
    if (wareHouseUuid.present) {
      map['ware_house_uuid'] = Variable<String>(wareHouseUuid.value);
    }
    if (wareHouseType.present) {
      map['ware_house_type'] = Variable<int>(wareHouseType.value);
    }
    if (qty.present) {
      map['qty'] = Variable<double>(qty.value);
    }
    if (price.present) {
      map['price'] = Variable<int>(price.value);
    }
    if (warehouseCostFinal.present) {
      map['warehouse_cost_final'] = Variable<bool>(warehouseCostFinal.value);
    }
    if (wareNameSnapshot.present) {
      map['ware_name_snapshot'] = Variable<String>(wareNameSnapshot.value);
    }
    if (wareUnitSnapshot.present) {
      map['ware_unit_snapshot'] = Variable<String>(wareUnitSnapshot.value);
    }
    if (wareUnitWeightSnapshot.present) {
      map['ware_unit_weight_snapshot'] = Variable<double>(
        wareUnitWeightSnapshot.value,
      );
    }
    if (wareNumberPerPackSnapshot.present) {
      map['ware_number_per_pack_snapshot'] = Variable<int>(
        wareNumberPerPackSnapshot.value,
      );
    }
    if (wareNumberPerMeterSnapshot.present) {
      map['ware_number_per_meter_snapshot'] = Variable<double>(
        wareNumberPerMeterSnapshot.value,
      );
    }
    if (wareLengthSnapshot.present) {
      map['ware_length_snapshot'] = Variable<double>(wareLengthSnapshot.value);
    }
    if (wareWidthSnapshot.present) {
      map['ware_width_snapshot'] = Variable<double>(wareWidthSnapshot.value);
    }
    if (wareThicknessSnapshot.present) {
      map['ware_thickness_snapshot'] = Variable<double>(
        wareThicknessSnapshot.value,
      );
    }
    if (weight.present) {
      map['weight'] = Variable<double>(weight.value);
    }
    if (costs.present) {
      map['costs'] = Variable<int>(costs.value);
    }
    if (fromLending.present) {
      map['from_lending'] = Variable<bool>(fromLending.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SubmitDetailCompanion(')
          ..write('uuid: $uuid, ')
          ..write('invoiceDetailUuid: $invoiceDetailUuid, ')
          ..write('submitUuid: $submitUuid, ')
          ..write('wareUuid: $wareUuid, ')
          ..write('colorUuid: $colorUuid, ')
          ..write('supplierUuid: $supplierUuid, ')
          ..write('wareHouseUuid: $wareHouseUuid, ')
          ..write('wareHouseType: $wareHouseType, ')
          ..write('qty: $qty, ')
          ..write('price: $price, ')
          ..write('warehouseCostFinal: $warehouseCostFinal, ')
          ..write('wareNameSnapshot: $wareNameSnapshot, ')
          ..write('wareUnitSnapshot: $wareUnitSnapshot, ')
          ..write('wareUnitWeightSnapshot: $wareUnitWeightSnapshot, ')
          ..write('wareNumberPerPackSnapshot: $wareNumberPerPackSnapshot, ')
          ..write('wareNumberPerMeterSnapshot: $wareNumberPerMeterSnapshot, ')
          ..write('wareLengthSnapshot: $wareLengthSnapshot, ')
          ..write('wareWidthSnapshot: $wareWidthSnapshot, ')
          ..write('wareThicknessSnapshot: $wareThicknessSnapshot, ')
          ..write('weight: $weight, ')
          ..write('costs: $costs, ')
          ..write('fromLending: $fromLending, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SubmitTable extends Submit with TableInfo<$SubmitTable, SubmitData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SubmitTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 36,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _driverUuidMeta = const VerificationMeta(
    'driverUuid',
  );
  @override
  late final GeneratedColumn<String> driverUuid = GeneratedColumn<String>(
    'driver_uuid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'REFERENCES person(uuid) ON DELETE CASCADE',
  );
  static const VerificationMeta _driverPhoneMeta = const VerificationMeta(
    'driverPhone',
  );
  @override
  late final GeneratedColumn<String> driverPhone = GeneratedColumn<String>(
    'driver_phone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _invoiceUuidMeta = const VerificationMeta(
    'invoiceUuid',
  );
  @override
  late final GeneratedColumn<String> invoiceUuid = GeneratedColumn<String>(
    'invoice_uuid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'REFERENCES invoice(uuid) ON DELETE CASCADE',
  );
  static const VerificationMeta _addressUuidMeta = const VerificationMeta(
    'addressUuid',
  );
  @override
  late final GeneratedColumn<String> addressUuid = GeneratedColumn<String>(
    'address_uuid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'REFERENCES address(uuid) ON DELETE CASCADE',
  );
  static const VerificationMeta _weightMeta = const VerificationMeta('weight');
  @override
  late final GeneratedColumn<double> weight = GeneratedColumn<double>(
    'weight',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: Constant(0),
  );
  static const VerificationMeta _descMeta = const VerificationMeta('desc');
  @override
  late final GeneratedColumn<String> desc = GeneratedColumn<String>(
    'desc',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 225),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isByCustomerMeta = const VerificationMeta(
    'isByCustomer',
  );
  @override
  late final GeneratedColumn<bool> isByCustomer = GeneratedColumn<bool>(
    'is_by_customer',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_by_customer" IN (0, 1))',
    ),
    defaultValue: Constant(false),
  );
  static const VerificationMeta _isTempMeta = const VerificationMeta('isTemp');
  @override
  late final GeneratedColumn<bool> isTemp = GeneratedColumn<bool>(
    'is_temp',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_temp" IN (0, 1))',
    ),
    defaultValue: Constant(false),
  );
  static const VerificationMeta _fareMeta = const VerificationMeta('fare');
  @override
  late final GeneratedColumn<int> fare = GeneratedColumn<int>(
    'fare',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(SyncStatus.pending),
  );
  @override
  List<GeneratedColumn> get $columns => [
    uuid,
    date,
    driverUuid,
    driverPhone,
    invoiceUuid,
    addressUuid,
    weight,
    desc,
    isByCustomer,
    isTemp,
    fare,
    createdAt,
    updatedAt,
    syncStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'submit';
  @override
  VerificationContext validateIntegrity(
    Insertable<SubmitData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    } else if (isInserting) {
      context.missing(_uuidMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('driver_uuid')) {
      context.handle(
        _driverUuidMeta,
        driverUuid.isAcceptableOrUnknown(data['driver_uuid']!, _driverUuidMeta),
      );
    }
    if (data.containsKey('driver_phone')) {
      context.handle(
        _driverPhoneMeta,
        driverPhone.isAcceptableOrUnknown(
          data['driver_phone']!,
          _driverPhoneMeta,
        ),
      );
    }
    if (data.containsKey('invoice_uuid')) {
      context.handle(
        _invoiceUuidMeta,
        invoiceUuid.isAcceptableOrUnknown(
          data['invoice_uuid']!,
          _invoiceUuidMeta,
        ),
      );
    }
    if (data.containsKey('address_uuid')) {
      context.handle(
        _addressUuidMeta,
        addressUuid.isAcceptableOrUnknown(
          data['address_uuid']!,
          _addressUuidMeta,
        ),
      );
    }
    if (data.containsKey('weight')) {
      context.handle(
        _weightMeta,
        weight.isAcceptableOrUnknown(data['weight']!, _weightMeta),
      );
    }
    if (data.containsKey('desc')) {
      context.handle(
        _descMeta,
        desc.isAcceptableOrUnknown(data['desc']!, _descMeta),
      );
    }
    if (data.containsKey('is_by_customer')) {
      context.handle(
        _isByCustomerMeta,
        isByCustomer.isAcceptableOrUnknown(
          data['is_by_customer']!,
          _isByCustomerMeta,
        ),
      );
    }
    if (data.containsKey('is_temp')) {
      context.handle(
        _isTempMeta,
        isTemp.isAcceptableOrUnknown(data['is_temp']!, _isTempMeta),
      );
    }
    if (data.containsKey('fare')) {
      context.handle(
        _fareMeta,
        fare.isAcceptableOrUnknown(data['fare']!, _fareMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {uuid};
  @override
  SubmitData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SubmitData(
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      driverUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}driver_uuid'],
      ),
      driverPhone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}driver_phone'],
      ),
      invoiceUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}invoice_uuid'],
      ),
      addressUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}address_uuid'],
      ),
      weight: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight'],
      )!,
      desc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}desc'],
      ),
      isByCustomer: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_by_customer'],
      )!,
      isTemp: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_temp'],
      )!,
      fare: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fare'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
    );
  }

  @override
  $SubmitTable createAlias(String alias) {
    return $SubmitTable(attachedDatabase, alias);
  }
}

class SubmitData extends DataClass implements Insertable<SubmitData> {
  final String uuid;
  final DateTime date;
  final String? driverUuid;
  final String? driverPhone;
  final String? invoiceUuid;
  final String? addressUuid;
  final double weight;
  final String? desc;
  final bool isByCustomer;
  final bool isTemp;
  final int fare;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String syncStatus;
  const SubmitData({
    required this.uuid,
    required this.date,
    this.driverUuid,
    this.driverPhone,
    this.invoiceUuid,
    this.addressUuid,
    required this.weight,
    this.desc,
    required this.isByCustomer,
    required this.isTemp,
    required this.fare,
    this.createdAt,
    this.updatedAt,
    required this.syncStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uuid'] = Variable<String>(uuid);
    map['date'] = Variable<DateTime>(date);
    if (!nullToAbsent || driverUuid != null) {
      map['driver_uuid'] = Variable<String>(driverUuid);
    }
    if (!nullToAbsent || driverPhone != null) {
      map['driver_phone'] = Variable<String>(driverPhone);
    }
    if (!nullToAbsent || invoiceUuid != null) {
      map['invoice_uuid'] = Variable<String>(invoiceUuid);
    }
    if (!nullToAbsent || addressUuid != null) {
      map['address_uuid'] = Variable<String>(addressUuid);
    }
    map['weight'] = Variable<double>(weight);
    if (!nullToAbsent || desc != null) {
      map['desc'] = Variable<String>(desc);
    }
    map['is_by_customer'] = Variable<bool>(isByCustomer);
    map['is_temp'] = Variable<bool>(isTemp);
    map['fare'] = Variable<int>(fare);
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<DateTime>(createdAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  SubmitCompanion toCompanion(bool nullToAbsent) {
    return SubmitCompanion(
      uuid: Value(uuid),
      date: Value(date),
      driverUuid: driverUuid == null && nullToAbsent
          ? const Value.absent()
          : Value(driverUuid),
      driverPhone: driverPhone == null && nullToAbsent
          ? const Value.absent()
          : Value(driverPhone),
      invoiceUuid: invoiceUuid == null && nullToAbsent
          ? const Value.absent()
          : Value(invoiceUuid),
      addressUuid: addressUuid == null && nullToAbsent
          ? const Value.absent()
          : Value(addressUuid),
      weight: Value(weight),
      desc: desc == null && nullToAbsent ? const Value.absent() : Value(desc),
      isByCustomer: Value(isByCustomer),
      isTemp: Value(isTemp),
      fare: Value(fare),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory SubmitData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SubmitData(
      uuid: serializer.fromJson<String>(json['uuid']),
      date: serializer.fromJson<DateTime>(json['date']),
      driverUuid: serializer.fromJson<String?>(json['driverUuid']),
      driverPhone: serializer.fromJson<String?>(json['driverPhone']),
      invoiceUuid: serializer.fromJson<String?>(json['invoiceUuid']),
      addressUuid: serializer.fromJson<String?>(json['addressUuid']),
      weight: serializer.fromJson<double>(json['weight']),
      desc: serializer.fromJson<String?>(json['desc']),
      isByCustomer: serializer.fromJson<bool>(json['isByCustomer']),
      isTemp: serializer.fromJson<bool>(json['isTemp']),
      fare: serializer.fromJson<int>(json['fare']),
      createdAt: serializer.fromJson<DateTime?>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uuid': serializer.toJson<String>(uuid),
      'date': serializer.toJson<DateTime>(date),
      'driverUuid': serializer.toJson<String?>(driverUuid),
      'driverPhone': serializer.toJson<String?>(driverPhone),
      'invoiceUuid': serializer.toJson<String?>(invoiceUuid),
      'addressUuid': serializer.toJson<String?>(addressUuid),
      'weight': serializer.toJson<double>(weight),
      'desc': serializer.toJson<String?>(desc),
      'isByCustomer': serializer.toJson<bool>(isByCustomer),
      'isTemp': serializer.toJson<bool>(isTemp),
      'fare': serializer.toJson<int>(fare),
      'createdAt': serializer.toJson<DateTime?>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  SubmitData copyWith({
    String? uuid,
    DateTime? date,
    Value<String?> driverUuid = const Value.absent(),
    Value<String?> driverPhone = const Value.absent(),
    Value<String?> invoiceUuid = const Value.absent(),
    Value<String?> addressUuid = const Value.absent(),
    double? weight,
    Value<String?> desc = const Value.absent(),
    bool? isByCustomer,
    bool? isTemp,
    int? fare,
    Value<DateTime?> createdAt = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
    String? syncStatus,
  }) => SubmitData(
    uuid: uuid ?? this.uuid,
    date: date ?? this.date,
    driverUuid: driverUuid.present ? driverUuid.value : this.driverUuid,
    driverPhone: driverPhone.present ? driverPhone.value : this.driverPhone,
    invoiceUuid: invoiceUuid.present ? invoiceUuid.value : this.invoiceUuid,
    addressUuid: addressUuid.present ? addressUuid.value : this.addressUuid,
    weight: weight ?? this.weight,
    desc: desc.present ? desc.value : this.desc,
    isByCustomer: isByCustomer ?? this.isByCustomer,
    isTemp: isTemp ?? this.isTemp,
    fare: fare ?? this.fare,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    syncStatus: syncStatus ?? this.syncStatus,
  );
  SubmitData copyWithCompanion(SubmitCompanion data) {
    return SubmitData(
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      date: data.date.present ? data.date.value : this.date,
      driverUuid: data.driverUuid.present
          ? data.driverUuid.value
          : this.driverUuid,
      driverPhone: data.driverPhone.present
          ? data.driverPhone.value
          : this.driverPhone,
      invoiceUuid: data.invoiceUuid.present
          ? data.invoiceUuid.value
          : this.invoiceUuid,
      addressUuid: data.addressUuid.present
          ? data.addressUuid.value
          : this.addressUuid,
      weight: data.weight.present ? data.weight.value : this.weight,
      desc: data.desc.present ? data.desc.value : this.desc,
      isByCustomer: data.isByCustomer.present
          ? data.isByCustomer.value
          : this.isByCustomer,
      isTemp: data.isTemp.present ? data.isTemp.value : this.isTemp,
      fare: data.fare.present ? data.fare.value : this.fare,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SubmitData(')
          ..write('uuid: $uuid, ')
          ..write('date: $date, ')
          ..write('driverUuid: $driverUuid, ')
          ..write('driverPhone: $driverPhone, ')
          ..write('invoiceUuid: $invoiceUuid, ')
          ..write('addressUuid: $addressUuid, ')
          ..write('weight: $weight, ')
          ..write('desc: $desc, ')
          ..write('isByCustomer: $isByCustomer, ')
          ..write('isTemp: $isTemp, ')
          ..write('fare: $fare, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    uuid,
    date,
    driverUuid,
    driverPhone,
    invoiceUuid,
    addressUuid,
    weight,
    desc,
    isByCustomer,
    isTemp,
    fare,
    createdAt,
    updatedAt,
    syncStatus,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SubmitData &&
          other.uuid == this.uuid &&
          other.date == this.date &&
          other.driverUuid == this.driverUuid &&
          other.driverPhone == this.driverPhone &&
          other.invoiceUuid == this.invoiceUuid &&
          other.addressUuid == this.addressUuid &&
          other.weight == this.weight &&
          other.desc == this.desc &&
          other.isByCustomer == this.isByCustomer &&
          other.isTemp == this.isTemp &&
          other.fare == this.fare &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.syncStatus == this.syncStatus);
}

class SubmitCompanion extends UpdateCompanion<SubmitData> {
  final Value<String> uuid;
  final Value<DateTime> date;
  final Value<String?> driverUuid;
  final Value<String?> driverPhone;
  final Value<String?> invoiceUuid;
  final Value<String?> addressUuid;
  final Value<double> weight;
  final Value<String?> desc;
  final Value<bool> isByCustomer;
  final Value<bool> isTemp;
  final Value<int> fare;
  final Value<DateTime?> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const SubmitCompanion({
    this.uuid = const Value.absent(),
    this.date = const Value.absent(),
    this.driverUuid = const Value.absent(),
    this.driverPhone = const Value.absent(),
    this.invoiceUuid = const Value.absent(),
    this.addressUuid = const Value.absent(),
    this.weight = const Value.absent(),
    this.desc = const Value.absent(),
    this.isByCustomer = const Value.absent(),
    this.isTemp = const Value.absent(),
    this.fare = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SubmitCompanion.insert({
    required String uuid,
    required DateTime date,
    this.driverUuid = const Value.absent(),
    this.driverPhone = const Value.absent(),
    this.invoiceUuid = const Value.absent(),
    this.addressUuid = const Value.absent(),
    this.weight = const Value.absent(),
    this.desc = const Value.absent(),
    this.isByCustomer = const Value.absent(),
    this.isTemp = const Value.absent(),
    this.fare = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : uuid = Value(uuid),
       date = Value(date);
  static Insertable<SubmitData> custom({
    Expression<String>? uuid,
    Expression<DateTime>? date,
    Expression<String>? driverUuid,
    Expression<String>? driverPhone,
    Expression<String>? invoiceUuid,
    Expression<String>? addressUuid,
    Expression<double>? weight,
    Expression<String>? desc,
    Expression<bool>? isByCustomer,
    Expression<bool>? isTemp,
    Expression<int>? fare,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (uuid != null) 'uuid': uuid,
      if (date != null) 'date': date,
      if (driverUuid != null) 'driver_uuid': driverUuid,
      if (driverPhone != null) 'driver_phone': driverPhone,
      if (invoiceUuid != null) 'invoice_uuid': invoiceUuid,
      if (addressUuid != null) 'address_uuid': addressUuid,
      if (weight != null) 'weight': weight,
      if (desc != null) 'desc': desc,
      if (isByCustomer != null) 'is_by_customer': isByCustomer,
      if (isTemp != null) 'is_temp': isTemp,
      if (fare != null) 'fare': fare,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SubmitCompanion copyWith({
    Value<String>? uuid,
    Value<DateTime>? date,
    Value<String?>? driverUuid,
    Value<String?>? driverPhone,
    Value<String?>? invoiceUuid,
    Value<String?>? addressUuid,
    Value<double>? weight,
    Value<String?>? desc,
    Value<bool>? isByCustomer,
    Value<bool>? isTemp,
    Value<int>? fare,
    Value<DateTime?>? createdAt,
    Value<DateTime?>? updatedAt,
    Value<String>? syncStatus,
    Value<int>? rowid,
  }) {
    return SubmitCompanion(
      uuid: uuid ?? this.uuid,
      date: date ?? this.date,
      driverUuid: driverUuid ?? this.driverUuid,
      driverPhone: driverPhone ?? this.driverPhone,
      invoiceUuid: invoiceUuid ?? this.invoiceUuid,
      addressUuid: addressUuid ?? this.addressUuid,
      weight: weight ?? this.weight,
      desc: desc ?? this.desc,
      isByCustomer: isByCustomer ?? this.isByCustomer,
      isTemp: isTemp ?? this.isTemp,
      fare: fare ?? this.fare,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (driverUuid.present) {
      map['driver_uuid'] = Variable<String>(driverUuid.value);
    }
    if (driverPhone.present) {
      map['driver_phone'] = Variable<String>(driverPhone.value);
    }
    if (invoiceUuid.present) {
      map['invoice_uuid'] = Variable<String>(invoiceUuid.value);
    }
    if (addressUuid.present) {
      map['address_uuid'] = Variable<String>(addressUuid.value);
    }
    if (weight.present) {
      map['weight'] = Variable<double>(weight.value);
    }
    if (desc.present) {
      map['desc'] = Variable<String>(desc.value);
    }
    if (isByCustomer.present) {
      map['is_by_customer'] = Variable<bool>(isByCustomer.value);
    }
    if (isTemp.present) {
      map['is_temp'] = Variable<bool>(isTemp.value);
    }
    if (fare.present) {
      map['fare'] = Variable<int>(fare.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SubmitCompanion(')
          ..write('uuid: $uuid, ')
          ..write('date: $date, ')
          ..write('driverUuid: $driverUuid, ')
          ..write('driverPhone: $driverPhone, ')
          ..write('invoiceUuid: $invoiceUuid, ')
          ..write('addressUuid: $addressUuid, ')
          ..write('weight: $weight, ')
          ..write('desc: $desc, ')
          ..write('isByCustomer: $isByCustomer, ')
          ..write('isTemp: $isTemp, ')
          ..write('fare: $fare, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class WareHouseStockData extends DataClass {
  final String? wareHouseUuid;
  final String wareUuid;
  final String? colorUuid;
  final double? qty;
  const WareHouseStockData({
    this.wareHouseUuid,
    required this.wareUuid,
    this.colorUuid,
    this.qty,
  });
  factory WareHouseStockData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WareHouseStockData(
      wareHouseUuid: serializer.fromJson<String?>(json['ware_house_uuid']),
      wareUuid: serializer.fromJson<String>(json['ware_uuid']),
      colorUuid: serializer.fromJson<String?>(json['color_uuid']),
      qty: serializer.fromJson<double?>(json['qty']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'ware_house_uuid': serializer.toJson<String?>(wareHouseUuid),
      'ware_uuid': serializer.toJson<String>(wareUuid),
      'color_uuid': serializer.toJson<String?>(colorUuid),
      'qty': serializer.toJson<double?>(qty),
    };
  }

  WareHouseStockData copyWith({
    Value<String?> wareHouseUuid = const Value.absent(),
    String? wareUuid,
    Value<String?> colorUuid = const Value.absent(),
    Value<double?> qty = const Value.absent(),
  }) => WareHouseStockData(
    wareHouseUuid: wareHouseUuid.present
        ? wareHouseUuid.value
        : this.wareHouseUuid,
    wareUuid: wareUuid ?? this.wareUuid,
    colorUuid: colorUuid.present ? colorUuid.value : this.colorUuid,
    qty: qty.present ? qty.value : this.qty,
  );
  @override
  String toString() {
    return (StringBuffer('WareHouseStockData(')
          ..write('wareHouseUuid: $wareHouseUuid, ')
          ..write('wareUuid: $wareUuid, ')
          ..write('colorUuid: $colorUuid, ')
          ..write('qty: $qty')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(wareHouseUuid, wareUuid, colorUuid, qty);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WareHouseStockData &&
          other.wareHouseUuid == this.wareHouseUuid &&
          other.wareUuid == this.wareUuid &&
          other.colorUuid == this.colorUuid &&
          other.qty == this.qty);
}

class WareHouseStock extends ViewInfo<WareHouseStock, WareHouseStockData>
    implements HasResultSet {
  final String? _alias;
  @override
  final _$AppDatabase attachedDatabase;
  WareHouseStock(this.attachedDatabase, [this._alias]);
  @override
  List<GeneratedColumn> get $columns => [
    wareHouseUuid,
    wareUuid,
    colorUuid,
    qty,
  ];
  @override
  String get aliasedName => _alias ?? entityName;
  @override
  String get entityName => 'ware_house_stock';
  @override
  Map<SqlDialect, String> get createViewStatements => {
    SqlDialect.sqlite: 'CREATE VIEW ware_house_stock AS SELECT sd.ware_house_uuid, sd.ware_uuid, sd.color_uuid, SUM(sd.qty * sd.ware_house_type) AS qty FROM submit_detail AS sd LEFT JOIN submit AS s ON s.uuid = sd.submit_uuid WHERE sd.ware_house_uuid IS NOT NULL AND sd.sync_status != \'deleted\' AND(sd.submit_uuid IS NULL OR s.is_temp = 0)GROUP BY sd.ware_house_uuid, sd.ware_uuid, sd.color_uuid',
  };
  @override
  WareHouseStock get asDslTable => this;
  @override
  WareHouseStockData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WareHouseStockData(
      wareHouseUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ware_house_uuid'],
      ),
      wareUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ware_uuid'],
      )!,
      colorUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color_uuid'],
      ),
      qty: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}qty'],
      ),
    );
  }

  late final GeneratedColumn<String> wareHouseUuid = GeneratedColumn<String>(
    'ware_house_uuid',
    aliasedName,
    true,
    type: DriftSqlType.string,
  );
  late final GeneratedColumn<String> wareUuid = GeneratedColumn<String>(
    'ware_uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
  );
  late final GeneratedColumn<String> colorUuid = GeneratedColumn<String>(
    'color_uuid',
    aliasedName,
    true,
    type: DriftSqlType.string,
  );
  late final GeneratedColumn<double> qty = GeneratedColumn<double>(
    'qty',
    aliasedName,
    true,
    type: DriftSqlType.double,
  );
  @override
  WareHouseStock createAlias(String alias) {
    return WareHouseStock(attachedDatabase, alias);
  }

  @override
  Query? get query => null;
  @override
  Set<String> get readTables => const {'submit_detail', 'submit'};
}

class $AppLogTable extends AppLog with TableInfo<$AppLogTable, AppLogData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppLogTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 36,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tableMeta = const VerificationMeta('table');
  @override
  late final GeneratedColumn<String> table = GeneratedColumn<String>(
    'table',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _logMeta = const VerificationMeta('log');
  @override
  late final GeneratedColumn<String> log = GeneratedColumn<String>(
    'log',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _logAtMeta = const VerificationMeta('logAt');
  @override
  late final GeneratedColumn<DateTime> logAt = GeneratedColumn<DateTime>(
    'log_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [uuid, table, kind, log, logAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_log';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppLogData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    } else if (isInserting) {
      context.missing(_uuidMeta);
    }
    if (data.containsKey('table')) {
      context.handle(
        _tableMeta,
        table.isAcceptableOrUnknown(data['table']!, _tableMeta),
      );
    } else if (isInserting) {
      context.missing(_tableMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('log')) {
      context.handle(
        _logMeta,
        log.isAcceptableOrUnknown(data['log']!, _logMeta),
      );
    } else if (isInserting) {
      context.missing(_logMeta);
    }
    if (data.containsKey('log_at')) {
      context.handle(
        _logAtMeta,
        logAt.isAcceptableOrUnknown(data['log_at']!, _logAtMeta),
      );
    } else if (isInserting) {
      context.missing(_logAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {uuid};
  @override
  AppLogData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppLogData(
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      table: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}table'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      log: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}log'],
      )!,
      logAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}log_at'],
      )!,
    );
  }

  @override
  $AppLogTable createAlias(String alias) {
    return $AppLogTable(attachedDatabase, alias);
  }
}

class AppLogData extends DataClass implements Insertable<AppLogData> {
  final String uuid;
  final String table;
  final String kind;
  final String log;
  final DateTime logAt;
  const AppLogData({
    required this.uuid,
    required this.table,
    required this.kind,
    required this.log,
    required this.logAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uuid'] = Variable<String>(uuid);
    map['table'] = Variable<String>(table);
    map['kind'] = Variable<String>(kind);
    map['log'] = Variable<String>(log);
    map['log_at'] = Variable<DateTime>(logAt);
    return map;
  }

  AppLogCompanion toCompanion(bool nullToAbsent) {
    return AppLogCompanion(
      uuid: Value(uuid),
      table: Value(table),
      kind: Value(kind),
      log: Value(log),
      logAt: Value(logAt),
    );
  }

  factory AppLogData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppLogData(
      uuid: serializer.fromJson<String>(json['uuid']),
      table: serializer.fromJson<String>(json['table']),
      kind: serializer.fromJson<String>(json['kind']),
      log: serializer.fromJson<String>(json['log']),
      logAt: serializer.fromJson<DateTime>(json['logAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uuid': serializer.toJson<String>(uuid),
      'table': serializer.toJson<String>(table),
      'kind': serializer.toJson<String>(kind),
      'log': serializer.toJson<String>(log),
      'logAt': serializer.toJson<DateTime>(logAt),
    };
  }

  AppLogData copyWith({
    String? uuid,
    String? table,
    String? kind,
    String? log,
    DateTime? logAt,
  }) => AppLogData(
    uuid: uuid ?? this.uuid,
    table: table ?? this.table,
    kind: kind ?? this.kind,
    log: log ?? this.log,
    logAt: logAt ?? this.logAt,
  );
  AppLogData copyWithCompanion(AppLogCompanion data) {
    return AppLogData(
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      table: data.table.present ? data.table.value : this.table,
      kind: data.kind.present ? data.kind.value : this.kind,
      log: data.log.present ? data.log.value : this.log,
      logAt: data.logAt.present ? data.logAt.value : this.logAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppLogData(')
          ..write('uuid: $uuid, ')
          ..write('table: $table, ')
          ..write('kind: $kind, ')
          ..write('log: $log, ')
          ..write('logAt: $logAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(uuid, table, kind, log, logAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppLogData &&
          other.uuid == this.uuid &&
          other.table == this.table &&
          other.kind == this.kind &&
          other.log == this.log &&
          other.logAt == this.logAt);
}

class AppLogCompanion extends UpdateCompanion<AppLogData> {
  final Value<String> uuid;
  final Value<String> table;
  final Value<String> kind;
  final Value<String> log;
  final Value<DateTime> logAt;
  final Value<int> rowid;
  const AppLogCompanion({
    this.uuid = const Value.absent(),
    this.table = const Value.absent(),
    this.kind = const Value.absent(),
    this.log = const Value.absent(),
    this.logAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppLogCompanion.insert({
    required String uuid,
    required String table,
    required String kind,
    required String log,
    required DateTime logAt,
    this.rowid = const Value.absent(),
  }) : uuid = Value(uuid),
       table = Value(table),
       kind = Value(kind),
       log = Value(log),
       logAt = Value(logAt);
  static Insertable<AppLogData> custom({
    Expression<String>? uuid,
    Expression<String>? table,
    Expression<String>? kind,
    Expression<String>? log,
    Expression<DateTime>? logAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (uuid != null) 'uuid': uuid,
      if (table != null) 'table': table,
      if (kind != null) 'kind': kind,
      if (log != null) 'log': log,
      if (logAt != null) 'log_at': logAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppLogCompanion copyWith({
    Value<String>? uuid,
    Value<String>? table,
    Value<String>? kind,
    Value<String>? log,
    Value<DateTime>? logAt,
    Value<int>? rowid,
  }) {
    return AppLogCompanion(
      uuid: uuid ?? this.uuid,
      table: table ?? this.table,
      kind: kind ?? this.kind,
      log: log ?? this.log,
      logAt: logAt ?? this.logAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (table.present) {
      map['table'] = Variable<String>(table.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (log.present) {
      map['log'] = Variable<String>(log.value);
    }
    if (logAt.present) {
      map['log_at'] = Variable<DateTime>(logAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppLogCompanion(')
          ..write('uuid: $uuid, ')
          ..write('table: $table, ')
          ..write('kind: $kind, ')
          ..write('log: $log, ')
          ..write('logAt: $logAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FetchTable extends Fetch with TableInfo<$FetchTable, FetchData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FetchTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 36,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tableMeta = const VerificationMeta('table');
  @override
  late final GeneratedColumn<String> table = GeneratedColumn<String>(
    'table',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _countMeta = const VerificationMeta('count');
  @override
  late final GeneratedColumn<int> count = GeneratedColumn<int>(
    'count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fetchedAtMeta = const VerificationMeta(
    'fetchedAt',
  );
  @override
  late final GeneratedColumn<DateTime> fetchedAt = GeneratedColumn<DateTime>(
    'fetched_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [uuid, table, count, fetchedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'fetch';
  @override
  VerificationContext validateIntegrity(
    Insertable<FetchData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    } else if (isInserting) {
      context.missing(_uuidMeta);
    }
    if (data.containsKey('table')) {
      context.handle(
        _tableMeta,
        table.isAcceptableOrUnknown(data['table']!, _tableMeta),
      );
    } else if (isInserting) {
      context.missing(_tableMeta);
    }
    if (data.containsKey('count')) {
      context.handle(
        _countMeta,
        count.isAcceptableOrUnknown(data['count']!, _countMeta),
      );
    } else if (isInserting) {
      context.missing(_countMeta);
    }
    if (data.containsKey('fetched_at')) {
      context.handle(
        _fetchedAtMeta,
        fetchedAt.isAcceptableOrUnknown(data['fetched_at']!, _fetchedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_fetchedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {uuid};
  @override
  FetchData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FetchData(
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      table: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}table'],
      )!,
      count: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}count'],
      )!,
      fetchedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fetched_at'],
      )!,
    );
  }

  @override
  $FetchTable createAlias(String alias) {
    return $FetchTable(attachedDatabase, alias);
  }
}

class FetchData extends DataClass implements Insertable<FetchData> {
  final String uuid;
  final String table;
  final int count;
  final DateTime fetchedAt;
  const FetchData({
    required this.uuid,
    required this.table,
    required this.count,
    required this.fetchedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uuid'] = Variable<String>(uuid);
    map['table'] = Variable<String>(table);
    map['count'] = Variable<int>(count);
    map['fetched_at'] = Variable<DateTime>(fetchedAt);
    return map;
  }

  FetchCompanion toCompanion(bool nullToAbsent) {
    return FetchCompanion(
      uuid: Value(uuid),
      table: Value(table),
      count: Value(count),
      fetchedAt: Value(fetchedAt),
    );
  }

  factory FetchData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FetchData(
      uuid: serializer.fromJson<String>(json['uuid']),
      table: serializer.fromJson<String>(json['table']),
      count: serializer.fromJson<int>(json['count']),
      fetchedAt: serializer.fromJson<DateTime>(json['fetchedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uuid': serializer.toJson<String>(uuid),
      'table': serializer.toJson<String>(table),
      'count': serializer.toJson<int>(count),
      'fetchedAt': serializer.toJson<DateTime>(fetchedAt),
    };
  }

  FetchData copyWith({
    String? uuid,
    String? table,
    int? count,
    DateTime? fetchedAt,
  }) => FetchData(
    uuid: uuid ?? this.uuid,
    table: table ?? this.table,
    count: count ?? this.count,
    fetchedAt: fetchedAt ?? this.fetchedAt,
  );
  FetchData copyWithCompanion(FetchCompanion data) {
    return FetchData(
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      table: data.table.present ? data.table.value : this.table,
      count: data.count.present ? data.count.value : this.count,
      fetchedAt: data.fetchedAt.present ? data.fetchedAt.value : this.fetchedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FetchData(')
          ..write('uuid: $uuid, ')
          ..write('table: $table, ')
          ..write('count: $count, ')
          ..write('fetchedAt: $fetchedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(uuid, table, count, fetchedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FetchData &&
          other.uuid == this.uuid &&
          other.table == this.table &&
          other.count == this.count &&
          other.fetchedAt == this.fetchedAt);
}

class FetchCompanion extends UpdateCompanion<FetchData> {
  final Value<String> uuid;
  final Value<String> table;
  final Value<int> count;
  final Value<DateTime> fetchedAt;
  final Value<int> rowid;
  const FetchCompanion({
    this.uuid = const Value.absent(),
    this.table = const Value.absent(),
    this.count = const Value.absent(),
    this.fetchedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FetchCompanion.insert({
    required String uuid,
    required String table,
    required int count,
    required DateTime fetchedAt,
    this.rowid = const Value.absent(),
  }) : uuid = Value(uuid),
       table = Value(table),
       count = Value(count),
       fetchedAt = Value(fetchedAt);
  static Insertable<FetchData> custom({
    Expression<String>? uuid,
    Expression<String>? table,
    Expression<int>? count,
    Expression<DateTime>? fetchedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (uuid != null) 'uuid': uuid,
      if (table != null) 'table': table,
      if (count != null) 'count': count,
      if (fetchedAt != null) 'fetched_at': fetchedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FetchCompanion copyWith({
    Value<String>? uuid,
    Value<String>? table,
    Value<int>? count,
    Value<DateTime>? fetchedAt,
    Value<int>? rowid,
  }) {
    return FetchCompanion(
      uuid: uuid ?? this.uuid,
      table: table ?? this.table,
      count: count ?? this.count,
      fetchedAt: fetchedAt ?? this.fetchedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (table.present) {
      map['table'] = Variable<String>(table.value);
    }
    if (count.present) {
      map['count'] = Variable<int>(count.value);
    }
    if (fetchedAt.present) {
      map['fetched_at'] = Variable<DateTime>(fetchedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FetchCompanion(')
          ..write('uuid: $uuid, ')
          ..write('table: $table, ')
          ..write('count: $count, ')
          ..write('fetchedAt: $fetchedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PersonTable extends Person with TableInfo<$PersonTable, PersonData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PersonTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 36,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _marketerUuidMeta = const VerificationMeta(
    'marketerUuid',
  );
  @override
  late final GeneratedColumn<String> marketerUuid = GeneratedColumn<String>(
    'marketer_uuid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _marketerDocumentModeMeta =
      const VerificationMeta('marketerDocumentMode');
  @override
  late final GeneratedColumn<String> marketerDocumentMode =
      GeneratedColumn<String>(
        'marketer_document_mode',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _marketerSmsCopyPhoneMeta =
      const VerificationMeta('marketerSmsCopyPhone');
  @override
  late final GeneratedColumn<String> marketerSmsCopyPhone =
      GeneratedColumn<String>(
        'marketer_sms_copy_phone',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _introducedByMeta = const VerificationMeta(
    'introducedBy',
  );
  @override
  late final GeneratedColumn<String> introducedBy = GeneratedColumn<String>(
    'introduced_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _phone1Meta = const VerificationMeta('phone1');
  @override
  late final GeneratedColumn<String> phone1 = GeneratedColumn<String>(
    'phone1',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _phone2Meta = const VerificationMeta('phone2');
  @override
  late final GeneratedColumn<String> phone2 = GeneratedColumn<String>(
    'phone2',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _phone3Meta = const VerificationMeta('phone3');
  @override
  late final GeneratedColumn<String> phone3 = GeneratedColumn<String>(
    'phone3',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isSelectedMeta = const VerificationMeta(
    'isSelected',
  );
  @override
  late final GeneratedColumn<bool> isSelected = GeneratedColumn<bool>(
    'is_selected',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_selected" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _descMeta = const VerificationMeta('desc');
  @override
  late final GeneratedColumn<String> desc = GeneratedColumn<String>(
    'desc',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _addressMeta = const VerificationMeta(
    'address',
  );
  @override
  late final GeneratedColumn<String> address = GeneratedColumn<String>(
    'address',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _organizationMeta = const VerificationMeta(
    'organization',
  );
  @override
  late final GeneratedColumn<int> organization = GeneratedColumn<int>(
    'organization',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<int> kind = GeneratedColumn<int>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _carMeta = const VerificationMeta('car');
  @override
  late final GeneratedColumn<String> car = GeneratedColumn<String>(
    'car',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _plateMeta = const VerificationMeta('plate');
  @override
  late final GeneratedColumn<String> plate = GeneratedColumn<String>(
    'plate',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdByMeta = const VerificationMeta(
    'createdBy',
  );
  @override
  late final GeneratedColumn<int> createdBy = GeneratedColumn<int>(
    'created_by',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta(
    'updatedBy',
  );
  @override
  late final GeneratedColumn<int> updatedBy = GeneratedColumn<int>(
    'updated_by',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _monthlySalaryMeta = const VerificationMeta(
    'monthlySalary',
  );
  @override
  late final GeneratedColumn<int> monthlySalary = GeneratedColumn<int>(
    'monthly_salary',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _dailySalaryMeta = const VerificationMeta(
    'dailySalary',
  );
  @override
  late final GeneratedColumn<int> dailySalary = GeneratedColumn<int>(
    'daily_salary',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _hourlySalaryMeta = const VerificationMeta(
    'hourlySalary',
  );
  @override
  late final GeneratedColumn<int> hourlySalary = GeneratedColumn<int>(
    'hourly_salary',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _smsAllowMeta = const VerificationMeta(
    'smsAllow',
  );
  @override
  late final GeneratedColumn<bool> smsAllow = GeneratedColumn<bool>(
    'sms_allow',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("sms_allow" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(SyncStatus.pending),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    uuid,
    name,
    marketerUuid,
    marketerDocumentMode,
    marketerSmsCopyPhone,
    introducedBy,
    phone,
    phone1,
    phone2,
    phone3,
    isSelected,
    isActive,
    desc,
    address,
    organization,
    kind,
    car,
    plate,
    createdAt,
    updatedAt,
    createdBy,
    updatedBy,
    monthlySalary,
    dailySalary,
    hourlySalary,
    smsAllow,
    syncStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'person';
  @override
  VerificationContext validateIntegrity(
    Insertable<PersonData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    } else if (isInserting) {
      context.missing(_uuidMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('marketer_uuid')) {
      context.handle(
        _marketerUuidMeta,
        marketerUuid.isAcceptableOrUnknown(
          data['marketer_uuid']!,
          _marketerUuidMeta,
        ),
      );
    }
    if (data.containsKey('marketer_document_mode')) {
      context.handle(
        _marketerDocumentModeMeta,
        marketerDocumentMode.isAcceptableOrUnknown(
          data['marketer_document_mode']!,
          _marketerDocumentModeMeta,
        ),
      );
    }
    if (data.containsKey('marketer_sms_copy_phone')) {
      context.handle(
        _marketerSmsCopyPhoneMeta,
        marketerSmsCopyPhone.isAcceptableOrUnknown(
          data['marketer_sms_copy_phone']!,
          _marketerSmsCopyPhoneMeta,
        ),
      );
    }
    if (data.containsKey('introduced_by')) {
      context.handle(
        _introducedByMeta,
        introducedBy.isAcceptableOrUnknown(
          data['introduced_by']!,
          _introducedByMeta,
        ),
      );
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    }
    if (data.containsKey('phone1')) {
      context.handle(
        _phone1Meta,
        phone1.isAcceptableOrUnknown(data['phone1']!, _phone1Meta),
      );
    }
    if (data.containsKey('phone2')) {
      context.handle(
        _phone2Meta,
        phone2.isAcceptableOrUnknown(data['phone2']!, _phone2Meta),
      );
    }
    if (data.containsKey('phone3')) {
      context.handle(
        _phone3Meta,
        phone3.isAcceptableOrUnknown(data['phone3']!, _phone3Meta),
      );
    }
    if (data.containsKey('is_selected')) {
      context.handle(
        _isSelectedMeta,
        isSelected.isAcceptableOrUnknown(data['is_selected']!, _isSelectedMeta),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('desc')) {
      context.handle(
        _descMeta,
        desc.isAcceptableOrUnknown(data['desc']!, _descMeta),
      );
    }
    if (data.containsKey('address')) {
      context.handle(
        _addressMeta,
        address.isAcceptableOrUnknown(data['address']!, _addressMeta),
      );
    }
    if (data.containsKey('organization')) {
      context.handle(
        _organizationMeta,
        organization.isAcceptableOrUnknown(
          data['organization']!,
          _organizationMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_organizationMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('car')) {
      context.handle(
        _carMeta,
        car.isAcceptableOrUnknown(data['car']!, _carMeta),
      );
    }
    if (data.containsKey('plate')) {
      context.handle(
        _plateMeta,
        plate.isAcceptableOrUnknown(data['plate']!, _plateMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('created_by')) {
      context.handle(
        _createdByMeta,
        createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta),
      );
    }
    if (data.containsKey('updated_by')) {
      context.handle(
        _updatedByMeta,
        updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta),
      );
    }
    if (data.containsKey('monthly_salary')) {
      context.handle(
        _monthlySalaryMeta,
        monthlySalary.isAcceptableOrUnknown(
          data['monthly_salary']!,
          _monthlySalaryMeta,
        ),
      );
    }
    if (data.containsKey('daily_salary')) {
      context.handle(
        _dailySalaryMeta,
        dailySalary.isAcceptableOrUnknown(
          data['daily_salary']!,
          _dailySalaryMeta,
        ),
      );
    }
    if (data.containsKey('hourly_salary')) {
      context.handle(
        _hourlySalaryMeta,
        hourlySalary.isAcceptableOrUnknown(
          data['hourly_salary']!,
          _hourlySalaryMeta,
        ),
      );
    }
    if (data.containsKey('sms_allow')) {
      context.handle(
        _smsAllowMeta,
        smsAllow.isAcceptableOrUnknown(data['sms_allow']!, _smsAllowMeta),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {uuid};
  @override
  PersonData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PersonData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      marketerUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}marketer_uuid'],
      ),
      marketerDocumentMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}marketer_document_mode'],
      ),
      marketerSmsCopyPhone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}marketer_sms_copy_phone'],
      ),
      introducedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}introduced_by'],
      ),
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      ),
      phone1: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone1'],
      ),
      phone2: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone2'],
      ),
      phone3: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone3'],
      ),
      isSelected: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_selected'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      desc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}desc'],
      ),
      address: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}address'],
      ),
      organization: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}organization'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}kind'],
      )!,
      car: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}car'],
      ),
      plate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plate'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      createdBy: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_by'],
      ),
      updatedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_by'],
      ),
      monthlySalary: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}monthly_salary'],
      )!,
      dailySalary: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}daily_salary'],
      )!,
      hourlySalary: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hourly_salary'],
      )!,
      smsAllow: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}sms_allow'],
      )!,
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
    );
  }

  @override
  $PersonTable createAlias(String alias) {
    return $PersonTable(attachedDatabase, alias);
  }
}

class PersonData extends DataClass implements Insertable<PersonData> {
  final int id;
  final String uuid;
  final String name;
  final String? marketerUuid;
  final String? marketerDocumentMode;
  final String? marketerSmsCopyPhone;
  final String? introducedBy;
  final String? phone;
  final String? phone1;
  final String? phone2;
  final String? phone3;
  final bool isSelected;
  final bool isActive;
  final String? desc;
  final String? address;
  final int organization;
  final int kind;
  final String? car;
  final String? plate;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int? createdBy;
  final int? updatedBy;
  final int monthlySalary;
  final int dailySalary;
  final int hourlySalary;
  final bool smsAllow;
  final String syncStatus;
  const PersonData({
    required this.id,
    required this.uuid,
    required this.name,
    this.marketerUuid,
    this.marketerDocumentMode,
    this.marketerSmsCopyPhone,
    this.introducedBy,
    this.phone,
    this.phone1,
    this.phone2,
    this.phone3,
    required this.isSelected,
    required this.isActive,
    this.desc,
    this.address,
    required this.organization,
    required this.kind,
    this.car,
    this.plate,
    this.createdAt,
    this.updatedAt,
    this.createdBy,
    this.updatedBy,
    required this.monthlySalary,
    required this.dailySalary,
    required this.hourlySalary,
    required this.smsAllow,
    required this.syncStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['uuid'] = Variable<String>(uuid);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || marketerUuid != null) {
      map['marketer_uuid'] = Variable<String>(marketerUuid);
    }
    if (!nullToAbsent || marketerDocumentMode != null) {
      map['marketer_document_mode'] = Variable<String>(marketerDocumentMode);
    }
    if (!nullToAbsent || marketerSmsCopyPhone != null) {
      map['marketer_sms_copy_phone'] = Variable<String>(marketerSmsCopyPhone);
    }
    if (!nullToAbsent || introducedBy != null) {
      map['introduced_by'] = Variable<String>(introducedBy);
    }
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    if (!nullToAbsent || phone1 != null) {
      map['phone1'] = Variable<String>(phone1);
    }
    if (!nullToAbsent || phone2 != null) {
      map['phone2'] = Variable<String>(phone2);
    }
    if (!nullToAbsent || phone3 != null) {
      map['phone3'] = Variable<String>(phone3);
    }
    map['is_selected'] = Variable<bool>(isSelected);
    map['is_active'] = Variable<bool>(isActive);
    if (!nullToAbsent || desc != null) {
      map['desc'] = Variable<String>(desc);
    }
    if (!nullToAbsent || address != null) {
      map['address'] = Variable<String>(address);
    }
    map['organization'] = Variable<int>(organization);
    map['kind'] = Variable<int>(kind);
    if (!nullToAbsent || car != null) {
      map['car'] = Variable<String>(car);
    }
    if (!nullToAbsent || plate != null) {
      map['plate'] = Variable<String>(plate);
    }
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<DateTime>(createdAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    if (!nullToAbsent || createdBy != null) {
      map['created_by'] = Variable<int>(createdBy);
    }
    if (!nullToAbsent || updatedBy != null) {
      map['updated_by'] = Variable<int>(updatedBy);
    }
    map['monthly_salary'] = Variable<int>(monthlySalary);
    map['daily_salary'] = Variable<int>(dailySalary);
    map['hourly_salary'] = Variable<int>(hourlySalary);
    map['sms_allow'] = Variable<bool>(smsAllow);
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  PersonCompanion toCompanion(bool nullToAbsent) {
    return PersonCompanion(
      id: Value(id),
      uuid: Value(uuid),
      name: Value(name),
      marketerUuid: marketerUuid == null && nullToAbsent
          ? const Value.absent()
          : Value(marketerUuid),
      marketerDocumentMode: marketerDocumentMode == null && nullToAbsent
          ? const Value.absent()
          : Value(marketerDocumentMode),
      marketerSmsCopyPhone: marketerSmsCopyPhone == null && nullToAbsent
          ? const Value.absent()
          : Value(marketerSmsCopyPhone),
      introducedBy: introducedBy == null && nullToAbsent
          ? const Value.absent()
          : Value(introducedBy),
      phone: phone == null && nullToAbsent
          ? const Value.absent()
          : Value(phone),
      phone1: phone1 == null && nullToAbsent
          ? const Value.absent()
          : Value(phone1),
      phone2: phone2 == null && nullToAbsent
          ? const Value.absent()
          : Value(phone2),
      phone3: phone3 == null && nullToAbsent
          ? const Value.absent()
          : Value(phone3),
      isSelected: Value(isSelected),
      isActive: Value(isActive),
      desc: desc == null && nullToAbsent ? const Value.absent() : Value(desc),
      address: address == null && nullToAbsent
          ? const Value.absent()
          : Value(address),
      organization: Value(organization),
      kind: Value(kind),
      car: car == null && nullToAbsent ? const Value.absent() : Value(car),
      plate: plate == null && nullToAbsent
          ? const Value.absent()
          : Value(plate),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      createdBy: createdBy == null && nullToAbsent
          ? const Value.absent()
          : Value(createdBy),
      updatedBy: updatedBy == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedBy),
      monthlySalary: Value(monthlySalary),
      dailySalary: Value(dailySalary),
      hourlySalary: Value(hourlySalary),
      smsAllow: Value(smsAllow),
      syncStatus: Value(syncStatus),
    );
  }

  factory PersonData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PersonData(
      id: serializer.fromJson<int>(json['id']),
      uuid: serializer.fromJson<String>(json['uuid']),
      name: serializer.fromJson<String>(json['name']),
      marketerUuid: serializer.fromJson<String?>(json['marketerUuid']),
      marketerDocumentMode: serializer.fromJson<String?>(
        json['marketerDocumentMode'],
      ),
      marketerSmsCopyPhone: serializer.fromJson<String?>(
        json['marketerSmsCopyPhone'],
      ),
      introducedBy: serializer.fromJson<String?>(json['introducedBy']),
      phone: serializer.fromJson<String?>(json['phone']),
      phone1: serializer.fromJson<String?>(json['phone1']),
      phone2: serializer.fromJson<String?>(json['phone2']),
      phone3: serializer.fromJson<String?>(json['phone3']),
      isSelected: serializer.fromJson<bool>(json['isSelected']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      desc: serializer.fromJson<String?>(json['desc']),
      address: serializer.fromJson<String?>(json['address']),
      organization: serializer.fromJson<int>(json['organization']),
      kind: serializer.fromJson<int>(json['kind']),
      car: serializer.fromJson<String?>(json['car']),
      plate: serializer.fromJson<String?>(json['plate']),
      createdAt: serializer.fromJson<DateTime?>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      createdBy: serializer.fromJson<int?>(json['createdBy']),
      updatedBy: serializer.fromJson<int?>(json['updatedBy']),
      monthlySalary: serializer.fromJson<int>(json['monthlySalary']),
      dailySalary: serializer.fromJson<int>(json['dailySalary']),
      hourlySalary: serializer.fromJson<int>(json['hourlySalary']),
      smsAllow: serializer.fromJson<bool>(json['smsAllow']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'uuid': serializer.toJson<String>(uuid),
      'name': serializer.toJson<String>(name),
      'marketerUuid': serializer.toJson<String?>(marketerUuid),
      'marketerDocumentMode': serializer.toJson<String?>(marketerDocumentMode),
      'marketerSmsCopyPhone': serializer.toJson<String?>(marketerSmsCopyPhone),
      'introducedBy': serializer.toJson<String?>(introducedBy),
      'phone': serializer.toJson<String?>(phone),
      'phone1': serializer.toJson<String?>(phone1),
      'phone2': serializer.toJson<String?>(phone2),
      'phone3': serializer.toJson<String?>(phone3),
      'isSelected': serializer.toJson<bool>(isSelected),
      'isActive': serializer.toJson<bool>(isActive),
      'desc': serializer.toJson<String?>(desc),
      'address': serializer.toJson<String?>(address),
      'organization': serializer.toJson<int>(organization),
      'kind': serializer.toJson<int>(kind),
      'car': serializer.toJson<String?>(car),
      'plate': serializer.toJson<String?>(plate),
      'createdAt': serializer.toJson<DateTime?>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'createdBy': serializer.toJson<int?>(createdBy),
      'updatedBy': serializer.toJson<int?>(updatedBy),
      'monthlySalary': serializer.toJson<int>(monthlySalary),
      'dailySalary': serializer.toJson<int>(dailySalary),
      'hourlySalary': serializer.toJson<int>(hourlySalary),
      'smsAllow': serializer.toJson<bool>(smsAllow),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  PersonData copyWith({
    int? id,
    String? uuid,
    String? name,
    Value<String?> marketerUuid = const Value.absent(),
    Value<String?> marketerDocumentMode = const Value.absent(),
    Value<String?> marketerSmsCopyPhone = const Value.absent(),
    Value<String?> introducedBy = const Value.absent(),
    Value<String?> phone = const Value.absent(),
    Value<String?> phone1 = const Value.absent(),
    Value<String?> phone2 = const Value.absent(),
    Value<String?> phone3 = const Value.absent(),
    bool? isSelected,
    bool? isActive,
    Value<String?> desc = const Value.absent(),
    Value<String?> address = const Value.absent(),
    int? organization,
    int? kind,
    Value<String?> car = const Value.absent(),
    Value<String?> plate = const Value.absent(),
    Value<DateTime?> createdAt = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
    Value<int?> createdBy = const Value.absent(),
    Value<int?> updatedBy = const Value.absent(),
    int? monthlySalary,
    int? dailySalary,
    int? hourlySalary,
    bool? smsAllow,
    String? syncStatus,
  }) => PersonData(
    id: id ?? this.id,
    uuid: uuid ?? this.uuid,
    name: name ?? this.name,
    marketerUuid: marketerUuid.present ? marketerUuid.value : this.marketerUuid,
    marketerDocumentMode: marketerDocumentMode.present
        ? marketerDocumentMode.value
        : this.marketerDocumentMode,
    marketerSmsCopyPhone: marketerSmsCopyPhone.present
        ? marketerSmsCopyPhone.value
        : this.marketerSmsCopyPhone,
    introducedBy: introducedBy.present ? introducedBy.value : this.introducedBy,
    phone: phone.present ? phone.value : this.phone,
    phone1: phone1.present ? phone1.value : this.phone1,
    phone2: phone2.present ? phone2.value : this.phone2,
    phone3: phone3.present ? phone3.value : this.phone3,
    isSelected: isSelected ?? this.isSelected,
    isActive: isActive ?? this.isActive,
    desc: desc.present ? desc.value : this.desc,
    address: address.present ? address.value : this.address,
    organization: organization ?? this.organization,
    kind: kind ?? this.kind,
    car: car.present ? car.value : this.car,
    plate: plate.present ? plate.value : this.plate,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    createdBy: createdBy.present ? createdBy.value : this.createdBy,
    updatedBy: updatedBy.present ? updatedBy.value : this.updatedBy,
    monthlySalary: monthlySalary ?? this.monthlySalary,
    dailySalary: dailySalary ?? this.dailySalary,
    hourlySalary: hourlySalary ?? this.hourlySalary,
    smsAllow: smsAllow ?? this.smsAllow,
    syncStatus: syncStatus ?? this.syncStatus,
  );
  PersonData copyWithCompanion(PersonCompanion data) {
    return PersonData(
      id: data.id.present ? data.id.value : this.id,
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      name: data.name.present ? data.name.value : this.name,
      marketerUuid: data.marketerUuid.present
          ? data.marketerUuid.value
          : this.marketerUuid,
      marketerDocumentMode: data.marketerDocumentMode.present
          ? data.marketerDocumentMode.value
          : this.marketerDocumentMode,
      marketerSmsCopyPhone: data.marketerSmsCopyPhone.present
          ? data.marketerSmsCopyPhone.value
          : this.marketerSmsCopyPhone,
      introducedBy: data.introducedBy.present
          ? data.introducedBy.value
          : this.introducedBy,
      phone: data.phone.present ? data.phone.value : this.phone,
      phone1: data.phone1.present ? data.phone1.value : this.phone1,
      phone2: data.phone2.present ? data.phone2.value : this.phone2,
      phone3: data.phone3.present ? data.phone3.value : this.phone3,
      isSelected: data.isSelected.present
          ? data.isSelected.value
          : this.isSelected,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      desc: data.desc.present ? data.desc.value : this.desc,
      address: data.address.present ? data.address.value : this.address,
      organization: data.organization.present
          ? data.organization.value
          : this.organization,
      kind: data.kind.present ? data.kind.value : this.kind,
      car: data.car.present ? data.car.value : this.car,
      plate: data.plate.present ? data.plate.value : this.plate,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      monthlySalary: data.monthlySalary.present
          ? data.monthlySalary.value
          : this.monthlySalary,
      dailySalary: data.dailySalary.present
          ? data.dailySalary.value
          : this.dailySalary,
      hourlySalary: data.hourlySalary.present
          ? data.hourlySalary.value
          : this.hourlySalary,
      smsAllow: data.smsAllow.present ? data.smsAllow.value : this.smsAllow,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PersonData(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('name: $name, ')
          ..write('marketerUuid: $marketerUuid, ')
          ..write('marketerDocumentMode: $marketerDocumentMode, ')
          ..write('marketerSmsCopyPhone: $marketerSmsCopyPhone, ')
          ..write('introducedBy: $introducedBy, ')
          ..write('phone: $phone, ')
          ..write('phone1: $phone1, ')
          ..write('phone2: $phone2, ')
          ..write('phone3: $phone3, ')
          ..write('isSelected: $isSelected, ')
          ..write('isActive: $isActive, ')
          ..write('desc: $desc, ')
          ..write('address: $address, ')
          ..write('organization: $organization, ')
          ..write('kind: $kind, ')
          ..write('car: $car, ')
          ..write('plate: $plate, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('createdBy: $createdBy, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('monthlySalary: $monthlySalary, ')
          ..write('dailySalary: $dailySalary, ')
          ..write('hourlySalary: $hourlySalary, ')
          ..write('smsAllow: $smsAllow, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    uuid,
    name,
    marketerUuid,
    marketerDocumentMode,
    marketerSmsCopyPhone,
    introducedBy,
    phone,
    phone1,
    phone2,
    phone3,
    isSelected,
    isActive,
    desc,
    address,
    organization,
    kind,
    car,
    plate,
    createdAt,
    updatedAt,
    createdBy,
    updatedBy,
    monthlySalary,
    dailySalary,
    hourlySalary,
    smsAllow,
    syncStatus,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PersonData &&
          other.id == this.id &&
          other.uuid == this.uuid &&
          other.name == this.name &&
          other.marketerUuid == this.marketerUuid &&
          other.marketerDocumentMode == this.marketerDocumentMode &&
          other.marketerSmsCopyPhone == this.marketerSmsCopyPhone &&
          other.introducedBy == this.introducedBy &&
          other.phone == this.phone &&
          other.phone1 == this.phone1 &&
          other.phone2 == this.phone2 &&
          other.phone3 == this.phone3 &&
          other.isSelected == this.isSelected &&
          other.isActive == this.isActive &&
          other.desc == this.desc &&
          other.address == this.address &&
          other.organization == this.organization &&
          other.kind == this.kind &&
          other.car == this.car &&
          other.plate == this.plate &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.createdBy == this.createdBy &&
          other.updatedBy == this.updatedBy &&
          other.monthlySalary == this.monthlySalary &&
          other.dailySalary == this.dailySalary &&
          other.hourlySalary == this.hourlySalary &&
          other.smsAllow == this.smsAllow &&
          other.syncStatus == this.syncStatus);
}

class PersonCompanion extends UpdateCompanion<PersonData> {
  final Value<int> id;
  final Value<String> uuid;
  final Value<String> name;
  final Value<String?> marketerUuid;
  final Value<String?> marketerDocumentMode;
  final Value<String?> marketerSmsCopyPhone;
  final Value<String?> introducedBy;
  final Value<String?> phone;
  final Value<String?> phone1;
  final Value<String?> phone2;
  final Value<String?> phone3;
  final Value<bool> isSelected;
  final Value<bool> isActive;
  final Value<String?> desc;
  final Value<String?> address;
  final Value<int> organization;
  final Value<int> kind;
  final Value<String?> car;
  final Value<String?> plate;
  final Value<DateTime?> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<int?> createdBy;
  final Value<int?> updatedBy;
  final Value<int> monthlySalary;
  final Value<int> dailySalary;
  final Value<int> hourlySalary;
  final Value<bool> smsAllow;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const PersonCompanion({
    this.id = const Value.absent(),
    this.uuid = const Value.absent(),
    this.name = const Value.absent(),
    this.marketerUuid = const Value.absent(),
    this.marketerDocumentMode = const Value.absent(),
    this.marketerSmsCopyPhone = const Value.absent(),
    this.introducedBy = const Value.absent(),
    this.phone = const Value.absent(),
    this.phone1 = const Value.absent(),
    this.phone2 = const Value.absent(),
    this.phone3 = const Value.absent(),
    this.isSelected = const Value.absent(),
    this.isActive = const Value.absent(),
    this.desc = const Value.absent(),
    this.address = const Value.absent(),
    this.organization = const Value.absent(),
    this.kind = const Value.absent(),
    this.car = const Value.absent(),
    this.plate = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.monthlySalary = const Value.absent(),
    this.dailySalary = const Value.absent(),
    this.hourlySalary = const Value.absent(),
    this.smsAllow = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PersonCompanion.insert({
    required int id,
    required String uuid,
    required String name,
    this.marketerUuid = const Value.absent(),
    this.marketerDocumentMode = const Value.absent(),
    this.marketerSmsCopyPhone = const Value.absent(),
    this.introducedBy = const Value.absent(),
    this.phone = const Value.absent(),
    this.phone1 = const Value.absent(),
    this.phone2 = const Value.absent(),
    this.phone3 = const Value.absent(),
    this.isSelected = const Value.absent(),
    this.isActive = const Value.absent(),
    this.desc = const Value.absent(),
    this.address = const Value.absent(),
    required int organization,
    required int kind,
    this.car = const Value.absent(),
    this.plate = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.monthlySalary = const Value.absent(),
    this.dailySalary = const Value.absent(),
    this.hourlySalary = const Value.absent(),
    this.smsAllow = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       uuid = Value(uuid),
       name = Value(name),
       organization = Value(organization),
       kind = Value(kind);
  static Insertable<PersonData> custom({
    Expression<int>? id,
    Expression<String>? uuid,
    Expression<String>? name,
    Expression<String>? marketerUuid,
    Expression<String>? marketerDocumentMode,
    Expression<String>? marketerSmsCopyPhone,
    Expression<String>? introducedBy,
    Expression<String>? phone,
    Expression<String>? phone1,
    Expression<String>? phone2,
    Expression<String>? phone3,
    Expression<bool>? isSelected,
    Expression<bool>? isActive,
    Expression<String>? desc,
    Expression<String>? address,
    Expression<int>? organization,
    Expression<int>? kind,
    Expression<String>? car,
    Expression<String>? plate,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? createdBy,
    Expression<int>? updatedBy,
    Expression<int>? monthlySalary,
    Expression<int>? dailySalary,
    Expression<int>? hourlySalary,
    Expression<bool>? smsAllow,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (uuid != null) 'uuid': uuid,
      if (name != null) 'name': name,
      if (marketerUuid != null) 'marketer_uuid': marketerUuid,
      if (marketerDocumentMode != null)
        'marketer_document_mode': marketerDocumentMode,
      if (marketerSmsCopyPhone != null)
        'marketer_sms_copy_phone': marketerSmsCopyPhone,
      if (introducedBy != null) 'introduced_by': introducedBy,
      if (phone != null) 'phone': phone,
      if (phone1 != null) 'phone1': phone1,
      if (phone2 != null) 'phone2': phone2,
      if (phone3 != null) 'phone3': phone3,
      if (isSelected != null) 'is_selected': isSelected,
      if (isActive != null) 'is_active': isActive,
      if (desc != null) 'desc': desc,
      if (address != null) 'address': address,
      if (organization != null) 'organization': organization,
      if (kind != null) 'kind': kind,
      if (car != null) 'car': car,
      if (plate != null) 'plate': plate,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (createdBy != null) 'created_by': createdBy,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (monthlySalary != null) 'monthly_salary': monthlySalary,
      if (dailySalary != null) 'daily_salary': dailySalary,
      if (hourlySalary != null) 'hourly_salary': hourlySalary,
      if (smsAllow != null) 'sms_allow': smsAllow,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PersonCompanion copyWith({
    Value<int>? id,
    Value<String>? uuid,
    Value<String>? name,
    Value<String?>? marketerUuid,
    Value<String?>? marketerDocumentMode,
    Value<String?>? marketerSmsCopyPhone,
    Value<String?>? introducedBy,
    Value<String?>? phone,
    Value<String?>? phone1,
    Value<String?>? phone2,
    Value<String?>? phone3,
    Value<bool>? isSelected,
    Value<bool>? isActive,
    Value<String?>? desc,
    Value<String?>? address,
    Value<int>? organization,
    Value<int>? kind,
    Value<String?>? car,
    Value<String?>? plate,
    Value<DateTime?>? createdAt,
    Value<DateTime?>? updatedAt,
    Value<int?>? createdBy,
    Value<int?>? updatedBy,
    Value<int>? monthlySalary,
    Value<int>? dailySalary,
    Value<int>? hourlySalary,
    Value<bool>? smsAllow,
    Value<String>? syncStatus,
    Value<int>? rowid,
  }) {
    return PersonCompanion(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      name: name ?? this.name,
      marketerUuid: marketerUuid ?? this.marketerUuid,
      marketerDocumentMode: marketerDocumentMode ?? this.marketerDocumentMode,
      marketerSmsCopyPhone: marketerSmsCopyPhone ?? this.marketerSmsCopyPhone,
      introducedBy: introducedBy ?? this.introducedBy,
      phone: phone ?? this.phone,
      phone1: phone1 ?? this.phone1,
      phone2: phone2 ?? this.phone2,
      phone3: phone3 ?? this.phone3,
      isSelected: isSelected ?? this.isSelected,
      isActive: isActive ?? this.isActive,
      desc: desc ?? this.desc,
      address: address ?? this.address,
      organization: organization ?? this.organization,
      kind: kind ?? this.kind,
      car: car ?? this.car,
      plate: plate ?? this.plate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      createdBy: createdBy ?? this.createdBy,
      updatedBy: updatedBy ?? this.updatedBy,
      monthlySalary: monthlySalary ?? this.monthlySalary,
      dailySalary: dailySalary ?? this.dailySalary,
      hourlySalary: hourlySalary ?? this.hourlySalary,
      smsAllow: smsAllow ?? this.smsAllow,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (marketerUuid.present) {
      map['marketer_uuid'] = Variable<String>(marketerUuid.value);
    }
    if (marketerDocumentMode.present) {
      map['marketer_document_mode'] = Variable<String>(
        marketerDocumentMode.value,
      );
    }
    if (marketerSmsCopyPhone.present) {
      map['marketer_sms_copy_phone'] = Variable<String>(
        marketerSmsCopyPhone.value,
      );
    }
    if (introducedBy.present) {
      map['introduced_by'] = Variable<String>(introducedBy.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (phone1.present) {
      map['phone1'] = Variable<String>(phone1.value);
    }
    if (phone2.present) {
      map['phone2'] = Variable<String>(phone2.value);
    }
    if (phone3.present) {
      map['phone3'] = Variable<String>(phone3.value);
    }
    if (isSelected.present) {
      map['is_selected'] = Variable<bool>(isSelected.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (desc.present) {
      map['desc'] = Variable<String>(desc.value);
    }
    if (address.present) {
      map['address'] = Variable<String>(address.value);
    }
    if (organization.present) {
      map['organization'] = Variable<int>(organization.value);
    }
    if (kind.present) {
      map['kind'] = Variable<int>(kind.value);
    }
    if (car.present) {
      map['car'] = Variable<String>(car.value);
    }
    if (plate.present) {
      map['plate'] = Variable<String>(plate.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (createdBy.present) {
      map['created_by'] = Variable<int>(createdBy.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<int>(updatedBy.value);
    }
    if (monthlySalary.present) {
      map['monthly_salary'] = Variable<int>(monthlySalary.value);
    }
    if (dailySalary.present) {
      map['daily_salary'] = Variable<int>(dailySalary.value);
    }
    if (hourlySalary.present) {
      map['hourly_salary'] = Variable<int>(hourlySalary.value);
    }
    if (smsAllow.present) {
      map['sms_allow'] = Variable<bool>(smsAllow.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PersonCompanion(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('name: $name, ')
          ..write('marketerUuid: $marketerUuid, ')
          ..write('marketerDocumentMode: $marketerDocumentMode, ')
          ..write('marketerSmsCopyPhone: $marketerSmsCopyPhone, ')
          ..write('introducedBy: $introducedBy, ')
          ..write('phone: $phone, ')
          ..write('phone1: $phone1, ')
          ..write('phone2: $phone2, ')
          ..write('phone3: $phone3, ')
          ..write('isSelected: $isSelected, ')
          ..write('isActive: $isActive, ')
          ..write('desc: $desc, ')
          ..write('address: $address, ')
          ..write('organization: $organization, ')
          ..write('kind: $kind, ')
          ..write('car: $car, ')
          ..write('plate: $plate, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('createdBy: $createdBy, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('monthlySalary: $monthlySalary, ')
          ..write('dailySalary: $dailySalary, ')
          ..write('hourlySalary: $hourlySalary, ')
          ..write('smsAllow: $smsAllow, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AddressTable extends Address with TableInfo<$AddressTable, AddressData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AddressTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 36,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _personUuidMeta = const VerificationMeta(
    'personUuid',
  );
  @override
  late final GeneratedColumn<String> personUuid = GeneratedColumn<String>(
    'person_uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'REFERENCES person(uuid) ON DELETE CASCADE NOT NULL',
  );
  static const VerificationMeta _tagMeta = const VerificationMeta('tag');
  @override
  late final GeneratedColumn<String> tag = GeneratedColumn<String>(
    'tag',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _addressMeta = const VerificationMeta(
    'address',
  );
  @override
  late final GeneratedColumn<String> address = GeneratedColumn<String>(
    'address',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(SyncStatus.pending),
  );
  @override
  List<GeneratedColumn> get $columns => [
    uuid,
    personUuid,
    tag,
    address,
    createdAt,
    updatedAt,
    syncStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'address';
  @override
  VerificationContext validateIntegrity(
    Insertable<AddressData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    } else if (isInserting) {
      context.missing(_uuidMeta);
    }
    if (data.containsKey('person_uuid')) {
      context.handle(
        _personUuidMeta,
        personUuid.isAcceptableOrUnknown(data['person_uuid']!, _personUuidMeta),
      );
    } else if (isInserting) {
      context.missing(_personUuidMeta);
    }
    if (data.containsKey('tag')) {
      context.handle(
        _tagMeta,
        tag.isAcceptableOrUnknown(data['tag']!, _tagMeta),
      );
    }
    if (data.containsKey('address')) {
      context.handle(
        _addressMeta,
        address.isAcceptableOrUnknown(data['address']!, _addressMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {uuid};
  @override
  AddressData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AddressData(
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      personUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}person_uuid'],
      )!,
      tag: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tag'],
      ),
      address: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}address'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
    );
  }

  @override
  $AddressTable createAlias(String alias) {
    return $AddressTable(attachedDatabase, alias);
  }
}

class AddressData extends DataClass implements Insertable<AddressData> {
  final String uuid;
  final String personUuid;
  final String? tag;
  final String? address;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String syncStatus;
  const AddressData({
    required this.uuid,
    required this.personUuid,
    this.tag,
    this.address,
    this.createdAt,
    this.updatedAt,
    required this.syncStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uuid'] = Variable<String>(uuid);
    map['person_uuid'] = Variable<String>(personUuid);
    if (!nullToAbsent || tag != null) {
      map['tag'] = Variable<String>(tag);
    }
    if (!nullToAbsent || address != null) {
      map['address'] = Variable<String>(address);
    }
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<DateTime>(createdAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  AddressCompanion toCompanion(bool nullToAbsent) {
    return AddressCompanion(
      uuid: Value(uuid),
      personUuid: Value(personUuid),
      tag: tag == null && nullToAbsent ? const Value.absent() : Value(tag),
      address: address == null && nullToAbsent
          ? const Value.absent()
          : Value(address),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory AddressData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AddressData(
      uuid: serializer.fromJson<String>(json['uuid']),
      personUuid: serializer.fromJson<String>(json['personUuid']),
      tag: serializer.fromJson<String?>(json['tag']),
      address: serializer.fromJson<String?>(json['address']),
      createdAt: serializer.fromJson<DateTime?>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uuid': serializer.toJson<String>(uuid),
      'personUuid': serializer.toJson<String>(personUuid),
      'tag': serializer.toJson<String?>(tag),
      'address': serializer.toJson<String?>(address),
      'createdAt': serializer.toJson<DateTime?>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  AddressData copyWith({
    String? uuid,
    String? personUuid,
    Value<String?> tag = const Value.absent(),
    Value<String?> address = const Value.absent(),
    Value<DateTime?> createdAt = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
    String? syncStatus,
  }) => AddressData(
    uuid: uuid ?? this.uuid,
    personUuid: personUuid ?? this.personUuid,
    tag: tag.present ? tag.value : this.tag,
    address: address.present ? address.value : this.address,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    syncStatus: syncStatus ?? this.syncStatus,
  );
  AddressData copyWithCompanion(AddressCompanion data) {
    return AddressData(
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      personUuid: data.personUuid.present
          ? data.personUuid.value
          : this.personUuid,
      tag: data.tag.present ? data.tag.value : this.tag,
      address: data.address.present ? data.address.value : this.address,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AddressData(')
          ..write('uuid: $uuid, ')
          ..write('personUuid: $personUuid, ')
          ..write('tag: $tag, ')
          ..write('address: $address, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    uuid,
    personUuid,
    tag,
    address,
    createdAt,
    updatedAt,
    syncStatus,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AddressData &&
          other.uuid == this.uuid &&
          other.personUuid == this.personUuid &&
          other.tag == this.tag &&
          other.address == this.address &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.syncStatus == this.syncStatus);
}

class AddressCompanion extends UpdateCompanion<AddressData> {
  final Value<String> uuid;
  final Value<String> personUuid;
  final Value<String?> tag;
  final Value<String?> address;
  final Value<DateTime?> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const AddressCompanion({
    this.uuid = const Value.absent(),
    this.personUuid = const Value.absent(),
    this.tag = const Value.absent(),
    this.address = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AddressCompanion.insert({
    required String uuid,
    required String personUuid,
    this.tag = const Value.absent(),
    this.address = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : uuid = Value(uuid),
       personUuid = Value(personUuid);
  static Insertable<AddressData> custom({
    Expression<String>? uuid,
    Expression<String>? personUuid,
    Expression<String>? tag,
    Expression<String>? address,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (uuid != null) 'uuid': uuid,
      if (personUuid != null) 'person_uuid': personUuid,
      if (tag != null) 'tag': tag,
      if (address != null) 'address': address,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AddressCompanion copyWith({
    Value<String>? uuid,
    Value<String>? personUuid,
    Value<String?>? tag,
    Value<String?>? address,
    Value<DateTime?>? createdAt,
    Value<DateTime?>? updatedAt,
    Value<String>? syncStatus,
    Value<int>? rowid,
  }) {
    return AddressCompanion(
      uuid: uuid ?? this.uuid,
      personUuid: personUuid ?? this.personUuid,
      tag: tag ?? this.tag,
      address: address ?? this.address,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (personUuid.present) {
      map['person_uuid'] = Variable<String>(personUuid.value);
    }
    if (tag.present) {
      map['tag'] = Variable<String>(tag.value);
    }
    if (address.present) {
      map['address'] = Variable<String>(address.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AddressCompanion(')
          ..write('uuid: $uuid, ')
          ..write('personUuid: $personUuid, ')
          ..write('tag: $tag, ')
          ..write('address: $address, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PersonRoleTable extends PersonRole
    with TableInfo<$PersonRoleTable, PersonRoleData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PersonRoleTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 36,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _personUuidMeta = const VerificationMeta(
    'personUuid',
  );
  @override
  late final GeneratedColumn<String> personUuid = GeneratedColumn<String>(
    'person_uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'REFERENCES person(uuid) ON DELETE CASCADE NOT NULL',
  );
  static const VerificationMeta _roleMeta = const VerificationMeta('role');
  @override
  late final GeneratedColumn<String> role = GeneratedColumn<String>(
    'role',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(SyncStatus.pending),
  );
  @override
  List<GeneratedColumn> get $columns => [
    uuid,
    personUuid,
    role,
    createdAt,
    updatedAt,
    syncStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'person_role';
  @override
  VerificationContext validateIntegrity(
    Insertable<PersonRoleData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    } else if (isInserting) {
      context.missing(_uuidMeta);
    }
    if (data.containsKey('person_uuid')) {
      context.handle(
        _personUuidMeta,
        personUuid.isAcceptableOrUnknown(data['person_uuid']!, _personUuidMeta),
      );
    } else if (isInserting) {
      context.missing(_personUuidMeta);
    }
    if (data.containsKey('role')) {
      context.handle(
        _roleMeta,
        role.isAcceptableOrUnknown(data['role']!, _roleMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {uuid};
  @override
  PersonRoleData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PersonRoleData(
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      personUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}person_uuid'],
      )!,
      role: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}role'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
    );
  }

  @override
  $PersonRoleTable createAlias(String alias) {
    return $PersonRoleTable(attachedDatabase, alias);
  }
}

class PersonRoleData extends DataClass implements Insertable<PersonRoleData> {
  final String uuid;
  final String personUuid;
  final String? role;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String syncStatus;
  const PersonRoleData({
    required this.uuid,
    required this.personUuid,
    this.role,
    this.createdAt,
    this.updatedAt,
    required this.syncStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uuid'] = Variable<String>(uuid);
    map['person_uuid'] = Variable<String>(personUuid);
    if (!nullToAbsent || role != null) {
      map['role'] = Variable<String>(role);
    }
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<DateTime>(createdAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  PersonRoleCompanion toCompanion(bool nullToAbsent) {
    return PersonRoleCompanion(
      uuid: Value(uuid),
      personUuid: Value(personUuid),
      role: role == null && nullToAbsent ? const Value.absent() : Value(role),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory PersonRoleData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PersonRoleData(
      uuid: serializer.fromJson<String>(json['uuid']),
      personUuid: serializer.fromJson<String>(json['personUuid']),
      role: serializer.fromJson<String?>(json['role']),
      createdAt: serializer.fromJson<DateTime?>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uuid': serializer.toJson<String>(uuid),
      'personUuid': serializer.toJson<String>(personUuid),
      'role': serializer.toJson<String?>(role),
      'createdAt': serializer.toJson<DateTime?>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  PersonRoleData copyWith({
    String? uuid,
    String? personUuid,
    Value<String?> role = const Value.absent(),
    Value<DateTime?> createdAt = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
    String? syncStatus,
  }) => PersonRoleData(
    uuid: uuid ?? this.uuid,
    personUuid: personUuid ?? this.personUuid,
    role: role.present ? role.value : this.role,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    syncStatus: syncStatus ?? this.syncStatus,
  );
  PersonRoleData copyWithCompanion(PersonRoleCompanion data) {
    return PersonRoleData(
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      personUuid: data.personUuid.present
          ? data.personUuid.value
          : this.personUuid,
      role: data.role.present ? data.role.value : this.role,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PersonRoleData(')
          ..write('uuid: $uuid, ')
          ..write('personUuid: $personUuid, ')
          ..write('role: $role, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(uuid, personUuid, role, createdAt, updatedAt, syncStatus);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PersonRoleData &&
          other.uuid == this.uuid &&
          other.personUuid == this.personUuid &&
          other.role == this.role &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.syncStatus == this.syncStatus);
}

class PersonRoleCompanion extends UpdateCompanion<PersonRoleData> {
  final Value<String> uuid;
  final Value<String> personUuid;
  final Value<String?> role;
  final Value<DateTime?> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const PersonRoleCompanion({
    this.uuid = const Value.absent(),
    this.personUuid = const Value.absent(),
    this.role = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PersonRoleCompanion.insert({
    required String uuid,
    required String personUuid,
    this.role = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : uuid = Value(uuid),
       personUuid = Value(personUuid);
  static Insertable<PersonRoleData> custom({
    Expression<String>? uuid,
    Expression<String>? personUuid,
    Expression<String>? role,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (uuid != null) 'uuid': uuid,
      if (personUuid != null) 'person_uuid': personUuid,
      if (role != null) 'role': role,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PersonRoleCompanion copyWith({
    Value<String>? uuid,
    Value<String>? personUuid,
    Value<String?>? role,
    Value<DateTime?>? createdAt,
    Value<DateTime?>? updatedAt,
    Value<String>? syncStatus,
    Value<int>? rowid,
  }) {
    return PersonRoleCompanion(
      uuid: uuid ?? this.uuid,
      personUuid: personUuid ?? this.personUuid,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (personUuid.present) {
      map['person_uuid'] = Variable<String>(personUuid.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(role.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PersonRoleCompanion(')
          ..write('uuid: $uuid, ')
          ..write('personUuid: $personUuid, ')
          ..write('role: $role, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InvoiceTable extends Invoice with TableInfo<$InvoiceTable, InvoiceData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InvoiceTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 36,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _customerUuidMeta = const VerificationMeta(
    'customerUuid',
  );
  @override
  late final GeneratedColumn<String> customerUuid = GeneratedColumn<String>(
    'customer_uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'REFERENCES person(uuid) ON DELETE CASCADE NOT NULL',
  );
  static const VerificationMeta _marketerUuidMeta = const VerificationMeta(
    'marketerUuid',
  );
  @override
  late final GeneratedColumn<String> marketerUuid = GeneratedColumn<String>(
    'marketer_uuid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _addressUuidMeta = const VerificationMeta(
    'addressUuid',
  );
  @override
  late final GeneratedColumn<String> addressUuid = GeneratedColumn<String>(
    'address_uuid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'REFERENCES address(uuid) ON DELETE CASCADE',
  );
  static const VerificationMeta _orderByMeta = const VerificationMeta(
    'orderBy',
  );
  @override
  late final GeneratedColumn<String> orderBy = GeneratedColumn<String>(
    'order_by',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 225),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _descMeta = const VerificationMeta('desc');
  @override
  late final GeneratedColumn<String> desc = GeneratedColumn<String>(
    'desc',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 225),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _totalMeta = const VerificationMeta('total');
  @override
  late final GeneratedColumn<double> total = GeneratedColumn<double>(
    'total',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _discountMeta = const VerificationMeta(
    'discount',
  );
  @override
  late final GeneratedColumn<double> discount = GeneratedColumn<double>(
    'discount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _remainMeta = const VerificationMeta('remain');
  @override
  late final GeneratedColumn<double> remain = GeneratedColumn<double>(
    'remain',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalWeightMeta = const VerificationMeta(
    'totalWeight',
  );
  @override
  late final GeneratedColumn<double> totalWeight = GeneratedColumn<double>(
    'total_weight',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _remainWeightMeta = const VerificationMeta(
    'remainWeight',
  );
  @override
  late final GeneratedColumn<double> remainWeight = GeneratedColumn<double>(
    'remain_weight',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isArchiveMeta = const VerificationMeta(
    'isArchive',
  );
  @override
  late final GeneratedColumn<bool> isArchive = GeneratedColumn<bool>(
    'is_archive',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_archive" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isMarkMeta = const VerificationMeta('isMark');
  @override
  late final GeneratedColumn<bool> isMark = GeneratedColumn<bool>(
    'is_mark',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_mark" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isTempMeta = const VerificationMeta('isTemp');
  @override
  late final GeneratedColumn<bool> isTemp = GeneratedColumn<bool>(
    'is_temp',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_temp" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _smsAllowMeta = const VerificationMeta(
    'smsAllow',
  );
  @override
  late final GeneratedColumn<bool> smsAllow = GeneratedColumn<bool>(
    'sms_allow',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("sms_allow" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _smsSentMeta = const VerificationMeta(
    'smsSent',
  );
  @override
  late final GeneratedColumn<bool> smsSent = GeneratedColumn<bool>(
    'sms_sent',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("sms_sent" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdByMeta = const VerificationMeta(
    'createdBy',
  );
  @override
  late final GeneratedColumn<int> createdBy = GeneratedColumn<int>(
    'created_by',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta(
    'updatedBy',
  );
  @override
  late final GeneratedColumn<int> updatedBy = GeneratedColumn<int>(
    'updated_by',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(SyncStatus.pending),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    uuid,
    date,
    customerUuid,
    marketerUuid,
    addressUuid,
    orderBy,
    desc,
    total,
    discount,
    remain,
    totalWeight,
    remainWeight,
    isArchive,
    isMark,
    isTemp,
    smsAllow,
    smsSent,
    createdBy,
    updatedBy,
    createdAt,
    updatedAt,
    syncStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'invoice';
  @override
  VerificationContext validateIntegrity(
    Insertable<InvoiceData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    } else if (isInserting) {
      context.missing(_uuidMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('customer_uuid')) {
      context.handle(
        _customerUuidMeta,
        customerUuid.isAcceptableOrUnknown(
          data['customer_uuid']!,
          _customerUuidMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_customerUuidMeta);
    }
    if (data.containsKey('marketer_uuid')) {
      context.handle(
        _marketerUuidMeta,
        marketerUuid.isAcceptableOrUnknown(
          data['marketer_uuid']!,
          _marketerUuidMeta,
        ),
      );
    }
    if (data.containsKey('address_uuid')) {
      context.handle(
        _addressUuidMeta,
        addressUuid.isAcceptableOrUnknown(
          data['address_uuid']!,
          _addressUuidMeta,
        ),
      );
    }
    if (data.containsKey('order_by')) {
      context.handle(
        _orderByMeta,
        orderBy.isAcceptableOrUnknown(data['order_by']!, _orderByMeta),
      );
    }
    if (data.containsKey('desc')) {
      context.handle(
        _descMeta,
        desc.isAcceptableOrUnknown(data['desc']!, _descMeta),
      );
    }
    if (data.containsKey('total')) {
      context.handle(
        _totalMeta,
        total.isAcceptableOrUnknown(data['total']!, _totalMeta),
      );
    }
    if (data.containsKey('discount')) {
      context.handle(
        _discountMeta,
        discount.isAcceptableOrUnknown(data['discount']!, _discountMeta),
      );
    }
    if (data.containsKey('remain')) {
      context.handle(
        _remainMeta,
        remain.isAcceptableOrUnknown(data['remain']!, _remainMeta),
      );
    }
    if (data.containsKey('total_weight')) {
      context.handle(
        _totalWeightMeta,
        totalWeight.isAcceptableOrUnknown(
          data['total_weight']!,
          _totalWeightMeta,
        ),
      );
    }
    if (data.containsKey('remain_weight')) {
      context.handle(
        _remainWeightMeta,
        remainWeight.isAcceptableOrUnknown(
          data['remain_weight']!,
          _remainWeightMeta,
        ),
      );
    }
    if (data.containsKey('is_archive')) {
      context.handle(
        _isArchiveMeta,
        isArchive.isAcceptableOrUnknown(data['is_archive']!, _isArchiveMeta),
      );
    }
    if (data.containsKey('is_mark')) {
      context.handle(
        _isMarkMeta,
        isMark.isAcceptableOrUnknown(data['is_mark']!, _isMarkMeta),
      );
    }
    if (data.containsKey('is_temp')) {
      context.handle(
        _isTempMeta,
        isTemp.isAcceptableOrUnknown(data['is_temp']!, _isTempMeta),
      );
    }
    if (data.containsKey('sms_allow')) {
      context.handle(
        _smsAllowMeta,
        smsAllow.isAcceptableOrUnknown(data['sms_allow']!, _smsAllowMeta),
      );
    }
    if (data.containsKey('sms_sent')) {
      context.handle(
        _smsSentMeta,
        smsSent.isAcceptableOrUnknown(data['sms_sent']!, _smsSentMeta),
      );
    }
    if (data.containsKey('created_by')) {
      context.handle(
        _createdByMeta,
        createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta),
      );
    }
    if (data.containsKey('updated_by')) {
      context.handle(
        _updatedByMeta,
        updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {uuid};
  @override
  InvoiceData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InvoiceData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      customerUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_uuid'],
      )!,
      marketerUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}marketer_uuid'],
      ),
      addressUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}address_uuid'],
      ),
      orderBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}order_by'],
      ),
      desc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}desc'],
      ),
      total: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}total'],
      )!,
      discount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}discount'],
      )!,
      remain: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}remain'],
      )!,
      totalWeight: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}total_weight'],
      )!,
      remainWeight: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}remain_weight'],
      )!,
      isArchive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_archive'],
      )!,
      isMark: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_mark'],
      )!,
      isTemp: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_temp'],
      )!,
      smsAllow: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}sms_allow'],
      )!,
      smsSent: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}sms_sent'],
      )!,
      createdBy: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_by'],
      ),
      updatedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_by'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
    );
  }

  @override
  $InvoiceTable createAlias(String alias) {
    return $InvoiceTable(attachedDatabase, alias);
  }
}

class InvoiceData extends DataClass implements Insertable<InvoiceData> {
  final int id;
  final String uuid;
  final DateTime date;
  final String customerUuid;
  final String? marketerUuid;
  final String? addressUuid;
  final String? orderBy;
  final String? desc;
  final double total;
  final double discount;
  final double remain;
  final double totalWeight;
  final double remainWeight;
  final bool isArchive;
  final bool isMark;
  final bool isTemp;
  final bool smsAllow;
  final bool smsSent;
  final int? createdBy;
  final int? updatedBy;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String syncStatus;
  const InvoiceData({
    required this.id,
    required this.uuid,
    required this.date,
    required this.customerUuid,
    this.marketerUuid,
    this.addressUuid,
    this.orderBy,
    this.desc,
    required this.total,
    required this.discount,
    required this.remain,
    required this.totalWeight,
    required this.remainWeight,
    required this.isArchive,
    required this.isMark,
    required this.isTemp,
    required this.smsAllow,
    required this.smsSent,
    this.createdBy,
    this.updatedBy,
    this.createdAt,
    this.updatedAt,
    required this.syncStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['uuid'] = Variable<String>(uuid);
    map['date'] = Variable<DateTime>(date);
    map['customer_uuid'] = Variable<String>(customerUuid);
    if (!nullToAbsent || marketerUuid != null) {
      map['marketer_uuid'] = Variable<String>(marketerUuid);
    }
    if (!nullToAbsent || addressUuid != null) {
      map['address_uuid'] = Variable<String>(addressUuid);
    }
    if (!nullToAbsent || orderBy != null) {
      map['order_by'] = Variable<String>(orderBy);
    }
    if (!nullToAbsent || desc != null) {
      map['desc'] = Variable<String>(desc);
    }
    map['total'] = Variable<double>(total);
    map['discount'] = Variable<double>(discount);
    map['remain'] = Variable<double>(remain);
    map['total_weight'] = Variable<double>(totalWeight);
    map['remain_weight'] = Variable<double>(remainWeight);
    map['is_archive'] = Variable<bool>(isArchive);
    map['is_mark'] = Variable<bool>(isMark);
    map['is_temp'] = Variable<bool>(isTemp);
    map['sms_allow'] = Variable<bool>(smsAllow);
    map['sms_sent'] = Variable<bool>(smsSent);
    if (!nullToAbsent || createdBy != null) {
      map['created_by'] = Variable<int>(createdBy);
    }
    if (!nullToAbsent || updatedBy != null) {
      map['updated_by'] = Variable<int>(updatedBy);
    }
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<DateTime>(createdAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  InvoiceCompanion toCompanion(bool nullToAbsent) {
    return InvoiceCompanion(
      id: Value(id),
      uuid: Value(uuid),
      date: Value(date),
      customerUuid: Value(customerUuid),
      marketerUuid: marketerUuid == null && nullToAbsent
          ? const Value.absent()
          : Value(marketerUuid),
      addressUuid: addressUuid == null && nullToAbsent
          ? const Value.absent()
          : Value(addressUuid),
      orderBy: orderBy == null && nullToAbsent
          ? const Value.absent()
          : Value(orderBy),
      desc: desc == null && nullToAbsent ? const Value.absent() : Value(desc),
      total: Value(total),
      discount: Value(discount),
      remain: Value(remain),
      totalWeight: Value(totalWeight),
      remainWeight: Value(remainWeight),
      isArchive: Value(isArchive),
      isMark: Value(isMark),
      isTemp: Value(isTemp),
      smsAllow: Value(smsAllow),
      smsSent: Value(smsSent),
      createdBy: createdBy == null && nullToAbsent
          ? const Value.absent()
          : Value(createdBy),
      updatedBy: updatedBy == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedBy),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory InvoiceData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InvoiceData(
      id: serializer.fromJson<int>(json['id']),
      uuid: serializer.fromJson<String>(json['uuid']),
      date: serializer.fromJson<DateTime>(json['date']),
      customerUuid: serializer.fromJson<String>(json['customerUuid']),
      marketerUuid: serializer.fromJson<String?>(json['marketerUuid']),
      addressUuid: serializer.fromJson<String?>(json['addressUuid']),
      orderBy: serializer.fromJson<String?>(json['orderBy']),
      desc: serializer.fromJson<String?>(json['desc']),
      total: serializer.fromJson<double>(json['total']),
      discount: serializer.fromJson<double>(json['discount']),
      remain: serializer.fromJson<double>(json['remain']),
      totalWeight: serializer.fromJson<double>(json['totalWeight']),
      remainWeight: serializer.fromJson<double>(json['remainWeight']),
      isArchive: serializer.fromJson<bool>(json['isArchive']),
      isMark: serializer.fromJson<bool>(json['isMark']),
      isTemp: serializer.fromJson<bool>(json['isTemp']),
      smsAllow: serializer.fromJson<bool>(json['smsAllow']),
      smsSent: serializer.fromJson<bool>(json['smsSent']),
      createdBy: serializer.fromJson<int?>(json['createdBy']),
      updatedBy: serializer.fromJson<int?>(json['updatedBy']),
      createdAt: serializer.fromJson<DateTime?>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'uuid': serializer.toJson<String>(uuid),
      'date': serializer.toJson<DateTime>(date),
      'customerUuid': serializer.toJson<String>(customerUuid),
      'marketerUuid': serializer.toJson<String?>(marketerUuid),
      'addressUuid': serializer.toJson<String?>(addressUuid),
      'orderBy': serializer.toJson<String?>(orderBy),
      'desc': serializer.toJson<String?>(desc),
      'total': serializer.toJson<double>(total),
      'discount': serializer.toJson<double>(discount),
      'remain': serializer.toJson<double>(remain),
      'totalWeight': serializer.toJson<double>(totalWeight),
      'remainWeight': serializer.toJson<double>(remainWeight),
      'isArchive': serializer.toJson<bool>(isArchive),
      'isMark': serializer.toJson<bool>(isMark),
      'isTemp': serializer.toJson<bool>(isTemp),
      'smsAllow': serializer.toJson<bool>(smsAllow),
      'smsSent': serializer.toJson<bool>(smsSent),
      'createdBy': serializer.toJson<int?>(createdBy),
      'updatedBy': serializer.toJson<int?>(updatedBy),
      'createdAt': serializer.toJson<DateTime?>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  InvoiceData copyWith({
    int? id,
    String? uuid,
    DateTime? date,
    String? customerUuid,
    Value<String?> marketerUuid = const Value.absent(),
    Value<String?> addressUuid = const Value.absent(),
    Value<String?> orderBy = const Value.absent(),
    Value<String?> desc = const Value.absent(),
    double? total,
    double? discount,
    double? remain,
    double? totalWeight,
    double? remainWeight,
    bool? isArchive,
    bool? isMark,
    bool? isTemp,
    bool? smsAllow,
    bool? smsSent,
    Value<int?> createdBy = const Value.absent(),
    Value<int?> updatedBy = const Value.absent(),
    Value<DateTime?> createdAt = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
    String? syncStatus,
  }) => InvoiceData(
    id: id ?? this.id,
    uuid: uuid ?? this.uuid,
    date: date ?? this.date,
    customerUuid: customerUuid ?? this.customerUuid,
    marketerUuid: marketerUuid.present ? marketerUuid.value : this.marketerUuid,
    addressUuid: addressUuid.present ? addressUuid.value : this.addressUuid,
    orderBy: orderBy.present ? orderBy.value : this.orderBy,
    desc: desc.present ? desc.value : this.desc,
    total: total ?? this.total,
    discount: discount ?? this.discount,
    remain: remain ?? this.remain,
    totalWeight: totalWeight ?? this.totalWeight,
    remainWeight: remainWeight ?? this.remainWeight,
    isArchive: isArchive ?? this.isArchive,
    isMark: isMark ?? this.isMark,
    isTemp: isTemp ?? this.isTemp,
    smsAllow: smsAllow ?? this.smsAllow,
    smsSent: smsSent ?? this.smsSent,
    createdBy: createdBy.present ? createdBy.value : this.createdBy,
    updatedBy: updatedBy.present ? updatedBy.value : this.updatedBy,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    syncStatus: syncStatus ?? this.syncStatus,
  );
  InvoiceData copyWithCompanion(InvoiceCompanion data) {
    return InvoiceData(
      id: data.id.present ? data.id.value : this.id,
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      date: data.date.present ? data.date.value : this.date,
      customerUuid: data.customerUuid.present
          ? data.customerUuid.value
          : this.customerUuid,
      marketerUuid: data.marketerUuid.present
          ? data.marketerUuid.value
          : this.marketerUuid,
      addressUuid: data.addressUuid.present
          ? data.addressUuid.value
          : this.addressUuid,
      orderBy: data.orderBy.present ? data.orderBy.value : this.orderBy,
      desc: data.desc.present ? data.desc.value : this.desc,
      total: data.total.present ? data.total.value : this.total,
      discount: data.discount.present ? data.discount.value : this.discount,
      remain: data.remain.present ? data.remain.value : this.remain,
      totalWeight: data.totalWeight.present
          ? data.totalWeight.value
          : this.totalWeight,
      remainWeight: data.remainWeight.present
          ? data.remainWeight.value
          : this.remainWeight,
      isArchive: data.isArchive.present ? data.isArchive.value : this.isArchive,
      isMark: data.isMark.present ? data.isMark.value : this.isMark,
      isTemp: data.isTemp.present ? data.isTemp.value : this.isTemp,
      smsAllow: data.smsAllow.present ? data.smsAllow.value : this.smsAllow,
      smsSent: data.smsSent.present ? data.smsSent.value : this.smsSent,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InvoiceData(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('date: $date, ')
          ..write('customerUuid: $customerUuid, ')
          ..write('marketerUuid: $marketerUuid, ')
          ..write('addressUuid: $addressUuid, ')
          ..write('orderBy: $orderBy, ')
          ..write('desc: $desc, ')
          ..write('total: $total, ')
          ..write('discount: $discount, ')
          ..write('remain: $remain, ')
          ..write('totalWeight: $totalWeight, ')
          ..write('remainWeight: $remainWeight, ')
          ..write('isArchive: $isArchive, ')
          ..write('isMark: $isMark, ')
          ..write('isTemp: $isTemp, ')
          ..write('smsAllow: $smsAllow, ')
          ..write('smsSent: $smsSent, ')
          ..write('createdBy: $createdBy, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    uuid,
    date,
    customerUuid,
    marketerUuid,
    addressUuid,
    orderBy,
    desc,
    total,
    discount,
    remain,
    totalWeight,
    remainWeight,
    isArchive,
    isMark,
    isTemp,
    smsAllow,
    smsSent,
    createdBy,
    updatedBy,
    createdAt,
    updatedAt,
    syncStatus,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InvoiceData &&
          other.id == this.id &&
          other.uuid == this.uuid &&
          other.date == this.date &&
          other.customerUuid == this.customerUuid &&
          other.marketerUuid == this.marketerUuid &&
          other.addressUuid == this.addressUuid &&
          other.orderBy == this.orderBy &&
          other.desc == this.desc &&
          other.total == this.total &&
          other.discount == this.discount &&
          other.remain == this.remain &&
          other.totalWeight == this.totalWeight &&
          other.remainWeight == this.remainWeight &&
          other.isArchive == this.isArchive &&
          other.isMark == this.isMark &&
          other.isTemp == this.isTemp &&
          other.smsAllow == this.smsAllow &&
          other.smsSent == this.smsSent &&
          other.createdBy == this.createdBy &&
          other.updatedBy == this.updatedBy &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.syncStatus == this.syncStatus);
}

class InvoiceCompanion extends UpdateCompanion<InvoiceData> {
  final Value<int> id;
  final Value<String> uuid;
  final Value<DateTime> date;
  final Value<String> customerUuid;
  final Value<String?> marketerUuid;
  final Value<String?> addressUuid;
  final Value<String?> orderBy;
  final Value<String?> desc;
  final Value<double> total;
  final Value<double> discount;
  final Value<double> remain;
  final Value<double> totalWeight;
  final Value<double> remainWeight;
  final Value<bool> isArchive;
  final Value<bool> isMark;
  final Value<bool> isTemp;
  final Value<bool> smsAllow;
  final Value<bool> smsSent;
  final Value<int?> createdBy;
  final Value<int?> updatedBy;
  final Value<DateTime?> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const InvoiceCompanion({
    this.id = const Value.absent(),
    this.uuid = const Value.absent(),
    this.date = const Value.absent(),
    this.customerUuid = const Value.absent(),
    this.marketerUuid = const Value.absent(),
    this.addressUuid = const Value.absent(),
    this.orderBy = const Value.absent(),
    this.desc = const Value.absent(),
    this.total = const Value.absent(),
    this.discount = const Value.absent(),
    this.remain = const Value.absent(),
    this.totalWeight = const Value.absent(),
    this.remainWeight = const Value.absent(),
    this.isArchive = const Value.absent(),
    this.isMark = const Value.absent(),
    this.isTemp = const Value.absent(),
    this.smsAllow = const Value.absent(),
    this.smsSent = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InvoiceCompanion.insert({
    required int id,
    required String uuid,
    required DateTime date,
    required String customerUuid,
    this.marketerUuid = const Value.absent(),
    this.addressUuid = const Value.absent(),
    this.orderBy = const Value.absent(),
    this.desc = const Value.absent(),
    this.total = const Value.absent(),
    this.discount = const Value.absent(),
    this.remain = const Value.absent(),
    this.totalWeight = const Value.absent(),
    this.remainWeight = const Value.absent(),
    this.isArchive = const Value.absent(),
    this.isMark = const Value.absent(),
    this.isTemp = const Value.absent(),
    this.smsAllow = const Value.absent(),
    this.smsSent = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       uuid = Value(uuid),
       date = Value(date),
       customerUuid = Value(customerUuid);
  static Insertable<InvoiceData> custom({
    Expression<int>? id,
    Expression<String>? uuid,
    Expression<DateTime>? date,
    Expression<String>? customerUuid,
    Expression<String>? marketerUuid,
    Expression<String>? addressUuid,
    Expression<String>? orderBy,
    Expression<String>? desc,
    Expression<double>? total,
    Expression<double>? discount,
    Expression<double>? remain,
    Expression<double>? totalWeight,
    Expression<double>? remainWeight,
    Expression<bool>? isArchive,
    Expression<bool>? isMark,
    Expression<bool>? isTemp,
    Expression<bool>? smsAllow,
    Expression<bool>? smsSent,
    Expression<int>? createdBy,
    Expression<int>? updatedBy,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (uuid != null) 'uuid': uuid,
      if (date != null) 'date': date,
      if (customerUuid != null) 'customer_uuid': customerUuid,
      if (marketerUuid != null) 'marketer_uuid': marketerUuid,
      if (addressUuid != null) 'address_uuid': addressUuid,
      if (orderBy != null) 'order_by': orderBy,
      if (desc != null) 'desc': desc,
      if (total != null) 'total': total,
      if (discount != null) 'discount': discount,
      if (remain != null) 'remain': remain,
      if (totalWeight != null) 'total_weight': totalWeight,
      if (remainWeight != null) 'remain_weight': remainWeight,
      if (isArchive != null) 'is_archive': isArchive,
      if (isMark != null) 'is_mark': isMark,
      if (isTemp != null) 'is_temp': isTemp,
      if (smsAllow != null) 'sms_allow': smsAllow,
      if (smsSent != null) 'sms_sent': smsSent,
      if (createdBy != null) 'created_by': createdBy,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InvoiceCompanion copyWith({
    Value<int>? id,
    Value<String>? uuid,
    Value<DateTime>? date,
    Value<String>? customerUuid,
    Value<String?>? marketerUuid,
    Value<String?>? addressUuid,
    Value<String?>? orderBy,
    Value<String?>? desc,
    Value<double>? total,
    Value<double>? discount,
    Value<double>? remain,
    Value<double>? totalWeight,
    Value<double>? remainWeight,
    Value<bool>? isArchive,
    Value<bool>? isMark,
    Value<bool>? isTemp,
    Value<bool>? smsAllow,
    Value<bool>? smsSent,
    Value<int?>? createdBy,
    Value<int?>? updatedBy,
    Value<DateTime?>? createdAt,
    Value<DateTime?>? updatedAt,
    Value<String>? syncStatus,
    Value<int>? rowid,
  }) {
    return InvoiceCompanion(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      date: date ?? this.date,
      customerUuid: customerUuid ?? this.customerUuid,
      marketerUuid: marketerUuid ?? this.marketerUuid,
      addressUuid: addressUuid ?? this.addressUuid,
      orderBy: orderBy ?? this.orderBy,
      desc: desc ?? this.desc,
      total: total ?? this.total,
      discount: discount ?? this.discount,
      remain: remain ?? this.remain,
      totalWeight: totalWeight ?? this.totalWeight,
      remainWeight: remainWeight ?? this.remainWeight,
      isArchive: isArchive ?? this.isArchive,
      isMark: isMark ?? this.isMark,
      isTemp: isTemp ?? this.isTemp,
      smsAllow: smsAllow ?? this.smsAllow,
      smsSent: smsSent ?? this.smsSent,
      createdBy: createdBy ?? this.createdBy,
      updatedBy: updatedBy ?? this.updatedBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (customerUuid.present) {
      map['customer_uuid'] = Variable<String>(customerUuid.value);
    }
    if (marketerUuid.present) {
      map['marketer_uuid'] = Variable<String>(marketerUuid.value);
    }
    if (addressUuid.present) {
      map['address_uuid'] = Variable<String>(addressUuid.value);
    }
    if (orderBy.present) {
      map['order_by'] = Variable<String>(orderBy.value);
    }
    if (desc.present) {
      map['desc'] = Variable<String>(desc.value);
    }
    if (total.present) {
      map['total'] = Variable<double>(total.value);
    }
    if (discount.present) {
      map['discount'] = Variable<double>(discount.value);
    }
    if (remain.present) {
      map['remain'] = Variable<double>(remain.value);
    }
    if (totalWeight.present) {
      map['total_weight'] = Variable<double>(totalWeight.value);
    }
    if (remainWeight.present) {
      map['remain_weight'] = Variable<double>(remainWeight.value);
    }
    if (isArchive.present) {
      map['is_archive'] = Variable<bool>(isArchive.value);
    }
    if (isMark.present) {
      map['is_mark'] = Variable<bool>(isMark.value);
    }
    if (isTemp.present) {
      map['is_temp'] = Variable<bool>(isTemp.value);
    }
    if (smsAllow.present) {
      map['sms_allow'] = Variable<bool>(smsAllow.value);
    }
    if (smsSent.present) {
      map['sms_sent'] = Variable<bool>(smsSent.value);
    }
    if (createdBy.present) {
      map['created_by'] = Variable<int>(createdBy.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<int>(updatedBy.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InvoiceCompanion(')
          ..write('id: $id, ')
          ..write('uuid: $uuid, ')
          ..write('date: $date, ')
          ..write('customerUuid: $customerUuid, ')
          ..write('marketerUuid: $marketerUuid, ')
          ..write('addressUuid: $addressUuid, ')
          ..write('orderBy: $orderBy, ')
          ..write('desc: $desc, ')
          ..write('total: $total, ')
          ..write('discount: $discount, ')
          ..write('remain: $remain, ')
          ..write('totalWeight: $totalWeight, ')
          ..write('remainWeight: $remainWeight, ')
          ..write('isArchive: $isArchive, ')
          ..write('isMark: $isMark, ')
          ..write('isTemp: $isTemp, ')
          ..write('smsAllow: $smsAllow, ')
          ..write('smsSent: $smsSent, ')
          ..write('createdBy: $createdBy, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InvoiceDetailTable extends InvoiceDetail
    with TableInfo<$InvoiceDetailTable, InvoiceDetailData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InvoiceDetailTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 36,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _invoiceUuidMeta = const VerificationMeta(
    'invoiceUuid',
  );
  @override
  late final GeneratedColumn<String> invoiceUuid = GeneratedColumn<String>(
    'invoice_uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'REFERENCES invoice(uuid) ON DELETE CASCADE NOT NULL',
  );
  static const VerificationMeta _wareUuidMeta = const VerificationMeta(
    'wareUuid',
  );
  @override
  late final GeneratedColumn<String> wareUuid = GeneratedColumn<String>(
    'ware_uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'REFERENCES ware(uuid) ON DELETE CASCADE NOT NULL',
  );
  static const VerificationMeta _colorUuidMeta = const VerificationMeta(
    'colorUuid',
  );
  @override
  late final GeneratedColumn<String> colorUuid = GeneratedColumn<String>(
    'color_uuid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'REFERENCES color(uuid) ON DELETE CASCADE',
  );
  static const VerificationMeta _rowMeta = const VerificationMeta('row');
  @override
  late final GeneratedColumn<int> row = GeneratedColumn<int>(
    'row',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _qtyMeta = const VerificationMeta('qty');
  @override
  late final GeneratedColumn<double> qty = GeneratedColumn<double>(
    'qty',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _priceMeta = const VerificationMeta('price');
  @override
  late final GeneratedColumn<int> price = GeneratedColumn<int>(
    'price',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _buyPriceSnapshotMeta = const VerificationMeta(
    'buyPriceSnapshot',
  );
  @override
  late final GeneratedColumn<int> buyPriceSnapshot = GeneratedColumn<int>(
    'buy_price_snapshot',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _salePriceSnapshotMeta = const VerificationMeta(
    'salePriceSnapshot',
  );
  @override
  late final GeneratedColumn<int> salePriceSnapshot = GeneratedColumn<int>(
    'sale_price_snapshot',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _wareNameSnapshotMeta = const VerificationMeta(
    'wareNameSnapshot',
  );
  @override
  late final GeneratedColumn<String> wareNameSnapshot = GeneratedColumn<String>(
    'ware_name_snapshot',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _wareUnitSnapshotMeta = const VerificationMeta(
    'wareUnitSnapshot',
  );
  @override
  late final GeneratedColumn<String> wareUnitSnapshot = GeneratedColumn<String>(
    'ware_unit_snapshot',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _wareUnitWeightSnapshotMeta =
      const VerificationMeta('wareUnitWeightSnapshot');
  @override
  late final GeneratedColumn<double> wareUnitWeightSnapshot =
      GeneratedColumn<double>(
        'ware_unit_weight_snapshot',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _wareNumberPerPackSnapshotMeta =
      const VerificationMeta('wareNumberPerPackSnapshot');
  @override
  late final GeneratedColumn<int> wareNumberPerPackSnapshot =
      GeneratedColumn<int>(
        'ware_number_per_pack_snapshot',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _wareNumberPerMeterSnapshotMeta =
      const VerificationMeta('wareNumberPerMeterSnapshot');
  @override
  late final GeneratedColumn<double> wareNumberPerMeterSnapshot =
      GeneratedColumn<double>(
        'ware_number_per_meter_snapshot',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _wareLengthSnapshotMeta =
      const VerificationMeta('wareLengthSnapshot');
  @override
  late final GeneratedColumn<double> wareLengthSnapshot =
      GeneratedColumn<double>(
        'ware_length_snapshot',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _wareWidthSnapshotMeta = const VerificationMeta(
    'wareWidthSnapshot',
  );
  @override
  late final GeneratedColumn<double> wareWidthSnapshot =
      GeneratedColumn<double>(
        'ware_width_snapshot',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _wareThicknessSnapshotMeta =
      const VerificationMeta('wareThicknessSnapshot');
  @override
  late final GeneratedColumn<double> wareThicknessSnapshot =
      GeneratedColumn<double>(
        'ware_thickness_snapshot',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isMiscellaneousMeta = const VerificationMeta(
    'isMiscellaneous',
  );
  @override
  late final GeneratedColumn<bool> isMiscellaneous = GeneratedColumn<bool>(
    'is_miscellaneous',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_miscellaneous" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(SyncStatus.pending),
  );
  @override
  List<GeneratedColumn> get $columns => [
    uuid,
    invoiceUuid,
    wareUuid,
    colorUuid,
    row,
    qty,
    price,
    buyPriceSnapshot,
    salePriceSnapshot,
    wareNameSnapshot,
    wareUnitSnapshot,
    wareUnitWeightSnapshot,
    wareNumberPerPackSnapshot,
    wareNumberPerMeterSnapshot,
    wareLengthSnapshot,
    wareWidthSnapshot,
    wareThicknessSnapshot,
    createdAt,
    updatedAt,
    isMiscellaneous,
    syncStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'invoice_detail';
  @override
  VerificationContext validateIntegrity(
    Insertable<InvoiceDetailData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    } else if (isInserting) {
      context.missing(_uuidMeta);
    }
    if (data.containsKey('invoice_uuid')) {
      context.handle(
        _invoiceUuidMeta,
        invoiceUuid.isAcceptableOrUnknown(
          data['invoice_uuid']!,
          _invoiceUuidMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_invoiceUuidMeta);
    }
    if (data.containsKey('ware_uuid')) {
      context.handle(
        _wareUuidMeta,
        wareUuid.isAcceptableOrUnknown(data['ware_uuid']!, _wareUuidMeta),
      );
    } else if (isInserting) {
      context.missing(_wareUuidMeta);
    }
    if (data.containsKey('color_uuid')) {
      context.handle(
        _colorUuidMeta,
        colorUuid.isAcceptableOrUnknown(data['color_uuid']!, _colorUuidMeta),
      );
    }
    if (data.containsKey('row')) {
      context.handle(
        _rowMeta,
        row.isAcceptableOrUnknown(data['row']!, _rowMeta),
      );
    } else if (isInserting) {
      context.missing(_rowMeta);
    }
    if (data.containsKey('qty')) {
      context.handle(
        _qtyMeta,
        qty.isAcceptableOrUnknown(data['qty']!, _qtyMeta),
      );
    } else if (isInserting) {
      context.missing(_qtyMeta);
    }
    if (data.containsKey('price')) {
      context.handle(
        _priceMeta,
        price.isAcceptableOrUnknown(data['price']!, _priceMeta),
      );
    } else if (isInserting) {
      context.missing(_priceMeta);
    }
    if (data.containsKey('buy_price_snapshot')) {
      context.handle(
        _buyPriceSnapshotMeta,
        buyPriceSnapshot.isAcceptableOrUnknown(
          data['buy_price_snapshot']!,
          _buyPriceSnapshotMeta,
        ),
      );
    }
    if (data.containsKey('sale_price_snapshot')) {
      context.handle(
        _salePriceSnapshotMeta,
        salePriceSnapshot.isAcceptableOrUnknown(
          data['sale_price_snapshot']!,
          _salePriceSnapshotMeta,
        ),
      );
    }
    if (data.containsKey('ware_name_snapshot')) {
      context.handle(
        _wareNameSnapshotMeta,
        wareNameSnapshot.isAcceptableOrUnknown(
          data['ware_name_snapshot']!,
          _wareNameSnapshotMeta,
        ),
      );
    }
    if (data.containsKey('ware_unit_snapshot')) {
      context.handle(
        _wareUnitSnapshotMeta,
        wareUnitSnapshot.isAcceptableOrUnknown(
          data['ware_unit_snapshot']!,
          _wareUnitSnapshotMeta,
        ),
      );
    }
    if (data.containsKey('ware_unit_weight_snapshot')) {
      context.handle(
        _wareUnitWeightSnapshotMeta,
        wareUnitWeightSnapshot.isAcceptableOrUnknown(
          data['ware_unit_weight_snapshot']!,
          _wareUnitWeightSnapshotMeta,
        ),
      );
    }
    if (data.containsKey('ware_number_per_pack_snapshot')) {
      context.handle(
        _wareNumberPerPackSnapshotMeta,
        wareNumberPerPackSnapshot.isAcceptableOrUnknown(
          data['ware_number_per_pack_snapshot']!,
          _wareNumberPerPackSnapshotMeta,
        ),
      );
    }
    if (data.containsKey('ware_number_per_meter_snapshot')) {
      context.handle(
        _wareNumberPerMeterSnapshotMeta,
        wareNumberPerMeterSnapshot.isAcceptableOrUnknown(
          data['ware_number_per_meter_snapshot']!,
          _wareNumberPerMeterSnapshotMeta,
        ),
      );
    }
    if (data.containsKey('ware_length_snapshot')) {
      context.handle(
        _wareLengthSnapshotMeta,
        wareLengthSnapshot.isAcceptableOrUnknown(
          data['ware_length_snapshot']!,
          _wareLengthSnapshotMeta,
        ),
      );
    }
    if (data.containsKey('ware_width_snapshot')) {
      context.handle(
        _wareWidthSnapshotMeta,
        wareWidthSnapshot.isAcceptableOrUnknown(
          data['ware_width_snapshot']!,
          _wareWidthSnapshotMeta,
        ),
      );
    }
    if (data.containsKey('ware_thickness_snapshot')) {
      context.handle(
        _wareThicknessSnapshotMeta,
        wareThicknessSnapshot.isAcceptableOrUnknown(
          data['ware_thickness_snapshot']!,
          _wareThicknessSnapshotMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('is_miscellaneous')) {
      context.handle(
        _isMiscellaneousMeta,
        isMiscellaneous.isAcceptableOrUnknown(
          data['is_miscellaneous']!,
          _isMiscellaneousMeta,
        ),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {uuid};
  @override
  InvoiceDetailData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InvoiceDetailData(
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      invoiceUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}invoice_uuid'],
      )!,
      wareUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ware_uuid'],
      )!,
      colorUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color_uuid'],
      ),
      row: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}row'],
      )!,
      qty: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}qty'],
      )!,
      price: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}price'],
      )!,
      buyPriceSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}buy_price_snapshot'],
      ),
      salePriceSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sale_price_snapshot'],
      ),
      wareNameSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ware_name_snapshot'],
      ),
      wareUnitSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ware_unit_snapshot'],
      ),
      wareUnitWeightSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}ware_unit_weight_snapshot'],
      ),
      wareNumberPerPackSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ware_number_per_pack_snapshot'],
      ),
      wareNumberPerMeterSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}ware_number_per_meter_snapshot'],
      ),
      wareLengthSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}ware_length_snapshot'],
      ),
      wareWidthSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}ware_width_snapshot'],
      ),
      wareThicknessSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}ware_thickness_snapshot'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      isMiscellaneous: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_miscellaneous'],
      )!,
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
    );
  }

  @override
  $InvoiceDetailTable createAlias(String alias) {
    return $InvoiceDetailTable(attachedDatabase, alias);
  }
}

class InvoiceDetailData extends DataClass
    implements Insertable<InvoiceDetailData> {
  final String uuid;
  final String invoiceUuid;
  final String wareUuid;
  final String? colorUuid;
  final int row;
  final double qty;
  final int price;
  final int? buyPriceSnapshot;
  final int? salePriceSnapshot;
  final String? wareNameSnapshot;
  final String? wareUnitSnapshot;
  final double? wareUnitWeightSnapshot;
  final int? wareNumberPerPackSnapshot;
  final double? wareNumberPerMeterSnapshot;
  final double? wareLengthSnapshot;
  final double? wareWidthSnapshot;
  final double? wareThicknessSnapshot;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final bool isMiscellaneous;
  final String syncStatus;
  const InvoiceDetailData({
    required this.uuid,
    required this.invoiceUuid,
    required this.wareUuid,
    this.colorUuid,
    required this.row,
    required this.qty,
    required this.price,
    this.buyPriceSnapshot,
    this.salePriceSnapshot,
    this.wareNameSnapshot,
    this.wareUnitSnapshot,
    this.wareUnitWeightSnapshot,
    this.wareNumberPerPackSnapshot,
    this.wareNumberPerMeterSnapshot,
    this.wareLengthSnapshot,
    this.wareWidthSnapshot,
    this.wareThicknessSnapshot,
    this.createdAt,
    this.updatedAt,
    required this.isMiscellaneous,
    required this.syncStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uuid'] = Variable<String>(uuid);
    map['invoice_uuid'] = Variable<String>(invoiceUuid);
    map['ware_uuid'] = Variable<String>(wareUuid);
    if (!nullToAbsent || colorUuid != null) {
      map['color_uuid'] = Variable<String>(colorUuid);
    }
    map['row'] = Variable<int>(row);
    map['qty'] = Variable<double>(qty);
    map['price'] = Variable<int>(price);
    if (!nullToAbsent || buyPriceSnapshot != null) {
      map['buy_price_snapshot'] = Variable<int>(buyPriceSnapshot);
    }
    if (!nullToAbsent || salePriceSnapshot != null) {
      map['sale_price_snapshot'] = Variable<int>(salePriceSnapshot);
    }
    if (!nullToAbsent || wareNameSnapshot != null) {
      map['ware_name_snapshot'] = Variable<String>(wareNameSnapshot);
    }
    if (!nullToAbsent || wareUnitSnapshot != null) {
      map['ware_unit_snapshot'] = Variable<String>(wareUnitSnapshot);
    }
    if (!nullToAbsent || wareUnitWeightSnapshot != null) {
      map['ware_unit_weight_snapshot'] = Variable<double>(
        wareUnitWeightSnapshot,
      );
    }
    if (!nullToAbsent || wareNumberPerPackSnapshot != null) {
      map['ware_number_per_pack_snapshot'] = Variable<int>(
        wareNumberPerPackSnapshot,
      );
    }
    if (!nullToAbsent || wareNumberPerMeterSnapshot != null) {
      map['ware_number_per_meter_snapshot'] = Variable<double>(
        wareNumberPerMeterSnapshot,
      );
    }
    if (!nullToAbsent || wareLengthSnapshot != null) {
      map['ware_length_snapshot'] = Variable<double>(wareLengthSnapshot);
    }
    if (!nullToAbsent || wareWidthSnapshot != null) {
      map['ware_width_snapshot'] = Variable<double>(wareWidthSnapshot);
    }
    if (!nullToAbsent || wareThicknessSnapshot != null) {
      map['ware_thickness_snapshot'] = Variable<double>(wareThicknessSnapshot);
    }
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<DateTime>(createdAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    map['is_miscellaneous'] = Variable<bool>(isMiscellaneous);
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  InvoiceDetailCompanion toCompanion(bool nullToAbsent) {
    return InvoiceDetailCompanion(
      uuid: Value(uuid),
      invoiceUuid: Value(invoiceUuid),
      wareUuid: Value(wareUuid),
      colorUuid: colorUuid == null && nullToAbsent
          ? const Value.absent()
          : Value(colorUuid),
      row: Value(row),
      qty: Value(qty),
      price: Value(price),
      buyPriceSnapshot: buyPriceSnapshot == null && nullToAbsent
          ? const Value.absent()
          : Value(buyPriceSnapshot),
      salePriceSnapshot: salePriceSnapshot == null && nullToAbsent
          ? const Value.absent()
          : Value(salePriceSnapshot),
      wareNameSnapshot: wareNameSnapshot == null && nullToAbsent
          ? const Value.absent()
          : Value(wareNameSnapshot),
      wareUnitSnapshot: wareUnitSnapshot == null && nullToAbsent
          ? const Value.absent()
          : Value(wareUnitSnapshot),
      wareUnitWeightSnapshot: wareUnitWeightSnapshot == null && nullToAbsent
          ? const Value.absent()
          : Value(wareUnitWeightSnapshot),
      wareNumberPerPackSnapshot:
          wareNumberPerPackSnapshot == null && nullToAbsent
          ? const Value.absent()
          : Value(wareNumberPerPackSnapshot),
      wareNumberPerMeterSnapshot:
          wareNumberPerMeterSnapshot == null && nullToAbsent
          ? const Value.absent()
          : Value(wareNumberPerMeterSnapshot),
      wareLengthSnapshot: wareLengthSnapshot == null && nullToAbsent
          ? const Value.absent()
          : Value(wareLengthSnapshot),
      wareWidthSnapshot: wareWidthSnapshot == null && nullToAbsent
          ? const Value.absent()
          : Value(wareWidthSnapshot),
      wareThicknessSnapshot: wareThicknessSnapshot == null && nullToAbsent
          ? const Value.absent()
          : Value(wareThicknessSnapshot),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      isMiscellaneous: Value(isMiscellaneous),
      syncStatus: Value(syncStatus),
    );
  }

  factory InvoiceDetailData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InvoiceDetailData(
      uuid: serializer.fromJson<String>(json['uuid']),
      invoiceUuid: serializer.fromJson<String>(json['invoiceUuid']),
      wareUuid: serializer.fromJson<String>(json['wareUuid']),
      colorUuid: serializer.fromJson<String?>(json['colorUuid']),
      row: serializer.fromJson<int>(json['row']),
      qty: serializer.fromJson<double>(json['qty']),
      price: serializer.fromJson<int>(json['price']),
      buyPriceSnapshot: serializer.fromJson<int?>(json['buyPriceSnapshot']),
      salePriceSnapshot: serializer.fromJson<int?>(json['salePriceSnapshot']),
      wareNameSnapshot: serializer.fromJson<String?>(json['wareNameSnapshot']),
      wareUnitSnapshot: serializer.fromJson<String?>(json['wareUnitSnapshot']),
      wareUnitWeightSnapshot: serializer.fromJson<double?>(
        json['wareUnitWeightSnapshot'],
      ),
      wareNumberPerPackSnapshot: serializer.fromJson<int?>(
        json['wareNumberPerPackSnapshot'],
      ),
      wareNumberPerMeterSnapshot: serializer.fromJson<double?>(
        json['wareNumberPerMeterSnapshot'],
      ),
      wareLengthSnapshot: serializer.fromJson<double?>(
        json['wareLengthSnapshot'],
      ),
      wareWidthSnapshot: serializer.fromJson<double?>(
        json['wareWidthSnapshot'],
      ),
      wareThicknessSnapshot: serializer.fromJson<double?>(
        json['wareThicknessSnapshot'],
      ),
      createdAt: serializer.fromJson<DateTime?>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      isMiscellaneous: serializer.fromJson<bool>(json['isMiscellaneous']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uuid': serializer.toJson<String>(uuid),
      'invoiceUuid': serializer.toJson<String>(invoiceUuid),
      'wareUuid': serializer.toJson<String>(wareUuid),
      'colorUuid': serializer.toJson<String?>(colorUuid),
      'row': serializer.toJson<int>(row),
      'qty': serializer.toJson<double>(qty),
      'price': serializer.toJson<int>(price),
      'buyPriceSnapshot': serializer.toJson<int?>(buyPriceSnapshot),
      'salePriceSnapshot': serializer.toJson<int?>(salePriceSnapshot),
      'wareNameSnapshot': serializer.toJson<String?>(wareNameSnapshot),
      'wareUnitSnapshot': serializer.toJson<String?>(wareUnitSnapshot),
      'wareUnitWeightSnapshot': serializer.toJson<double?>(
        wareUnitWeightSnapshot,
      ),
      'wareNumberPerPackSnapshot': serializer.toJson<int?>(
        wareNumberPerPackSnapshot,
      ),
      'wareNumberPerMeterSnapshot': serializer.toJson<double?>(
        wareNumberPerMeterSnapshot,
      ),
      'wareLengthSnapshot': serializer.toJson<double?>(wareLengthSnapshot),
      'wareWidthSnapshot': serializer.toJson<double?>(wareWidthSnapshot),
      'wareThicknessSnapshot': serializer.toJson<double?>(
        wareThicknessSnapshot,
      ),
      'createdAt': serializer.toJson<DateTime?>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'isMiscellaneous': serializer.toJson<bool>(isMiscellaneous),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  InvoiceDetailData copyWith({
    String? uuid,
    String? invoiceUuid,
    String? wareUuid,
    Value<String?> colorUuid = const Value.absent(),
    int? row,
    double? qty,
    int? price,
    Value<int?> buyPriceSnapshot = const Value.absent(),
    Value<int?> salePriceSnapshot = const Value.absent(),
    Value<String?> wareNameSnapshot = const Value.absent(),
    Value<String?> wareUnitSnapshot = const Value.absent(),
    Value<double?> wareUnitWeightSnapshot = const Value.absent(),
    Value<int?> wareNumberPerPackSnapshot = const Value.absent(),
    Value<double?> wareNumberPerMeterSnapshot = const Value.absent(),
    Value<double?> wareLengthSnapshot = const Value.absent(),
    Value<double?> wareWidthSnapshot = const Value.absent(),
    Value<double?> wareThicknessSnapshot = const Value.absent(),
    Value<DateTime?> createdAt = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
    bool? isMiscellaneous,
    String? syncStatus,
  }) => InvoiceDetailData(
    uuid: uuid ?? this.uuid,
    invoiceUuid: invoiceUuid ?? this.invoiceUuid,
    wareUuid: wareUuid ?? this.wareUuid,
    colorUuid: colorUuid.present ? colorUuid.value : this.colorUuid,
    row: row ?? this.row,
    qty: qty ?? this.qty,
    price: price ?? this.price,
    buyPriceSnapshot: buyPriceSnapshot.present
        ? buyPriceSnapshot.value
        : this.buyPriceSnapshot,
    salePriceSnapshot: salePriceSnapshot.present
        ? salePriceSnapshot.value
        : this.salePriceSnapshot,
    wareNameSnapshot: wareNameSnapshot.present
        ? wareNameSnapshot.value
        : this.wareNameSnapshot,
    wareUnitSnapshot: wareUnitSnapshot.present
        ? wareUnitSnapshot.value
        : this.wareUnitSnapshot,
    wareUnitWeightSnapshot: wareUnitWeightSnapshot.present
        ? wareUnitWeightSnapshot.value
        : this.wareUnitWeightSnapshot,
    wareNumberPerPackSnapshot: wareNumberPerPackSnapshot.present
        ? wareNumberPerPackSnapshot.value
        : this.wareNumberPerPackSnapshot,
    wareNumberPerMeterSnapshot: wareNumberPerMeterSnapshot.present
        ? wareNumberPerMeterSnapshot.value
        : this.wareNumberPerMeterSnapshot,
    wareLengthSnapshot: wareLengthSnapshot.present
        ? wareLengthSnapshot.value
        : this.wareLengthSnapshot,
    wareWidthSnapshot: wareWidthSnapshot.present
        ? wareWidthSnapshot.value
        : this.wareWidthSnapshot,
    wareThicknessSnapshot: wareThicknessSnapshot.present
        ? wareThicknessSnapshot.value
        : this.wareThicknessSnapshot,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    isMiscellaneous: isMiscellaneous ?? this.isMiscellaneous,
    syncStatus: syncStatus ?? this.syncStatus,
  );
  InvoiceDetailData copyWithCompanion(InvoiceDetailCompanion data) {
    return InvoiceDetailData(
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      invoiceUuid: data.invoiceUuid.present
          ? data.invoiceUuid.value
          : this.invoiceUuid,
      wareUuid: data.wareUuid.present ? data.wareUuid.value : this.wareUuid,
      colorUuid: data.colorUuid.present ? data.colorUuid.value : this.colorUuid,
      row: data.row.present ? data.row.value : this.row,
      qty: data.qty.present ? data.qty.value : this.qty,
      price: data.price.present ? data.price.value : this.price,
      buyPriceSnapshot: data.buyPriceSnapshot.present
          ? data.buyPriceSnapshot.value
          : this.buyPriceSnapshot,
      salePriceSnapshot: data.salePriceSnapshot.present
          ? data.salePriceSnapshot.value
          : this.salePriceSnapshot,
      wareNameSnapshot: data.wareNameSnapshot.present
          ? data.wareNameSnapshot.value
          : this.wareNameSnapshot,
      wareUnitSnapshot: data.wareUnitSnapshot.present
          ? data.wareUnitSnapshot.value
          : this.wareUnitSnapshot,
      wareUnitWeightSnapshot: data.wareUnitWeightSnapshot.present
          ? data.wareUnitWeightSnapshot.value
          : this.wareUnitWeightSnapshot,
      wareNumberPerPackSnapshot: data.wareNumberPerPackSnapshot.present
          ? data.wareNumberPerPackSnapshot.value
          : this.wareNumberPerPackSnapshot,
      wareNumberPerMeterSnapshot: data.wareNumberPerMeterSnapshot.present
          ? data.wareNumberPerMeterSnapshot.value
          : this.wareNumberPerMeterSnapshot,
      wareLengthSnapshot: data.wareLengthSnapshot.present
          ? data.wareLengthSnapshot.value
          : this.wareLengthSnapshot,
      wareWidthSnapshot: data.wareWidthSnapshot.present
          ? data.wareWidthSnapshot.value
          : this.wareWidthSnapshot,
      wareThicknessSnapshot: data.wareThicknessSnapshot.present
          ? data.wareThicknessSnapshot.value
          : this.wareThicknessSnapshot,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      isMiscellaneous: data.isMiscellaneous.present
          ? data.isMiscellaneous.value
          : this.isMiscellaneous,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InvoiceDetailData(')
          ..write('uuid: $uuid, ')
          ..write('invoiceUuid: $invoiceUuid, ')
          ..write('wareUuid: $wareUuid, ')
          ..write('colorUuid: $colorUuid, ')
          ..write('row: $row, ')
          ..write('qty: $qty, ')
          ..write('price: $price, ')
          ..write('buyPriceSnapshot: $buyPriceSnapshot, ')
          ..write('salePriceSnapshot: $salePriceSnapshot, ')
          ..write('wareNameSnapshot: $wareNameSnapshot, ')
          ..write('wareUnitSnapshot: $wareUnitSnapshot, ')
          ..write('wareUnitWeightSnapshot: $wareUnitWeightSnapshot, ')
          ..write('wareNumberPerPackSnapshot: $wareNumberPerPackSnapshot, ')
          ..write('wareNumberPerMeterSnapshot: $wareNumberPerMeterSnapshot, ')
          ..write('wareLengthSnapshot: $wareLengthSnapshot, ')
          ..write('wareWidthSnapshot: $wareWidthSnapshot, ')
          ..write('wareThicknessSnapshot: $wareThicknessSnapshot, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('isMiscellaneous: $isMiscellaneous, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    uuid,
    invoiceUuid,
    wareUuid,
    colorUuid,
    row,
    qty,
    price,
    buyPriceSnapshot,
    salePriceSnapshot,
    wareNameSnapshot,
    wareUnitSnapshot,
    wareUnitWeightSnapshot,
    wareNumberPerPackSnapshot,
    wareNumberPerMeterSnapshot,
    wareLengthSnapshot,
    wareWidthSnapshot,
    wareThicknessSnapshot,
    createdAt,
    updatedAt,
    isMiscellaneous,
    syncStatus,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InvoiceDetailData &&
          other.uuid == this.uuid &&
          other.invoiceUuid == this.invoiceUuid &&
          other.wareUuid == this.wareUuid &&
          other.colorUuid == this.colorUuid &&
          other.row == this.row &&
          other.qty == this.qty &&
          other.price == this.price &&
          other.buyPriceSnapshot == this.buyPriceSnapshot &&
          other.salePriceSnapshot == this.salePriceSnapshot &&
          other.wareNameSnapshot == this.wareNameSnapshot &&
          other.wareUnitSnapshot == this.wareUnitSnapshot &&
          other.wareUnitWeightSnapshot == this.wareUnitWeightSnapshot &&
          other.wareNumberPerPackSnapshot == this.wareNumberPerPackSnapshot &&
          other.wareNumberPerMeterSnapshot == this.wareNumberPerMeterSnapshot &&
          other.wareLengthSnapshot == this.wareLengthSnapshot &&
          other.wareWidthSnapshot == this.wareWidthSnapshot &&
          other.wareThicknessSnapshot == this.wareThicknessSnapshot &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.isMiscellaneous == this.isMiscellaneous &&
          other.syncStatus == this.syncStatus);
}

class InvoiceDetailCompanion extends UpdateCompanion<InvoiceDetailData> {
  final Value<String> uuid;
  final Value<String> invoiceUuid;
  final Value<String> wareUuid;
  final Value<String?> colorUuid;
  final Value<int> row;
  final Value<double> qty;
  final Value<int> price;
  final Value<int?> buyPriceSnapshot;
  final Value<int?> salePriceSnapshot;
  final Value<String?> wareNameSnapshot;
  final Value<String?> wareUnitSnapshot;
  final Value<double?> wareUnitWeightSnapshot;
  final Value<int?> wareNumberPerPackSnapshot;
  final Value<double?> wareNumberPerMeterSnapshot;
  final Value<double?> wareLengthSnapshot;
  final Value<double?> wareWidthSnapshot;
  final Value<double?> wareThicknessSnapshot;
  final Value<DateTime?> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<bool> isMiscellaneous;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const InvoiceDetailCompanion({
    this.uuid = const Value.absent(),
    this.invoiceUuid = const Value.absent(),
    this.wareUuid = const Value.absent(),
    this.colorUuid = const Value.absent(),
    this.row = const Value.absent(),
    this.qty = const Value.absent(),
    this.price = const Value.absent(),
    this.buyPriceSnapshot = const Value.absent(),
    this.salePriceSnapshot = const Value.absent(),
    this.wareNameSnapshot = const Value.absent(),
    this.wareUnitSnapshot = const Value.absent(),
    this.wareUnitWeightSnapshot = const Value.absent(),
    this.wareNumberPerPackSnapshot = const Value.absent(),
    this.wareNumberPerMeterSnapshot = const Value.absent(),
    this.wareLengthSnapshot = const Value.absent(),
    this.wareWidthSnapshot = const Value.absent(),
    this.wareThicknessSnapshot = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.isMiscellaneous = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InvoiceDetailCompanion.insert({
    required String uuid,
    required String invoiceUuid,
    required String wareUuid,
    this.colorUuid = const Value.absent(),
    required int row,
    required double qty,
    required int price,
    this.buyPriceSnapshot = const Value.absent(),
    this.salePriceSnapshot = const Value.absent(),
    this.wareNameSnapshot = const Value.absent(),
    this.wareUnitSnapshot = const Value.absent(),
    this.wareUnitWeightSnapshot = const Value.absent(),
    this.wareNumberPerPackSnapshot = const Value.absent(),
    this.wareNumberPerMeterSnapshot = const Value.absent(),
    this.wareLengthSnapshot = const Value.absent(),
    this.wareWidthSnapshot = const Value.absent(),
    this.wareThicknessSnapshot = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.isMiscellaneous = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : uuid = Value(uuid),
       invoiceUuid = Value(invoiceUuid),
       wareUuid = Value(wareUuid),
       row = Value(row),
       qty = Value(qty),
       price = Value(price);
  static Insertable<InvoiceDetailData> custom({
    Expression<String>? uuid,
    Expression<String>? invoiceUuid,
    Expression<String>? wareUuid,
    Expression<String>? colorUuid,
    Expression<int>? row,
    Expression<double>? qty,
    Expression<int>? price,
    Expression<int>? buyPriceSnapshot,
    Expression<int>? salePriceSnapshot,
    Expression<String>? wareNameSnapshot,
    Expression<String>? wareUnitSnapshot,
    Expression<double>? wareUnitWeightSnapshot,
    Expression<int>? wareNumberPerPackSnapshot,
    Expression<double>? wareNumberPerMeterSnapshot,
    Expression<double>? wareLengthSnapshot,
    Expression<double>? wareWidthSnapshot,
    Expression<double>? wareThicknessSnapshot,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<bool>? isMiscellaneous,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (uuid != null) 'uuid': uuid,
      if (invoiceUuid != null) 'invoice_uuid': invoiceUuid,
      if (wareUuid != null) 'ware_uuid': wareUuid,
      if (colorUuid != null) 'color_uuid': colorUuid,
      if (row != null) 'row': row,
      if (qty != null) 'qty': qty,
      if (price != null) 'price': price,
      if (buyPriceSnapshot != null) 'buy_price_snapshot': buyPriceSnapshot,
      if (salePriceSnapshot != null) 'sale_price_snapshot': salePriceSnapshot,
      if (wareNameSnapshot != null) 'ware_name_snapshot': wareNameSnapshot,
      if (wareUnitSnapshot != null) 'ware_unit_snapshot': wareUnitSnapshot,
      if (wareUnitWeightSnapshot != null)
        'ware_unit_weight_snapshot': wareUnitWeightSnapshot,
      if (wareNumberPerPackSnapshot != null)
        'ware_number_per_pack_snapshot': wareNumberPerPackSnapshot,
      if (wareNumberPerMeterSnapshot != null)
        'ware_number_per_meter_snapshot': wareNumberPerMeterSnapshot,
      if (wareLengthSnapshot != null)
        'ware_length_snapshot': wareLengthSnapshot,
      if (wareWidthSnapshot != null) 'ware_width_snapshot': wareWidthSnapshot,
      if (wareThicknessSnapshot != null)
        'ware_thickness_snapshot': wareThicknessSnapshot,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (isMiscellaneous != null) 'is_miscellaneous': isMiscellaneous,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InvoiceDetailCompanion copyWith({
    Value<String>? uuid,
    Value<String>? invoiceUuid,
    Value<String>? wareUuid,
    Value<String?>? colorUuid,
    Value<int>? row,
    Value<double>? qty,
    Value<int>? price,
    Value<int?>? buyPriceSnapshot,
    Value<int?>? salePriceSnapshot,
    Value<String?>? wareNameSnapshot,
    Value<String?>? wareUnitSnapshot,
    Value<double?>? wareUnitWeightSnapshot,
    Value<int?>? wareNumberPerPackSnapshot,
    Value<double?>? wareNumberPerMeterSnapshot,
    Value<double?>? wareLengthSnapshot,
    Value<double?>? wareWidthSnapshot,
    Value<double?>? wareThicknessSnapshot,
    Value<DateTime?>? createdAt,
    Value<DateTime?>? updatedAt,
    Value<bool>? isMiscellaneous,
    Value<String>? syncStatus,
    Value<int>? rowid,
  }) {
    return InvoiceDetailCompanion(
      uuid: uuid ?? this.uuid,
      invoiceUuid: invoiceUuid ?? this.invoiceUuid,
      wareUuid: wareUuid ?? this.wareUuid,
      colorUuid: colorUuid ?? this.colorUuid,
      row: row ?? this.row,
      qty: qty ?? this.qty,
      price: price ?? this.price,
      buyPriceSnapshot: buyPriceSnapshot ?? this.buyPriceSnapshot,
      salePriceSnapshot: salePriceSnapshot ?? this.salePriceSnapshot,
      wareNameSnapshot: wareNameSnapshot ?? this.wareNameSnapshot,
      wareUnitSnapshot: wareUnitSnapshot ?? this.wareUnitSnapshot,
      wareUnitWeightSnapshot:
          wareUnitWeightSnapshot ?? this.wareUnitWeightSnapshot,
      wareNumberPerPackSnapshot:
          wareNumberPerPackSnapshot ?? this.wareNumberPerPackSnapshot,
      wareNumberPerMeterSnapshot:
          wareNumberPerMeterSnapshot ?? this.wareNumberPerMeterSnapshot,
      wareLengthSnapshot: wareLengthSnapshot ?? this.wareLengthSnapshot,
      wareWidthSnapshot: wareWidthSnapshot ?? this.wareWidthSnapshot,
      wareThicknessSnapshot:
          wareThicknessSnapshot ?? this.wareThicknessSnapshot,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isMiscellaneous: isMiscellaneous ?? this.isMiscellaneous,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (invoiceUuid.present) {
      map['invoice_uuid'] = Variable<String>(invoiceUuid.value);
    }
    if (wareUuid.present) {
      map['ware_uuid'] = Variable<String>(wareUuid.value);
    }
    if (colorUuid.present) {
      map['color_uuid'] = Variable<String>(colorUuid.value);
    }
    if (row.present) {
      map['row'] = Variable<int>(row.value);
    }
    if (qty.present) {
      map['qty'] = Variable<double>(qty.value);
    }
    if (price.present) {
      map['price'] = Variable<int>(price.value);
    }
    if (buyPriceSnapshot.present) {
      map['buy_price_snapshot'] = Variable<int>(buyPriceSnapshot.value);
    }
    if (salePriceSnapshot.present) {
      map['sale_price_snapshot'] = Variable<int>(salePriceSnapshot.value);
    }
    if (wareNameSnapshot.present) {
      map['ware_name_snapshot'] = Variable<String>(wareNameSnapshot.value);
    }
    if (wareUnitSnapshot.present) {
      map['ware_unit_snapshot'] = Variable<String>(wareUnitSnapshot.value);
    }
    if (wareUnitWeightSnapshot.present) {
      map['ware_unit_weight_snapshot'] = Variable<double>(
        wareUnitWeightSnapshot.value,
      );
    }
    if (wareNumberPerPackSnapshot.present) {
      map['ware_number_per_pack_snapshot'] = Variable<int>(
        wareNumberPerPackSnapshot.value,
      );
    }
    if (wareNumberPerMeterSnapshot.present) {
      map['ware_number_per_meter_snapshot'] = Variable<double>(
        wareNumberPerMeterSnapshot.value,
      );
    }
    if (wareLengthSnapshot.present) {
      map['ware_length_snapshot'] = Variable<double>(wareLengthSnapshot.value);
    }
    if (wareWidthSnapshot.present) {
      map['ware_width_snapshot'] = Variable<double>(wareWidthSnapshot.value);
    }
    if (wareThicknessSnapshot.present) {
      map['ware_thickness_snapshot'] = Variable<double>(
        wareThicknessSnapshot.value,
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (isMiscellaneous.present) {
      map['is_miscellaneous'] = Variable<bool>(isMiscellaneous.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InvoiceDetailCompanion(')
          ..write('uuid: $uuid, ')
          ..write('invoiceUuid: $invoiceUuid, ')
          ..write('wareUuid: $wareUuid, ')
          ..write('colorUuid: $colorUuid, ')
          ..write('row: $row, ')
          ..write('qty: $qty, ')
          ..write('price: $price, ')
          ..write('buyPriceSnapshot: $buyPriceSnapshot, ')
          ..write('salePriceSnapshot: $salePriceSnapshot, ')
          ..write('wareNameSnapshot: $wareNameSnapshot, ')
          ..write('wareUnitSnapshot: $wareUnitSnapshot, ')
          ..write('wareUnitWeightSnapshot: $wareUnitWeightSnapshot, ')
          ..write('wareNumberPerPackSnapshot: $wareNumberPerPackSnapshot, ')
          ..write('wareNumberPerMeterSnapshot: $wareNumberPerMeterSnapshot, ')
          ..write('wareLengthSnapshot: $wareLengthSnapshot, ')
          ..write('wareWidthSnapshot: $wareWidthSnapshot, ')
          ..write('wareThicknessSnapshot: $wareThicknessSnapshot, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('isMiscellaneous: $isMiscellaneous, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReturnedTable extends Returned
    with TableInfo<$ReturnedTable, ReturnedData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReturnedTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 36,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _customerUuidMeta = const VerificationMeta(
    'customerUuid',
  );
  @override
  late final GeneratedColumn<String> customerUuid = GeneratedColumn<String>(
    'customer_uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'REFERENCES person(uuid) ON DELETE CASCADE',
  );
  static const VerificationMeta _supplierUuidMeta = const VerificationMeta(
    'supplierUuid',
  );
  @override
  late final GeneratedColumn<String> supplierUuid = GeneratedColumn<String>(
    'supplier_uuid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'REFERENCES person(uuid) ON DELETE CASCADE',
  );
  static const VerificationMeta _invoiceUuidMeta = const VerificationMeta(
    'invoiceUuid',
  );
  @override
  late final GeneratedColumn<String> invoiceUuid = GeneratedColumn<String>(
    'invoice_uuid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'REFERENCES invoice(uuid) ON DELETE CASCADE',
  );
  static const VerificationMeta _submitDetailsUuidMeta = const VerificationMeta(
    'submitDetailsUuid',
  );
  @override
  late final GeneratedColumn<String> submitDetailsUuid =
      GeneratedColumn<String>(
        'submit_details_uuid',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        $customConstraints: 'REFERENCES submitDetail(uuid) ON DELETE CASCADE',
      );
  static const VerificationMeta _wareUuidMeta = const VerificationMeta(
    'wareUuid',
  );
  @override
  late final GeneratedColumn<String> wareUuid = GeneratedColumn<String>(
    'ware_uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'REFERENCES ware(uuid) ON DELETE CASCADE NOT NULL',
  );
  static const VerificationMeta _colorUuidMeta = const VerificationMeta(
    'colorUuid',
  );
  @override
  late final GeneratedColumn<String> colorUuid = GeneratedColumn<String>(
    'color_uuid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'REFERENCES color(uuid) ON DELETE CASCADE',
  );
  static const VerificationMeta _qtyMeta = const VerificationMeta('qty');
  @override
  late final GeneratedColumn<double> qty = GeneratedColumn<double>(
    'qty',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _priceMeta = const VerificationMeta('price');
  @override
  late final GeneratedColumn<int> price = GeneratedColumn<int>(
    'price',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weightMeta = const VerificationMeta('weight');
  @override
  late final GeneratedColumn<double> weight = GeneratedColumn<double>(
    'weight',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: Constant(0),
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<int> type = GeneratedColumn<int>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descMeta = const VerificationMeta('desc');
  @override
  late final GeneratedColumn<String> desc = GeneratedColumn<String>(
    'desc',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _remainMeta = const VerificationMeta('remain');
  @override
  late final GeneratedColumn<double> remain = GeneratedColumn<double>(
    'remain',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: Constant(0),
  );
  static const VerificationMeta _isTempMeta = const VerificationMeta('isTemp');
  @override
  late final GeneratedColumn<bool> isTemp = GeneratedColumn<bool>(
    'is_temp',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_temp" IN (0, 1))',
    ),
    defaultValue: Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(SyncStatus.pending),
  );
  @override
  List<GeneratedColumn> get $columns => [
    uuid,
    customerUuid,
    supplierUuid,
    invoiceUuid,
    submitDetailsUuid,
    wareUuid,
    colorUuid,
    qty,
    price,
    weight,
    type,
    desc,
    date,
    remain,
    isTemp,
    createdAt,
    updatedAt,
    syncStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'returned';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReturnedData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    } else if (isInserting) {
      context.missing(_uuidMeta);
    }
    if (data.containsKey('customer_uuid')) {
      context.handle(
        _customerUuidMeta,
        customerUuid.isAcceptableOrUnknown(
          data['customer_uuid']!,
          _customerUuidMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_customerUuidMeta);
    }
    if (data.containsKey('supplier_uuid')) {
      context.handle(
        _supplierUuidMeta,
        supplierUuid.isAcceptableOrUnknown(
          data['supplier_uuid']!,
          _supplierUuidMeta,
        ),
      );
    }
    if (data.containsKey('invoice_uuid')) {
      context.handle(
        _invoiceUuidMeta,
        invoiceUuid.isAcceptableOrUnknown(
          data['invoice_uuid']!,
          _invoiceUuidMeta,
        ),
      );
    }
    if (data.containsKey('submit_details_uuid')) {
      context.handle(
        _submitDetailsUuidMeta,
        submitDetailsUuid.isAcceptableOrUnknown(
          data['submit_details_uuid']!,
          _submitDetailsUuidMeta,
        ),
      );
    }
    if (data.containsKey('ware_uuid')) {
      context.handle(
        _wareUuidMeta,
        wareUuid.isAcceptableOrUnknown(data['ware_uuid']!, _wareUuidMeta),
      );
    } else if (isInserting) {
      context.missing(_wareUuidMeta);
    }
    if (data.containsKey('color_uuid')) {
      context.handle(
        _colorUuidMeta,
        colorUuid.isAcceptableOrUnknown(data['color_uuid']!, _colorUuidMeta),
      );
    }
    if (data.containsKey('qty')) {
      context.handle(
        _qtyMeta,
        qty.isAcceptableOrUnknown(data['qty']!, _qtyMeta),
      );
    } else if (isInserting) {
      context.missing(_qtyMeta);
    }
    if (data.containsKey('price')) {
      context.handle(
        _priceMeta,
        price.isAcceptableOrUnknown(data['price']!, _priceMeta),
      );
    } else if (isInserting) {
      context.missing(_priceMeta);
    }
    if (data.containsKey('weight')) {
      context.handle(
        _weightMeta,
        weight.isAcceptableOrUnknown(data['weight']!, _weightMeta),
      );
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('desc')) {
      context.handle(
        _descMeta,
        desc.isAcceptableOrUnknown(data['desc']!, _descMeta),
      );
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('remain')) {
      context.handle(
        _remainMeta,
        remain.isAcceptableOrUnknown(data['remain']!, _remainMeta),
      );
    }
    if (data.containsKey('is_temp')) {
      context.handle(
        _isTempMeta,
        isTemp.isAcceptableOrUnknown(data['is_temp']!, _isTempMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {uuid};
  @override
  ReturnedData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReturnedData(
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      customerUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_uuid'],
      )!,
      supplierUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}supplier_uuid'],
      ),
      invoiceUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}invoice_uuid'],
      ),
      submitDetailsUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}submit_details_uuid'],
      ),
      wareUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ware_uuid'],
      )!,
      colorUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color_uuid'],
      ),
      qty: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}qty'],
      )!,
      price: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}price'],
      )!,
      weight: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}type'],
      )!,
      desc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}desc'],
      ),
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      remain: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}remain'],
      )!,
      isTemp: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_temp'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
    );
  }

  @override
  $ReturnedTable createAlias(String alias) {
    return $ReturnedTable(attachedDatabase, alias);
  }
}

class ReturnedData extends DataClass implements Insertable<ReturnedData> {
  final String uuid;
  final String customerUuid;
  final String? supplierUuid;
  final String? invoiceUuid;
  final String? submitDetailsUuid;
  final String wareUuid;
  final String? colorUuid;
  final double qty;
  final int price;
  final double weight;
  final int type;
  final String? desc;
  final DateTime date;
  final double remain;
  final bool isTemp;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String syncStatus;
  const ReturnedData({
    required this.uuid,
    required this.customerUuid,
    this.supplierUuid,
    this.invoiceUuid,
    this.submitDetailsUuid,
    required this.wareUuid,
    this.colorUuid,
    required this.qty,
    required this.price,
    required this.weight,
    required this.type,
    this.desc,
    required this.date,
    required this.remain,
    required this.isTemp,
    this.createdAt,
    this.updatedAt,
    required this.syncStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uuid'] = Variable<String>(uuid);
    map['customer_uuid'] = Variable<String>(customerUuid);
    if (!nullToAbsent || supplierUuid != null) {
      map['supplier_uuid'] = Variable<String>(supplierUuid);
    }
    if (!nullToAbsent || invoiceUuid != null) {
      map['invoice_uuid'] = Variable<String>(invoiceUuid);
    }
    if (!nullToAbsent || submitDetailsUuid != null) {
      map['submit_details_uuid'] = Variable<String>(submitDetailsUuid);
    }
    map['ware_uuid'] = Variable<String>(wareUuid);
    if (!nullToAbsent || colorUuid != null) {
      map['color_uuid'] = Variable<String>(colorUuid);
    }
    map['qty'] = Variable<double>(qty);
    map['price'] = Variable<int>(price);
    map['weight'] = Variable<double>(weight);
    map['type'] = Variable<int>(type);
    if (!nullToAbsent || desc != null) {
      map['desc'] = Variable<String>(desc);
    }
    map['date'] = Variable<DateTime>(date);
    map['remain'] = Variable<double>(remain);
    map['is_temp'] = Variable<bool>(isTemp);
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<DateTime>(createdAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  ReturnedCompanion toCompanion(bool nullToAbsent) {
    return ReturnedCompanion(
      uuid: Value(uuid),
      customerUuid: Value(customerUuid),
      supplierUuid: supplierUuid == null && nullToAbsent
          ? const Value.absent()
          : Value(supplierUuid),
      invoiceUuid: invoiceUuid == null && nullToAbsent
          ? const Value.absent()
          : Value(invoiceUuid),
      submitDetailsUuid: submitDetailsUuid == null && nullToAbsent
          ? const Value.absent()
          : Value(submitDetailsUuid),
      wareUuid: Value(wareUuid),
      colorUuid: colorUuid == null && nullToAbsent
          ? const Value.absent()
          : Value(colorUuid),
      qty: Value(qty),
      price: Value(price),
      weight: Value(weight),
      type: Value(type),
      desc: desc == null && nullToAbsent ? const Value.absent() : Value(desc),
      date: Value(date),
      remain: Value(remain),
      isTemp: Value(isTemp),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory ReturnedData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReturnedData(
      uuid: serializer.fromJson<String>(json['uuid']),
      customerUuid: serializer.fromJson<String>(json['customerUuid']),
      supplierUuid: serializer.fromJson<String?>(json['supplierUuid']),
      invoiceUuid: serializer.fromJson<String?>(json['invoiceUuid']),
      submitDetailsUuid: serializer.fromJson<String?>(
        json['submitDetailsUuid'],
      ),
      wareUuid: serializer.fromJson<String>(json['wareUuid']),
      colorUuid: serializer.fromJson<String?>(json['colorUuid']),
      qty: serializer.fromJson<double>(json['qty']),
      price: serializer.fromJson<int>(json['price']),
      weight: serializer.fromJson<double>(json['weight']),
      type: serializer.fromJson<int>(json['type']),
      desc: serializer.fromJson<String?>(json['desc']),
      date: serializer.fromJson<DateTime>(json['date']),
      remain: serializer.fromJson<double>(json['remain']),
      isTemp: serializer.fromJson<bool>(json['isTemp']),
      createdAt: serializer.fromJson<DateTime?>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uuid': serializer.toJson<String>(uuid),
      'customerUuid': serializer.toJson<String>(customerUuid),
      'supplierUuid': serializer.toJson<String?>(supplierUuid),
      'invoiceUuid': serializer.toJson<String?>(invoiceUuid),
      'submitDetailsUuid': serializer.toJson<String?>(submitDetailsUuid),
      'wareUuid': serializer.toJson<String>(wareUuid),
      'colorUuid': serializer.toJson<String?>(colorUuid),
      'qty': serializer.toJson<double>(qty),
      'price': serializer.toJson<int>(price),
      'weight': serializer.toJson<double>(weight),
      'type': serializer.toJson<int>(type),
      'desc': serializer.toJson<String?>(desc),
      'date': serializer.toJson<DateTime>(date),
      'remain': serializer.toJson<double>(remain),
      'isTemp': serializer.toJson<bool>(isTemp),
      'createdAt': serializer.toJson<DateTime?>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  ReturnedData copyWith({
    String? uuid,
    String? customerUuid,
    Value<String?> supplierUuid = const Value.absent(),
    Value<String?> invoiceUuid = const Value.absent(),
    Value<String?> submitDetailsUuid = const Value.absent(),
    String? wareUuid,
    Value<String?> colorUuid = const Value.absent(),
    double? qty,
    int? price,
    double? weight,
    int? type,
    Value<String?> desc = const Value.absent(),
    DateTime? date,
    double? remain,
    bool? isTemp,
    Value<DateTime?> createdAt = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
    String? syncStatus,
  }) => ReturnedData(
    uuid: uuid ?? this.uuid,
    customerUuid: customerUuid ?? this.customerUuid,
    supplierUuid: supplierUuid.present ? supplierUuid.value : this.supplierUuid,
    invoiceUuid: invoiceUuid.present ? invoiceUuid.value : this.invoiceUuid,
    submitDetailsUuid: submitDetailsUuid.present
        ? submitDetailsUuid.value
        : this.submitDetailsUuid,
    wareUuid: wareUuid ?? this.wareUuid,
    colorUuid: colorUuid.present ? colorUuid.value : this.colorUuid,
    qty: qty ?? this.qty,
    price: price ?? this.price,
    weight: weight ?? this.weight,
    type: type ?? this.type,
    desc: desc.present ? desc.value : this.desc,
    date: date ?? this.date,
    remain: remain ?? this.remain,
    isTemp: isTemp ?? this.isTemp,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    syncStatus: syncStatus ?? this.syncStatus,
  );
  ReturnedData copyWithCompanion(ReturnedCompanion data) {
    return ReturnedData(
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      customerUuid: data.customerUuid.present
          ? data.customerUuid.value
          : this.customerUuid,
      supplierUuid: data.supplierUuid.present
          ? data.supplierUuid.value
          : this.supplierUuid,
      invoiceUuid: data.invoiceUuid.present
          ? data.invoiceUuid.value
          : this.invoiceUuid,
      submitDetailsUuid: data.submitDetailsUuid.present
          ? data.submitDetailsUuid.value
          : this.submitDetailsUuid,
      wareUuid: data.wareUuid.present ? data.wareUuid.value : this.wareUuid,
      colorUuid: data.colorUuid.present ? data.colorUuid.value : this.colorUuid,
      qty: data.qty.present ? data.qty.value : this.qty,
      price: data.price.present ? data.price.value : this.price,
      weight: data.weight.present ? data.weight.value : this.weight,
      type: data.type.present ? data.type.value : this.type,
      desc: data.desc.present ? data.desc.value : this.desc,
      date: data.date.present ? data.date.value : this.date,
      remain: data.remain.present ? data.remain.value : this.remain,
      isTemp: data.isTemp.present ? data.isTemp.value : this.isTemp,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReturnedData(')
          ..write('uuid: $uuid, ')
          ..write('customerUuid: $customerUuid, ')
          ..write('supplierUuid: $supplierUuid, ')
          ..write('invoiceUuid: $invoiceUuid, ')
          ..write('submitDetailsUuid: $submitDetailsUuid, ')
          ..write('wareUuid: $wareUuid, ')
          ..write('colorUuid: $colorUuid, ')
          ..write('qty: $qty, ')
          ..write('price: $price, ')
          ..write('weight: $weight, ')
          ..write('type: $type, ')
          ..write('desc: $desc, ')
          ..write('date: $date, ')
          ..write('remain: $remain, ')
          ..write('isTemp: $isTemp, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    uuid,
    customerUuid,
    supplierUuid,
    invoiceUuid,
    submitDetailsUuid,
    wareUuid,
    colorUuid,
    qty,
    price,
    weight,
    type,
    desc,
    date,
    remain,
    isTemp,
    createdAt,
    updatedAt,
    syncStatus,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReturnedData &&
          other.uuid == this.uuid &&
          other.customerUuid == this.customerUuid &&
          other.supplierUuid == this.supplierUuid &&
          other.invoiceUuid == this.invoiceUuid &&
          other.submitDetailsUuid == this.submitDetailsUuid &&
          other.wareUuid == this.wareUuid &&
          other.colorUuid == this.colorUuid &&
          other.qty == this.qty &&
          other.price == this.price &&
          other.weight == this.weight &&
          other.type == this.type &&
          other.desc == this.desc &&
          other.date == this.date &&
          other.remain == this.remain &&
          other.isTemp == this.isTemp &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.syncStatus == this.syncStatus);
}

class ReturnedCompanion extends UpdateCompanion<ReturnedData> {
  final Value<String> uuid;
  final Value<String> customerUuid;
  final Value<String?> supplierUuid;
  final Value<String?> invoiceUuid;
  final Value<String?> submitDetailsUuid;
  final Value<String> wareUuid;
  final Value<String?> colorUuid;
  final Value<double> qty;
  final Value<int> price;
  final Value<double> weight;
  final Value<int> type;
  final Value<String?> desc;
  final Value<DateTime> date;
  final Value<double> remain;
  final Value<bool> isTemp;
  final Value<DateTime?> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const ReturnedCompanion({
    this.uuid = const Value.absent(),
    this.customerUuid = const Value.absent(),
    this.supplierUuid = const Value.absent(),
    this.invoiceUuid = const Value.absent(),
    this.submitDetailsUuid = const Value.absent(),
    this.wareUuid = const Value.absent(),
    this.colorUuid = const Value.absent(),
    this.qty = const Value.absent(),
    this.price = const Value.absent(),
    this.weight = const Value.absent(),
    this.type = const Value.absent(),
    this.desc = const Value.absent(),
    this.date = const Value.absent(),
    this.remain = const Value.absent(),
    this.isTemp = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReturnedCompanion.insert({
    required String uuid,
    required String customerUuid,
    this.supplierUuid = const Value.absent(),
    this.invoiceUuid = const Value.absent(),
    this.submitDetailsUuid = const Value.absent(),
    required String wareUuid,
    this.colorUuid = const Value.absent(),
    required double qty,
    required int price,
    this.weight = const Value.absent(),
    required int type,
    this.desc = const Value.absent(),
    required DateTime date,
    this.remain = const Value.absent(),
    this.isTemp = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : uuid = Value(uuid),
       customerUuid = Value(customerUuid),
       wareUuid = Value(wareUuid),
       qty = Value(qty),
       price = Value(price),
       type = Value(type),
       date = Value(date);
  static Insertable<ReturnedData> custom({
    Expression<String>? uuid,
    Expression<String>? customerUuid,
    Expression<String>? supplierUuid,
    Expression<String>? invoiceUuid,
    Expression<String>? submitDetailsUuid,
    Expression<String>? wareUuid,
    Expression<String>? colorUuid,
    Expression<double>? qty,
    Expression<int>? price,
    Expression<double>? weight,
    Expression<int>? type,
    Expression<String>? desc,
    Expression<DateTime>? date,
    Expression<double>? remain,
    Expression<bool>? isTemp,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (uuid != null) 'uuid': uuid,
      if (customerUuid != null) 'customer_uuid': customerUuid,
      if (supplierUuid != null) 'supplier_uuid': supplierUuid,
      if (invoiceUuid != null) 'invoice_uuid': invoiceUuid,
      if (submitDetailsUuid != null) 'submit_details_uuid': submitDetailsUuid,
      if (wareUuid != null) 'ware_uuid': wareUuid,
      if (colorUuid != null) 'color_uuid': colorUuid,
      if (qty != null) 'qty': qty,
      if (price != null) 'price': price,
      if (weight != null) 'weight': weight,
      if (type != null) 'type': type,
      if (desc != null) 'desc': desc,
      if (date != null) 'date': date,
      if (remain != null) 'remain': remain,
      if (isTemp != null) 'is_temp': isTemp,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReturnedCompanion copyWith({
    Value<String>? uuid,
    Value<String>? customerUuid,
    Value<String?>? supplierUuid,
    Value<String?>? invoiceUuid,
    Value<String?>? submitDetailsUuid,
    Value<String>? wareUuid,
    Value<String?>? colorUuid,
    Value<double>? qty,
    Value<int>? price,
    Value<double>? weight,
    Value<int>? type,
    Value<String?>? desc,
    Value<DateTime>? date,
    Value<double>? remain,
    Value<bool>? isTemp,
    Value<DateTime?>? createdAt,
    Value<DateTime?>? updatedAt,
    Value<String>? syncStatus,
    Value<int>? rowid,
  }) {
    return ReturnedCompanion(
      uuid: uuid ?? this.uuid,
      customerUuid: customerUuid ?? this.customerUuid,
      supplierUuid: supplierUuid ?? this.supplierUuid,
      invoiceUuid: invoiceUuid ?? this.invoiceUuid,
      submitDetailsUuid: submitDetailsUuid ?? this.submitDetailsUuid,
      wareUuid: wareUuid ?? this.wareUuid,
      colorUuid: colorUuid ?? this.colorUuid,
      qty: qty ?? this.qty,
      price: price ?? this.price,
      weight: weight ?? this.weight,
      type: type ?? this.type,
      desc: desc ?? this.desc,
      date: date ?? this.date,
      remain: remain ?? this.remain,
      isTemp: isTemp ?? this.isTemp,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (customerUuid.present) {
      map['customer_uuid'] = Variable<String>(customerUuid.value);
    }
    if (supplierUuid.present) {
      map['supplier_uuid'] = Variable<String>(supplierUuid.value);
    }
    if (invoiceUuid.present) {
      map['invoice_uuid'] = Variable<String>(invoiceUuid.value);
    }
    if (submitDetailsUuid.present) {
      map['submit_details_uuid'] = Variable<String>(submitDetailsUuid.value);
    }
    if (wareUuid.present) {
      map['ware_uuid'] = Variable<String>(wareUuid.value);
    }
    if (colorUuid.present) {
      map['color_uuid'] = Variable<String>(colorUuid.value);
    }
    if (qty.present) {
      map['qty'] = Variable<double>(qty.value);
    }
    if (price.present) {
      map['price'] = Variable<int>(price.value);
    }
    if (weight.present) {
      map['weight'] = Variable<double>(weight.value);
    }
    if (type.present) {
      map['type'] = Variable<int>(type.value);
    }
    if (desc.present) {
      map['desc'] = Variable<String>(desc.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (remain.present) {
      map['remain'] = Variable<double>(remain.value);
    }
    if (isTemp.present) {
      map['is_temp'] = Variable<bool>(isTemp.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReturnedCompanion(')
          ..write('uuid: $uuid, ')
          ..write('customerUuid: $customerUuid, ')
          ..write('supplierUuid: $supplierUuid, ')
          ..write('invoiceUuid: $invoiceUuid, ')
          ..write('submitDetailsUuid: $submitDetailsUuid, ')
          ..write('wareUuid: $wareUuid, ')
          ..write('colorUuid: $colorUuid, ')
          ..write('qty: $qty, ')
          ..write('price: $price, ')
          ..write('weight: $weight, ')
          ..write('type: $type, ')
          ..write('desc: $desc, ')
          ..write('date: $date, ')
          ..write('remain: $remain, ')
          ..write('isTemp: $isTemp, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PhoneTable extends Phone with TableInfo<$PhoneTable, PhoneData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PhoneTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 36,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _personUuidMeta = const VerificationMeta(
    'personUuid',
  );
  @override
  late final GeneratedColumn<String> personUuid = GeneratedColumn<String>(
    'person_uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'REFERENCES person(uuid) ON DELETE CASCADE NOT NULL',
  );
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tagMeta = const VerificationMeta('tag');
  @override
  late final GeneratedColumn<String> tag = GeneratedColumn<String>(
    'tag',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(SyncStatus.pending),
  );
  @override
  List<GeneratedColumn> get $columns => [
    uuid,
    personUuid,
    phone,
    tag,
    createdAt,
    updatedAt,
    syncStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'phone';
  @override
  VerificationContext validateIntegrity(
    Insertable<PhoneData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    } else if (isInserting) {
      context.missing(_uuidMeta);
    }
    if (data.containsKey('person_uuid')) {
      context.handle(
        _personUuidMeta,
        personUuid.isAcceptableOrUnknown(data['person_uuid']!, _personUuidMeta),
      );
    } else if (isInserting) {
      context.missing(_personUuidMeta);
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    }
    if (data.containsKey('tag')) {
      context.handle(
        _tagMeta,
        tag.isAcceptableOrUnknown(data['tag']!, _tagMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {uuid};
  @override
  PhoneData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PhoneData(
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      personUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}person_uuid'],
      )!,
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      ),
      tag: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tag'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
    );
  }

  @override
  $PhoneTable createAlias(String alias) {
    return $PhoneTable(attachedDatabase, alias);
  }
}

class PhoneData extends DataClass implements Insertable<PhoneData> {
  final String uuid;
  final String personUuid;
  final String? phone;
  final String? tag;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String syncStatus;
  const PhoneData({
    required this.uuid,
    required this.personUuid,
    this.phone,
    this.tag,
    this.createdAt,
    this.updatedAt,
    required this.syncStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uuid'] = Variable<String>(uuid);
    map['person_uuid'] = Variable<String>(personUuid);
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    if (!nullToAbsent || tag != null) {
      map['tag'] = Variable<String>(tag);
    }
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<DateTime>(createdAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  PhoneCompanion toCompanion(bool nullToAbsent) {
    return PhoneCompanion(
      uuid: Value(uuid),
      personUuid: Value(personUuid),
      phone: phone == null && nullToAbsent
          ? const Value.absent()
          : Value(phone),
      tag: tag == null && nullToAbsent ? const Value.absent() : Value(tag),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory PhoneData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PhoneData(
      uuid: serializer.fromJson<String>(json['uuid']),
      personUuid: serializer.fromJson<String>(json['personUuid']),
      phone: serializer.fromJson<String?>(json['phone']),
      tag: serializer.fromJson<String?>(json['tag']),
      createdAt: serializer.fromJson<DateTime?>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uuid': serializer.toJson<String>(uuid),
      'personUuid': serializer.toJson<String>(personUuid),
      'phone': serializer.toJson<String?>(phone),
      'tag': serializer.toJson<String?>(tag),
      'createdAt': serializer.toJson<DateTime?>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  PhoneData copyWith({
    String? uuid,
    String? personUuid,
    Value<String?> phone = const Value.absent(),
    Value<String?> tag = const Value.absent(),
    Value<DateTime?> createdAt = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
    String? syncStatus,
  }) => PhoneData(
    uuid: uuid ?? this.uuid,
    personUuid: personUuid ?? this.personUuid,
    phone: phone.present ? phone.value : this.phone,
    tag: tag.present ? tag.value : this.tag,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    syncStatus: syncStatus ?? this.syncStatus,
  );
  PhoneData copyWithCompanion(PhoneCompanion data) {
    return PhoneData(
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      personUuid: data.personUuid.present
          ? data.personUuid.value
          : this.personUuid,
      phone: data.phone.present ? data.phone.value : this.phone,
      tag: data.tag.present ? data.tag.value : this.tag,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PhoneData(')
          ..write('uuid: $uuid, ')
          ..write('personUuid: $personUuid, ')
          ..write('phone: $phone, ')
          ..write('tag: $tag, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    uuid,
    personUuid,
    phone,
    tag,
    createdAt,
    updatedAt,
    syncStatus,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PhoneData &&
          other.uuid == this.uuid &&
          other.personUuid == this.personUuid &&
          other.phone == this.phone &&
          other.tag == this.tag &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.syncStatus == this.syncStatus);
}

class PhoneCompanion extends UpdateCompanion<PhoneData> {
  final Value<String> uuid;
  final Value<String> personUuid;
  final Value<String?> phone;
  final Value<String?> tag;
  final Value<DateTime?> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const PhoneCompanion({
    this.uuid = const Value.absent(),
    this.personUuid = const Value.absent(),
    this.phone = const Value.absent(),
    this.tag = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PhoneCompanion.insert({
    required String uuid,
    required String personUuid,
    this.phone = const Value.absent(),
    this.tag = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : uuid = Value(uuid),
       personUuid = Value(personUuid);
  static Insertable<PhoneData> custom({
    Expression<String>? uuid,
    Expression<String>? personUuid,
    Expression<String>? phone,
    Expression<String>? tag,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (uuid != null) 'uuid': uuid,
      if (personUuid != null) 'person_uuid': personUuid,
      if (phone != null) 'phone': phone,
      if (tag != null) 'tag': tag,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PhoneCompanion copyWith({
    Value<String>? uuid,
    Value<String>? personUuid,
    Value<String?>? phone,
    Value<String?>? tag,
    Value<DateTime?>? createdAt,
    Value<DateTime?>? updatedAt,
    Value<String>? syncStatus,
    Value<int>? rowid,
  }) {
    return PhoneCompanion(
      uuid: uuid ?? this.uuid,
      personUuid: personUuid ?? this.personUuid,
      phone: phone ?? this.phone,
      tag: tag ?? this.tag,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (personUuid.present) {
      map['person_uuid'] = Variable<String>(personUuid.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (tag.present) {
      map['tag'] = Variable<String>(tag.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PhoneCompanion(')
          ..write('uuid: $uuid, ')
          ..write('personUuid: $personUuid, ')
          ..write('phone: $phone, ')
          ..write('tag: $tag, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MessageTable extends Message with TableInfo<$MessageTable, MessageData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MessageTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 36,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _personUuidMeta = const VerificationMeta(
    'personUuid',
  );
  @override
  late final GeneratedColumn<String> personUuid = GeneratedColumn<String>(
    'person_uuid',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 36,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'REFERENCES person(uuid) ON DELETE CASCADE',
  );
  static const VerificationMeta _submitUuidMeta = const VerificationMeta(
    'submitUuid',
  );
  @override
  late final GeneratedColumn<String> submitUuid = GeneratedColumn<String>(
    'submit_uuid',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 36,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'REFERENCES submit(uuid) ON DELETE CASCADE',
  );
  static const VerificationMeta _invoiceUuidMeta = const VerificationMeta(
    'invoiceUuid',
  );
  @override
  late final GeneratedColumn<String> invoiceUuid = GeneratedColumn<String>(
    'invoice_uuid',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 36,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'REFERENCES invoice(uuid) ON DELETE CASCADE',
  );
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 11,
      maxTextLength: 20,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _messageMeta = const VerificationMeta(
    'message',
  );
  @override
  late final GeneratedColumn<String> message = GeneratedColumn<String>(
    'message',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(SyncStatus.pending),
  );
  @override
  List<GeneratedColumn> get $columns => [
    uuid,
    personUuid,
    submitUuid,
    invoiceUuid,
    phone,
    type,
    message,
    createdAt,
    updatedAt,
    syncStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'message';
  @override
  VerificationContext validateIntegrity(
    Insertable<MessageData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    } else if (isInserting) {
      context.missing(_uuidMeta);
    }
    if (data.containsKey('person_uuid')) {
      context.handle(
        _personUuidMeta,
        personUuid.isAcceptableOrUnknown(data['person_uuid']!, _personUuidMeta),
      );
    } else if (isInserting) {
      context.missing(_personUuidMeta);
    }
    if (data.containsKey('submit_uuid')) {
      context.handle(
        _submitUuidMeta,
        submitUuid.isAcceptableOrUnknown(data['submit_uuid']!, _submitUuidMeta),
      );
    }
    if (data.containsKey('invoice_uuid')) {
      context.handle(
        _invoiceUuidMeta,
        invoiceUuid.isAcceptableOrUnknown(
          data['invoice_uuid']!,
          _invoiceUuidMeta,
        ),
      );
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('message')) {
      context.handle(
        _messageMeta,
        message.isAcceptableOrUnknown(data['message']!, _messageMeta),
      );
    } else if (isInserting) {
      context.missing(_messageMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {uuid};
  @override
  MessageData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MessageData(
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      personUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}person_uuid'],
      )!,
      submitUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}submit_uuid'],
      ),
      invoiceUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}invoice_uuid'],
      ),
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      ),
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      message: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}message'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
    );
  }

  @override
  $MessageTable createAlias(String alias) {
    return $MessageTable(attachedDatabase, alias);
  }
}

class MessageData extends DataClass implements Insertable<MessageData> {
  final String uuid;
  final String personUuid;
  final String? submitUuid;
  final String? invoiceUuid;
  final String? phone;
  final String type;
  final String message;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String syncStatus;
  const MessageData({
    required this.uuid,
    required this.personUuid,
    this.submitUuid,
    this.invoiceUuid,
    this.phone,
    required this.type,
    required this.message,
    this.createdAt,
    this.updatedAt,
    required this.syncStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uuid'] = Variable<String>(uuid);
    map['person_uuid'] = Variable<String>(personUuid);
    if (!nullToAbsent || submitUuid != null) {
      map['submit_uuid'] = Variable<String>(submitUuid);
    }
    if (!nullToAbsent || invoiceUuid != null) {
      map['invoice_uuid'] = Variable<String>(invoiceUuid);
    }
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    map['type'] = Variable<String>(type);
    map['message'] = Variable<String>(message);
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<DateTime>(createdAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  MessageCompanion toCompanion(bool nullToAbsent) {
    return MessageCompanion(
      uuid: Value(uuid),
      personUuid: Value(personUuid),
      submitUuid: submitUuid == null && nullToAbsent
          ? const Value.absent()
          : Value(submitUuid),
      invoiceUuid: invoiceUuid == null && nullToAbsent
          ? const Value.absent()
          : Value(invoiceUuid),
      phone: phone == null && nullToAbsent
          ? const Value.absent()
          : Value(phone),
      type: Value(type),
      message: Value(message),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory MessageData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MessageData(
      uuid: serializer.fromJson<String>(json['uuid']),
      personUuid: serializer.fromJson<String>(json['personUuid']),
      submitUuid: serializer.fromJson<String?>(json['submitUuid']),
      invoiceUuid: serializer.fromJson<String?>(json['invoiceUuid']),
      phone: serializer.fromJson<String?>(json['phone']),
      type: serializer.fromJson<String>(json['type']),
      message: serializer.fromJson<String>(json['message']),
      createdAt: serializer.fromJson<DateTime?>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uuid': serializer.toJson<String>(uuid),
      'personUuid': serializer.toJson<String>(personUuid),
      'submitUuid': serializer.toJson<String?>(submitUuid),
      'invoiceUuid': serializer.toJson<String?>(invoiceUuid),
      'phone': serializer.toJson<String?>(phone),
      'type': serializer.toJson<String>(type),
      'message': serializer.toJson<String>(message),
      'createdAt': serializer.toJson<DateTime?>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  MessageData copyWith({
    String? uuid,
    String? personUuid,
    Value<String?> submitUuid = const Value.absent(),
    Value<String?> invoiceUuid = const Value.absent(),
    Value<String?> phone = const Value.absent(),
    String? type,
    String? message,
    Value<DateTime?> createdAt = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
    String? syncStatus,
  }) => MessageData(
    uuid: uuid ?? this.uuid,
    personUuid: personUuid ?? this.personUuid,
    submitUuid: submitUuid.present ? submitUuid.value : this.submitUuid,
    invoiceUuid: invoiceUuid.present ? invoiceUuid.value : this.invoiceUuid,
    phone: phone.present ? phone.value : this.phone,
    type: type ?? this.type,
    message: message ?? this.message,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    syncStatus: syncStatus ?? this.syncStatus,
  );
  MessageData copyWithCompanion(MessageCompanion data) {
    return MessageData(
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      personUuid: data.personUuid.present
          ? data.personUuid.value
          : this.personUuid,
      submitUuid: data.submitUuid.present
          ? data.submitUuid.value
          : this.submitUuid,
      invoiceUuid: data.invoiceUuid.present
          ? data.invoiceUuid.value
          : this.invoiceUuid,
      phone: data.phone.present ? data.phone.value : this.phone,
      type: data.type.present ? data.type.value : this.type,
      message: data.message.present ? data.message.value : this.message,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MessageData(')
          ..write('uuid: $uuid, ')
          ..write('personUuid: $personUuid, ')
          ..write('submitUuid: $submitUuid, ')
          ..write('invoiceUuid: $invoiceUuid, ')
          ..write('phone: $phone, ')
          ..write('type: $type, ')
          ..write('message: $message, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    uuid,
    personUuid,
    submitUuid,
    invoiceUuid,
    phone,
    type,
    message,
    createdAt,
    updatedAt,
    syncStatus,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MessageData &&
          other.uuid == this.uuid &&
          other.personUuid == this.personUuid &&
          other.submitUuid == this.submitUuid &&
          other.invoiceUuid == this.invoiceUuid &&
          other.phone == this.phone &&
          other.type == this.type &&
          other.message == this.message &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.syncStatus == this.syncStatus);
}

class MessageCompanion extends UpdateCompanion<MessageData> {
  final Value<String> uuid;
  final Value<String> personUuid;
  final Value<String?> submitUuid;
  final Value<String?> invoiceUuid;
  final Value<String?> phone;
  final Value<String> type;
  final Value<String> message;
  final Value<DateTime?> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const MessageCompanion({
    this.uuid = const Value.absent(),
    this.personUuid = const Value.absent(),
    this.submitUuid = const Value.absent(),
    this.invoiceUuid = const Value.absent(),
    this.phone = const Value.absent(),
    this.type = const Value.absent(),
    this.message = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MessageCompanion.insert({
    required String uuid,
    required String personUuid,
    this.submitUuid = const Value.absent(),
    this.invoiceUuid = const Value.absent(),
    this.phone = const Value.absent(),
    required String type,
    required String message,
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : uuid = Value(uuid),
       personUuid = Value(personUuid),
       type = Value(type),
       message = Value(message);
  static Insertable<MessageData> custom({
    Expression<String>? uuid,
    Expression<String>? personUuid,
    Expression<String>? submitUuid,
    Expression<String>? invoiceUuid,
    Expression<String>? phone,
    Expression<String>? type,
    Expression<String>? message,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (uuid != null) 'uuid': uuid,
      if (personUuid != null) 'person_uuid': personUuid,
      if (submitUuid != null) 'submit_uuid': submitUuid,
      if (invoiceUuid != null) 'invoice_uuid': invoiceUuid,
      if (phone != null) 'phone': phone,
      if (type != null) 'type': type,
      if (message != null) 'message': message,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MessageCompanion copyWith({
    Value<String>? uuid,
    Value<String>? personUuid,
    Value<String?>? submitUuid,
    Value<String?>? invoiceUuid,
    Value<String?>? phone,
    Value<String>? type,
    Value<String>? message,
    Value<DateTime?>? createdAt,
    Value<DateTime?>? updatedAt,
    Value<String>? syncStatus,
    Value<int>? rowid,
  }) {
    return MessageCompanion(
      uuid: uuid ?? this.uuid,
      personUuid: personUuid ?? this.personUuid,
      submitUuid: submitUuid ?? this.submitUuid,
      invoiceUuid: invoiceUuid ?? this.invoiceUuid,
      phone: phone ?? this.phone,
      type: type ?? this.type,
      message: message ?? this.message,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (personUuid.present) {
      map['person_uuid'] = Variable<String>(personUuid.value);
    }
    if (submitUuid.present) {
      map['submit_uuid'] = Variable<String>(submitUuid.value);
    }
    if (invoiceUuid.present) {
      map['invoice_uuid'] = Variable<String>(invoiceUuid.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (message.present) {
      map['message'] = Variable<String>(message.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MessageCompanion(')
          ..write('uuid: $uuid, ')
          ..write('personUuid: $personUuid, ')
          ..write('submitUuid: $submitUuid, ')
          ..write('invoiceUuid: $invoiceUuid, ')
          ..write('phone: $phone, ')
          ..write('type: $type, ')
          ..write('message: $message, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ColorTable extends Color with TableInfo<$ColorTable, ColorData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ColorTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 36,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 50),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(SyncStatus.pending),
  );
  @override
  List<GeneratedColumn> get $columns => [
    uuid,
    name,
    createdAt,
    updatedAt,
    syncStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'color';
  @override
  VerificationContext validateIntegrity(
    Insertable<ColorData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    } else if (isInserting) {
      context.missing(_uuidMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {uuid};
  @override
  ColorData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ColorData(
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
    );
  }

  @override
  $ColorTable createAlias(String alias) {
    return $ColorTable(attachedDatabase, alias);
  }
}

class ColorData extends DataClass implements Insertable<ColorData> {
  final String uuid;
  final String name;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String syncStatus;
  const ColorData({
    required this.uuid,
    required this.name,
    this.createdAt,
    this.updatedAt,
    required this.syncStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uuid'] = Variable<String>(uuid);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<DateTime>(createdAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  ColorCompanion toCompanion(bool nullToAbsent) {
    return ColorCompanion(
      uuid: Value(uuid),
      name: Value(name),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory ColorData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ColorData(
      uuid: serializer.fromJson<String>(json['uuid']),
      name: serializer.fromJson<String>(json['name']),
      createdAt: serializer.fromJson<DateTime?>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uuid': serializer.toJson<String>(uuid),
      'name': serializer.toJson<String>(name),
      'createdAt': serializer.toJson<DateTime?>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  ColorData copyWith({
    String? uuid,
    String? name,
    Value<DateTime?> createdAt = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
    String? syncStatus,
  }) => ColorData(
    uuid: uuid ?? this.uuid,
    name: name ?? this.name,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    syncStatus: syncStatus ?? this.syncStatus,
  );
  ColorData copyWithCompanion(ColorCompanion data) {
    return ColorData(
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      name: data.name.present ? data.name.value : this.name,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ColorData(')
          ..write('uuid: $uuid, ')
          ..write('name: $name, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(uuid, name, createdAt, updatedAt, syncStatus);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ColorData &&
          other.uuid == this.uuid &&
          other.name == this.name &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.syncStatus == this.syncStatus);
}

class ColorCompanion extends UpdateCompanion<ColorData> {
  final Value<String> uuid;
  final Value<String> name;
  final Value<DateTime?> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const ColorCompanion({
    this.uuid = const Value.absent(),
    this.name = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ColorCompanion.insert({
    required String uuid,
    required String name,
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : uuid = Value(uuid),
       name = Value(name);
  static Insertable<ColorData> custom({
    Expression<String>? uuid,
    Expression<String>? name,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (uuid != null) 'uuid': uuid,
      if (name != null) 'name': name,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ColorCompanion copyWith({
    Value<String>? uuid,
    Value<String>? name,
    Value<DateTime?>? createdAt,
    Value<DateTime?>? updatedAt,
    Value<String>? syncStatus,
    Value<int>? rowid,
  }) {
    return ColorCompanion(
      uuid: uuid ?? this.uuid,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ColorCompanion(')
          ..write('uuid: $uuid, ')
          ..write('name: $name, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FactoryTable extends Factory with TableInfo<$FactoryTable, FactoryData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FactoryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 36,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _addressMeta = const VerificationMeta(
    'address',
  );
  @override
  late final GeneratedColumn<String> address = GeneratedColumn<String>(
    'address',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _discountMeta = const VerificationMeta(
    'discount',
  );
  @override
  late final GeneratedColumn<double> discount = GeneratedColumn<double>(
    'discount',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(SyncStatus.pending),
  );
  @override
  List<GeneratedColumn> get $columns => [
    uuid,
    name,
    address,
    discount,
    isActive,
    createdAt,
    updatedAt,
    syncStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'factory';
  @override
  VerificationContext validateIntegrity(
    Insertable<FactoryData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    } else if (isInserting) {
      context.missing(_uuidMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('address')) {
      context.handle(
        _addressMeta,
        address.isAcceptableOrUnknown(data['address']!, _addressMeta),
      );
    }
    if (data.containsKey('discount')) {
      context.handle(
        _discountMeta,
        discount.isAcceptableOrUnknown(data['discount']!, _discountMeta),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    } else if (isInserting) {
      context.missing(_isActiveMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {uuid};
  @override
  FactoryData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FactoryData(
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      address: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}address'],
      ),
      discount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}discount'],
      ),
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
    );
  }

  @override
  $FactoryTable createAlias(String alias) {
    return $FactoryTable(attachedDatabase, alias);
  }
}

class FactoryData extends DataClass implements Insertable<FactoryData> {
  final String uuid;
  final String name;
  final String? address;
  final double? discount;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String syncStatus;
  const FactoryData({
    required this.uuid,
    required this.name,
    this.address,
    this.discount,
    required this.isActive,
    this.createdAt,
    this.updatedAt,
    required this.syncStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uuid'] = Variable<String>(uuid);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || address != null) {
      map['address'] = Variable<String>(address);
    }
    if (!nullToAbsent || discount != null) {
      map['discount'] = Variable<double>(discount);
    }
    map['is_active'] = Variable<bool>(isActive);
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<DateTime>(createdAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  FactoryCompanion toCompanion(bool nullToAbsent) {
    return FactoryCompanion(
      uuid: Value(uuid),
      name: Value(name),
      address: address == null && nullToAbsent
          ? const Value.absent()
          : Value(address),
      discount: discount == null && nullToAbsent
          ? const Value.absent()
          : Value(discount),
      isActive: Value(isActive),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory FactoryData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FactoryData(
      uuid: serializer.fromJson<String>(json['uuid']),
      name: serializer.fromJson<String>(json['name']),
      address: serializer.fromJson<String?>(json['address']),
      discount: serializer.fromJson<double?>(json['discount']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      createdAt: serializer.fromJson<DateTime?>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uuid': serializer.toJson<String>(uuid),
      'name': serializer.toJson<String>(name),
      'address': serializer.toJson<String?>(address),
      'discount': serializer.toJson<double?>(discount),
      'isActive': serializer.toJson<bool>(isActive),
      'createdAt': serializer.toJson<DateTime?>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  FactoryData copyWith({
    String? uuid,
    String? name,
    Value<String?> address = const Value.absent(),
    Value<double?> discount = const Value.absent(),
    bool? isActive,
    Value<DateTime?> createdAt = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
    String? syncStatus,
  }) => FactoryData(
    uuid: uuid ?? this.uuid,
    name: name ?? this.name,
    address: address.present ? address.value : this.address,
    discount: discount.present ? discount.value : this.discount,
    isActive: isActive ?? this.isActive,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    syncStatus: syncStatus ?? this.syncStatus,
  );
  FactoryData copyWithCompanion(FactoryCompanion data) {
    return FactoryData(
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      name: data.name.present ? data.name.value : this.name,
      address: data.address.present ? data.address.value : this.address,
      discount: data.discount.present ? data.discount.value : this.discount,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FactoryData(')
          ..write('uuid: $uuid, ')
          ..write('name: $name, ')
          ..write('address: $address, ')
          ..write('discount: $discount, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    uuid,
    name,
    address,
    discount,
    isActive,
    createdAt,
    updatedAt,
    syncStatus,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FactoryData &&
          other.uuid == this.uuid &&
          other.name == this.name &&
          other.address == this.address &&
          other.discount == this.discount &&
          other.isActive == this.isActive &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.syncStatus == this.syncStatus);
}

class FactoryCompanion extends UpdateCompanion<FactoryData> {
  final Value<String> uuid;
  final Value<String> name;
  final Value<String?> address;
  final Value<double?> discount;
  final Value<bool> isActive;
  final Value<DateTime?> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const FactoryCompanion({
    this.uuid = const Value.absent(),
    this.name = const Value.absent(),
    this.address = const Value.absent(),
    this.discount = const Value.absent(),
    this.isActive = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FactoryCompanion.insert({
    required String uuid,
    required String name,
    this.address = const Value.absent(),
    this.discount = const Value.absent(),
    required bool isActive,
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : uuid = Value(uuid),
       name = Value(name),
       isActive = Value(isActive);
  static Insertable<FactoryData> custom({
    Expression<String>? uuid,
    Expression<String>? name,
    Expression<String>? address,
    Expression<double>? discount,
    Expression<bool>? isActive,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (uuid != null) 'uuid': uuid,
      if (name != null) 'name': name,
      if (address != null) 'address': address,
      if (discount != null) 'discount': discount,
      if (isActive != null) 'is_active': isActive,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FactoryCompanion copyWith({
    Value<String>? uuid,
    Value<String>? name,
    Value<String?>? address,
    Value<double?>? discount,
    Value<bool>? isActive,
    Value<DateTime?>? createdAt,
    Value<DateTime?>? updatedAt,
    Value<String>? syncStatus,
    Value<int>? rowid,
  }) {
    return FactoryCompanion(
      uuid: uuid ?? this.uuid,
      name: name ?? this.name,
      address: address ?? this.address,
      discount: discount ?? this.discount,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (address.present) {
      map['address'] = Variable<String>(address.value);
    }
    if (discount.present) {
      map['discount'] = Variable<double>(discount.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FactoryCompanion(')
          ..write('uuid: $uuid, ')
          ..write('name: $name, ')
          ..write('address: $address, ')
          ..write('discount: $discount, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CategoryTable extends Category
    with TableInfo<$CategoryTable, CategoryData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 36,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _factoryUuidMeta = const VerificationMeta(
    'factoryUuid',
  );
  @override
  late final GeneratedColumn<String> factoryUuid = GeneratedColumn<String>(
    'factory_uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'REFERENCES factory(uuid) ON DELETE CASCADE NOT NULL',
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(SyncStatus.pending),
  );
  @override
  List<GeneratedColumn> get $columns => [
    uuid,
    factoryUuid,
    name,
    isActive,
    createdAt,
    updatedAt,
    syncStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'category';
  @override
  VerificationContext validateIntegrity(
    Insertable<CategoryData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    } else if (isInserting) {
      context.missing(_uuidMeta);
    }
    if (data.containsKey('factory_uuid')) {
      context.handle(
        _factoryUuidMeta,
        factoryUuid.isAcceptableOrUnknown(
          data['factory_uuid']!,
          _factoryUuidMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_factoryUuidMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    } else if (isInserting) {
      context.missing(_isActiveMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {uuid};
  @override
  CategoryData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CategoryData(
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      factoryUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}factory_uuid'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
    );
  }

  @override
  $CategoryTable createAlias(String alias) {
    return $CategoryTable(attachedDatabase, alias);
  }
}

class CategoryData extends DataClass implements Insertable<CategoryData> {
  final String uuid;
  final String factoryUuid;
  final String name;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String syncStatus;
  const CategoryData({
    required this.uuid,
    required this.factoryUuid,
    required this.name,
    required this.isActive,
    this.createdAt,
    this.updatedAt,
    required this.syncStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uuid'] = Variable<String>(uuid);
    map['factory_uuid'] = Variable<String>(factoryUuid);
    map['name'] = Variable<String>(name);
    map['is_active'] = Variable<bool>(isActive);
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<DateTime>(createdAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  CategoryCompanion toCompanion(bool nullToAbsent) {
    return CategoryCompanion(
      uuid: Value(uuid),
      factoryUuid: Value(factoryUuid),
      name: Value(name),
      isActive: Value(isActive),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory CategoryData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CategoryData(
      uuid: serializer.fromJson<String>(json['uuid']),
      factoryUuid: serializer.fromJson<String>(json['factoryUuid']),
      name: serializer.fromJson<String>(json['name']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      createdAt: serializer.fromJson<DateTime?>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uuid': serializer.toJson<String>(uuid),
      'factoryUuid': serializer.toJson<String>(factoryUuid),
      'name': serializer.toJson<String>(name),
      'isActive': serializer.toJson<bool>(isActive),
      'createdAt': serializer.toJson<DateTime?>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  CategoryData copyWith({
    String? uuid,
    String? factoryUuid,
    String? name,
    bool? isActive,
    Value<DateTime?> createdAt = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
    String? syncStatus,
  }) => CategoryData(
    uuid: uuid ?? this.uuid,
    factoryUuid: factoryUuid ?? this.factoryUuid,
    name: name ?? this.name,
    isActive: isActive ?? this.isActive,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    syncStatus: syncStatus ?? this.syncStatus,
  );
  CategoryData copyWithCompanion(CategoryCompanion data) {
    return CategoryData(
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      factoryUuid: data.factoryUuid.present
          ? data.factoryUuid.value
          : this.factoryUuid,
      name: data.name.present ? data.name.value : this.name,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CategoryData(')
          ..write('uuid: $uuid, ')
          ..write('factoryUuid: $factoryUuid, ')
          ..write('name: $name, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    uuid,
    factoryUuid,
    name,
    isActive,
    createdAt,
    updatedAt,
    syncStatus,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CategoryData &&
          other.uuid == this.uuid &&
          other.factoryUuid == this.factoryUuid &&
          other.name == this.name &&
          other.isActive == this.isActive &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.syncStatus == this.syncStatus);
}

class CategoryCompanion extends UpdateCompanion<CategoryData> {
  final Value<String> uuid;
  final Value<String> factoryUuid;
  final Value<String> name;
  final Value<bool> isActive;
  final Value<DateTime?> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const CategoryCompanion({
    this.uuid = const Value.absent(),
    this.factoryUuid = const Value.absent(),
    this.name = const Value.absent(),
    this.isActive = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoryCompanion.insert({
    required String uuid,
    required String factoryUuid,
    required String name,
    required bool isActive,
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : uuid = Value(uuid),
       factoryUuid = Value(factoryUuid),
       name = Value(name),
       isActive = Value(isActive);
  static Insertable<CategoryData> custom({
    Expression<String>? uuid,
    Expression<String>? factoryUuid,
    Expression<String>? name,
    Expression<bool>? isActive,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (uuid != null) 'uuid': uuid,
      if (factoryUuid != null) 'factory_uuid': factoryUuid,
      if (name != null) 'name': name,
      if (isActive != null) 'is_active': isActive,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CategoryCompanion copyWith({
    Value<String>? uuid,
    Value<String>? factoryUuid,
    Value<String>? name,
    Value<bool>? isActive,
    Value<DateTime?>? createdAt,
    Value<DateTime?>? updatedAt,
    Value<String>? syncStatus,
    Value<int>? rowid,
  }) {
    return CategoryCompanion(
      uuid: uuid ?? this.uuid,
      factoryUuid: factoryUuid ?? this.factoryUuid,
      name: name ?? this.name,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (factoryUuid.present) {
      map['factory_uuid'] = Variable<String>(factoryUuid.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoryCompanion(')
          ..write('uuid: $uuid, ')
          ..write('factoryUuid: $factoryUuid, ')
          ..write('name: $name, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CategoryColorTable extends CategoryColor
    with TableInfo<$CategoryColorTable, CategoryColorData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoryColorTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 36,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryUuidMeta = const VerificationMeta(
    'categoryUuid',
  );
  @override
  late final GeneratedColumn<String> categoryUuid = GeneratedColumn<String>(
    'category_uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'REFERENCES category(uuid) ON DELETE CASCADE NOT NULL',
  );
  static const VerificationMeta _colorUuidMeta = const VerificationMeta(
    'colorUuid',
  );
  @override
  late final GeneratedColumn<String> colorUuid = GeneratedColumn<String>(
    'color_uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'REFERENCES color(uuid) ON DELETE CASCADE NOT NULL',
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(SyncStatus.pending),
  );
  @override
  List<GeneratedColumn> get $columns => [
    uuid,
    categoryUuid,
    colorUuid,
    createdAt,
    updatedAt,
    syncStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'category_color';
  @override
  VerificationContext validateIntegrity(
    Insertable<CategoryColorData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    } else if (isInserting) {
      context.missing(_uuidMeta);
    }
    if (data.containsKey('category_uuid')) {
      context.handle(
        _categoryUuidMeta,
        categoryUuid.isAcceptableOrUnknown(
          data['category_uuid']!,
          _categoryUuidMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_categoryUuidMeta);
    }
    if (data.containsKey('color_uuid')) {
      context.handle(
        _colorUuidMeta,
        colorUuid.isAcceptableOrUnknown(data['color_uuid']!, _colorUuidMeta),
      );
    } else if (isInserting) {
      context.missing(_colorUuidMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {uuid};
  @override
  CategoryColorData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CategoryColorData(
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      categoryUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_uuid'],
      )!,
      colorUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color_uuid'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
    );
  }

  @override
  $CategoryColorTable createAlias(String alias) {
    return $CategoryColorTable(attachedDatabase, alias);
  }
}

class CategoryColorData extends DataClass
    implements Insertable<CategoryColorData> {
  final String uuid;
  final String categoryUuid;
  final String colorUuid;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String syncStatus;
  const CategoryColorData({
    required this.uuid,
    required this.categoryUuid,
    required this.colorUuid,
    this.createdAt,
    this.updatedAt,
    required this.syncStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uuid'] = Variable<String>(uuid);
    map['category_uuid'] = Variable<String>(categoryUuid);
    map['color_uuid'] = Variable<String>(colorUuid);
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<DateTime>(createdAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  CategoryColorCompanion toCompanion(bool nullToAbsent) {
    return CategoryColorCompanion(
      uuid: Value(uuid),
      categoryUuid: Value(categoryUuid),
      colorUuid: Value(colorUuid),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory CategoryColorData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CategoryColorData(
      uuid: serializer.fromJson<String>(json['uuid']),
      categoryUuid: serializer.fromJson<String>(json['categoryUuid']),
      colorUuid: serializer.fromJson<String>(json['colorUuid']),
      createdAt: serializer.fromJson<DateTime?>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uuid': serializer.toJson<String>(uuid),
      'categoryUuid': serializer.toJson<String>(categoryUuid),
      'colorUuid': serializer.toJson<String>(colorUuid),
      'createdAt': serializer.toJson<DateTime?>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  CategoryColorData copyWith({
    String? uuid,
    String? categoryUuid,
    String? colorUuid,
    Value<DateTime?> createdAt = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
    String? syncStatus,
  }) => CategoryColorData(
    uuid: uuid ?? this.uuid,
    categoryUuid: categoryUuid ?? this.categoryUuid,
    colorUuid: colorUuid ?? this.colorUuid,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    syncStatus: syncStatus ?? this.syncStatus,
  );
  CategoryColorData copyWithCompanion(CategoryColorCompanion data) {
    return CategoryColorData(
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      categoryUuid: data.categoryUuid.present
          ? data.categoryUuid.value
          : this.categoryUuid,
      colorUuid: data.colorUuid.present ? data.colorUuid.value : this.colorUuid,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CategoryColorData(')
          ..write('uuid: $uuid, ')
          ..write('categoryUuid: $categoryUuid, ')
          ..write('colorUuid: $colorUuid, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    uuid,
    categoryUuid,
    colorUuid,
    createdAt,
    updatedAt,
    syncStatus,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CategoryColorData &&
          other.uuid == this.uuid &&
          other.categoryUuid == this.categoryUuid &&
          other.colorUuid == this.colorUuid &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.syncStatus == this.syncStatus);
}

class CategoryColorCompanion extends UpdateCompanion<CategoryColorData> {
  final Value<String> uuid;
  final Value<String> categoryUuid;
  final Value<String> colorUuid;
  final Value<DateTime?> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const CategoryColorCompanion({
    this.uuid = const Value.absent(),
    this.categoryUuid = const Value.absent(),
    this.colorUuid = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CategoryColorCompanion.insert({
    required String uuid,
    required String categoryUuid,
    required String colorUuid,
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : uuid = Value(uuid),
       categoryUuid = Value(categoryUuid),
       colorUuid = Value(colorUuid);
  static Insertable<CategoryColorData> custom({
    Expression<String>? uuid,
    Expression<String>? categoryUuid,
    Expression<String>? colorUuid,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (uuid != null) 'uuid': uuid,
      if (categoryUuid != null) 'category_uuid': categoryUuid,
      if (colorUuid != null) 'color_uuid': colorUuid,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CategoryColorCompanion copyWith({
    Value<String>? uuid,
    Value<String>? categoryUuid,
    Value<String>? colorUuid,
    Value<DateTime?>? createdAt,
    Value<DateTime?>? updatedAt,
    Value<String>? syncStatus,
    Value<int>? rowid,
  }) {
    return CategoryColorCompanion(
      uuid: uuid ?? this.uuid,
      categoryUuid: categoryUuid ?? this.categoryUuid,
      colorUuid: colorUuid ?? this.colorUuid,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (categoryUuid.present) {
      map['category_uuid'] = Variable<String>(categoryUuid.value);
    }
    if (colorUuid.present) {
      map['color_uuid'] = Variable<String>(colorUuid.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoryColorCompanion(')
          ..write('uuid: $uuid, ')
          ..write('categoryUuid: $categoryUuid, ')
          ..write('colorUuid: $colorUuid, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WareTable extends Ware with TableInfo<$WareTable, WareData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WareTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 36,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryUuidMeta = const VerificationMeta(
    'categoryUuid',
  );
  @override
  late final GeneratedColumn<String> categoryUuid = GeneratedColumn<String>(
    'category_uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'REFERENCES category(uuid) ON DELETE CASCADE NOT NULL',
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitWeightMeta = const VerificationMeta(
    'unitWeight',
  );
  @override
  late final GeneratedColumn<double> unitWeight = GeneratedColumn<double>(
    'unit_weight',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _numberPerPackMeta = const VerificationMeta(
    'numberPerPack',
  );
  @override
  late final GeneratedColumn<int> numberPerPack = GeneratedColumn<int>(
    'number_per_pack',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _numberPerMeterMeta = const VerificationMeta(
    'numberPerMeter',
  );
  @override
  late final GeneratedColumn<double> numberPerMeter = GeneratedColumn<double>(
    'number_per_meter',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _buyPriceMeta = const VerificationMeta(
    'buyPrice',
  );
  @override
  late final GeneratedColumn<int> buyPrice = GeneratedColumn<int>(
    'buy_price',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _salePriceMeta = const VerificationMeta(
    'salePrice',
  );
  @override
  late final GeneratedColumn<int> salePrice = GeneratedColumn<int>(
    'sale_price',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _salePriceUpdatedAtMeta =
      const VerificationMeta('salePriceUpdatedAt');
  @override
  late final GeneratedColumn<DateTime> salePriceUpdatedAt =
      GeneratedColumn<DateTime>(
        'sale_price_updated_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _factoryDiscountMeta = const VerificationMeta(
    'factoryDiscount',
  );
  @override
  late final GeneratedColumn<double> factoryDiscount = GeneratedColumn<double>(
    'factory_discount',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lengthMeta = const VerificationMeta('length');
  @override
  late final GeneratedColumn<double> length = GeneratedColumn<double>(
    'length',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _widthMeta = const VerificationMeta('width');
  @override
  late final GeneratedColumn<double> width = GeneratedColumn<double>(
    'width',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _thicknessMeta = const VerificationMeta(
    'thickness',
  );
  @override
  late final GeneratedColumn<double> thickness = GeneratedColumn<double>(
    'thickness',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isServiceMeta = const VerificationMeta(
    'isService',
  );
  @override
  late final GeneratedColumn<bool> isService = GeneratedColumn<bool>(
    'is_service',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_service" IN (0, 1))',
    ),
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(SyncStatus.pending),
  );
  @override
  List<GeneratedColumn> get $columns => [
    uuid,
    name,
    categoryUuid,
    unit,
    unitWeight,
    numberPerPack,
    numberPerMeter,
    buyPrice,
    salePrice,
    salePriceUpdatedAt,
    factoryDiscount,
    length,
    width,
    thickness,
    isService,
    isActive,
    createdAt,
    updatedAt,
    syncStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ware';
  @override
  VerificationContext validateIntegrity(
    Insertable<WareData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    } else if (isInserting) {
      context.missing(_uuidMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('category_uuid')) {
      context.handle(
        _categoryUuidMeta,
        categoryUuid.isAcceptableOrUnknown(
          data['category_uuid']!,
          _categoryUuidMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_categoryUuidMeta);
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    } else if (isInserting) {
      context.missing(_unitMeta);
    }
    if (data.containsKey('unit_weight')) {
      context.handle(
        _unitWeightMeta,
        unitWeight.isAcceptableOrUnknown(data['unit_weight']!, _unitWeightMeta),
      );
    }
    if (data.containsKey('number_per_pack')) {
      context.handle(
        _numberPerPackMeta,
        numberPerPack.isAcceptableOrUnknown(
          data['number_per_pack']!,
          _numberPerPackMeta,
        ),
      );
    }
    if (data.containsKey('number_per_meter')) {
      context.handle(
        _numberPerMeterMeta,
        numberPerMeter.isAcceptableOrUnknown(
          data['number_per_meter']!,
          _numberPerMeterMeta,
        ),
      );
    }
    if (data.containsKey('buy_price')) {
      context.handle(
        _buyPriceMeta,
        buyPrice.isAcceptableOrUnknown(data['buy_price']!, _buyPriceMeta),
      );
    }
    if (data.containsKey('sale_price')) {
      context.handle(
        _salePriceMeta,
        salePrice.isAcceptableOrUnknown(data['sale_price']!, _salePriceMeta),
      );
    }
    if (data.containsKey('sale_price_updated_at')) {
      context.handle(
        _salePriceUpdatedAtMeta,
        salePriceUpdatedAt.isAcceptableOrUnknown(
          data['sale_price_updated_at']!,
          _salePriceUpdatedAtMeta,
        ),
      );
    }
    if (data.containsKey('factory_discount')) {
      context.handle(
        _factoryDiscountMeta,
        factoryDiscount.isAcceptableOrUnknown(
          data['factory_discount']!,
          _factoryDiscountMeta,
        ),
      );
    }
    if (data.containsKey('length')) {
      context.handle(
        _lengthMeta,
        length.isAcceptableOrUnknown(data['length']!, _lengthMeta),
      );
    }
    if (data.containsKey('width')) {
      context.handle(
        _widthMeta,
        width.isAcceptableOrUnknown(data['width']!, _widthMeta),
      );
    }
    if (data.containsKey('thickness')) {
      context.handle(
        _thicknessMeta,
        thickness.isAcceptableOrUnknown(data['thickness']!, _thicknessMeta),
      );
    }
    if (data.containsKey('is_service')) {
      context.handle(
        _isServiceMeta,
        isService.isAcceptableOrUnknown(data['is_service']!, _isServiceMeta),
      );
    } else if (isInserting) {
      context.missing(_isServiceMeta);
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    } else if (isInserting) {
      context.missing(_isActiveMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {uuid};
  @override
  WareData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WareData(
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      categoryUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_uuid'],
      )!,
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      )!,
      unitWeight: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}unit_weight'],
      ),
      numberPerPack: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}number_per_pack'],
      ),
      numberPerMeter: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}number_per_meter'],
      ),
      buyPrice: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}buy_price'],
      ),
      salePrice: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sale_price'],
      ),
      salePriceUpdatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}sale_price_updated_at'],
      ),
      factoryDiscount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}factory_discount'],
      ),
      length: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}length'],
      ),
      width: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}width'],
      ),
      thickness: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}thickness'],
      ),
      isService: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_service'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
    );
  }

  @override
  $WareTable createAlias(String alias) {
    return $WareTable(attachedDatabase, alias);
  }
}

class WareData extends DataClass implements Insertable<WareData> {
  final String uuid;
  final String name;
  final String categoryUuid;
  final String unit;
  final double? unitWeight;
  final int? numberPerPack;
  final double? numberPerMeter;
  final int? buyPrice;
  final int? salePrice;
  final DateTime? salePriceUpdatedAt;
  final double? factoryDiscount;
  final double? length;
  final double? width;
  final double? thickness;
  final bool isService;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String syncStatus;
  const WareData({
    required this.uuid,
    required this.name,
    required this.categoryUuid,
    required this.unit,
    this.unitWeight,
    this.numberPerPack,
    this.numberPerMeter,
    this.buyPrice,
    this.salePrice,
    this.salePriceUpdatedAt,
    this.factoryDiscount,
    this.length,
    this.width,
    this.thickness,
    required this.isService,
    required this.isActive,
    this.createdAt,
    this.updatedAt,
    required this.syncStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uuid'] = Variable<String>(uuid);
    map['name'] = Variable<String>(name);
    map['category_uuid'] = Variable<String>(categoryUuid);
    map['unit'] = Variable<String>(unit);
    if (!nullToAbsent || unitWeight != null) {
      map['unit_weight'] = Variable<double>(unitWeight);
    }
    if (!nullToAbsent || numberPerPack != null) {
      map['number_per_pack'] = Variable<int>(numberPerPack);
    }
    if (!nullToAbsent || numberPerMeter != null) {
      map['number_per_meter'] = Variable<double>(numberPerMeter);
    }
    if (!nullToAbsent || buyPrice != null) {
      map['buy_price'] = Variable<int>(buyPrice);
    }
    if (!nullToAbsent || salePrice != null) {
      map['sale_price'] = Variable<int>(salePrice);
    }
    if (!nullToAbsent || salePriceUpdatedAt != null) {
      map['sale_price_updated_at'] = Variable<DateTime>(salePriceUpdatedAt);
    }
    if (!nullToAbsent || factoryDiscount != null) {
      map['factory_discount'] = Variable<double>(factoryDiscount);
    }
    if (!nullToAbsent || length != null) {
      map['length'] = Variable<double>(length);
    }
    if (!nullToAbsent || width != null) {
      map['width'] = Variable<double>(width);
    }
    if (!nullToAbsent || thickness != null) {
      map['thickness'] = Variable<double>(thickness);
    }
    map['is_service'] = Variable<bool>(isService);
    map['is_active'] = Variable<bool>(isActive);
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<DateTime>(createdAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  WareCompanion toCompanion(bool nullToAbsent) {
    return WareCompanion(
      uuid: Value(uuid),
      name: Value(name),
      categoryUuid: Value(categoryUuid),
      unit: Value(unit),
      unitWeight: unitWeight == null && nullToAbsent
          ? const Value.absent()
          : Value(unitWeight),
      numberPerPack: numberPerPack == null && nullToAbsent
          ? const Value.absent()
          : Value(numberPerPack),
      numberPerMeter: numberPerMeter == null && nullToAbsent
          ? const Value.absent()
          : Value(numberPerMeter),
      buyPrice: buyPrice == null && nullToAbsent
          ? const Value.absent()
          : Value(buyPrice),
      salePrice: salePrice == null && nullToAbsent
          ? const Value.absent()
          : Value(salePrice),
      salePriceUpdatedAt: salePriceUpdatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(salePriceUpdatedAt),
      factoryDiscount: factoryDiscount == null && nullToAbsent
          ? const Value.absent()
          : Value(factoryDiscount),
      length: length == null && nullToAbsent
          ? const Value.absent()
          : Value(length),
      width: width == null && nullToAbsent
          ? const Value.absent()
          : Value(width),
      thickness: thickness == null && nullToAbsent
          ? const Value.absent()
          : Value(thickness),
      isService: Value(isService),
      isActive: Value(isActive),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory WareData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WareData(
      uuid: serializer.fromJson<String>(json['uuid']),
      name: serializer.fromJson<String>(json['name']),
      categoryUuid: serializer.fromJson<String>(json['categoryUuid']),
      unit: serializer.fromJson<String>(json['unit']),
      unitWeight: serializer.fromJson<double?>(json['unitWeight']),
      numberPerPack: serializer.fromJson<int?>(json['numberPerPack']),
      numberPerMeter: serializer.fromJson<double?>(json['numberPerMeter']),
      buyPrice: serializer.fromJson<int?>(json['buyPrice']),
      salePrice: serializer.fromJson<int?>(json['salePrice']),
      salePriceUpdatedAt: serializer.fromJson<DateTime?>(
        json['salePriceUpdatedAt'],
      ),
      factoryDiscount: serializer.fromJson<double?>(json['factoryDiscount']),
      length: serializer.fromJson<double?>(json['length']),
      width: serializer.fromJson<double?>(json['width']),
      thickness: serializer.fromJson<double?>(json['thickness']),
      isService: serializer.fromJson<bool>(json['isService']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      createdAt: serializer.fromJson<DateTime?>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uuid': serializer.toJson<String>(uuid),
      'name': serializer.toJson<String>(name),
      'categoryUuid': serializer.toJson<String>(categoryUuid),
      'unit': serializer.toJson<String>(unit),
      'unitWeight': serializer.toJson<double?>(unitWeight),
      'numberPerPack': serializer.toJson<int?>(numberPerPack),
      'numberPerMeter': serializer.toJson<double?>(numberPerMeter),
      'buyPrice': serializer.toJson<int?>(buyPrice),
      'salePrice': serializer.toJson<int?>(salePrice),
      'salePriceUpdatedAt': serializer.toJson<DateTime?>(salePriceUpdatedAt),
      'factoryDiscount': serializer.toJson<double?>(factoryDiscount),
      'length': serializer.toJson<double?>(length),
      'width': serializer.toJson<double?>(width),
      'thickness': serializer.toJson<double?>(thickness),
      'isService': serializer.toJson<bool>(isService),
      'isActive': serializer.toJson<bool>(isActive),
      'createdAt': serializer.toJson<DateTime?>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  WareData copyWith({
    String? uuid,
    String? name,
    String? categoryUuid,
    String? unit,
    Value<double?> unitWeight = const Value.absent(),
    Value<int?> numberPerPack = const Value.absent(),
    Value<double?> numberPerMeter = const Value.absent(),
    Value<int?> buyPrice = const Value.absent(),
    Value<int?> salePrice = const Value.absent(),
    Value<DateTime?> salePriceUpdatedAt = const Value.absent(),
    Value<double?> factoryDiscount = const Value.absent(),
    Value<double?> length = const Value.absent(),
    Value<double?> width = const Value.absent(),
    Value<double?> thickness = const Value.absent(),
    bool? isService,
    bool? isActive,
    Value<DateTime?> createdAt = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
    String? syncStatus,
  }) => WareData(
    uuid: uuid ?? this.uuid,
    name: name ?? this.name,
    categoryUuid: categoryUuid ?? this.categoryUuid,
    unit: unit ?? this.unit,
    unitWeight: unitWeight.present ? unitWeight.value : this.unitWeight,
    numberPerPack: numberPerPack.present
        ? numberPerPack.value
        : this.numberPerPack,
    numberPerMeter: numberPerMeter.present
        ? numberPerMeter.value
        : this.numberPerMeter,
    buyPrice: buyPrice.present ? buyPrice.value : this.buyPrice,
    salePrice: salePrice.present ? salePrice.value : this.salePrice,
    salePriceUpdatedAt: salePriceUpdatedAt.present
        ? salePriceUpdatedAt.value
        : this.salePriceUpdatedAt,
    factoryDiscount: factoryDiscount.present
        ? factoryDiscount.value
        : this.factoryDiscount,
    length: length.present ? length.value : this.length,
    width: width.present ? width.value : this.width,
    thickness: thickness.present ? thickness.value : this.thickness,
    isService: isService ?? this.isService,
    isActive: isActive ?? this.isActive,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    syncStatus: syncStatus ?? this.syncStatus,
  );
  WareData copyWithCompanion(WareCompanion data) {
    return WareData(
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      name: data.name.present ? data.name.value : this.name,
      categoryUuid: data.categoryUuid.present
          ? data.categoryUuid.value
          : this.categoryUuid,
      unit: data.unit.present ? data.unit.value : this.unit,
      unitWeight: data.unitWeight.present
          ? data.unitWeight.value
          : this.unitWeight,
      numberPerPack: data.numberPerPack.present
          ? data.numberPerPack.value
          : this.numberPerPack,
      numberPerMeter: data.numberPerMeter.present
          ? data.numberPerMeter.value
          : this.numberPerMeter,
      buyPrice: data.buyPrice.present ? data.buyPrice.value : this.buyPrice,
      salePrice: data.salePrice.present ? data.salePrice.value : this.salePrice,
      salePriceUpdatedAt: data.salePriceUpdatedAt.present
          ? data.salePriceUpdatedAt.value
          : this.salePriceUpdatedAt,
      factoryDiscount: data.factoryDiscount.present
          ? data.factoryDiscount.value
          : this.factoryDiscount,
      length: data.length.present ? data.length.value : this.length,
      width: data.width.present ? data.width.value : this.width,
      thickness: data.thickness.present ? data.thickness.value : this.thickness,
      isService: data.isService.present ? data.isService.value : this.isService,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WareData(')
          ..write('uuid: $uuid, ')
          ..write('name: $name, ')
          ..write('categoryUuid: $categoryUuid, ')
          ..write('unit: $unit, ')
          ..write('unitWeight: $unitWeight, ')
          ..write('numberPerPack: $numberPerPack, ')
          ..write('numberPerMeter: $numberPerMeter, ')
          ..write('buyPrice: $buyPrice, ')
          ..write('salePrice: $salePrice, ')
          ..write('salePriceUpdatedAt: $salePriceUpdatedAt, ')
          ..write('factoryDiscount: $factoryDiscount, ')
          ..write('length: $length, ')
          ..write('width: $width, ')
          ..write('thickness: $thickness, ')
          ..write('isService: $isService, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    uuid,
    name,
    categoryUuid,
    unit,
    unitWeight,
    numberPerPack,
    numberPerMeter,
    buyPrice,
    salePrice,
    salePriceUpdatedAt,
    factoryDiscount,
    length,
    width,
    thickness,
    isService,
    isActive,
    createdAt,
    updatedAt,
    syncStatus,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WareData &&
          other.uuid == this.uuid &&
          other.name == this.name &&
          other.categoryUuid == this.categoryUuid &&
          other.unit == this.unit &&
          other.unitWeight == this.unitWeight &&
          other.numberPerPack == this.numberPerPack &&
          other.numberPerMeter == this.numberPerMeter &&
          other.buyPrice == this.buyPrice &&
          other.salePrice == this.salePrice &&
          other.salePriceUpdatedAt == this.salePriceUpdatedAt &&
          other.factoryDiscount == this.factoryDiscount &&
          other.length == this.length &&
          other.width == this.width &&
          other.thickness == this.thickness &&
          other.isService == this.isService &&
          other.isActive == this.isActive &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.syncStatus == this.syncStatus);
}

class WareCompanion extends UpdateCompanion<WareData> {
  final Value<String> uuid;
  final Value<String> name;
  final Value<String> categoryUuid;
  final Value<String> unit;
  final Value<double?> unitWeight;
  final Value<int?> numberPerPack;
  final Value<double?> numberPerMeter;
  final Value<int?> buyPrice;
  final Value<int?> salePrice;
  final Value<DateTime?> salePriceUpdatedAt;
  final Value<double?> factoryDiscount;
  final Value<double?> length;
  final Value<double?> width;
  final Value<double?> thickness;
  final Value<bool> isService;
  final Value<bool> isActive;
  final Value<DateTime?> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const WareCompanion({
    this.uuid = const Value.absent(),
    this.name = const Value.absent(),
    this.categoryUuid = const Value.absent(),
    this.unit = const Value.absent(),
    this.unitWeight = const Value.absent(),
    this.numberPerPack = const Value.absent(),
    this.numberPerMeter = const Value.absent(),
    this.buyPrice = const Value.absent(),
    this.salePrice = const Value.absent(),
    this.salePriceUpdatedAt = const Value.absent(),
    this.factoryDiscount = const Value.absent(),
    this.length = const Value.absent(),
    this.width = const Value.absent(),
    this.thickness = const Value.absent(),
    this.isService = const Value.absent(),
    this.isActive = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WareCompanion.insert({
    required String uuid,
    required String name,
    required String categoryUuid,
    required String unit,
    this.unitWeight = const Value.absent(),
    this.numberPerPack = const Value.absent(),
    this.numberPerMeter = const Value.absent(),
    this.buyPrice = const Value.absent(),
    this.salePrice = const Value.absent(),
    this.salePriceUpdatedAt = const Value.absent(),
    this.factoryDiscount = const Value.absent(),
    this.length = const Value.absent(),
    this.width = const Value.absent(),
    this.thickness = const Value.absent(),
    required bool isService,
    required bool isActive,
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : uuid = Value(uuid),
       name = Value(name),
       categoryUuid = Value(categoryUuid),
       unit = Value(unit),
       isService = Value(isService),
       isActive = Value(isActive);
  static Insertable<WareData> custom({
    Expression<String>? uuid,
    Expression<String>? name,
    Expression<String>? categoryUuid,
    Expression<String>? unit,
    Expression<double>? unitWeight,
    Expression<int>? numberPerPack,
    Expression<double>? numberPerMeter,
    Expression<int>? buyPrice,
    Expression<int>? salePrice,
    Expression<DateTime>? salePriceUpdatedAt,
    Expression<double>? factoryDiscount,
    Expression<double>? length,
    Expression<double>? width,
    Expression<double>? thickness,
    Expression<bool>? isService,
    Expression<bool>? isActive,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (uuid != null) 'uuid': uuid,
      if (name != null) 'name': name,
      if (categoryUuid != null) 'category_uuid': categoryUuid,
      if (unit != null) 'unit': unit,
      if (unitWeight != null) 'unit_weight': unitWeight,
      if (numberPerPack != null) 'number_per_pack': numberPerPack,
      if (numberPerMeter != null) 'number_per_meter': numberPerMeter,
      if (buyPrice != null) 'buy_price': buyPrice,
      if (salePrice != null) 'sale_price': salePrice,
      if (salePriceUpdatedAt != null)
        'sale_price_updated_at': salePriceUpdatedAt,
      if (factoryDiscount != null) 'factory_discount': factoryDiscount,
      if (length != null) 'length': length,
      if (width != null) 'width': width,
      if (thickness != null) 'thickness': thickness,
      if (isService != null) 'is_service': isService,
      if (isActive != null) 'is_active': isActive,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WareCompanion copyWith({
    Value<String>? uuid,
    Value<String>? name,
    Value<String>? categoryUuid,
    Value<String>? unit,
    Value<double?>? unitWeight,
    Value<int?>? numberPerPack,
    Value<double?>? numberPerMeter,
    Value<int?>? buyPrice,
    Value<int?>? salePrice,
    Value<DateTime?>? salePriceUpdatedAt,
    Value<double?>? factoryDiscount,
    Value<double?>? length,
    Value<double?>? width,
    Value<double?>? thickness,
    Value<bool>? isService,
    Value<bool>? isActive,
    Value<DateTime?>? createdAt,
    Value<DateTime?>? updatedAt,
    Value<String>? syncStatus,
    Value<int>? rowid,
  }) {
    return WareCompanion(
      uuid: uuid ?? this.uuid,
      name: name ?? this.name,
      categoryUuid: categoryUuid ?? this.categoryUuid,
      unit: unit ?? this.unit,
      unitWeight: unitWeight ?? this.unitWeight,
      numberPerPack: numberPerPack ?? this.numberPerPack,
      numberPerMeter: numberPerMeter ?? this.numberPerMeter,
      buyPrice: buyPrice ?? this.buyPrice,
      salePrice: salePrice ?? this.salePrice,
      salePriceUpdatedAt: salePriceUpdatedAt ?? this.salePriceUpdatedAt,
      factoryDiscount: factoryDiscount ?? this.factoryDiscount,
      length: length ?? this.length,
      width: width ?? this.width,
      thickness: thickness ?? this.thickness,
      isService: isService ?? this.isService,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (categoryUuid.present) {
      map['category_uuid'] = Variable<String>(categoryUuid.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (unitWeight.present) {
      map['unit_weight'] = Variable<double>(unitWeight.value);
    }
    if (numberPerPack.present) {
      map['number_per_pack'] = Variable<int>(numberPerPack.value);
    }
    if (numberPerMeter.present) {
      map['number_per_meter'] = Variable<double>(numberPerMeter.value);
    }
    if (buyPrice.present) {
      map['buy_price'] = Variable<int>(buyPrice.value);
    }
    if (salePrice.present) {
      map['sale_price'] = Variable<int>(salePrice.value);
    }
    if (salePriceUpdatedAt.present) {
      map['sale_price_updated_at'] = Variable<DateTime>(
        salePriceUpdatedAt.value,
      );
    }
    if (factoryDiscount.present) {
      map['factory_discount'] = Variable<double>(factoryDiscount.value);
    }
    if (length.present) {
      map['length'] = Variable<double>(length.value);
    }
    if (width.present) {
      map['width'] = Variable<double>(width.value);
    }
    if (thickness.present) {
      map['thickness'] = Variable<double>(thickness.value);
    }
    if (isService.present) {
      map['is_service'] = Variable<bool>(isService.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WareCompanion(')
          ..write('uuid: $uuid, ')
          ..write('name: $name, ')
          ..write('categoryUuid: $categoryUuid, ')
          ..write('unit: $unit, ')
          ..write('unitWeight: $unitWeight, ')
          ..write('numberPerPack: $numberPerPack, ')
          ..write('numberPerMeter: $numberPerMeter, ')
          ..write('buyPrice: $buyPrice, ')
          ..write('salePrice: $salePrice, ')
          ..write('salePriceUpdatedAt: $salePriceUpdatedAt, ')
          ..write('factoryDiscount: $factoryDiscount, ')
          ..write('length: $length, ')
          ..write('width: $width, ')
          ..write('thickness: $thickness, ')
          ..write('isService: $isService, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PayTable extends Pay with TableInfo<$PayTable, PayData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PayTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 36,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _personUuidMeta = const VerificationMeta(
    'personUuid',
  );
  @override
  late final GeneratedColumn<String> personUuid = GeneratedColumn<String>(
    'person_uuid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    $customConstraints: 'REFERENCES person(uuid) ON DELETE CASCADE',
  );
  static const VerificationMeta _payMethodMeta = const VerificationMeta(
    'payMethod',
  );
  @override
  late final GeneratedColumn<String> payMethod = GeneratedColumn<String>(
    'pay_method',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descMeta = const VerificationMeta('desc');
  @override
  late final GeneratedColumn<String> desc = GeneratedColumn<String>(
    'desc',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _chequeUuidMeta = const VerificationMeta(
    'chequeUuid',
  );
  @override
  late final GeneratedColumn<String> chequeUuid = GeneratedColumn<String>(
    'cheque_uuid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(SyncStatus.pending),
  );
  @override
  List<GeneratedColumn> get $columns => [
    uuid,
    date,
    personUuid,
    payMethod,
    amount,
    desc,
    type,
    chequeUuid,
    createdAt,
    updatedAt,
    syncStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'pay';
  @override
  VerificationContext validateIntegrity(
    Insertable<PayData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    } else if (isInserting) {
      context.missing(_uuidMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('person_uuid')) {
      context.handle(
        _personUuidMeta,
        personUuid.isAcceptableOrUnknown(data['person_uuid']!, _personUuidMeta),
      );
    }
    if (data.containsKey('pay_method')) {
      context.handle(
        _payMethodMeta,
        payMethod.isAcceptableOrUnknown(data['pay_method']!, _payMethodMeta),
      );
    } else if (isInserting) {
      context.missing(_payMethodMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('desc')) {
      context.handle(
        _descMeta,
        desc.isAcceptableOrUnknown(data['desc']!, _descMeta),
      );
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('cheque_uuid')) {
      context.handle(
        _chequeUuidMeta,
        chequeUuid.isAcceptableOrUnknown(data['cheque_uuid']!, _chequeUuidMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {uuid};
  @override
  PayData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PayData(
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      personUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}person_uuid'],
      ),
      payMethod: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pay_method'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      desc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}desc'],
      ),
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      chequeUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cheque_uuid'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
    );
  }

  @override
  $PayTable createAlias(String alias) {
    return $PayTable(attachedDatabase, alias);
  }
}

class PayData extends DataClass implements Insertable<PayData> {
  final String uuid;
  final DateTime date;
  final String? personUuid;
  final String payMethod;
  final int amount;
  final String? desc;
  final String type;
  final String? chequeUuid;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String syncStatus;
  const PayData({
    required this.uuid,
    required this.date,
    this.personUuid,
    required this.payMethod,
    required this.amount,
    this.desc,
    required this.type,
    this.chequeUuid,
    this.createdAt,
    this.updatedAt,
    required this.syncStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uuid'] = Variable<String>(uuid);
    map['date'] = Variable<DateTime>(date);
    if (!nullToAbsent || personUuid != null) {
      map['person_uuid'] = Variable<String>(personUuid);
    }
    map['pay_method'] = Variable<String>(payMethod);
    map['amount'] = Variable<int>(amount);
    if (!nullToAbsent || desc != null) {
      map['desc'] = Variable<String>(desc);
    }
    map['type'] = Variable<String>(type);
    if (!nullToAbsent || chequeUuid != null) {
      map['cheque_uuid'] = Variable<String>(chequeUuid);
    }
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<DateTime>(createdAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  PayCompanion toCompanion(bool nullToAbsent) {
    return PayCompanion(
      uuid: Value(uuid),
      date: Value(date),
      personUuid: personUuid == null && nullToAbsent
          ? const Value.absent()
          : Value(personUuid),
      payMethod: Value(payMethod),
      amount: Value(amount),
      desc: desc == null && nullToAbsent ? const Value.absent() : Value(desc),
      type: Value(type),
      chequeUuid: chequeUuid == null && nullToAbsent
          ? const Value.absent()
          : Value(chequeUuid),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory PayData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PayData(
      uuid: serializer.fromJson<String>(json['uuid']),
      date: serializer.fromJson<DateTime>(json['date']),
      personUuid: serializer.fromJson<String?>(json['personUuid']),
      payMethod: serializer.fromJson<String>(json['payMethod']),
      amount: serializer.fromJson<int>(json['amount']),
      desc: serializer.fromJson<String?>(json['desc']),
      type: serializer.fromJson<String>(json['type']),
      chequeUuid: serializer.fromJson<String?>(json['chequeUuid']),
      createdAt: serializer.fromJson<DateTime?>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uuid': serializer.toJson<String>(uuid),
      'date': serializer.toJson<DateTime>(date),
      'personUuid': serializer.toJson<String?>(personUuid),
      'payMethod': serializer.toJson<String>(payMethod),
      'amount': serializer.toJson<int>(amount),
      'desc': serializer.toJson<String?>(desc),
      'type': serializer.toJson<String>(type),
      'chequeUuid': serializer.toJson<String?>(chequeUuid),
      'createdAt': serializer.toJson<DateTime?>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  PayData copyWith({
    String? uuid,
    DateTime? date,
    Value<String?> personUuid = const Value.absent(),
    String? payMethod,
    int? amount,
    Value<String?> desc = const Value.absent(),
    String? type,
    Value<String?> chequeUuid = const Value.absent(),
    Value<DateTime?> createdAt = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
    String? syncStatus,
  }) => PayData(
    uuid: uuid ?? this.uuid,
    date: date ?? this.date,
    personUuid: personUuid.present ? personUuid.value : this.personUuid,
    payMethod: payMethod ?? this.payMethod,
    amount: amount ?? this.amount,
    desc: desc.present ? desc.value : this.desc,
    type: type ?? this.type,
    chequeUuid: chequeUuid.present ? chequeUuid.value : this.chequeUuid,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    syncStatus: syncStatus ?? this.syncStatus,
  );
  PayData copyWithCompanion(PayCompanion data) {
    return PayData(
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      date: data.date.present ? data.date.value : this.date,
      personUuid: data.personUuid.present
          ? data.personUuid.value
          : this.personUuid,
      payMethod: data.payMethod.present ? data.payMethod.value : this.payMethod,
      amount: data.amount.present ? data.amount.value : this.amount,
      desc: data.desc.present ? data.desc.value : this.desc,
      type: data.type.present ? data.type.value : this.type,
      chequeUuid: data.chequeUuid.present
          ? data.chequeUuid.value
          : this.chequeUuid,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PayData(')
          ..write('uuid: $uuid, ')
          ..write('date: $date, ')
          ..write('personUuid: $personUuid, ')
          ..write('payMethod: $payMethod, ')
          ..write('amount: $amount, ')
          ..write('desc: $desc, ')
          ..write('type: $type, ')
          ..write('chequeUuid: $chequeUuid, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    uuid,
    date,
    personUuid,
    payMethod,
    amount,
    desc,
    type,
    chequeUuid,
    createdAt,
    updatedAt,
    syncStatus,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PayData &&
          other.uuid == this.uuid &&
          other.date == this.date &&
          other.personUuid == this.personUuid &&
          other.payMethod == this.payMethod &&
          other.amount == this.amount &&
          other.desc == this.desc &&
          other.type == this.type &&
          other.chequeUuid == this.chequeUuid &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.syncStatus == this.syncStatus);
}

class PayCompanion extends UpdateCompanion<PayData> {
  final Value<String> uuid;
  final Value<DateTime> date;
  final Value<String?> personUuid;
  final Value<String> payMethod;
  final Value<int> amount;
  final Value<String?> desc;
  final Value<String> type;
  final Value<String?> chequeUuid;
  final Value<DateTime?> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const PayCompanion({
    this.uuid = const Value.absent(),
    this.date = const Value.absent(),
    this.personUuid = const Value.absent(),
    this.payMethod = const Value.absent(),
    this.amount = const Value.absent(),
    this.desc = const Value.absent(),
    this.type = const Value.absent(),
    this.chequeUuid = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PayCompanion.insert({
    required String uuid,
    required DateTime date,
    this.personUuid = const Value.absent(),
    required String payMethod,
    required int amount,
    this.desc = const Value.absent(),
    required String type,
    this.chequeUuid = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : uuid = Value(uuid),
       date = Value(date),
       payMethod = Value(payMethod),
       amount = Value(amount),
       type = Value(type);
  static Insertable<PayData> custom({
    Expression<String>? uuid,
    Expression<DateTime>? date,
    Expression<String>? personUuid,
    Expression<String>? payMethod,
    Expression<int>? amount,
    Expression<String>? desc,
    Expression<String>? type,
    Expression<String>? chequeUuid,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (uuid != null) 'uuid': uuid,
      if (date != null) 'date': date,
      if (personUuid != null) 'person_uuid': personUuid,
      if (payMethod != null) 'pay_method': payMethod,
      if (amount != null) 'amount': amount,
      if (desc != null) 'desc': desc,
      if (type != null) 'type': type,
      if (chequeUuid != null) 'cheque_uuid': chequeUuid,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PayCompanion copyWith({
    Value<String>? uuid,
    Value<DateTime>? date,
    Value<String?>? personUuid,
    Value<String>? payMethod,
    Value<int>? amount,
    Value<String?>? desc,
    Value<String>? type,
    Value<String?>? chequeUuid,
    Value<DateTime?>? createdAt,
    Value<DateTime?>? updatedAt,
    Value<String>? syncStatus,
    Value<int>? rowid,
  }) {
    return PayCompanion(
      uuid: uuid ?? this.uuid,
      date: date ?? this.date,
      personUuid: personUuid ?? this.personUuid,
      payMethod: payMethod ?? this.payMethod,
      amount: amount ?? this.amount,
      desc: desc ?? this.desc,
      type: type ?? this.type,
      chequeUuid: chequeUuid ?? this.chequeUuid,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (personUuid.present) {
      map['person_uuid'] = Variable<String>(personUuid.value);
    }
    if (payMethod.present) {
      map['pay_method'] = Variable<String>(payMethod.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (desc.present) {
      map['desc'] = Variable<String>(desc.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (chequeUuid.present) {
      map['cheque_uuid'] = Variable<String>(chequeUuid.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PayCompanion(')
          ..write('uuid: $uuid, ')
          ..write('date: $date, ')
          ..write('personUuid: $personUuid, ')
          ..write('payMethod: $payMethod, ')
          ..write('amount: $amount, ')
          ..write('desc: $desc, ')
          ..write('type: $type, ')
          ..write('chequeUuid: $chequeUuid, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ChequeTable extends Cheque with TableInfo<$ChequeTable, ChequeData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChequeTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 36,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bankMeta = const VerificationMeta('bank');
  @override
  late final GeneratedColumn<String> bank = GeneratedColumn<String>(
    'bank',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bankCodeMeta = const VerificationMeta(
    'bankCode',
  );
  @override
  late final GeneratedColumn<int> bankCode = GeneratedColumn<int>(
    'bank_code',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ownerMeta = const VerificationMeta('owner');
  @override
  late final GeneratedColumn<String> owner = GeneratedColumn<String>(
    'owner',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _receiverMeta = const VerificationMeta(
    'receiver',
  );
  @override
  late final GeneratedColumn<String> receiver = GeneratedColumn<String>(
    'receiver',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _receiverCodeMeta = const VerificationMeta(
    'receiverCode',
  );
  @override
  late final GeneratedColumn<String> receiverCode = GeneratedColumn<String>(
    'receiver_code',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 10,
      maxTextLength: 10,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serieMeta = const VerificationMeta('serie');
  @override
  late final GeneratedColumn<String> serie = GeneratedColumn<String>(
    'serie',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sayadMeta = const VerificationMeta('sayad');
  @override
  late final GeneratedColumn<String> sayad = GeneratedColumn<String>(
    'sayad',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sentBankMeta = const VerificationMeta(
    'sentBank',
  );
  @override
  late final GeneratedColumn<bool> sentBank = GeneratedColumn<bool>(
    'sent_bank',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("sent_bank" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isRegisteredMeta = const VerificationMeta(
    'isRegistered',
  );
  @override
  late final GeneratedColumn<bool> isRegistered = GeneratedColumn<bool>(
    'is_registered',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_registered" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(SyncStatus.pending),
  );
  @override
  List<GeneratedColumn> get $columns => [
    uuid,
    date,
    code,
    bank,
    bankCode,
    owner,
    receiver,
    receiverCode,
    amount,
    status,
    serie,
    sayad,
    sentBank,
    isRegistered,
    createdAt,
    updatedAt,
    syncStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cheque';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChequeData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    } else if (isInserting) {
      context.missing(_uuidMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    }
    if (data.containsKey('bank')) {
      context.handle(
        _bankMeta,
        bank.isAcceptableOrUnknown(data['bank']!, _bankMeta),
      );
    }
    if (data.containsKey('bank_code')) {
      context.handle(
        _bankCodeMeta,
        bankCode.isAcceptableOrUnknown(data['bank_code']!, _bankCodeMeta),
      );
    }
    if (data.containsKey('owner')) {
      context.handle(
        _ownerMeta,
        owner.isAcceptableOrUnknown(data['owner']!, _ownerMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerMeta);
    }
    if (data.containsKey('receiver')) {
      context.handle(
        _receiverMeta,
        receiver.isAcceptableOrUnknown(data['receiver']!, _receiverMeta),
      );
    }
    if (data.containsKey('receiver_code')) {
      context.handle(
        _receiverCodeMeta,
        receiverCode.isAcceptableOrUnknown(
          data['receiver_code']!,
          _receiverCodeMeta,
        ),
      );
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('serie')) {
      context.handle(
        _serieMeta,
        serie.isAcceptableOrUnknown(data['serie']!, _serieMeta),
      );
    }
    if (data.containsKey('sayad')) {
      context.handle(
        _sayadMeta,
        sayad.isAcceptableOrUnknown(data['sayad']!, _sayadMeta),
      );
    }
    if (data.containsKey('sent_bank')) {
      context.handle(
        _sentBankMeta,
        sentBank.isAcceptableOrUnknown(data['sent_bank']!, _sentBankMeta),
      );
    }
    if (data.containsKey('is_registered')) {
      context.handle(
        _isRegisteredMeta,
        isRegistered.isAcceptableOrUnknown(
          data['is_registered']!,
          _isRegisteredMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {uuid};
  @override
  ChequeData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChequeData(
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      ),
      bank: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bank'],
      ),
      bankCode: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bank_code'],
      ),
      owner: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner'],
      )!,
      receiver: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}receiver'],
      ),
      receiverCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}receiver_code'],
      ),
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      serie: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}serie'],
      ),
      sayad: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sayad'],
      ),
      sentBank: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}sent_bank'],
      )!,
      isRegistered: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_registered'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
    );
  }

  @override
  $ChequeTable createAlias(String alias) {
    return $ChequeTable(attachedDatabase, alias);
  }
}

class ChequeData extends DataClass implements Insertable<ChequeData> {
  final String uuid;
  final DateTime date;
  final String? code;
  final String? bank;
  final int? bankCode;
  final String owner;
  final String? receiver;
  final String? receiverCode;
  final int amount;
  final String status;
  final String? serie;
  final String? sayad;
  final bool sentBank;
  final bool isRegistered;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String syncStatus;
  const ChequeData({
    required this.uuid,
    required this.date,
    this.code,
    this.bank,
    this.bankCode,
    required this.owner,
    this.receiver,
    this.receiverCode,
    required this.amount,
    required this.status,
    this.serie,
    this.sayad,
    required this.sentBank,
    required this.isRegistered,
    this.createdAt,
    this.updatedAt,
    required this.syncStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uuid'] = Variable<String>(uuid);
    map['date'] = Variable<DateTime>(date);
    if (!nullToAbsent || code != null) {
      map['code'] = Variable<String>(code);
    }
    if (!nullToAbsent || bank != null) {
      map['bank'] = Variable<String>(bank);
    }
    if (!nullToAbsent || bankCode != null) {
      map['bank_code'] = Variable<int>(bankCode);
    }
    map['owner'] = Variable<String>(owner);
    if (!nullToAbsent || receiver != null) {
      map['receiver'] = Variable<String>(receiver);
    }
    if (!nullToAbsent || receiverCode != null) {
      map['receiver_code'] = Variable<String>(receiverCode);
    }
    map['amount'] = Variable<int>(amount);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || serie != null) {
      map['serie'] = Variable<String>(serie);
    }
    if (!nullToAbsent || sayad != null) {
      map['sayad'] = Variable<String>(sayad);
    }
    map['sent_bank'] = Variable<bool>(sentBank);
    map['is_registered'] = Variable<bool>(isRegistered);
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<DateTime>(createdAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  ChequeCompanion toCompanion(bool nullToAbsent) {
    return ChequeCompanion(
      uuid: Value(uuid),
      date: Value(date),
      code: code == null && nullToAbsent ? const Value.absent() : Value(code),
      bank: bank == null && nullToAbsent ? const Value.absent() : Value(bank),
      bankCode: bankCode == null && nullToAbsent
          ? const Value.absent()
          : Value(bankCode),
      owner: Value(owner),
      receiver: receiver == null && nullToAbsent
          ? const Value.absent()
          : Value(receiver),
      receiverCode: receiverCode == null && nullToAbsent
          ? const Value.absent()
          : Value(receiverCode),
      amount: Value(amount),
      status: Value(status),
      serie: serie == null && nullToAbsent
          ? const Value.absent()
          : Value(serie),
      sayad: sayad == null && nullToAbsent
          ? const Value.absent()
          : Value(sayad),
      sentBank: Value(sentBank),
      isRegistered: Value(isRegistered),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory ChequeData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChequeData(
      uuid: serializer.fromJson<String>(json['uuid']),
      date: serializer.fromJson<DateTime>(json['date']),
      code: serializer.fromJson<String?>(json['code']),
      bank: serializer.fromJson<String?>(json['bank']),
      bankCode: serializer.fromJson<int?>(json['bankCode']),
      owner: serializer.fromJson<String>(json['owner']),
      receiver: serializer.fromJson<String?>(json['receiver']),
      receiverCode: serializer.fromJson<String?>(json['receiverCode']),
      amount: serializer.fromJson<int>(json['amount']),
      status: serializer.fromJson<String>(json['status']),
      serie: serializer.fromJson<String?>(json['serie']),
      sayad: serializer.fromJson<String?>(json['sayad']),
      sentBank: serializer.fromJson<bool>(json['sentBank']),
      isRegistered: serializer.fromJson<bool>(json['isRegistered']),
      createdAt: serializer.fromJson<DateTime?>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uuid': serializer.toJson<String>(uuid),
      'date': serializer.toJson<DateTime>(date),
      'code': serializer.toJson<String?>(code),
      'bank': serializer.toJson<String?>(bank),
      'bankCode': serializer.toJson<int?>(bankCode),
      'owner': serializer.toJson<String>(owner),
      'receiver': serializer.toJson<String?>(receiver),
      'receiverCode': serializer.toJson<String?>(receiverCode),
      'amount': serializer.toJson<int>(amount),
      'status': serializer.toJson<String>(status),
      'serie': serializer.toJson<String?>(serie),
      'sayad': serializer.toJson<String?>(sayad),
      'sentBank': serializer.toJson<bool>(sentBank),
      'isRegistered': serializer.toJson<bool>(isRegistered),
      'createdAt': serializer.toJson<DateTime?>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  ChequeData copyWith({
    String? uuid,
    DateTime? date,
    Value<String?> code = const Value.absent(),
    Value<String?> bank = const Value.absent(),
    Value<int?> bankCode = const Value.absent(),
    String? owner,
    Value<String?> receiver = const Value.absent(),
    Value<String?> receiverCode = const Value.absent(),
    int? amount,
    String? status,
    Value<String?> serie = const Value.absent(),
    Value<String?> sayad = const Value.absent(),
    bool? sentBank,
    bool? isRegistered,
    Value<DateTime?> createdAt = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
    String? syncStatus,
  }) => ChequeData(
    uuid: uuid ?? this.uuid,
    date: date ?? this.date,
    code: code.present ? code.value : this.code,
    bank: bank.present ? bank.value : this.bank,
    bankCode: bankCode.present ? bankCode.value : this.bankCode,
    owner: owner ?? this.owner,
    receiver: receiver.present ? receiver.value : this.receiver,
    receiverCode: receiverCode.present ? receiverCode.value : this.receiverCode,
    amount: amount ?? this.amount,
    status: status ?? this.status,
    serie: serie.present ? serie.value : this.serie,
    sayad: sayad.present ? sayad.value : this.sayad,
    sentBank: sentBank ?? this.sentBank,
    isRegistered: isRegistered ?? this.isRegistered,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    syncStatus: syncStatus ?? this.syncStatus,
  );
  ChequeData copyWithCompanion(ChequeCompanion data) {
    return ChequeData(
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      date: data.date.present ? data.date.value : this.date,
      code: data.code.present ? data.code.value : this.code,
      bank: data.bank.present ? data.bank.value : this.bank,
      bankCode: data.bankCode.present ? data.bankCode.value : this.bankCode,
      owner: data.owner.present ? data.owner.value : this.owner,
      receiver: data.receiver.present ? data.receiver.value : this.receiver,
      receiverCode: data.receiverCode.present
          ? data.receiverCode.value
          : this.receiverCode,
      amount: data.amount.present ? data.amount.value : this.amount,
      status: data.status.present ? data.status.value : this.status,
      serie: data.serie.present ? data.serie.value : this.serie,
      sayad: data.sayad.present ? data.sayad.value : this.sayad,
      sentBank: data.sentBank.present ? data.sentBank.value : this.sentBank,
      isRegistered: data.isRegistered.present
          ? data.isRegistered.value
          : this.isRegistered,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChequeData(')
          ..write('uuid: $uuid, ')
          ..write('date: $date, ')
          ..write('code: $code, ')
          ..write('bank: $bank, ')
          ..write('bankCode: $bankCode, ')
          ..write('owner: $owner, ')
          ..write('receiver: $receiver, ')
          ..write('receiverCode: $receiverCode, ')
          ..write('amount: $amount, ')
          ..write('status: $status, ')
          ..write('serie: $serie, ')
          ..write('sayad: $sayad, ')
          ..write('sentBank: $sentBank, ')
          ..write('isRegistered: $isRegistered, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    uuid,
    date,
    code,
    bank,
    bankCode,
    owner,
    receiver,
    receiverCode,
    amount,
    status,
    serie,
    sayad,
    sentBank,
    isRegistered,
    createdAt,
    updatedAt,
    syncStatus,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChequeData &&
          other.uuid == this.uuid &&
          other.date == this.date &&
          other.code == this.code &&
          other.bank == this.bank &&
          other.bankCode == this.bankCode &&
          other.owner == this.owner &&
          other.receiver == this.receiver &&
          other.receiverCode == this.receiverCode &&
          other.amount == this.amount &&
          other.status == this.status &&
          other.serie == this.serie &&
          other.sayad == this.sayad &&
          other.sentBank == this.sentBank &&
          other.isRegistered == this.isRegistered &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.syncStatus == this.syncStatus);
}

class ChequeCompanion extends UpdateCompanion<ChequeData> {
  final Value<String> uuid;
  final Value<DateTime> date;
  final Value<String?> code;
  final Value<String?> bank;
  final Value<int?> bankCode;
  final Value<String> owner;
  final Value<String?> receiver;
  final Value<String?> receiverCode;
  final Value<int> amount;
  final Value<String> status;
  final Value<String?> serie;
  final Value<String?> sayad;
  final Value<bool> sentBank;
  final Value<bool> isRegistered;
  final Value<DateTime?> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const ChequeCompanion({
    this.uuid = const Value.absent(),
    this.date = const Value.absent(),
    this.code = const Value.absent(),
    this.bank = const Value.absent(),
    this.bankCode = const Value.absent(),
    this.owner = const Value.absent(),
    this.receiver = const Value.absent(),
    this.receiverCode = const Value.absent(),
    this.amount = const Value.absent(),
    this.status = const Value.absent(),
    this.serie = const Value.absent(),
    this.sayad = const Value.absent(),
    this.sentBank = const Value.absent(),
    this.isRegistered = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChequeCompanion.insert({
    required String uuid,
    required DateTime date,
    this.code = const Value.absent(),
    this.bank = const Value.absent(),
    this.bankCode = const Value.absent(),
    required String owner,
    this.receiver = const Value.absent(),
    this.receiverCode = const Value.absent(),
    required int amount,
    required String status,
    this.serie = const Value.absent(),
    this.sayad = const Value.absent(),
    this.sentBank = const Value.absent(),
    this.isRegistered = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : uuid = Value(uuid),
       date = Value(date),
       owner = Value(owner),
       amount = Value(amount),
       status = Value(status);
  static Insertable<ChequeData> custom({
    Expression<String>? uuid,
    Expression<DateTime>? date,
    Expression<String>? code,
    Expression<String>? bank,
    Expression<int>? bankCode,
    Expression<String>? owner,
    Expression<String>? receiver,
    Expression<String>? receiverCode,
    Expression<int>? amount,
    Expression<String>? status,
    Expression<String>? serie,
    Expression<String>? sayad,
    Expression<bool>? sentBank,
    Expression<bool>? isRegistered,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (uuid != null) 'uuid': uuid,
      if (date != null) 'date': date,
      if (code != null) 'code': code,
      if (bank != null) 'bank': bank,
      if (bankCode != null) 'bank_code': bankCode,
      if (owner != null) 'owner': owner,
      if (receiver != null) 'receiver': receiver,
      if (receiverCode != null) 'receiver_code': receiverCode,
      if (amount != null) 'amount': amount,
      if (status != null) 'status': status,
      if (serie != null) 'serie': serie,
      if (sayad != null) 'sayad': sayad,
      if (sentBank != null) 'sent_bank': sentBank,
      if (isRegistered != null) 'is_registered': isRegistered,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChequeCompanion copyWith({
    Value<String>? uuid,
    Value<DateTime>? date,
    Value<String?>? code,
    Value<String?>? bank,
    Value<int?>? bankCode,
    Value<String>? owner,
    Value<String?>? receiver,
    Value<String?>? receiverCode,
    Value<int>? amount,
    Value<String>? status,
    Value<String?>? serie,
    Value<String?>? sayad,
    Value<bool>? sentBank,
    Value<bool>? isRegistered,
    Value<DateTime?>? createdAt,
    Value<DateTime?>? updatedAt,
    Value<String>? syncStatus,
    Value<int>? rowid,
  }) {
    return ChequeCompanion(
      uuid: uuid ?? this.uuid,
      date: date ?? this.date,
      code: code ?? this.code,
      bank: bank ?? this.bank,
      bankCode: bankCode ?? this.bankCode,
      owner: owner ?? this.owner,
      receiver: receiver ?? this.receiver,
      receiverCode: receiverCode ?? this.receiverCode,
      amount: amount ?? this.amount,
      status: status ?? this.status,
      serie: serie ?? this.serie,
      sayad: sayad ?? this.sayad,
      sentBank: sentBank ?? this.sentBank,
      isRegistered: isRegistered ?? this.isRegistered,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (bank.present) {
      map['bank'] = Variable<String>(bank.value);
    }
    if (bankCode.present) {
      map['bank_code'] = Variable<int>(bankCode.value);
    }
    if (owner.present) {
      map['owner'] = Variable<String>(owner.value);
    }
    if (receiver.present) {
      map['receiver'] = Variable<String>(receiver.value);
    }
    if (receiverCode.present) {
      map['receiver_code'] = Variable<String>(receiverCode.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (serie.present) {
      map['serie'] = Variable<String>(serie.value);
    }
    if (sayad.present) {
      map['sayad'] = Variable<String>(sayad.value);
    }
    if (sentBank.present) {
      map['sent_bank'] = Variable<bool>(sentBank.value);
    }
    if (isRegistered.present) {
      map['is_registered'] = Variable<bool>(isRegistered.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChequeCompanion(')
          ..write('uuid: $uuid, ')
          ..write('date: $date, ')
          ..write('code: $code, ')
          ..write('bank: $bank, ')
          ..write('bankCode: $bankCode, ')
          ..write('owner: $owner, ')
          ..write('receiver: $receiver, ')
          ..write('receiverCode: $receiverCode, ')
          ..write('amount: $amount, ')
          ..write('status: $status, ')
          ..write('serie: $serie, ')
          ..write('sayad: $sayad, ')
          ..write('sentBank: $sentBank, ')
          ..write('isRegistered: $isRegistered, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WareHouseTable extends WareHouse
    with TableInfo<$WareHouseTable, WareHouseData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WareHouseTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 36,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _costsMeta = const VerificationMeta('costs');
  @override
  late final GeneratedColumn<int> costs = GeneratedColumn<int>(
    'costs',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(SyncStatus.pending),
  );
  @override
  List<GeneratedColumn> get $columns => [
    uuid,
    name,
    description,
    costs,
    createdAt,
    updatedAt,
    syncStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ware_house';
  @override
  VerificationContext validateIntegrity(
    Insertable<WareHouseData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    } else if (isInserting) {
      context.missing(_uuidMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('costs')) {
      context.handle(
        _costsMeta,
        costs.isAcceptableOrUnknown(data['costs']!, _costsMeta),
      );
    } else if (isInserting) {
      context.missing(_costsMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {uuid};
  @override
  WareHouseData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WareHouseData(
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      costs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}costs'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
    );
  }

  @override
  $WareHouseTable createAlias(String alias) {
    return $WareHouseTable(attachedDatabase, alias);
  }
}

class WareHouseData extends DataClass implements Insertable<WareHouseData> {
  final String uuid;
  final String name;
  final String description;
  final int costs;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String syncStatus;
  const WareHouseData({
    required this.uuid,
    required this.name,
    required this.description,
    required this.costs,
    this.createdAt,
    this.updatedAt,
    required this.syncStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uuid'] = Variable<String>(uuid);
    map['name'] = Variable<String>(name);
    map['description'] = Variable<String>(description);
    map['costs'] = Variable<int>(costs);
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<DateTime>(createdAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  WareHouseCompanion toCompanion(bool nullToAbsent) {
    return WareHouseCompanion(
      uuid: Value(uuid),
      name: Value(name),
      description: Value(description),
      costs: Value(costs),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory WareHouseData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WareHouseData(
      uuid: serializer.fromJson<String>(json['uuid']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String>(json['description']),
      costs: serializer.fromJson<int>(json['costs']),
      createdAt: serializer.fromJson<DateTime?>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uuid': serializer.toJson<String>(uuid),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String>(description),
      'costs': serializer.toJson<int>(costs),
      'createdAt': serializer.toJson<DateTime?>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  WareHouseData copyWith({
    String? uuid,
    String? name,
    String? description,
    int? costs,
    Value<DateTime?> createdAt = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
    String? syncStatus,
  }) => WareHouseData(
    uuid: uuid ?? this.uuid,
    name: name ?? this.name,
    description: description ?? this.description,
    costs: costs ?? this.costs,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    syncStatus: syncStatus ?? this.syncStatus,
  );
  WareHouseData copyWithCompanion(WareHouseCompanion data) {
    return WareHouseData(
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      costs: data.costs.present ? data.costs.value : this.costs,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WareHouseData(')
          ..write('uuid: $uuid, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('costs: $costs, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    uuid,
    name,
    description,
    costs,
    createdAt,
    updatedAt,
    syncStatus,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WareHouseData &&
          other.uuid == this.uuid &&
          other.name == this.name &&
          other.description == this.description &&
          other.costs == this.costs &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.syncStatus == this.syncStatus);
}

class WareHouseCompanion extends UpdateCompanion<WareHouseData> {
  final Value<String> uuid;
  final Value<String> name;
  final Value<String> description;
  final Value<int> costs;
  final Value<DateTime?> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const WareHouseCompanion({
    this.uuid = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.costs = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WareHouseCompanion.insert({
    required String uuid,
    required String name,
    required String description,
    required int costs,
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : uuid = Value(uuid),
       name = Value(name),
       description = Value(description),
       costs = Value(costs);
  static Insertable<WareHouseData> custom({
    Expression<String>? uuid,
    Expression<String>? name,
    Expression<String>? description,
    Expression<int>? costs,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (uuid != null) 'uuid': uuid,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (costs != null) 'costs': costs,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WareHouseCompanion copyWith({
    Value<String>? uuid,
    Value<String>? name,
    Value<String>? description,
    Value<int>? costs,
    Value<DateTime?>? createdAt,
    Value<DateTime?>? updatedAt,
    Value<String>? syncStatus,
    Value<int>? rowid,
  }) {
    return WareHouseCompanion(
      uuid: uuid ?? this.uuid,
      name: name ?? this.name,
      description: description ?? this.description,
      costs: costs ?? this.costs,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (costs.present) {
      map['costs'] = Variable<int>(costs.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WareHouseCompanion(')
          ..write('uuid: $uuid, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('costs: $costs, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SummaryTable extends Summary with TableInfo<$SummaryTable, SummaryData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SummaryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _personUuidMeta = const VerificationMeta(
    'personUuid',
  );
  @override
  late final GeneratedColumn<String> personUuid = GeneratedColumn<String>(
    'person_uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    $customConstraints: 'REFERENCES person(uuid) ON DELETE CASCADE',
  );
  static const VerificationMeta _totalSellMeta = const VerificationMeta(
    'totalSell',
  );
  @override
  late final GeneratedColumn<int> totalSell = GeneratedColumn<int>(
    'total_sell',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalDiscountMeta = const VerificationMeta(
    'totalDiscount',
  );
  @override
  late final GeneratedColumn<int> totalDiscount = GeneratedColumn<int>(
    'total_discount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _sellCountMeta = const VerificationMeta(
    'sellCount',
  );
  @override
  late final GeneratedColumn<int> sellCount = GeneratedColumn<int>(
    'sell_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastSellMeta = const VerificationMeta(
    'lastSell',
  );
  @override
  late final GeneratedColumn<DateTime> lastSell = GeneratedColumn<DateTime>(
    'last_sell',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notDeliveredWeightMeta =
      const VerificationMeta('notDeliveredWeight');
  @override
  late final GeneratedColumn<int> notDeliveredWeight = GeneratedColumn<int>(
    'not_delivered_weight',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _notDeliveredAmountMeta =
      const VerificationMeta('notDeliveredAmount');
  @override
  late final GeneratedColumn<int> notDeliveredAmount = GeneratedColumn<int>(
    'not_delivered_amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalReceiveMeta = const VerificationMeta(
    'totalReceive',
  );
  @override
  late final GeneratedColumn<int> totalReceive = GeneratedColumn<int>(
    'total_receive',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastReceiveDateMeta = const VerificationMeta(
    'lastReceiveDate',
  );
  @override
  late final GeneratedColumn<DateTime> lastReceiveDate =
      GeneratedColumn<DateTime>(
        'last_receive_date',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _lastReceiveAmountMeta = const VerificationMeta(
    'lastReceiveAmount',
  );
  @override
  late final GeneratedColumn<int> lastReceiveAmount = GeneratedColumn<int>(
    'last_receive_amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _receiveChequeCountMeta =
      const VerificationMeta('receiveChequeCount');
  @override
  late final GeneratedColumn<int> receiveChequeCount = GeneratedColumn<int>(
    'receive_cheque_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalReceiveChequeMeta =
      const VerificationMeta('totalReceiveCheque');
  @override
  late final GeneratedColumn<int> totalReceiveCheque = GeneratedColumn<int>(
    'total_receive_cheque',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalBuyMeta = const VerificationMeta(
    'totalBuy',
  );
  @override
  late final GeneratedColumn<int> totalBuy = GeneratedColumn<int>(
    'total_buy',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastBuyMeta = const VerificationMeta(
    'lastBuy',
  );
  @override
  late final GeneratedColumn<DateTime> lastBuy = GeneratedColumn<DateTime>(
    'last_buy',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _totalPayMeta = const VerificationMeta(
    'totalPay',
  );
  @override
  late final GeneratedColumn<int> totalPay = GeneratedColumn<int>(
    'total_pay',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastPayDateMeta = const VerificationMeta(
    'lastPayDate',
  );
  @override
  late final GeneratedColumn<DateTime> lastPayDate = GeneratedColumn<DateTime>(
    'last_pay_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastPayAmountMeta = const VerificationMeta(
    'lastPayAmount',
  );
  @override
  late final GeneratedColumn<int> lastPayAmount = GeneratedColumn<int>(
    'last_pay_amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _payChequeCountMeta = const VerificationMeta(
    'payChequeCount',
  );
  @override
  late final GeneratedColumn<int> payChequeCount = GeneratedColumn<int>(
    'pay_cheque_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalPayChequeMeta = const VerificationMeta(
    'totalPayCheque',
  );
  @override
  late final GeneratedColumn<int> totalPayCheque = GeneratedColumn<int>(
    'total_pay_cheque',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _remainMeta = const VerificationMeta('remain');
  @override
  late final GeneratedColumn<int> remain = GeneratedColumn<int>(
    'remain',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    personUuid,
    totalSell,
    totalDiscount,
    sellCount,
    lastSell,
    notDeliveredWeight,
    notDeliveredAmount,
    totalReceive,
    lastReceiveDate,
    lastReceiveAmount,
    receiveChequeCount,
    totalReceiveCheque,
    totalBuy,
    lastBuy,
    totalPay,
    lastPayDate,
    lastPayAmount,
    payChequeCount,
    totalPayCheque,
    remain,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'summary';
  @override
  VerificationContext validateIntegrity(
    Insertable<SummaryData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('person_uuid')) {
      context.handle(
        _personUuidMeta,
        personUuid.isAcceptableOrUnknown(data['person_uuid']!, _personUuidMeta),
      );
    } else if (isInserting) {
      context.missing(_personUuidMeta);
    }
    if (data.containsKey('total_sell')) {
      context.handle(
        _totalSellMeta,
        totalSell.isAcceptableOrUnknown(data['total_sell']!, _totalSellMeta),
      );
    }
    if (data.containsKey('total_discount')) {
      context.handle(
        _totalDiscountMeta,
        totalDiscount.isAcceptableOrUnknown(
          data['total_discount']!,
          _totalDiscountMeta,
        ),
      );
    }
    if (data.containsKey('sell_count')) {
      context.handle(
        _sellCountMeta,
        sellCount.isAcceptableOrUnknown(data['sell_count']!, _sellCountMeta),
      );
    }
    if (data.containsKey('last_sell')) {
      context.handle(
        _lastSellMeta,
        lastSell.isAcceptableOrUnknown(data['last_sell']!, _lastSellMeta),
      );
    }
    if (data.containsKey('not_delivered_weight')) {
      context.handle(
        _notDeliveredWeightMeta,
        notDeliveredWeight.isAcceptableOrUnknown(
          data['not_delivered_weight']!,
          _notDeliveredWeightMeta,
        ),
      );
    }
    if (data.containsKey('not_delivered_amount')) {
      context.handle(
        _notDeliveredAmountMeta,
        notDeliveredAmount.isAcceptableOrUnknown(
          data['not_delivered_amount']!,
          _notDeliveredAmountMeta,
        ),
      );
    }
    if (data.containsKey('total_receive')) {
      context.handle(
        _totalReceiveMeta,
        totalReceive.isAcceptableOrUnknown(
          data['total_receive']!,
          _totalReceiveMeta,
        ),
      );
    }
    if (data.containsKey('last_receive_date')) {
      context.handle(
        _lastReceiveDateMeta,
        lastReceiveDate.isAcceptableOrUnknown(
          data['last_receive_date']!,
          _lastReceiveDateMeta,
        ),
      );
    }
    if (data.containsKey('last_receive_amount')) {
      context.handle(
        _lastReceiveAmountMeta,
        lastReceiveAmount.isAcceptableOrUnknown(
          data['last_receive_amount']!,
          _lastReceiveAmountMeta,
        ),
      );
    }
    if (data.containsKey('receive_cheque_count')) {
      context.handle(
        _receiveChequeCountMeta,
        receiveChequeCount.isAcceptableOrUnknown(
          data['receive_cheque_count']!,
          _receiveChequeCountMeta,
        ),
      );
    }
    if (data.containsKey('total_receive_cheque')) {
      context.handle(
        _totalReceiveChequeMeta,
        totalReceiveCheque.isAcceptableOrUnknown(
          data['total_receive_cheque']!,
          _totalReceiveChequeMeta,
        ),
      );
    }
    if (data.containsKey('total_buy')) {
      context.handle(
        _totalBuyMeta,
        totalBuy.isAcceptableOrUnknown(data['total_buy']!, _totalBuyMeta),
      );
    }
    if (data.containsKey('last_buy')) {
      context.handle(
        _lastBuyMeta,
        lastBuy.isAcceptableOrUnknown(data['last_buy']!, _lastBuyMeta),
      );
    }
    if (data.containsKey('total_pay')) {
      context.handle(
        _totalPayMeta,
        totalPay.isAcceptableOrUnknown(data['total_pay']!, _totalPayMeta),
      );
    }
    if (data.containsKey('last_pay_date')) {
      context.handle(
        _lastPayDateMeta,
        lastPayDate.isAcceptableOrUnknown(
          data['last_pay_date']!,
          _lastPayDateMeta,
        ),
      );
    }
    if (data.containsKey('last_pay_amount')) {
      context.handle(
        _lastPayAmountMeta,
        lastPayAmount.isAcceptableOrUnknown(
          data['last_pay_amount']!,
          _lastPayAmountMeta,
        ),
      );
    }
    if (data.containsKey('pay_cheque_count')) {
      context.handle(
        _payChequeCountMeta,
        payChequeCount.isAcceptableOrUnknown(
          data['pay_cheque_count']!,
          _payChequeCountMeta,
        ),
      );
    }
    if (data.containsKey('total_pay_cheque')) {
      context.handle(
        _totalPayChequeMeta,
        totalPayCheque.isAcceptableOrUnknown(
          data['total_pay_cheque']!,
          _totalPayChequeMeta,
        ),
      );
    }
    if (data.containsKey('remain')) {
      context.handle(
        _remainMeta,
        remain.isAcceptableOrUnknown(data['remain']!, _remainMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {personUuid};
  @override
  SummaryData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SummaryData(
      personUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}person_uuid'],
      )!,
      totalSell: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_sell'],
      )!,
      totalDiscount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_discount'],
      )!,
      sellCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sell_count'],
      )!,
      lastSell: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_sell'],
      ),
      notDeliveredWeight: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}not_delivered_weight'],
      )!,
      notDeliveredAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}not_delivered_amount'],
      )!,
      totalReceive: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_receive'],
      )!,
      lastReceiveDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_receive_date'],
      ),
      lastReceiveAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_receive_amount'],
      )!,
      receiveChequeCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}receive_cheque_count'],
      )!,
      totalReceiveCheque: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_receive_cheque'],
      )!,
      totalBuy: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_buy'],
      )!,
      lastBuy: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_buy'],
      ),
      totalPay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_pay'],
      )!,
      lastPayDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_pay_date'],
      ),
      lastPayAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_pay_amount'],
      )!,
      payChequeCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pay_cheque_count'],
      )!,
      totalPayCheque: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_pay_cheque'],
      )!,
      remain: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}remain'],
      )!,
    );
  }

  @override
  $SummaryTable createAlias(String alias) {
    return $SummaryTable(attachedDatabase, alias);
  }
}

class SummaryData extends DataClass implements Insertable<SummaryData> {
  final String personUuid;
  final int totalSell;
  final int totalDiscount;
  final int sellCount;
  final DateTime? lastSell;
  final int notDeliveredWeight;
  final int notDeliveredAmount;
  final int totalReceive;
  final DateTime? lastReceiveDate;
  final int lastReceiveAmount;
  final int receiveChequeCount;
  final int totalReceiveCheque;
  final int totalBuy;
  final DateTime? lastBuy;
  final int totalPay;
  final DateTime? lastPayDate;
  final int lastPayAmount;
  final int payChequeCount;
  final int totalPayCheque;
  final int remain;
  const SummaryData({
    required this.personUuid,
    required this.totalSell,
    required this.totalDiscount,
    required this.sellCount,
    this.lastSell,
    required this.notDeliveredWeight,
    required this.notDeliveredAmount,
    required this.totalReceive,
    this.lastReceiveDate,
    required this.lastReceiveAmount,
    required this.receiveChequeCount,
    required this.totalReceiveCheque,
    required this.totalBuy,
    this.lastBuy,
    required this.totalPay,
    this.lastPayDate,
    required this.lastPayAmount,
    required this.payChequeCount,
    required this.totalPayCheque,
    required this.remain,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['person_uuid'] = Variable<String>(personUuid);
    map['total_sell'] = Variable<int>(totalSell);
    map['total_discount'] = Variable<int>(totalDiscount);
    map['sell_count'] = Variable<int>(sellCount);
    if (!nullToAbsent || lastSell != null) {
      map['last_sell'] = Variable<DateTime>(lastSell);
    }
    map['not_delivered_weight'] = Variable<int>(notDeliveredWeight);
    map['not_delivered_amount'] = Variable<int>(notDeliveredAmount);
    map['total_receive'] = Variable<int>(totalReceive);
    if (!nullToAbsent || lastReceiveDate != null) {
      map['last_receive_date'] = Variable<DateTime>(lastReceiveDate);
    }
    map['last_receive_amount'] = Variable<int>(lastReceiveAmount);
    map['receive_cheque_count'] = Variable<int>(receiveChequeCount);
    map['total_receive_cheque'] = Variable<int>(totalReceiveCheque);
    map['total_buy'] = Variable<int>(totalBuy);
    if (!nullToAbsent || lastBuy != null) {
      map['last_buy'] = Variable<DateTime>(lastBuy);
    }
    map['total_pay'] = Variable<int>(totalPay);
    if (!nullToAbsent || lastPayDate != null) {
      map['last_pay_date'] = Variable<DateTime>(lastPayDate);
    }
    map['last_pay_amount'] = Variable<int>(lastPayAmount);
    map['pay_cheque_count'] = Variable<int>(payChequeCount);
    map['total_pay_cheque'] = Variable<int>(totalPayCheque);
    map['remain'] = Variable<int>(remain);
    return map;
  }

  SummaryCompanion toCompanion(bool nullToAbsent) {
    return SummaryCompanion(
      personUuid: Value(personUuid),
      totalSell: Value(totalSell),
      totalDiscount: Value(totalDiscount),
      sellCount: Value(sellCount),
      lastSell: lastSell == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSell),
      notDeliveredWeight: Value(notDeliveredWeight),
      notDeliveredAmount: Value(notDeliveredAmount),
      totalReceive: Value(totalReceive),
      lastReceiveDate: lastReceiveDate == null && nullToAbsent
          ? const Value.absent()
          : Value(lastReceiveDate),
      lastReceiveAmount: Value(lastReceiveAmount),
      receiveChequeCount: Value(receiveChequeCount),
      totalReceiveCheque: Value(totalReceiveCheque),
      totalBuy: Value(totalBuy),
      lastBuy: lastBuy == null && nullToAbsent
          ? const Value.absent()
          : Value(lastBuy),
      totalPay: Value(totalPay),
      lastPayDate: lastPayDate == null && nullToAbsent
          ? const Value.absent()
          : Value(lastPayDate),
      lastPayAmount: Value(lastPayAmount),
      payChequeCount: Value(payChequeCount),
      totalPayCheque: Value(totalPayCheque),
      remain: Value(remain),
    );
  }

  factory SummaryData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SummaryData(
      personUuid: serializer.fromJson<String>(json['personUuid']),
      totalSell: serializer.fromJson<int>(json['totalSell']),
      totalDiscount: serializer.fromJson<int>(json['totalDiscount']),
      sellCount: serializer.fromJson<int>(json['sellCount']),
      lastSell: serializer.fromJson<DateTime?>(json['lastSell']),
      notDeliveredWeight: serializer.fromJson<int>(json['notDeliveredWeight']),
      notDeliveredAmount: serializer.fromJson<int>(json['notDeliveredAmount']),
      totalReceive: serializer.fromJson<int>(json['totalReceive']),
      lastReceiveDate: serializer.fromJson<DateTime?>(json['lastReceiveDate']),
      lastReceiveAmount: serializer.fromJson<int>(json['lastReceiveAmount']),
      receiveChequeCount: serializer.fromJson<int>(json['receiveChequeCount']),
      totalReceiveCheque: serializer.fromJson<int>(json['totalReceiveCheque']),
      totalBuy: serializer.fromJson<int>(json['totalBuy']),
      lastBuy: serializer.fromJson<DateTime?>(json['lastBuy']),
      totalPay: serializer.fromJson<int>(json['totalPay']),
      lastPayDate: serializer.fromJson<DateTime?>(json['lastPayDate']),
      lastPayAmount: serializer.fromJson<int>(json['lastPayAmount']),
      payChequeCount: serializer.fromJson<int>(json['payChequeCount']),
      totalPayCheque: serializer.fromJson<int>(json['totalPayCheque']),
      remain: serializer.fromJson<int>(json['remain']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'personUuid': serializer.toJson<String>(personUuid),
      'totalSell': serializer.toJson<int>(totalSell),
      'totalDiscount': serializer.toJson<int>(totalDiscount),
      'sellCount': serializer.toJson<int>(sellCount),
      'lastSell': serializer.toJson<DateTime?>(lastSell),
      'notDeliveredWeight': serializer.toJson<int>(notDeliveredWeight),
      'notDeliveredAmount': serializer.toJson<int>(notDeliveredAmount),
      'totalReceive': serializer.toJson<int>(totalReceive),
      'lastReceiveDate': serializer.toJson<DateTime?>(lastReceiveDate),
      'lastReceiveAmount': serializer.toJson<int>(lastReceiveAmount),
      'receiveChequeCount': serializer.toJson<int>(receiveChequeCount),
      'totalReceiveCheque': serializer.toJson<int>(totalReceiveCheque),
      'totalBuy': serializer.toJson<int>(totalBuy),
      'lastBuy': serializer.toJson<DateTime?>(lastBuy),
      'totalPay': serializer.toJson<int>(totalPay),
      'lastPayDate': serializer.toJson<DateTime?>(lastPayDate),
      'lastPayAmount': serializer.toJson<int>(lastPayAmount),
      'payChequeCount': serializer.toJson<int>(payChequeCount),
      'totalPayCheque': serializer.toJson<int>(totalPayCheque),
      'remain': serializer.toJson<int>(remain),
    };
  }

  SummaryData copyWith({
    String? personUuid,
    int? totalSell,
    int? totalDiscount,
    int? sellCount,
    Value<DateTime?> lastSell = const Value.absent(),
    int? notDeliveredWeight,
    int? notDeliveredAmount,
    int? totalReceive,
    Value<DateTime?> lastReceiveDate = const Value.absent(),
    int? lastReceiveAmount,
    int? receiveChequeCount,
    int? totalReceiveCheque,
    int? totalBuy,
    Value<DateTime?> lastBuy = const Value.absent(),
    int? totalPay,
    Value<DateTime?> lastPayDate = const Value.absent(),
    int? lastPayAmount,
    int? payChequeCount,
    int? totalPayCheque,
    int? remain,
  }) => SummaryData(
    personUuid: personUuid ?? this.personUuid,
    totalSell: totalSell ?? this.totalSell,
    totalDiscount: totalDiscount ?? this.totalDiscount,
    sellCount: sellCount ?? this.sellCount,
    lastSell: lastSell.present ? lastSell.value : this.lastSell,
    notDeliveredWeight: notDeliveredWeight ?? this.notDeliveredWeight,
    notDeliveredAmount: notDeliveredAmount ?? this.notDeliveredAmount,
    totalReceive: totalReceive ?? this.totalReceive,
    lastReceiveDate: lastReceiveDate.present
        ? lastReceiveDate.value
        : this.lastReceiveDate,
    lastReceiveAmount: lastReceiveAmount ?? this.lastReceiveAmount,
    receiveChequeCount: receiveChequeCount ?? this.receiveChequeCount,
    totalReceiveCheque: totalReceiveCheque ?? this.totalReceiveCheque,
    totalBuy: totalBuy ?? this.totalBuy,
    lastBuy: lastBuy.present ? lastBuy.value : this.lastBuy,
    totalPay: totalPay ?? this.totalPay,
    lastPayDate: lastPayDate.present ? lastPayDate.value : this.lastPayDate,
    lastPayAmount: lastPayAmount ?? this.lastPayAmount,
    payChequeCount: payChequeCount ?? this.payChequeCount,
    totalPayCheque: totalPayCheque ?? this.totalPayCheque,
    remain: remain ?? this.remain,
  );
  SummaryData copyWithCompanion(SummaryCompanion data) {
    return SummaryData(
      personUuid: data.personUuid.present
          ? data.personUuid.value
          : this.personUuid,
      totalSell: data.totalSell.present ? data.totalSell.value : this.totalSell,
      totalDiscount: data.totalDiscount.present
          ? data.totalDiscount.value
          : this.totalDiscount,
      sellCount: data.sellCount.present ? data.sellCount.value : this.sellCount,
      lastSell: data.lastSell.present ? data.lastSell.value : this.lastSell,
      notDeliveredWeight: data.notDeliveredWeight.present
          ? data.notDeliveredWeight.value
          : this.notDeliveredWeight,
      notDeliveredAmount: data.notDeliveredAmount.present
          ? data.notDeliveredAmount.value
          : this.notDeliveredAmount,
      totalReceive: data.totalReceive.present
          ? data.totalReceive.value
          : this.totalReceive,
      lastReceiveDate: data.lastReceiveDate.present
          ? data.lastReceiveDate.value
          : this.lastReceiveDate,
      lastReceiveAmount: data.lastReceiveAmount.present
          ? data.lastReceiveAmount.value
          : this.lastReceiveAmount,
      receiveChequeCount: data.receiveChequeCount.present
          ? data.receiveChequeCount.value
          : this.receiveChequeCount,
      totalReceiveCheque: data.totalReceiveCheque.present
          ? data.totalReceiveCheque.value
          : this.totalReceiveCheque,
      totalBuy: data.totalBuy.present ? data.totalBuy.value : this.totalBuy,
      lastBuy: data.lastBuy.present ? data.lastBuy.value : this.lastBuy,
      totalPay: data.totalPay.present ? data.totalPay.value : this.totalPay,
      lastPayDate: data.lastPayDate.present
          ? data.lastPayDate.value
          : this.lastPayDate,
      lastPayAmount: data.lastPayAmount.present
          ? data.lastPayAmount.value
          : this.lastPayAmount,
      payChequeCount: data.payChequeCount.present
          ? data.payChequeCount.value
          : this.payChequeCount,
      totalPayCheque: data.totalPayCheque.present
          ? data.totalPayCheque.value
          : this.totalPayCheque,
      remain: data.remain.present ? data.remain.value : this.remain,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SummaryData(')
          ..write('personUuid: $personUuid, ')
          ..write('totalSell: $totalSell, ')
          ..write('totalDiscount: $totalDiscount, ')
          ..write('sellCount: $sellCount, ')
          ..write('lastSell: $lastSell, ')
          ..write('notDeliveredWeight: $notDeliveredWeight, ')
          ..write('notDeliveredAmount: $notDeliveredAmount, ')
          ..write('totalReceive: $totalReceive, ')
          ..write('lastReceiveDate: $lastReceiveDate, ')
          ..write('lastReceiveAmount: $lastReceiveAmount, ')
          ..write('receiveChequeCount: $receiveChequeCount, ')
          ..write('totalReceiveCheque: $totalReceiveCheque, ')
          ..write('totalBuy: $totalBuy, ')
          ..write('lastBuy: $lastBuy, ')
          ..write('totalPay: $totalPay, ')
          ..write('lastPayDate: $lastPayDate, ')
          ..write('lastPayAmount: $lastPayAmount, ')
          ..write('payChequeCount: $payChequeCount, ')
          ..write('totalPayCheque: $totalPayCheque, ')
          ..write('remain: $remain')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    personUuid,
    totalSell,
    totalDiscount,
    sellCount,
    lastSell,
    notDeliveredWeight,
    notDeliveredAmount,
    totalReceive,
    lastReceiveDate,
    lastReceiveAmount,
    receiveChequeCount,
    totalReceiveCheque,
    totalBuy,
    lastBuy,
    totalPay,
    lastPayDate,
    lastPayAmount,
    payChequeCount,
    totalPayCheque,
    remain,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SummaryData &&
          other.personUuid == this.personUuid &&
          other.totalSell == this.totalSell &&
          other.totalDiscount == this.totalDiscount &&
          other.sellCount == this.sellCount &&
          other.lastSell == this.lastSell &&
          other.notDeliveredWeight == this.notDeliveredWeight &&
          other.notDeliveredAmount == this.notDeliveredAmount &&
          other.totalReceive == this.totalReceive &&
          other.lastReceiveDate == this.lastReceiveDate &&
          other.lastReceiveAmount == this.lastReceiveAmount &&
          other.receiveChequeCount == this.receiveChequeCount &&
          other.totalReceiveCheque == this.totalReceiveCheque &&
          other.totalBuy == this.totalBuy &&
          other.lastBuy == this.lastBuy &&
          other.totalPay == this.totalPay &&
          other.lastPayDate == this.lastPayDate &&
          other.lastPayAmount == this.lastPayAmount &&
          other.payChequeCount == this.payChequeCount &&
          other.totalPayCheque == this.totalPayCheque &&
          other.remain == this.remain);
}

class SummaryCompanion extends UpdateCompanion<SummaryData> {
  final Value<String> personUuid;
  final Value<int> totalSell;
  final Value<int> totalDiscount;
  final Value<int> sellCount;
  final Value<DateTime?> lastSell;
  final Value<int> notDeliveredWeight;
  final Value<int> notDeliveredAmount;
  final Value<int> totalReceive;
  final Value<DateTime?> lastReceiveDate;
  final Value<int> lastReceiveAmount;
  final Value<int> receiveChequeCount;
  final Value<int> totalReceiveCheque;
  final Value<int> totalBuy;
  final Value<DateTime?> lastBuy;
  final Value<int> totalPay;
  final Value<DateTime?> lastPayDate;
  final Value<int> lastPayAmount;
  final Value<int> payChequeCount;
  final Value<int> totalPayCheque;
  final Value<int> remain;
  final Value<int> rowid;
  const SummaryCompanion({
    this.personUuid = const Value.absent(),
    this.totalSell = const Value.absent(),
    this.totalDiscount = const Value.absent(),
    this.sellCount = const Value.absent(),
    this.lastSell = const Value.absent(),
    this.notDeliveredWeight = const Value.absent(),
    this.notDeliveredAmount = const Value.absent(),
    this.totalReceive = const Value.absent(),
    this.lastReceiveDate = const Value.absent(),
    this.lastReceiveAmount = const Value.absent(),
    this.receiveChequeCount = const Value.absent(),
    this.totalReceiveCheque = const Value.absent(),
    this.totalBuy = const Value.absent(),
    this.lastBuy = const Value.absent(),
    this.totalPay = const Value.absent(),
    this.lastPayDate = const Value.absent(),
    this.lastPayAmount = const Value.absent(),
    this.payChequeCount = const Value.absent(),
    this.totalPayCheque = const Value.absent(),
    this.remain = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SummaryCompanion.insert({
    required String personUuid,
    this.totalSell = const Value.absent(),
    this.totalDiscount = const Value.absent(),
    this.sellCount = const Value.absent(),
    this.lastSell = const Value.absent(),
    this.notDeliveredWeight = const Value.absent(),
    this.notDeliveredAmount = const Value.absent(),
    this.totalReceive = const Value.absent(),
    this.lastReceiveDate = const Value.absent(),
    this.lastReceiveAmount = const Value.absent(),
    this.receiveChequeCount = const Value.absent(),
    this.totalReceiveCheque = const Value.absent(),
    this.totalBuy = const Value.absent(),
    this.lastBuy = const Value.absent(),
    this.totalPay = const Value.absent(),
    this.lastPayDate = const Value.absent(),
    this.lastPayAmount = const Value.absent(),
    this.payChequeCount = const Value.absent(),
    this.totalPayCheque = const Value.absent(),
    this.remain = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : personUuid = Value(personUuid);
  static Insertable<SummaryData> custom({
    Expression<String>? personUuid,
    Expression<int>? totalSell,
    Expression<int>? totalDiscount,
    Expression<int>? sellCount,
    Expression<DateTime>? lastSell,
    Expression<int>? notDeliveredWeight,
    Expression<int>? notDeliveredAmount,
    Expression<int>? totalReceive,
    Expression<DateTime>? lastReceiveDate,
    Expression<int>? lastReceiveAmount,
    Expression<int>? receiveChequeCount,
    Expression<int>? totalReceiveCheque,
    Expression<int>? totalBuy,
    Expression<DateTime>? lastBuy,
    Expression<int>? totalPay,
    Expression<DateTime>? lastPayDate,
    Expression<int>? lastPayAmount,
    Expression<int>? payChequeCount,
    Expression<int>? totalPayCheque,
    Expression<int>? remain,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (personUuid != null) 'person_uuid': personUuid,
      if (totalSell != null) 'total_sell': totalSell,
      if (totalDiscount != null) 'total_discount': totalDiscount,
      if (sellCount != null) 'sell_count': sellCount,
      if (lastSell != null) 'last_sell': lastSell,
      if (notDeliveredWeight != null)
        'not_delivered_weight': notDeliveredWeight,
      if (notDeliveredAmount != null)
        'not_delivered_amount': notDeliveredAmount,
      if (totalReceive != null) 'total_receive': totalReceive,
      if (lastReceiveDate != null) 'last_receive_date': lastReceiveDate,
      if (lastReceiveAmount != null) 'last_receive_amount': lastReceiveAmount,
      if (receiveChequeCount != null)
        'receive_cheque_count': receiveChequeCount,
      if (totalReceiveCheque != null)
        'total_receive_cheque': totalReceiveCheque,
      if (totalBuy != null) 'total_buy': totalBuy,
      if (lastBuy != null) 'last_buy': lastBuy,
      if (totalPay != null) 'total_pay': totalPay,
      if (lastPayDate != null) 'last_pay_date': lastPayDate,
      if (lastPayAmount != null) 'last_pay_amount': lastPayAmount,
      if (payChequeCount != null) 'pay_cheque_count': payChequeCount,
      if (totalPayCheque != null) 'total_pay_cheque': totalPayCheque,
      if (remain != null) 'remain': remain,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SummaryCompanion copyWith({
    Value<String>? personUuid,
    Value<int>? totalSell,
    Value<int>? totalDiscount,
    Value<int>? sellCount,
    Value<DateTime?>? lastSell,
    Value<int>? notDeliveredWeight,
    Value<int>? notDeliveredAmount,
    Value<int>? totalReceive,
    Value<DateTime?>? lastReceiveDate,
    Value<int>? lastReceiveAmount,
    Value<int>? receiveChequeCount,
    Value<int>? totalReceiveCheque,
    Value<int>? totalBuy,
    Value<DateTime?>? lastBuy,
    Value<int>? totalPay,
    Value<DateTime?>? lastPayDate,
    Value<int>? lastPayAmount,
    Value<int>? payChequeCount,
    Value<int>? totalPayCheque,
    Value<int>? remain,
    Value<int>? rowid,
  }) {
    return SummaryCompanion(
      personUuid: personUuid ?? this.personUuid,
      totalSell: totalSell ?? this.totalSell,
      totalDiscount: totalDiscount ?? this.totalDiscount,
      sellCount: sellCount ?? this.sellCount,
      lastSell: lastSell ?? this.lastSell,
      notDeliveredWeight: notDeliveredWeight ?? this.notDeliveredWeight,
      notDeliveredAmount: notDeliveredAmount ?? this.notDeliveredAmount,
      totalReceive: totalReceive ?? this.totalReceive,
      lastReceiveDate: lastReceiveDate ?? this.lastReceiveDate,
      lastReceiveAmount: lastReceiveAmount ?? this.lastReceiveAmount,
      receiveChequeCount: receiveChequeCount ?? this.receiveChequeCount,
      totalReceiveCheque: totalReceiveCheque ?? this.totalReceiveCheque,
      totalBuy: totalBuy ?? this.totalBuy,
      lastBuy: lastBuy ?? this.lastBuy,
      totalPay: totalPay ?? this.totalPay,
      lastPayDate: lastPayDate ?? this.lastPayDate,
      lastPayAmount: lastPayAmount ?? this.lastPayAmount,
      payChequeCount: payChequeCount ?? this.payChequeCount,
      totalPayCheque: totalPayCheque ?? this.totalPayCheque,
      remain: remain ?? this.remain,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (personUuid.present) {
      map['person_uuid'] = Variable<String>(personUuid.value);
    }
    if (totalSell.present) {
      map['total_sell'] = Variable<int>(totalSell.value);
    }
    if (totalDiscount.present) {
      map['total_discount'] = Variable<int>(totalDiscount.value);
    }
    if (sellCount.present) {
      map['sell_count'] = Variable<int>(sellCount.value);
    }
    if (lastSell.present) {
      map['last_sell'] = Variable<DateTime>(lastSell.value);
    }
    if (notDeliveredWeight.present) {
      map['not_delivered_weight'] = Variable<int>(notDeliveredWeight.value);
    }
    if (notDeliveredAmount.present) {
      map['not_delivered_amount'] = Variable<int>(notDeliveredAmount.value);
    }
    if (totalReceive.present) {
      map['total_receive'] = Variable<int>(totalReceive.value);
    }
    if (lastReceiveDate.present) {
      map['last_receive_date'] = Variable<DateTime>(lastReceiveDate.value);
    }
    if (lastReceiveAmount.present) {
      map['last_receive_amount'] = Variable<int>(lastReceiveAmount.value);
    }
    if (receiveChequeCount.present) {
      map['receive_cheque_count'] = Variable<int>(receiveChequeCount.value);
    }
    if (totalReceiveCheque.present) {
      map['total_receive_cheque'] = Variable<int>(totalReceiveCheque.value);
    }
    if (totalBuy.present) {
      map['total_buy'] = Variable<int>(totalBuy.value);
    }
    if (lastBuy.present) {
      map['last_buy'] = Variable<DateTime>(lastBuy.value);
    }
    if (totalPay.present) {
      map['total_pay'] = Variable<int>(totalPay.value);
    }
    if (lastPayDate.present) {
      map['last_pay_date'] = Variable<DateTime>(lastPayDate.value);
    }
    if (lastPayAmount.present) {
      map['last_pay_amount'] = Variable<int>(lastPayAmount.value);
    }
    if (payChequeCount.present) {
      map['pay_cheque_count'] = Variable<int>(payChequeCount.value);
    }
    if (totalPayCheque.present) {
      map['total_pay_cheque'] = Variable<int>(totalPayCheque.value);
    }
    if (remain.present) {
      map['remain'] = Variable<int>(remain.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SummaryCompanion(')
          ..write('personUuid: $personUuid, ')
          ..write('totalSell: $totalSell, ')
          ..write('totalDiscount: $totalDiscount, ')
          ..write('sellCount: $sellCount, ')
          ..write('lastSell: $lastSell, ')
          ..write('notDeliveredWeight: $notDeliveredWeight, ')
          ..write('notDeliveredAmount: $notDeliveredAmount, ')
          ..write('totalReceive: $totalReceive, ')
          ..write('lastReceiveDate: $lastReceiveDate, ')
          ..write('lastReceiveAmount: $lastReceiveAmount, ')
          ..write('receiveChequeCount: $receiveChequeCount, ')
          ..write('totalReceiveCheque: $totalReceiveCheque, ')
          ..write('totalBuy: $totalBuy, ')
          ..write('lastBuy: $lastBuy, ')
          ..write('totalPay: $totalPay, ')
          ..write('lastPayDate: $lastPayDate, ')
          ..write('lastPayAmount: $lastPayAmount, ')
          ..write('payChequeCount: $payChequeCount, ')
          ..write('totalPayCheque: $totalPayCheque, ')
          ..write('remain: $remain, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MonthlyReportTable extends MonthlyReport
    with TableInfo<$MonthlyReportTable, MonthlyReportData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MonthlyReportTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _monthMeta = const VerificationMeta('month');
  @override
  late final GeneratedColumn<int> month = GeneratedColumn<int>(
    'month',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _yearMeta = const VerificationMeta('year');
  @override
  late final GeneratedColumn<int> year = GeneratedColumn<int>(
    'year',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalSellMeta = const VerificationMeta(
    'totalSell',
  );
  @override
  late final GeneratedColumn<int> totalSell = GeneratedColumn<int>(
    'total_sell',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalSellAmountMeta = const VerificationMeta(
    'totalSellAmount',
  );
  @override
  late final GeneratedColumn<int> totalSellAmount = GeneratedColumn<int>(
    'total_sell_amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalDiscountMeta = const VerificationMeta(
    'totalDiscount',
  );
  @override
  late final GeneratedColumn<int> totalDiscount = GeneratedColumn<int>(
    'total_discount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _sellCountMeta = const VerificationMeta(
    'sellCount',
  );
  @override
  late final GeneratedColumn<int> sellCount = GeneratedColumn<int>(
    'sell_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _customerCountMeta = const VerificationMeta(
    'customerCount',
  );
  @override
  late final GeneratedColumn<int> customerCount = GeneratedColumn<int>(
    'customer_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastSellMeta = const VerificationMeta(
    'lastSell',
  );
  @override
  late final GeneratedColumn<DateTime> lastSell = GeneratedColumn<DateTime>(
    'last_sell',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notDeliveredWeightMeta =
      const VerificationMeta('notDeliveredWeight');
  @override
  late final GeneratedColumn<int> notDeliveredWeight = GeneratedColumn<int>(
    'not_delivered_weight',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _notDeliveredAmountMeta =
      const VerificationMeta('notDeliveredAmount');
  @override
  late final GeneratedColumn<int> notDeliveredAmount = GeneratedColumn<int>(
    'not_delivered_amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalReceiveMeta = const VerificationMeta(
    'totalReceive',
  );
  @override
  late final GeneratedColumn<int> totalReceive = GeneratedColumn<int>(
    'total_receive',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastReceiveDateMeta = const VerificationMeta(
    'lastReceiveDate',
  );
  @override
  late final GeneratedColumn<DateTime> lastReceiveDate =
      GeneratedColumn<DateTime>(
        'last_receive_date',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _lastReceiveAmountMeta = const VerificationMeta(
    'lastReceiveAmount',
  );
  @override
  late final GeneratedColumn<int> lastReceiveAmount = GeneratedColumn<int>(
    'last_receive_amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _receiveChequeCountMeta =
      const VerificationMeta('receiveChequeCount');
  @override
  late final GeneratedColumn<int> receiveChequeCount = GeneratedColumn<int>(
    'receive_cheque_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalReceiveChequeMeta =
      const VerificationMeta('totalReceiveCheque');
  @override
  late final GeneratedColumn<int> totalReceiveCheque = GeneratedColumn<int>(
    'total_receive_cheque',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalBuyMeta = const VerificationMeta(
    'totalBuy',
  );
  @override
  late final GeneratedColumn<int> totalBuy = GeneratedColumn<int>(
    'total_buy',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastBuyMeta = const VerificationMeta(
    'lastBuy',
  );
  @override
  late final GeneratedColumn<DateTime> lastBuy = GeneratedColumn<DateTime>(
    'last_buy',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _totalPayMeta = const VerificationMeta(
    'totalPay',
  );
  @override
  late final GeneratedColumn<int> totalPay = GeneratedColumn<int>(
    'total_pay',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastPayDateMeta = const VerificationMeta(
    'lastPayDate',
  );
  @override
  late final GeneratedColumn<DateTime> lastPayDate = GeneratedColumn<DateTime>(
    'last_pay_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastPayAmountMeta = const VerificationMeta(
    'lastPayAmount',
  );
  @override
  late final GeneratedColumn<int> lastPayAmount = GeneratedColumn<int>(
    'last_pay_amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _payChequeCountMeta = const VerificationMeta(
    'payChequeCount',
  );
  @override
  late final GeneratedColumn<int> payChequeCount = GeneratedColumn<int>(
    'pay_cheque_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalPayChequeMeta = const VerificationMeta(
    'totalPayCheque',
  );
  @override
  late final GeneratedColumn<int> totalPayCheque = GeneratedColumn<int>(
    'total_pay_cheque',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _benefitMeta = const VerificationMeta(
    'benefit',
  );
  @override
  late final GeneratedColumn<int> benefit = GeneratedColumn<int>(
    'benefit',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _sumDebtsMeta = const VerificationMeta(
    'sumDebts',
  );
  @override
  late final GeneratedColumn<int> sumDebts = GeneratedColumn<int>(
    'sum_debts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _sumCreditsMeta = const VerificationMeta(
    'sumCredits',
  );
  @override
  late final GeneratedColumn<int> sumCredits = GeneratedColumn<int>(
    'sum_credits',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _bankBalanceMeta = const VerificationMeta(
    'bankBalance',
  );
  @override
  late final GeneratedColumn<int> bankBalance = GeneratedColumn<int>(
    'bank_balance',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _bankBalanceDateMeta = const VerificationMeta(
    'bankBalanceDate',
  );
  @override
  late final GeneratedColumn<DateTime> bankBalanceDate =
      GeneratedColumn<DateTime>(
        'bank_balance_date',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    month,
    year,
    totalSell,
    totalSellAmount,
    totalDiscount,
    sellCount,
    customerCount,
    lastSell,
    notDeliveredWeight,
    notDeliveredAmount,
    totalReceive,
    lastReceiveDate,
    lastReceiveAmount,
    receiveChequeCount,
    totalReceiveCheque,
    totalBuy,
    lastBuy,
    totalPay,
    lastPayDate,
    lastPayAmount,
    payChequeCount,
    totalPayCheque,
    benefit,
    sumDebts,
    sumCredits,
    bankBalance,
    bankBalanceDate,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'monthly_report';
  @override
  VerificationContext validateIntegrity(
    Insertable<MonthlyReportData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('month')) {
      context.handle(
        _monthMeta,
        month.isAcceptableOrUnknown(data['month']!, _monthMeta),
      );
    }
    if (data.containsKey('year')) {
      context.handle(
        _yearMeta,
        year.isAcceptableOrUnknown(data['year']!, _yearMeta),
      );
    }
    if (data.containsKey('total_sell')) {
      context.handle(
        _totalSellMeta,
        totalSell.isAcceptableOrUnknown(data['total_sell']!, _totalSellMeta),
      );
    }
    if (data.containsKey('total_sell_amount')) {
      context.handle(
        _totalSellAmountMeta,
        totalSellAmount.isAcceptableOrUnknown(
          data['total_sell_amount']!,
          _totalSellAmountMeta,
        ),
      );
    }
    if (data.containsKey('total_discount')) {
      context.handle(
        _totalDiscountMeta,
        totalDiscount.isAcceptableOrUnknown(
          data['total_discount']!,
          _totalDiscountMeta,
        ),
      );
    }
    if (data.containsKey('sell_count')) {
      context.handle(
        _sellCountMeta,
        sellCount.isAcceptableOrUnknown(data['sell_count']!, _sellCountMeta),
      );
    }
    if (data.containsKey('customer_count')) {
      context.handle(
        _customerCountMeta,
        customerCount.isAcceptableOrUnknown(
          data['customer_count']!,
          _customerCountMeta,
        ),
      );
    }
    if (data.containsKey('last_sell')) {
      context.handle(
        _lastSellMeta,
        lastSell.isAcceptableOrUnknown(data['last_sell']!, _lastSellMeta),
      );
    }
    if (data.containsKey('not_delivered_weight')) {
      context.handle(
        _notDeliveredWeightMeta,
        notDeliveredWeight.isAcceptableOrUnknown(
          data['not_delivered_weight']!,
          _notDeliveredWeightMeta,
        ),
      );
    }
    if (data.containsKey('not_delivered_amount')) {
      context.handle(
        _notDeliveredAmountMeta,
        notDeliveredAmount.isAcceptableOrUnknown(
          data['not_delivered_amount']!,
          _notDeliveredAmountMeta,
        ),
      );
    }
    if (data.containsKey('total_receive')) {
      context.handle(
        _totalReceiveMeta,
        totalReceive.isAcceptableOrUnknown(
          data['total_receive']!,
          _totalReceiveMeta,
        ),
      );
    }
    if (data.containsKey('last_receive_date')) {
      context.handle(
        _lastReceiveDateMeta,
        lastReceiveDate.isAcceptableOrUnknown(
          data['last_receive_date']!,
          _lastReceiveDateMeta,
        ),
      );
    }
    if (data.containsKey('last_receive_amount')) {
      context.handle(
        _lastReceiveAmountMeta,
        lastReceiveAmount.isAcceptableOrUnknown(
          data['last_receive_amount']!,
          _lastReceiveAmountMeta,
        ),
      );
    }
    if (data.containsKey('receive_cheque_count')) {
      context.handle(
        _receiveChequeCountMeta,
        receiveChequeCount.isAcceptableOrUnknown(
          data['receive_cheque_count']!,
          _receiveChequeCountMeta,
        ),
      );
    }
    if (data.containsKey('total_receive_cheque')) {
      context.handle(
        _totalReceiveChequeMeta,
        totalReceiveCheque.isAcceptableOrUnknown(
          data['total_receive_cheque']!,
          _totalReceiveChequeMeta,
        ),
      );
    }
    if (data.containsKey('total_buy')) {
      context.handle(
        _totalBuyMeta,
        totalBuy.isAcceptableOrUnknown(data['total_buy']!, _totalBuyMeta),
      );
    }
    if (data.containsKey('last_buy')) {
      context.handle(
        _lastBuyMeta,
        lastBuy.isAcceptableOrUnknown(data['last_buy']!, _lastBuyMeta),
      );
    }
    if (data.containsKey('total_pay')) {
      context.handle(
        _totalPayMeta,
        totalPay.isAcceptableOrUnknown(data['total_pay']!, _totalPayMeta),
      );
    }
    if (data.containsKey('last_pay_date')) {
      context.handle(
        _lastPayDateMeta,
        lastPayDate.isAcceptableOrUnknown(
          data['last_pay_date']!,
          _lastPayDateMeta,
        ),
      );
    }
    if (data.containsKey('last_pay_amount')) {
      context.handle(
        _lastPayAmountMeta,
        lastPayAmount.isAcceptableOrUnknown(
          data['last_pay_amount']!,
          _lastPayAmountMeta,
        ),
      );
    }
    if (data.containsKey('pay_cheque_count')) {
      context.handle(
        _payChequeCountMeta,
        payChequeCount.isAcceptableOrUnknown(
          data['pay_cheque_count']!,
          _payChequeCountMeta,
        ),
      );
    }
    if (data.containsKey('total_pay_cheque')) {
      context.handle(
        _totalPayChequeMeta,
        totalPayCheque.isAcceptableOrUnknown(
          data['total_pay_cheque']!,
          _totalPayChequeMeta,
        ),
      );
    }
    if (data.containsKey('benefit')) {
      context.handle(
        _benefitMeta,
        benefit.isAcceptableOrUnknown(data['benefit']!, _benefitMeta),
      );
    }
    if (data.containsKey('sum_debts')) {
      context.handle(
        _sumDebtsMeta,
        sumDebts.isAcceptableOrUnknown(data['sum_debts']!, _sumDebtsMeta),
      );
    }
    if (data.containsKey('sum_credits')) {
      context.handle(
        _sumCreditsMeta,
        sumCredits.isAcceptableOrUnknown(data['sum_credits']!, _sumCreditsMeta),
      );
    }
    if (data.containsKey('bank_balance')) {
      context.handle(
        _bankBalanceMeta,
        bankBalance.isAcceptableOrUnknown(
          data['bank_balance']!,
          _bankBalanceMeta,
        ),
      );
    }
    if (data.containsKey('bank_balance_date')) {
      context.handle(
        _bankBalanceDateMeta,
        bankBalanceDate.isAcceptableOrUnknown(
          data['bank_balance_date']!,
          _bankBalanceDateMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {month, year};
  @override
  MonthlyReportData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MonthlyReportData(
      month: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}month'],
      )!,
      year: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}year'],
      )!,
      totalSell: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_sell'],
      )!,
      totalSellAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_sell_amount'],
      )!,
      totalDiscount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_discount'],
      )!,
      sellCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sell_count'],
      )!,
      customerCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}customer_count'],
      )!,
      lastSell: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_sell'],
      ),
      notDeliveredWeight: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}not_delivered_weight'],
      )!,
      notDeliveredAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}not_delivered_amount'],
      )!,
      totalReceive: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_receive'],
      )!,
      lastReceiveDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_receive_date'],
      ),
      lastReceiveAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_receive_amount'],
      )!,
      receiveChequeCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}receive_cheque_count'],
      )!,
      totalReceiveCheque: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_receive_cheque'],
      )!,
      totalBuy: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_buy'],
      )!,
      lastBuy: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_buy'],
      ),
      totalPay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_pay'],
      )!,
      lastPayDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_pay_date'],
      ),
      lastPayAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_pay_amount'],
      )!,
      payChequeCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pay_cheque_count'],
      )!,
      totalPayCheque: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_pay_cheque'],
      )!,
      benefit: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}benefit'],
      )!,
      sumDebts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sum_debts'],
      )!,
      sumCredits: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sum_credits'],
      )!,
      bankBalance: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bank_balance'],
      )!,
      bankBalanceDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}bank_balance_date'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $MonthlyReportTable createAlias(String alias) {
    return $MonthlyReportTable(attachedDatabase, alias);
  }
}

class MonthlyReportData extends DataClass
    implements Insertable<MonthlyReportData> {
  final int month;
  final int year;
  final int totalSell;
  final int totalSellAmount;
  final int totalDiscount;
  final int sellCount;
  final int customerCount;
  final DateTime? lastSell;
  final int notDeliveredWeight;
  final int notDeliveredAmount;
  final int totalReceive;
  final DateTime? lastReceiveDate;
  final int lastReceiveAmount;
  final int receiveChequeCount;
  final int totalReceiveCheque;
  final int totalBuy;
  final DateTime? lastBuy;
  final int totalPay;
  final DateTime? lastPayDate;
  final int lastPayAmount;
  final int payChequeCount;
  final int totalPayCheque;
  final int benefit;
  final int sumDebts;
  final int sumCredits;
  final int bankBalance;
  final DateTime? bankBalanceDate;
  final DateTime updatedAt;
  const MonthlyReportData({
    required this.month,
    required this.year,
    required this.totalSell,
    required this.totalSellAmount,
    required this.totalDiscount,
    required this.sellCount,
    required this.customerCount,
    this.lastSell,
    required this.notDeliveredWeight,
    required this.notDeliveredAmount,
    required this.totalReceive,
    this.lastReceiveDate,
    required this.lastReceiveAmount,
    required this.receiveChequeCount,
    required this.totalReceiveCheque,
    required this.totalBuy,
    this.lastBuy,
    required this.totalPay,
    this.lastPayDate,
    required this.lastPayAmount,
    required this.payChequeCount,
    required this.totalPayCheque,
    required this.benefit,
    required this.sumDebts,
    required this.sumCredits,
    required this.bankBalance,
    this.bankBalanceDate,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['month'] = Variable<int>(month);
    map['year'] = Variable<int>(year);
    map['total_sell'] = Variable<int>(totalSell);
    map['total_sell_amount'] = Variable<int>(totalSellAmount);
    map['total_discount'] = Variable<int>(totalDiscount);
    map['sell_count'] = Variable<int>(sellCount);
    map['customer_count'] = Variable<int>(customerCount);
    if (!nullToAbsent || lastSell != null) {
      map['last_sell'] = Variable<DateTime>(lastSell);
    }
    map['not_delivered_weight'] = Variable<int>(notDeliveredWeight);
    map['not_delivered_amount'] = Variable<int>(notDeliveredAmount);
    map['total_receive'] = Variable<int>(totalReceive);
    if (!nullToAbsent || lastReceiveDate != null) {
      map['last_receive_date'] = Variable<DateTime>(lastReceiveDate);
    }
    map['last_receive_amount'] = Variable<int>(lastReceiveAmount);
    map['receive_cheque_count'] = Variable<int>(receiveChequeCount);
    map['total_receive_cheque'] = Variable<int>(totalReceiveCheque);
    map['total_buy'] = Variable<int>(totalBuy);
    if (!nullToAbsent || lastBuy != null) {
      map['last_buy'] = Variable<DateTime>(lastBuy);
    }
    map['total_pay'] = Variable<int>(totalPay);
    if (!nullToAbsent || lastPayDate != null) {
      map['last_pay_date'] = Variable<DateTime>(lastPayDate);
    }
    map['last_pay_amount'] = Variable<int>(lastPayAmount);
    map['pay_cheque_count'] = Variable<int>(payChequeCount);
    map['total_pay_cheque'] = Variable<int>(totalPayCheque);
    map['benefit'] = Variable<int>(benefit);
    map['sum_debts'] = Variable<int>(sumDebts);
    map['sum_credits'] = Variable<int>(sumCredits);
    map['bank_balance'] = Variable<int>(bankBalance);
    if (!nullToAbsent || bankBalanceDate != null) {
      map['bank_balance_date'] = Variable<DateTime>(bankBalanceDate);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  MonthlyReportCompanion toCompanion(bool nullToAbsent) {
    return MonthlyReportCompanion(
      month: Value(month),
      year: Value(year),
      totalSell: Value(totalSell),
      totalSellAmount: Value(totalSellAmount),
      totalDiscount: Value(totalDiscount),
      sellCount: Value(sellCount),
      customerCount: Value(customerCount),
      lastSell: lastSell == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSell),
      notDeliveredWeight: Value(notDeliveredWeight),
      notDeliveredAmount: Value(notDeliveredAmount),
      totalReceive: Value(totalReceive),
      lastReceiveDate: lastReceiveDate == null && nullToAbsent
          ? const Value.absent()
          : Value(lastReceiveDate),
      lastReceiveAmount: Value(lastReceiveAmount),
      receiveChequeCount: Value(receiveChequeCount),
      totalReceiveCheque: Value(totalReceiveCheque),
      totalBuy: Value(totalBuy),
      lastBuy: lastBuy == null && nullToAbsent
          ? const Value.absent()
          : Value(lastBuy),
      totalPay: Value(totalPay),
      lastPayDate: lastPayDate == null && nullToAbsent
          ? const Value.absent()
          : Value(lastPayDate),
      lastPayAmount: Value(lastPayAmount),
      payChequeCount: Value(payChequeCount),
      totalPayCheque: Value(totalPayCheque),
      benefit: Value(benefit),
      sumDebts: Value(sumDebts),
      sumCredits: Value(sumCredits),
      bankBalance: Value(bankBalance),
      bankBalanceDate: bankBalanceDate == null && nullToAbsent
          ? const Value.absent()
          : Value(bankBalanceDate),
      updatedAt: Value(updatedAt),
    );
  }

  factory MonthlyReportData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MonthlyReportData(
      month: serializer.fromJson<int>(json['month']),
      year: serializer.fromJson<int>(json['year']),
      totalSell: serializer.fromJson<int>(json['totalSell']),
      totalSellAmount: serializer.fromJson<int>(json['totalSellAmount']),
      totalDiscount: serializer.fromJson<int>(json['totalDiscount']),
      sellCount: serializer.fromJson<int>(json['sellCount']),
      customerCount: serializer.fromJson<int>(json['customerCount']),
      lastSell: serializer.fromJson<DateTime?>(json['lastSell']),
      notDeliveredWeight: serializer.fromJson<int>(json['notDeliveredWeight']),
      notDeliveredAmount: serializer.fromJson<int>(json['notDeliveredAmount']),
      totalReceive: serializer.fromJson<int>(json['totalReceive']),
      lastReceiveDate: serializer.fromJson<DateTime?>(json['lastReceiveDate']),
      lastReceiveAmount: serializer.fromJson<int>(json['lastReceiveAmount']),
      receiveChequeCount: serializer.fromJson<int>(json['receiveChequeCount']),
      totalReceiveCheque: serializer.fromJson<int>(json['totalReceiveCheque']),
      totalBuy: serializer.fromJson<int>(json['totalBuy']),
      lastBuy: serializer.fromJson<DateTime?>(json['lastBuy']),
      totalPay: serializer.fromJson<int>(json['totalPay']),
      lastPayDate: serializer.fromJson<DateTime?>(json['lastPayDate']),
      lastPayAmount: serializer.fromJson<int>(json['lastPayAmount']),
      payChequeCount: serializer.fromJson<int>(json['payChequeCount']),
      totalPayCheque: serializer.fromJson<int>(json['totalPayCheque']),
      benefit: serializer.fromJson<int>(json['benefit']),
      sumDebts: serializer.fromJson<int>(json['sumDebts']),
      sumCredits: serializer.fromJson<int>(json['sumCredits']),
      bankBalance: serializer.fromJson<int>(json['bankBalance']),
      bankBalanceDate: serializer.fromJson<DateTime?>(json['bankBalanceDate']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'month': serializer.toJson<int>(month),
      'year': serializer.toJson<int>(year),
      'totalSell': serializer.toJson<int>(totalSell),
      'totalSellAmount': serializer.toJson<int>(totalSellAmount),
      'totalDiscount': serializer.toJson<int>(totalDiscount),
      'sellCount': serializer.toJson<int>(sellCount),
      'customerCount': serializer.toJson<int>(customerCount),
      'lastSell': serializer.toJson<DateTime?>(lastSell),
      'notDeliveredWeight': serializer.toJson<int>(notDeliveredWeight),
      'notDeliveredAmount': serializer.toJson<int>(notDeliveredAmount),
      'totalReceive': serializer.toJson<int>(totalReceive),
      'lastReceiveDate': serializer.toJson<DateTime?>(lastReceiveDate),
      'lastReceiveAmount': serializer.toJson<int>(lastReceiveAmount),
      'receiveChequeCount': serializer.toJson<int>(receiveChequeCount),
      'totalReceiveCheque': serializer.toJson<int>(totalReceiveCheque),
      'totalBuy': serializer.toJson<int>(totalBuy),
      'lastBuy': serializer.toJson<DateTime?>(lastBuy),
      'totalPay': serializer.toJson<int>(totalPay),
      'lastPayDate': serializer.toJson<DateTime?>(lastPayDate),
      'lastPayAmount': serializer.toJson<int>(lastPayAmount),
      'payChequeCount': serializer.toJson<int>(payChequeCount),
      'totalPayCheque': serializer.toJson<int>(totalPayCheque),
      'benefit': serializer.toJson<int>(benefit),
      'sumDebts': serializer.toJson<int>(sumDebts),
      'sumCredits': serializer.toJson<int>(sumCredits),
      'bankBalance': serializer.toJson<int>(bankBalance),
      'bankBalanceDate': serializer.toJson<DateTime?>(bankBalanceDate),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  MonthlyReportData copyWith({
    int? month,
    int? year,
    int? totalSell,
    int? totalSellAmount,
    int? totalDiscount,
    int? sellCount,
    int? customerCount,
    Value<DateTime?> lastSell = const Value.absent(),
    int? notDeliveredWeight,
    int? notDeliveredAmount,
    int? totalReceive,
    Value<DateTime?> lastReceiveDate = const Value.absent(),
    int? lastReceiveAmount,
    int? receiveChequeCount,
    int? totalReceiveCheque,
    int? totalBuy,
    Value<DateTime?> lastBuy = const Value.absent(),
    int? totalPay,
    Value<DateTime?> lastPayDate = const Value.absent(),
    int? lastPayAmount,
    int? payChequeCount,
    int? totalPayCheque,
    int? benefit,
    int? sumDebts,
    int? sumCredits,
    int? bankBalance,
    Value<DateTime?> bankBalanceDate = const Value.absent(),
    DateTime? updatedAt,
  }) => MonthlyReportData(
    month: month ?? this.month,
    year: year ?? this.year,
    totalSell: totalSell ?? this.totalSell,
    totalSellAmount: totalSellAmount ?? this.totalSellAmount,
    totalDiscount: totalDiscount ?? this.totalDiscount,
    sellCount: sellCount ?? this.sellCount,
    customerCount: customerCount ?? this.customerCount,
    lastSell: lastSell.present ? lastSell.value : this.lastSell,
    notDeliveredWeight: notDeliveredWeight ?? this.notDeliveredWeight,
    notDeliveredAmount: notDeliveredAmount ?? this.notDeliveredAmount,
    totalReceive: totalReceive ?? this.totalReceive,
    lastReceiveDate: lastReceiveDate.present
        ? lastReceiveDate.value
        : this.lastReceiveDate,
    lastReceiveAmount: lastReceiveAmount ?? this.lastReceiveAmount,
    receiveChequeCount: receiveChequeCount ?? this.receiveChequeCount,
    totalReceiveCheque: totalReceiveCheque ?? this.totalReceiveCheque,
    totalBuy: totalBuy ?? this.totalBuy,
    lastBuy: lastBuy.present ? lastBuy.value : this.lastBuy,
    totalPay: totalPay ?? this.totalPay,
    lastPayDate: lastPayDate.present ? lastPayDate.value : this.lastPayDate,
    lastPayAmount: lastPayAmount ?? this.lastPayAmount,
    payChequeCount: payChequeCount ?? this.payChequeCount,
    totalPayCheque: totalPayCheque ?? this.totalPayCheque,
    benefit: benefit ?? this.benefit,
    sumDebts: sumDebts ?? this.sumDebts,
    sumCredits: sumCredits ?? this.sumCredits,
    bankBalance: bankBalance ?? this.bankBalance,
    bankBalanceDate: bankBalanceDate.present
        ? bankBalanceDate.value
        : this.bankBalanceDate,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  MonthlyReportData copyWithCompanion(MonthlyReportCompanion data) {
    return MonthlyReportData(
      month: data.month.present ? data.month.value : this.month,
      year: data.year.present ? data.year.value : this.year,
      totalSell: data.totalSell.present ? data.totalSell.value : this.totalSell,
      totalSellAmount: data.totalSellAmount.present
          ? data.totalSellAmount.value
          : this.totalSellAmount,
      totalDiscount: data.totalDiscount.present
          ? data.totalDiscount.value
          : this.totalDiscount,
      sellCount: data.sellCount.present ? data.sellCount.value : this.sellCount,
      customerCount: data.customerCount.present
          ? data.customerCount.value
          : this.customerCount,
      lastSell: data.lastSell.present ? data.lastSell.value : this.lastSell,
      notDeliveredWeight: data.notDeliveredWeight.present
          ? data.notDeliveredWeight.value
          : this.notDeliveredWeight,
      notDeliveredAmount: data.notDeliveredAmount.present
          ? data.notDeliveredAmount.value
          : this.notDeliveredAmount,
      totalReceive: data.totalReceive.present
          ? data.totalReceive.value
          : this.totalReceive,
      lastReceiveDate: data.lastReceiveDate.present
          ? data.lastReceiveDate.value
          : this.lastReceiveDate,
      lastReceiveAmount: data.lastReceiveAmount.present
          ? data.lastReceiveAmount.value
          : this.lastReceiveAmount,
      receiveChequeCount: data.receiveChequeCount.present
          ? data.receiveChequeCount.value
          : this.receiveChequeCount,
      totalReceiveCheque: data.totalReceiveCheque.present
          ? data.totalReceiveCheque.value
          : this.totalReceiveCheque,
      totalBuy: data.totalBuy.present ? data.totalBuy.value : this.totalBuy,
      lastBuy: data.lastBuy.present ? data.lastBuy.value : this.lastBuy,
      totalPay: data.totalPay.present ? data.totalPay.value : this.totalPay,
      lastPayDate: data.lastPayDate.present
          ? data.lastPayDate.value
          : this.lastPayDate,
      lastPayAmount: data.lastPayAmount.present
          ? data.lastPayAmount.value
          : this.lastPayAmount,
      payChequeCount: data.payChequeCount.present
          ? data.payChequeCount.value
          : this.payChequeCount,
      totalPayCheque: data.totalPayCheque.present
          ? data.totalPayCheque.value
          : this.totalPayCheque,
      benefit: data.benefit.present ? data.benefit.value : this.benefit,
      sumDebts: data.sumDebts.present ? data.sumDebts.value : this.sumDebts,
      sumCredits: data.sumCredits.present
          ? data.sumCredits.value
          : this.sumCredits,
      bankBalance: data.bankBalance.present
          ? data.bankBalance.value
          : this.bankBalance,
      bankBalanceDate: data.bankBalanceDate.present
          ? data.bankBalanceDate.value
          : this.bankBalanceDate,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MonthlyReportData(')
          ..write('month: $month, ')
          ..write('year: $year, ')
          ..write('totalSell: $totalSell, ')
          ..write('totalSellAmount: $totalSellAmount, ')
          ..write('totalDiscount: $totalDiscount, ')
          ..write('sellCount: $sellCount, ')
          ..write('customerCount: $customerCount, ')
          ..write('lastSell: $lastSell, ')
          ..write('notDeliveredWeight: $notDeliveredWeight, ')
          ..write('notDeliveredAmount: $notDeliveredAmount, ')
          ..write('totalReceive: $totalReceive, ')
          ..write('lastReceiveDate: $lastReceiveDate, ')
          ..write('lastReceiveAmount: $lastReceiveAmount, ')
          ..write('receiveChequeCount: $receiveChequeCount, ')
          ..write('totalReceiveCheque: $totalReceiveCheque, ')
          ..write('totalBuy: $totalBuy, ')
          ..write('lastBuy: $lastBuy, ')
          ..write('totalPay: $totalPay, ')
          ..write('lastPayDate: $lastPayDate, ')
          ..write('lastPayAmount: $lastPayAmount, ')
          ..write('payChequeCount: $payChequeCount, ')
          ..write('totalPayCheque: $totalPayCheque, ')
          ..write('benefit: $benefit, ')
          ..write('sumDebts: $sumDebts, ')
          ..write('sumCredits: $sumCredits, ')
          ..write('bankBalance: $bankBalance, ')
          ..write('bankBalanceDate: $bankBalanceDate, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    month,
    year,
    totalSell,
    totalSellAmount,
    totalDiscount,
    sellCount,
    customerCount,
    lastSell,
    notDeliveredWeight,
    notDeliveredAmount,
    totalReceive,
    lastReceiveDate,
    lastReceiveAmount,
    receiveChequeCount,
    totalReceiveCheque,
    totalBuy,
    lastBuy,
    totalPay,
    lastPayDate,
    lastPayAmount,
    payChequeCount,
    totalPayCheque,
    benefit,
    sumDebts,
    sumCredits,
    bankBalance,
    bankBalanceDate,
    updatedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MonthlyReportData &&
          other.month == this.month &&
          other.year == this.year &&
          other.totalSell == this.totalSell &&
          other.totalSellAmount == this.totalSellAmount &&
          other.totalDiscount == this.totalDiscount &&
          other.sellCount == this.sellCount &&
          other.customerCount == this.customerCount &&
          other.lastSell == this.lastSell &&
          other.notDeliveredWeight == this.notDeliveredWeight &&
          other.notDeliveredAmount == this.notDeliveredAmount &&
          other.totalReceive == this.totalReceive &&
          other.lastReceiveDate == this.lastReceiveDate &&
          other.lastReceiveAmount == this.lastReceiveAmount &&
          other.receiveChequeCount == this.receiveChequeCount &&
          other.totalReceiveCheque == this.totalReceiveCheque &&
          other.totalBuy == this.totalBuy &&
          other.lastBuy == this.lastBuy &&
          other.totalPay == this.totalPay &&
          other.lastPayDate == this.lastPayDate &&
          other.lastPayAmount == this.lastPayAmount &&
          other.payChequeCount == this.payChequeCount &&
          other.totalPayCheque == this.totalPayCheque &&
          other.benefit == this.benefit &&
          other.sumDebts == this.sumDebts &&
          other.sumCredits == this.sumCredits &&
          other.bankBalance == this.bankBalance &&
          other.bankBalanceDate == this.bankBalanceDate &&
          other.updatedAt == this.updatedAt);
}

class MonthlyReportCompanion extends UpdateCompanion<MonthlyReportData> {
  final Value<int> month;
  final Value<int> year;
  final Value<int> totalSell;
  final Value<int> totalSellAmount;
  final Value<int> totalDiscount;
  final Value<int> sellCount;
  final Value<int> customerCount;
  final Value<DateTime?> lastSell;
  final Value<int> notDeliveredWeight;
  final Value<int> notDeliveredAmount;
  final Value<int> totalReceive;
  final Value<DateTime?> lastReceiveDate;
  final Value<int> lastReceiveAmount;
  final Value<int> receiveChequeCount;
  final Value<int> totalReceiveCheque;
  final Value<int> totalBuy;
  final Value<DateTime?> lastBuy;
  final Value<int> totalPay;
  final Value<DateTime?> lastPayDate;
  final Value<int> lastPayAmount;
  final Value<int> payChequeCount;
  final Value<int> totalPayCheque;
  final Value<int> benefit;
  final Value<int> sumDebts;
  final Value<int> sumCredits;
  final Value<int> bankBalance;
  final Value<DateTime?> bankBalanceDate;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const MonthlyReportCompanion({
    this.month = const Value.absent(),
    this.year = const Value.absent(),
    this.totalSell = const Value.absent(),
    this.totalSellAmount = const Value.absent(),
    this.totalDiscount = const Value.absent(),
    this.sellCount = const Value.absent(),
    this.customerCount = const Value.absent(),
    this.lastSell = const Value.absent(),
    this.notDeliveredWeight = const Value.absent(),
    this.notDeliveredAmount = const Value.absent(),
    this.totalReceive = const Value.absent(),
    this.lastReceiveDate = const Value.absent(),
    this.lastReceiveAmount = const Value.absent(),
    this.receiveChequeCount = const Value.absent(),
    this.totalReceiveCheque = const Value.absent(),
    this.totalBuy = const Value.absent(),
    this.lastBuy = const Value.absent(),
    this.totalPay = const Value.absent(),
    this.lastPayDate = const Value.absent(),
    this.lastPayAmount = const Value.absent(),
    this.payChequeCount = const Value.absent(),
    this.totalPayCheque = const Value.absent(),
    this.benefit = const Value.absent(),
    this.sumDebts = const Value.absent(),
    this.sumCredits = const Value.absent(),
    this.bankBalance = const Value.absent(),
    this.bankBalanceDate = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MonthlyReportCompanion.insert({
    this.month = const Value.absent(),
    this.year = const Value.absent(),
    this.totalSell = const Value.absent(),
    this.totalSellAmount = const Value.absent(),
    this.totalDiscount = const Value.absent(),
    this.sellCount = const Value.absent(),
    this.customerCount = const Value.absent(),
    this.lastSell = const Value.absent(),
    this.notDeliveredWeight = const Value.absent(),
    this.notDeliveredAmount = const Value.absent(),
    this.totalReceive = const Value.absent(),
    this.lastReceiveDate = const Value.absent(),
    this.lastReceiveAmount = const Value.absent(),
    this.receiveChequeCount = const Value.absent(),
    this.totalReceiveCheque = const Value.absent(),
    this.totalBuy = const Value.absent(),
    this.lastBuy = const Value.absent(),
    this.totalPay = const Value.absent(),
    this.lastPayDate = const Value.absent(),
    this.lastPayAmount = const Value.absent(),
    this.payChequeCount = const Value.absent(),
    this.totalPayCheque = const Value.absent(),
    this.benefit = const Value.absent(),
    this.sumDebts = const Value.absent(),
    this.sumCredits = const Value.absent(),
    this.bankBalance = const Value.absent(),
    this.bankBalanceDate = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  static Insertable<MonthlyReportData> custom({
    Expression<int>? month,
    Expression<int>? year,
    Expression<int>? totalSell,
    Expression<int>? totalSellAmount,
    Expression<int>? totalDiscount,
    Expression<int>? sellCount,
    Expression<int>? customerCount,
    Expression<DateTime>? lastSell,
    Expression<int>? notDeliveredWeight,
    Expression<int>? notDeliveredAmount,
    Expression<int>? totalReceive,
    Expression<DateTime>? lastReceiveDate,
    Expression<int>? lastReceiveAmount,
    Expression<int>? receiveChequeCount,
    Expression<int>? totalReceiveCheque,
    Expression<int>? totalBuy,
    Expression<DateTime>? lastBuy,
    Expression<int>? totalPay,
    Expression<DateTime>? lastPayDate,
    Expression<int>? lastPayAmount,
    Expression<int>? payChequeCount,
    Expression<int>? totalPayCheque,
    Expression<int>? benefit,
    Expression<int>? sumDebts,
    Expression<int>? sumCredits,
    Expression<int>? bankBalance,
    Expression<DateTime>? bankBalanceDate,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (month != null) 'month': month,
      if (year != null) 'year': year,
      if (totalSell != null) 'total_sell': totalSell,
      if (totalSellAmount != null) 'total_sell_amount': totalSellAmount,
      if (totalDiscount != null) 'total_discount': totalDiscount,
      if (sellCount != null) 'sell_count': sellCount,
      if (customerCount != null) 'customer_count': customerCount,
      if (lastSell != null) 'last_sell': lastSell,
      if (notDeliveredWeight != null)
        'not_delivered_weight': notDeliveredWeight,
      if (notDeliveredAmount != null)
        'not_delivered_amount': notDeliveredAmount,
      if (totalReceive != null) 'total_receive': totalReceive,
      if (lastReceiveDate != null) 'last_receive_date': lastReceiveDate,
      if (lastReceiveAmount != null) 'last_receive_amount': lastReceiveAmount,
      if (receiveChequeCount != null)
        'receive_cheque_count': receiveChequeCount,
      if (totalReceiveCheque != null)
        'total_receive_cheque': totalReceiveCheque,
      if (totalBuy != null) 'total_buy': totalBuy,
      if (lastBuy != null) 'last_buy': lastBuy,
      if (totalPay != null) 'total_pay': totalPay,
      if (lastPayDate != null) 'last_pay_date': lastPayDate,
      if (lastPayAmount != null) 'last_pay_amount': lastPayAmount,
      if (payChequeCount != null) 'pay_cheque_count': payChequeCount,
      if (totalPayCheque != null) 'total_pay_cheque': totalPayCheque,
      if (benefit != null) 'benefit': benefit,
      if (sumDebts != null) 'sum_debts': sumDebts,
      if (sumCredits != null) 'sum_credits': sumCredits,
      if (bankBalance != null) 'bank_balance': bankBalance,
      if (bankBalanceDate != null) 'bank_balance_date': bankBalanceDate,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MonthlyReportCompanion copyWith({
    Value<int>? month,
    Value<int>? year,
    Value<int>? totalSell,
    Value<int>? totalSellAmount,
    Value<int>? totalDiscount,
    Value<int>? sellCount,
    Value<int>? customerCount,
    Value<DateTime?>? lastSell,
    Value<int>? notDeliveredWeight,
    Value<int>? notDeliveredAmount,
    Value<int>? totalReceive,
    Value<DateTime?>? lastReceiveDate,
    Value<int>? lastReceiveAmount,
    Value<int>? receiveChequeCount,
    Value<int>? totalReceiveCheque,
    Value<int>? totalBuy,
    Value<DateTime?>? lastBuy,
    Value<int>? totalPay,
    Value<DateTime?>? lastPayDate,
    Value<int>? lastPayAmount,
    Value<int>? payChequeCount,
    Value<int>? totalPayCheque,
    Value<int>? benefit,
    Value<int>? sumDebts,
    Value<int>? sumCredits,
    Value<int>? bankBalance,
    Value<DateTime?>? bankBalanceDate,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return MonthlyReportCompanion(
      month: month ?? this.month,
      year: year ?? this.year,
      totalSell: totalSell ?? this.totalSell,
      totalSellAmount: totalSellAmount ?? this.totalSellAmount,
      totalDiscount: totalDiscount ?? this.totalDiscount,
      sellCount: sellCount ?? this.sellCount,
      customerCount: customerCount ?? this.customerCount,
      lastSell: lastSell ?? this.lastSell,
      notDeliveredWeight: notDeliveredWeight ?? this.notDeliveredWeight,
      notDeliveredAmount: notDeliveredAmount ?? this.notDeliveredAmount,
      totalReceive: totalReceive ?? this.totalReceive,
      lastReceiveDate: lastReceiveDate ?? this.lastReceiveDate,
      lastReceiveAmount: lastReceiveAmount ?? this.lastReceiveAmount,
      receiveChequeCount: receiveChequeCount ?? this.receiveChequeCount,
      totalReceiveCheque: totalReceiveCheque ?? this.totalReceiveCheque,
      totalBuy: totalBuy ?? this.totalBuy,
      lastBuy: lastBuy ?? this.lastBuy,
      totalPay: totalPay ?? this.totalPay,
      lastPayDate: lastPayDate ?? this.lastPayDate,
      lastPayAmount: lastPayAmount ?? this.lastPayAmount,
      payChequeCount: payChequeCount ?? this.payChequeCount,
      totalPayCheque: totalPayCheque ?? this.totalPayCheque,
      benefit: benefit ?? this.benefit,
      sumDebts: sumDebts ?? this.sumDebts,
      sumCredits: sumCredits ?? this.sumCredits,
      bankBalance: bankBalance ?? this.bankBalance,
      bankBalanceDate: bankBalanceDate ?? this.bankBalanceDate,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (month.present) {
      map['month'] = Variable<int>(month.value);
    }
    if (year.present) {
      map['year'] = Variable<int>(year.value);
    }
    if (totalSell.present) {
      map['total_sell'] = Variable<int>(totalSell.value);
    }
    if (totalSellAmount.present) {
      map['total_sell_amount'] = Variable<int>(totalSellAmount.value);
    }
    if (totalDiscount.present) {
      map['total_discount'] = Variable<int>(totalDiscount.value);
    }
    if (sellCount.present) {
      map['sell_count'] = Variable<int>(sellCount.value);
    }
    if (customerCount.present) {
      map['customer_count'] = Variable<int>(customerCount.value);
    }
    if (lastSell.present) {
      map['last_sell'] = Variable<DateTime>(lastSell.value);
    }
    if (notDeliveredWeight.present) {
      map['not_delivered_weight'] = Variable<int>(notDeliveredWeight.value);
    }
    if (notDeliveredAmount.present) {
      map['not_delivered_amount'] = Variable<int>(notDeliveredAmount.value);
    }
    if (totalReceive.present) {
      map['total_receive'] = Variable<int>(totalReceive.value);
    }
    if (lastReceiveDate.present) {
      map['last_receive_date'] = Variable<DateTime>(lastReceiveDate.value);
    }
    if (lastReceiveAmount.present) {
      map['last_receive_amount'] = Variable<int>(lastReceiveAmount.value);
    }
    if (receiveChequeCount.present) {
      map['receive_cheque_count'] = Variable<int>(receiveChequeCount.value);
    }
    if (totalReceiveCheque.present) {
      map['total_receive_cheque'] = Variable<int>(totalReceiveCheque.value);
    }
    if (totalBuy.present) {
      map['total_buy'] = Variable<int>(totalBuy.value);
    }
    if (lastBuy.present) {
      map['last_buy'] = Variable<DateTime>(lastBuy.value);
    }
    if (totalPay.present) {
      map['total_pay'] = Variable<int>(totalPay.value);
    }
    if (lastPayDate.present) {
      map['last_pay_date'] = Variable<DateTime>(lastPayDate.value);
    }
    if (lastPayAmount.present) {
      map['last_pay_amount'] = Variable<int>(lastPayAmount.value);
    }
    if (payChequeCount.present) {
      map['pay_cheque_count'] = Variable<int>(payChequeCount.value);
    }
    if (totalPayCheque.present) {
      map['total_pay_cheque'] = Variable<int>(totalPayCheque.value);
    }
    if (benefit.present) {
      map['benefit'] = Variable<int>(benefit.value);
    }
    if (sumDebts.present) {
      map['sum_debts'] = Variable<int>(sumDebts.value);
    }
    if (sumCredits.present) {
      map['sum_credits'] = Variable<int>(sumCredits.value);
    }
    if (bankBalance.present) {
      map['bank_balance'] = Variable<int>(bankBalance.value);
    }
    if (bankBalanceDate.present) {
      map['bank_balance_date'] = Variable<DateTime>(bankBalanceDate.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MonthlyReportCompanion(')
          ..write('month: $month, ')
          ..write('year: $year, ')
          ..write('totalSell: $totalSell, ')
          ..write('totalSellAmount: $totalSellAmount, ')
          ..write('totalDiscount: $totalDiscount, ')
          ..write('sellCount: $sellCount, ')
          ..write('customerCount: $customerCount, ')
          ..write('lastSell: $lastSell, ')
          ..write('notDeliveredWeight: $notDeliveredWeight, ')
          ..write('notDeliveredAmount: $notDeliveredAmount, ')
          ..write('totalReceive: $totalReceive, ')
          ..write('lastReceiveDate: $lastReceiveDate, ')
          ..write('lastReceiveAmount: $lastReceiveAmount, ')
          ..write('receiveChequeCount: $receiveChequeCount, ')
          ..write('totalReceiveCheque: $totalReceiveCheque, ')
          ..write('totalBuy: $totalBuy, ')
          ..write('lastBuy: $lastBuy, ')
          ..write('totalPay: $totalPay, ')
          ..write('lastPayDate: $lastPayDate, ')
          ..write('lastPayAmount: $lastPayAmount, ')
          ..write('payChequeCount: $payChequeCount, ')
          ..write('totalPayCheque: $totalPayCheque, ')
          ..write('benefit: $benefit, ')
          ..write('sumDebts: $sumDebts, ')
          ..write('sumCredits: $sumCredits, ')
          ..write('bankBalance: $bankBalance, ')
          ..write('bankBalanceDate: $bankBalanceDate, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BankTable extends Bank with TableInfo<$BankTable, BankData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BankTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 36,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(maxTextLength: 225),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _senderMeta = const VerificationMeta('sender');
  @override
  late final GeneratedColumn<String> sender = GeneratedColumn<String>(
    'sender',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _balanceKeyMeta = const VerificationMeta(
    'balanceKey',
  );
  @override
  late final GeneratedColumn<String> balanceKey = GeneratedColumn<String>(
    'balance_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accountNumberMeta = const VerificationMeta(
    'accountNumber',
  );
  @override
  late final GeneratedColumn<String> accountNumber = GeneratedColumn<String>(
    'account_number',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _balanceMeta = const VerificationMeta(
    'balance',
  );
  @override
  late final GeneratedColumn<int> balance = GeneratedColumn<int>(
    'balance',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _balanceDateMeta = const VerificationMeta(
    'balanceDate',
  );
  @override
  late final GeneratedColumn<DateTime> balanceDate = GeneratedColumn<DateTime>(
    'balance_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(SyncStatus.pending),
  );
  @override
  List<GeneratedColumn> get $columns => [
    uuid,
    name,
    sender,
    balanceKey,
    accountNumber,
    balance,
    balanceDate,
    createdAt,
    updatedAt,
    syncStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bank';
  @override
  VerificationContext validateIntegrity(
    Insertable<BankData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    } else if (isInserting) {
      context.missing(_uuidMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('sender')) {
      context.handle(
        _senderMeta,
        sender.isAcceptableOrUnknown(data['sender']!, _senderMeta),
      );
    } else if (isInserting) {
      context.missing(_senderMeta);
    }
    if (data.containsKey('balance_key')) {
      context.handle(
        _balanceKeyMeta,
        balanceKey.isAcceptableOrUnknown(data['balance_key']!, _balanceKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_balanceKeyMeta);
    }
    if (data.containsKey('account_number')) {
      context.handle(
        _accountNumberMeta,
        accountNumber.isAcceptableOrUnknown(
          data['account_number']!,
          _accountNumberMeta,
        ),
      );
    }
    if (data.containsKey('balance')) {
      context.handle(
        _balanceMeta,
        balance.isAcceptableOrUnknown(data['balance']!, _balanceMeta),
      );
    }
    if (data.containsKey('balance_date')) {
      context.handle(
        _balanceDateMeta,
        balanceDate.isAcceptableOrUnknown(
          data['balance_date']!,
          _balanceDateMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {uuid};
  @override
  BankData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BankData(
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      sender: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sender'],
      )!,
      balanceKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}balance_key'],
      )!,
      accountNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_number'],
      )!,
      balance: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}balance'],
      )!,
      balanceDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}balance_date'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
    );
  }

  @override
  $BankTable createAlias(String alias) {
    return $BankTable(attachedDatabase, alias);
  }
}

class BankData extends DataClass implements Insertable<BankData> {
  final String uuid;
  final String name;
  final String sender;
  final String balanceKey;
  final String accountNumber;
  final int balance;
  final DateTime? balanceDate;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String syncStatus;
  const BankData({
    required this.uuid,
    required this.name,
    required this.sender,
    required this.balanceKey,
    required this.accountNumber,
    required this.balance,
    this.balanceDate,
    this.createdAt,
    this.updatedAt,
    required this.syncStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uuid'] = Variable<String>(uuid);
    map['name'] = Variable<String>(name);
    map['sender'] = Variable<String>(sender);
    map['balance_key'] = Variable<String>(balanceKey);
    map['account_number'] = Variable<String>(accountNumber);
    map['balance'] = Variable<int>(balance);
    if (!nullToAbsent || balanceDate != null) {
      map['balance_date'] = Variable<DateTime>(balanceDate);
    }
    if (!nullToAbsent || createdAt != null) {
      map['created_at'] = Variable<DateTime>(createdAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  BankCompanion toCompanion(bool nullToAbsent) {
    return BankCompanion(
      uuid: Value(uuid),
      name: Value(name),
      sender: Value(sender),
      balanceKey: Value(balanceKey),
      accountNumber: Value(accountNumber),
      balance: Value(balance),
      balanceDate: balanceDate == null && nullToAbsent
          ? const Value.absent()
          : Value(balanceDate),
      createdAt: createdAt == null && nullToAbsent
          ? const Value.absent()
          : Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory BankData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BankData(
      uuid: serializer.fromJson<String>(json['uuid']),
      name: serializer.fromJson<String>(json['name']),
      sender: serializer.fromJson<String>(json['sender']),
      balanceKey: serializer.fromJson<String>(json['balanceKey']),
      accountNumber: serializer.fromJson<String>(json['accountNumber']),
      balance: serializer.fromJson<int>(json['balance']),
      balanceDate: serializer.fromJson<DateTime?>(json['balanceDate']),
      createdAt: serializer.fromJson<DateTime?>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uuid': serializer.toJson<String>(uuid),
      'name': serializer.toJson<String>(name),
      'sender': serializer.toJson<String>(sender),
      'balanceKey': serializer.toJson<String>(balanceKey),
      'accountNumber': serializer.toJson<String>(accountNumber),
      'balance': serializer.toJson<int>(balance),
      'balanceDate': serializer.toJson<DateTime?>(balanceDate),
      'createdAt': serializer.toJson<DateTime?>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  BankData copyWith({
    String? uuid,
    String? name,
    String? sender,
    String? balanceKey,
    String? accountNumber,
    int? balance,
    Value<DateTime?> balanceDate = const Value.absent(),
    Value<DateTime?> createdAt = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
    String? syncStatus,
  }) => BankData(
    uuid: uuid ?? this.uuid,
    name: name ?? this.name,
    sender: sender ?? this.sender,
    balanceKey: balanceKey ?? this.balanceKey,
    accountNumber: accountNumber ?? this.accountNumber,
    balance: balance ?? this.balance,
    balanceDate: balanceDate.present ? balanceDate.value : this.balanceDate,
    createdAt: createdAt.present ? createdAt.value : this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    syncStatus: syncStatus ?? this.syncStatus,
  );
  BankData copyWithCompanion(BankCompanion data) {
    return BankData(
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      name: data.name.present ? data.name.value : this.name,
      sender: data.sender.present ? data.sender.value : this.sender,
      balanceKey: data.balanceKey.present
          ? data.balanceKey.value
          : this.balanceKey,
      accountNumber: data.accountNumber.present
          ? data.accountNumber.value
          : this.accountNumber,
      balance: data.balance.present ? data.balance.value : this.balance,
      balanceDate: data.balanceDate.present
          ? data.balanceDate.value
          : this.balanceDate,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BankData(')
          ..write('uuid: $uuid, ')
          ..write('name: $name, ')
          ..write('sender: $sender, ')
          ..write('balanceKey: $balanceKey, ')
          ..write('accountNumber: $accountNumber, ')
          ..write('balance: $balance, ')
          ..write('balanceDate: $balanceDate, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    uuid,
    name,
    sender,
    balanceKey,
    accountNumber,
    balance,
    balanceDate,
    createdAt,
    updatedAt,
    syncStatus,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BankData &&
          other.uuid == this.uuid &&
          other.name == this.name &&
          other.sender == this.sender &&
          other.balanceKey == this.balanceKey &&
          other.accountNumber == this.accountNumber &&
          other.balance == this.balance &&
          other.balanceDate == this.balanceDate &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.syncStatus == this.syncStatus);
}

class BankCompanion extends UpdateCompanion<BankData> {
  final Value<String> uuid;
  final Value<String> name;
  final Value<String> sender;
  final Value<String> balanceKey;
  final Value<String> accountNumber;
  final Value<int> balance;
  final Value<DateTime?> balanceDate;
  final Value<DateTime?> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const BankCompanion({
    this.uuid = const Value.absent(),
    this.name = const Value.absent(),
    this.sender = const Value.absent(),
    this.balanceKey = const Value.absent(),
    this.accountNumber = const Value.absent(),
    this.balance = const Value.absent(),
    this.balanceDate = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BankCompanion.insert({
    required String uuid,
    required String name,
    required String sender,
    required String balanceKey,
    this.accountNumber = const Value.absent(),
    this.balance = const Value.absent(),
    this.balanceDate = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : uuid = Value(uuid),
       name = Value(name),
       sender = Value(sender),
       balanceKey = Value(balanceKey);
  static Insertable<BankData> custom({
    Expression<String>? uuid,
    Expression<String>? name,
    Expression<String>? sender,
    Expression<String>? balanceKey,
    Expression<String>? accountNumber,
    Expression<int>? balance,
    Expression<DateTime>? balanceDate,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (uuid != null) 'uuid': uuid,
      if (name != null) 'name': name,
      if (sender != null) 'sender': sender,
      if (balanceKey != null) 'balance_key': balanceKey,
      if (accountNumber != null) 'account_number': accountNumber,
      if (balance != null) 'balance': balance,
      if (balanceDate != null) 'balance_date': balanceDate,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BankCompanion copyWith({
    Value<String>? uuid,
    Value<String>? name,
    Value<String>? sender,
    Value<String>? balanceKey,
    Value<String>? accountNumber,
    Value<int>? balance,
    Value<DateTime?>? balanceDate,
    Value<DateTime?>? createdAt,
    Value<DateTime?>? updatedAt,
    Value<String>? syncStatus,
    Value<int>? rowid,
  }) {
    return BankCompanion(
      uuid: uuid ?? this.uuid,
      name: name ?? this.name,
      sender: sender ?? this.sender,
      balanceKey: balanceKey ?? this.balanceKey,
      accountNumber: accountNumber ?? this.accountNumber,
      balance: balance ?? this.balance,
      balanceDate: balanceDate ?? this.balanceDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (sender.present) {
      map['sender'] = Variable<String>(sender.value);
    }
    if (balanceKey.present) {
      map['balance_key'] = Variable<String>(balanceKey.value);
    }
    if (accountNumber.present) {
      map['account_number'] = Variable<String>(accountNumber.value);
    }
    if (balance.present) {
      map['balance'] = Variable<int>(balance.value);
    }
    if (balanceDate.present) {
      map['balance_date'] = Variable<DateTime>(balanceDate.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BankCompanion(')
          ..write('uuid: $uuid, ')
          ..write('name: $name, ')
          ..write('sender: $sender, ')
          ..write('balanceKey: $balanceKey, ')
          ..write('accountNumber: $accountNumber, ')
          ..write('balance: $balance, ')
          ..write('balanceDate: $balanceDate, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UserTable extends User with TableInfo<$UserTable, UserData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _uuidMeta = const VerificationMeta('uuid');
  @override
  late final GeneratedColumn<String> uuid = GeneratedColumn<String>(
    'uuid',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 36,
      maxTextLength: 36,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tokenMeta = const VerificationMeta('token');
  @override
  late final GeneratedColumn<String> token = GeneratedColumn<String>(
    'token',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 11,
      maxTextLength: 11,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(SyncStatus.pending),
  );
  @override
  List<GeneratedColumn> get $columns => [uuid, name, token, phone, syncStatus];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('uuid')) {
      context.handle(
        _uuidMeta,
        uuid.isAcceptableOrUnknown(data['uuid']!, _uuidMeta),
      );
    } else if (isInserting) {
      context.missing(_uuidMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('token')) {
      context.handle(
        _tokenMeta,
        token.isAcceptableOrUnknown(data['token']!, _tokenMeta),
      );
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {uuid};
  @override
  UserData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserData(
      uuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}uuid'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      token: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}token'],
      ),
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      ),
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
    );
  }

  @override
  $UserTable createAlias(String alias) {
    return $UserTable(attachedDatabase, alias);
  }
}

class UserData extends DataClass implements Insertable<UserData> {
  final String uuid;
  final String name;
  final String? token;
  final String? phone;
  final String syncStatus;
  const UserData({
    required this.uuid,
    required this.name,
    this.token,
    this.phone,
    required this.syncStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['uuid'] = Variable<String>(uuid);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || token != null) {
      map['token'] = Variable<String>(token);
    }
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  UserCompanion toCompanion(bool nullToAbsent) {
    return UserCompanion(
      uuid: Value(uuid),
      name: Value(name),
      token: token == null && nullToAbsent
          ? const Value.absent()
          : Value(token),
      phone: phone == null && nullToAbsent
          ? const Value.absent()
          : Value(phone),
      syncStatus: Value(syncStatus),
    );
  }

  factory UserData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserData(
      uuid: serializer.fromJson<String>(json['uuid']),
      name: serializer.fromJson<String>(json['name']),
      token: serializer.fromJson<String?>(json['token']),
      phone: serializer.fromJson<String?>(json['phone']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'uuid': serializer.toJson<String>(uuid),
      'name': serializer.toJson<String>(name),
      'token': serializer.toJson<String?>(token),
      'phone': serializer.toJson<String?>(phone),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  UserData copyWith({
    String? uuid,
    String? name,
    Value<String?> token = const Value.absent(),
    Value<String?> phone = const Value.absent(),
    String? syncStatus,
  }) => UserData(
    uuid: uuid ?? this.uuid,
    name: name ?? this.name,
    token: token.present ? token.value : this.token,
    phone: phone.present ? phone.value : this.phone,
    syncStatus: syncStatus ?? this.syncStatus,
  );
  UserData copyWithCompanion(UserCompanion data) {
    return UserData(
      uuid: data.uuid.present ? data.uuid.value : this.uuid,
      name: data.name.present ? data.name.value : this.name,
      token: data.token.present ? data.token.value : this.token,
      phone: data.phone.present ? data.phone.value : this.phone,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserData(')
          ..write('uuid: $uuid, ')
          ..write('name: $name, ')
          ..write('token: $token, ')
          ..write('phone: $phone, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(uuid, name, token, phone, syncStatus);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserData &&
          other.uuid == this.uuid &&
          other.name == this.name &&
          other.token == this.token &&
          other.phone == this.phone &&
          other.syncStatus == this.syncStatus);
}

class UserCompanion extends UpdateCompanion<UserData> {
  final Value<String> uuid;
  final Value<String> name;
  final Value<String?> token;
  final Value<String?> phone;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const UserCompanion({
    this.uuid = const Value.absent(),
    this.name = const Value.absent(),
    this.token = const Value.absent(),
    this.phone = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserCompanion.insert({
    required String uuid,
    required String name,
    this.token = const Value.absent(),
    this.phone = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : uuid = Value(uuid),
       name = Value(name);
  static Insertable<UserData> custom({
    Expression<String>? uuid,
    Expression<String>? name,
    Expression<String>? token,
    Expression<String>? phone,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (uuid != null) 'uuid': uuid,
      if (name != null) 'name': name,
      if (token != null) 'token': token,
      if (phone != null) 'phone': phone,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserCompanion copyWith({
    Value<String>? uuid,
    Value<String>? name,
    Value<String?>? token,
    Value<String?>? phone,
    Value<String>? syncStatus,
    Value<int>? rowid,
  }) {
    return UserCompanion(
      uuid: uuid ?? this.uuid,
      name: name ?? this.name,
      token: token ?? this.token,
      phone: phone ?? this.phone,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (uuid.present) {
      map['uuid'] = Variable<String>(uuid.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (token.present) {
      map['token'] = Variable<String>(token.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserCompanion(')
          ..write('uuid: $uuid, ')
          ..write('name: $name, ')
          ..write('token: $token, ')
          ..write('phone: $phone, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $SubmitDetailTable submitDetail = $SubmitDetailTable(this);
  late final $SubmitTable submit = $SubmitTable(this);
  late final WareHouseStock wareHouseStock = WareHouseStock(this);
  late final $AppLogTable appLog = $AppLogTable(this);
  late final $FetchTable fetch = $FetchTable(this);
  late final $PersonTable person = $PersonTable(this);
  late final $AddressTable address = $AddressTable(this);
  late final $PersonRoleTable personRole = $PersonRoleTable(this);
  late final $InvoiceTable invoice = $InvoiceTable(this);
  late final $InvoiceDetailTable invoiceDetail = $InvoiceDetailTable(this);
  late final $ReturnedTable returned = $ReturnedTable(this);
  late final $PhoneTable phone = $PhoneTable(this);
  late final $MessageTable message = $MessageTable(this);
  late final $ColorTable color = $ColorTable(this);
  late final $FactoryTable factory = $FactoryTable(this);
  late final $CategoryTable category = $CategoryTable(this);
  late final $CategoryColorTable categoryColor = $CategoryColorTable(this);
  late final $WareTable ware = $WareTable(this);
  late final $PayTable pay = $PayTable(this);
  late final $ChequeTable cheque = $ChequeTable(this);
  late final $WareHouseTable wareHouse = $WareHouseTable(this);
  late final $SummaryTable summary = $SummaryTable(this);
  late final $MonthlyReportTable monthlyReport = $MonthlyReportTable(this);
  late final $BankTable bank = $BankTable(this);
  late final $UserTable user = $UserTable(this);
  late final FetchDao fetchDao = FetchDao(this as AppDatabase);
  late final AppLogDao appLogDao = AppLogDao(this as AppDatabase);
  late final PersonDao personDao = PersonDao(this as AppDatabase);
  late final PersonRoleDao personRoleDao = PersonRoleDao(this as AppDatabase);
  late final InvoiceDao invoiceDao = InvoiceDao(this as AppDatabase);
  late final InvoiceDetailDao invoiceDetailDao = InvoiceDetailDao(
    this as AppDatabase,
  );
  late final SubmitDao submitDao = SubmitDao(this as AppDatabase);
  late final SubmitDetailDao submitDetailDao = SubmitDetailDao(
    this as AppDatabase,
  );
  late final ReturnedDao returnedDao = ReturnedDao(this as AppDatabase);
  late final PhoneDao phoneDao = PhoneDao(this as AppDatabase);
  late final MessageDao messageDao = MessageDao(this as AppDatabase);
  late final AddressDao addressDao = AddressDao(this as AppDatabase);
  late final FactoryDao factoryDao = FactoryDao(this as AppDatabase);
  late final CategoryDao categoryDao = CategoryDao(this as AppDatabase);
  late final CategoryColorDao categoryColorDao = CategoryColorDao(
    this as AppDatabase,
  );
  late final ColorDao colorDao = ColorDao(this as AppDatabase);
  late final WareDao wareDao = WareDao(this as AppDatabase);
  late final PayDao payDao = PayDao(this as AppDatabase);
  late final ChequeDao chequeDao = ChequeDao(this as AppDatabase);
  late final WareHouseDao wareHouseDao = WareHouseDao(this as AppDatabase);
  late final SummaryDao summaryDao = SummaryDao(this as AppDatabase);
  late final MonthlyReportDao monthlyReportDao = MonthlyReportDao(
    this as AppDatabase,
  );
  late final BankDao bankDao = BankDao(this as AppDatabase);
  late final UserDao userDao = UserDao(this as AppDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    submitDetail,
    submit,
    wareHouseStock,
    appLog,
    fetch,
    person,
    address,
    personRole,
    invoice,
    invoiceDetail,
    returned,
    phone,
    message,
    color,
    factory,
    category,
    categoryColor,
    ware,
    pay,
    cheque,
    wareHouse,
    summary,
    monthlyReport,
    bank,
    user,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'person',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('address', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'person',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('phone', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$SubmitDetailTableCreateCompanionBuilder =
    SubmitDetailCompanion Function({
      required String uuid,
      Value<String?> invoiceDetailUuid,
      Value<String?> submitUuid,
      required String wareUuid,
      Value<String?> colorUuid,
      Value<String?> supplierUuid,
      Value<String?> wareHouseUuid,
      required int wareHouseType,
      required double qty,
      required int price,
      Value<bool?> warehouseCostFinal,
      Value<String?> wareNameSnapshot,
      Value<String?> wareUnitSnapshot,
      Value<double?> wareUnitWeightSnapshot,
      Value<int?> wareNumberPerPackSnapshot,
      Value<double?> wareNumberPerMeterSnapshot,
      Value<double?> wareLengthSnapshot,
      Value<double?> wareWidthSnapshot,
      Value<double?> wareThicknessSnapshot,
      Value<double> weight,
      required int costs,
      Value<bool> fromLending,
      Value<DateTime?> createdAt,
      Value<DateTime?> updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });
typedef $$SubmitDetailTableUpdateCompanionBuilder =
    SubmitDetailCompanion Function({
      Value<String> uuid,
      Value<String?> invoiceDetailUuid,
      Value<String?> submitUuid,
      Value<String> wareUuid,
      Value<String?> colorUuid,
      Value<String?> supplierUuid,
      Value<String?> wareHouseUuid,
      Value<int> wareHouseType,
      Value<double> qty,
      Value<int> price,
      Value<bool?> warehouseCostFinal,
      Value<String?> wareNameSnapshot,
      Value<String?> wareUnitSnapshot,
      Value<double?> wareUnitWeightSnapshot,
      Value<int?> wareNumberPerPackSnapshot,
      Value<double?> wareNumberPerMeterSnapshot,
      Value<double?> wareLengthSnapshot,
      Value<double?> wareWidthSnapshot,
      Value<double?> wareThicknessSnapshot,
      Value<double> weight,
      Value<int> costs,
      Value<bool> fromLending,
      Value<DateTime?> createdAt,
      Value<DateTime?> updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });

class $$SubmitDetailTableFilterComposer
    extends Composer<_$AppDatabase, $SubmitDetailTable> {
  $$SubmitDetailTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get invoiceDetailUuid => $composableBuilder(
    column: $table.invoiceDetailUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get submitUuid => $composableBuilder(
    column: $table.submitUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get wareUuid => $composableBuilder(
    column: $table.wareUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get colorUuid => $composableBuilder(
    column: $table.colorUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get supplierUuid => $composableBuilder(
    column: $table.supplierUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get wareHouseUuid => $composableBuilder(
    column: $table.wareHouseUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wareHouseType => $composableBuilder(
    column: $table.wareHouseType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get qty => $composableBuilder(
    column: $table.qty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get warehouseCostFinal => $composableBuilder(
    column: $table.warehouseCostFinal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get wareNameSnapshot => $composableBuilder(
    column: $table.wareNameSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get wareUnitSnapshot => $composableBuilder(
    column: $table.wareUnitSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get wareUnitWeightSnapshot => $composableBuilder(
    column: $table.wareUnitWeightSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wareNumberPerPackSnapshot => $composableBuilder(
    column: $table.wareNumberPerPackSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get wareNumberPerMeterSnapshot => $composableBuilder(
    column: $table.wareNumberPerMeterSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get wareLengthSnapshot => $composableBuilder(
    column: $table.wareLengthSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get wareWidthSnapshot => $composableBuilder(
    column: $table.wareWidthSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get wareThicknessSnapshot => $composableBuilder(
    column: $table.wareThicknessSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get weight => $composableBuilder(
    column: $table.weight,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get costs => $composableBuilder(
    column: $table.costs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get fromLending => $composableBuilder(
    column: $table.fromLending,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SubmitDetailTableOrderingComposer
    extends Composer<_$AppDatabase, $SubmitDetailTable> {
  $$SubmitDetailTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get invoiceDetailUuid => $composableBuilder(
    column: $table.invoiceDetailUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get submitUuid => $composableBuilder(
    column: $table.submitUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get wareUuid => $composableBuilder(
    column: $table.wareUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get colorUuid => $composableBuilder(
    column: $table.colorUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get supplierUuid => $composableBuilder(
    column: $table.supplierUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get wareHouseUuid => $composableBuilder(
    column: $table.wareHouseUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wareHouseType => $composableBuilder(
    column: $table.wareHouseType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get qty => $composableBuilder(
    column: $table.qty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get warehouseCostFinal => $composableBuilder(
    column: $table.warehouseCostFinal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get wareNameSnapshot => $composableBuilder(
    column: $table.wareNameSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get wareUnitSnapshot => $composableBuilder(
    column: $table.wareUnitSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get wareUnitWeightSnapshot => $composableBuilder(
    column: $table.wareUnitWeightSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wareNumberPerPackSnapshot => $composableBuilder(
    column: $table.wareNumberPerPackSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get wareNumberPerMeterSnapshot => $composableBuilder(
    column: $table.wareNumberPerMeterSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get wareLengthSnapshot => $composableBuilder(
    column: $table.wareLengthSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get wareWidthSnapshot => $composableBuilder(
    column: $table.wareWidthSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get wareThicknessSnapshot => $composableBuilder(
    column: $table.wareThicknessSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weight => $composableBuilder(
    column: $table.weight,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get costs => $composableBuilder(
    column: $table.costs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get fromLending => $composableBuilder(
    column: $table.fromLending,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SubmitDetailTableAnnotationComposer
    extends Composer<_$AppDatabase, $SubmitDetailTable> {
  $$SubmitDetailTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<String> get invoiceDetailUuid => $composableBuilder(
    column: $table.invoiceDetailUuid,
    builder: (column) => column,
  );

  GeneratedColumn<String> get submitUuid => $composableBuilder(
    column: $table.submitUuid,
    builder: (column) => column,
  );

  GeneratedColumn<String> get wareUuid =>
      $composableBuilder(column: $table.wareUuid, builder: (column) => column);

  GeneratedColumn<String> get colorUuid =>
      $composableBuilder(column: $table.colorUuid, builder: (column) => column);

  GeneratedColumn<String> get supplierUuid => $composableBuilder(
    column: $table.supplierUuid,
    builder: (column) => column,
  );

  GeneratedColumn<String> get wareHouseUuid => $composableBuilder(
    column: $table.wareHouseUuid,
    builder: (column) => column,
  );

  GeneratedColumn<int> get wareHouseType => $composableBuilder(
    column: $table.wareHouseType,
    builder: (column) => column,
  );

  GeneratedColumn<double> get qty =>
      $composableBuilder(column: $table.qty, builder: (column) => column);

  GeneratedColumn<int> get price =>
      $composableBuilder(column: $table.price, builder: (column) => column);

  GeneratedColumn<bool> get warehouseCostFinal => $composableBuilder(
    column: $table.warehouseCostFinal,
    builder: (column) => column,
  );

  GeneratedColumn<String> get wareNameSnapshot => $composableBuilder(
    column: $table.wareNameSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<String> get wareUnitSnapshot => $composableBuilder(
    column: $table.wareUnitSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<double> get wareUnitWeightSnapshot => $composableBuilder(
    column: $table.wareUnitWeightSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<int> get wareNumberPerPackSnapshot => $composableBuilder(
    column: $table.wareNumberPerPackSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<double> get wareNumberPerMeterSnapshot => $composableBuilder(
    column: $table.wareNumberPerMeterSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<double> get wareLengthSnapshot => $composableBuilder(
    column: $table.wareLengthSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<double> get wareWidthSnapshot => $composableBuilder(
    column: $table.wareWidthSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<double> get wareThicknessSnapshot => $composableBuilder(
    column: $table.wareThicknessSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<double> get weight =>
      $composableBuilder(column: $table.weight, builder: (column) => column);

  GeneratedColumn<int> get costs =>
      $composableBuilder(column: $table.costs, builder: (column) => column);

  GeneratedColumn<bool> get fromLending => $composableBuilder(
    column: $table.fromLending,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );
}

class $$SubmitDetailTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SubmitDetailTable,
          SubmitDetailData,
          $$SubmitDetailTableFilterComposer,
          $$SubmitDetailTableOrderingComposer,
          $$SubmitDetailTableAnnotationComposer,
          $$SubmitDetailTableCreateCompanionBuilder,
          $$SubmitDetailTableUpdateCompanionBuilder,
          (
            SubmitDetailData,
            BaseReferences<_$AppDatabase, $SubmitDetailTable, SubmitDetailData>,
          ),
          SubmitDetailData,
          PrefetchHooks Function()
        > {
  $$SubmitDetailTableTableManager(_$AppDatabase db, $SubmitDetailTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SubmitDetailTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SubmitDetailTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SubmitDetailTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<String?> invoiceDetailUuid = const Value.absent(),
                Value<String?> submitUuid = const Value.absent(),
                Value<String> wareUuid = const Value.absent(),
                Value<String?> colorUuid = const Value.absent(),
                Value<String?> supplierUuid = const Value.absent(),
                Value<String?> wareHouseUuid = const Value.absent(),
                Value<int> wareHouseType = const Value.absent(),
                Value<double> qty = const Value.absent(),
                Value<int> price = const Value.absent(),
                Value<bool?> warehouseCostFinal = const Value.absent(),
                Value<String?> wareNameSnapshot = const Value.absent(),
                Value<String?> wareUnitSnapshot = const Value.absent(),
                Value<double?> wareUnitWeightSnapshot = const Value.absent(),
                Value<int?> wareNumberPerPackSnapshot = const Value.absent(),
                Value<double?> wareNumberPerMeterSnapshot =
                    const Value.absent(),
                Value<double?> wareLengthSnapshot = const Value.absent(),
                Value<double?> wareWidthSnapshot = const Value.absent(),
                Value<double?> wareThicknessSnapshot = const Value.absent(),
                Value<double> weight = const Value.absent(),
                Value<int> costs = const Value.absent(),
                Value<bool> fromLending = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SubmitDetailCompanion(
                uuid: uuid,
                invoiceDetailUuid: invoiceDetailUuid,
                submitUuid: submitUuid,
                wareUuid: wareUuid,
                colorUuid: colorUuid,
                supplierUuid: supplierUuid,
                wareHouseUuid: wareHouseUuid,
                wareHouseType: wareHouseType,
                qty: qty,
                price: price,
                warehouseCostFinal: warehouseCostFinal,
                wareNameSnapshot: wareNameSnapshot,
                wareUnitSnapshot: wareUnitSnapshot,
                wareUnitWeightSnapshot: wareUnitWeightSnapshot,
                wareNumberPerPackSnapshot: wareNumberPerPackSnapshot,
                wareNumberPerMeterSnapshot: wareNumberPerMeterSnapshot,
                wareLengthSnapshot: wareLengthSnapshot,
                wareWidthSnapshot: wareWidthSnapshot,
                wareThicknessSnapshot: wareThicknessSnapshot,
                weight: weight,
                costs: costs,
                fromLending: fromLending,
                createdAt: createdAt,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String uuid,
                Value<String?> invoiceDetailUuid = const Value.absent(),
                Value<String?> submitUuid = const Value.absent(),
                required String wareUuid,
                Value<String?> colorUuid = const Value.absent(),
                Value<String?> supplierUuid = const Value.absent(),
                Value<String?> wareHouseUuid = const Value.absent(),
                required int wareHouseType,
                required double qty,
                required int price,
                Value<bool?> warehouseCostFinal = const Value.absent(),
                Value<String?> wareNameSnapshot = const Value.absent(),
                Value<String?> wareUnitSnapshot = const Value.absent(),
                Value<double?> wareUnitWeightSnapshot = const Value.absent(),
                Value<int?> wareNumberPerPackSnapshot = const Value.absent(),
                Value<double?> wareNumberPerMeterSnapshot =
                    const Value.absent(),
                Value<double?> wareLengthSnapshot = const Value.absent(),
                Value<double?> wareWidthSnapshot = const Value.absent(),
                Value<double?> wareThicknessSnapshot = const Value.absent(),
                Value<double> weight = const Value.absent(),
                required int costs,
                Value<bool> fromLending = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SubmitDetailCompanion.insert(
                uuid: uuid,
                invoiceDetailUuid: invoiceDetailUuid,
                submitUuid: submitUuid,
                wareUuid: wareUuid,
                colorUuid: colorUuid,
                supplierUuid: supplierUuid,
                wareHouseUuid: wareHouseUuid,
                wareHouseType: wareHouseType,
                qty: qty,
                price: price,
                warehouseCostFinal: warehouseCostFinal,
                wareNameSnapshot: wareNameSnapshot,
                wareUnitSnapshot: wareUnitSnapshot,
                wareUnitWeightSnapshot: wareUnitWeightSnapshot,
                wareNumberPerPackSnapshot: wareNumberPerPackSnapshot,
                wareNumberPerMeterSnapshot: wareNumberPerMeterSnapshot,
                wareLengthSnapshot: wareLengthSnapshot,
                wareWidthSnapshot: wareWidthSnapshot,
                wareThicknessSnapshot: wareThicknessSnapshot,
                weight: weight,
                costs: costs,
                fromLending: fromLending,
                createdAt: createdAt,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SubmitDetailTable, SubmitDetailData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SubmitDetailTable,
                    SubmitDetailData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SubmitDetailTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SubmitDetailTable,
      SubmitDetailData,
      $$SubmitDetailTableFilterComposer,
      $$SubmitDetailTableOrderingComposer,
      $$SubmitDetailTableAnnotationComposer,
      $$SubmitDetailTableCreateCompanionBuilder,
      $$SubmitDetailTableUpdateCompanionBuilder,
      (
        SubmitDetailData,
        BaseReferences<_$AppDatabase, $SubmitDetailTable, SubmitDetailData>,
      ),
      SubmitDetailData,
      PrefetchHooks Function()
    >;
typedef $$SubmitTableCreateCompanionBuilder = SubmitCompanion Function({
  required String uuid,
  required DateTime date,
  Value<String?> driverUuid,
  Value<String?> driverPhone,
  Value<String?> invoiceUuid,
  Value<String?> addressUuid,
  Value<double> weight,
  Value<String?> desc,
  Value<bool> isByCustomer,
  Value<bool> isTemp,
  Value<int> fare,
  Value<DateTime?> createdAt,
  Value<DateTime?> updatedAt,
  Value<String> syncStatus,
  Value<int> rowid,
});
typedef $$SubmitTableUpdateCompanionBuilder = SubmitCompanion Function({
  Value<String> uuid,
  Value<DateTime> date,
  Value<String?> driverUuid,
  Value<String?> driverPhone,
  Value<String?> invoiceUuid,
  Value<String?> addressUuid,
  Value<double> weight,
  Value<String?> desc,
  Value<bool> isByCustomer,
  Value<bool> isTemp,
  Value<int> fare,
  Value<DateTime?> createdAt,
  Value<DateTime?> updatedAt,
  Value<String> syncStatus,
  Value<int> rowid,
});

class $$SubmitTableFilterComposer
    extends Composer<_$AppDatabase, $SubmitTable> {
  $$SubmitTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get driverUuid => $composableBuilder(
    column: $table.driverUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get driverPhone => $composableBuilder(
    column: $table.driverPhone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get invoiceUuid => $composableBuilder(
    column: $table.invoiceUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get addressUuid => $composableBuilder(
    column: $table.addressUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get weight => $composableBuilder(
    column: $table.weight,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get desc => $composableBuilder(
    column: $table.desc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isByCustomer => $composableBuilder(
    column: $table.isByCustomer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isTemp => $composableBuilder(
    column: $table.isTemp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fare => $composableBuilder(
    column: $table.fare,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SubmitTableOrderingComposer
    extends Composer<_$AppDatabase, $SubmitTable> {
  $$SubmitTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get driverUuid => $composableBuilder(
    column: $table.driverUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get driverPhone => $composableBuilder(
    column: $table.driverPhone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get invoiceUuid => $composableBuilder(
    column: $table.invoiceUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get addressUuid => $composableBuilder(
    column: $table.addressUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weight => $composableBuilder(
    column: $table.weight,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get desc => $composableBuilder(
    column: $table.desc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isByCustomer => $composableBuilder(
    column: $table.isByCustomer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isTemp => $composableBuilder(
    column: $table.isTemp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fare => $composableBuilder(
    column: $table.fare,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SubmitTableAnnotationComposer
    extends Composer<_$AppDatabase, $SubmitTable> {
  $$SubmitTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get driverUuid => $composableBuilder(
    column: $table.driverUuid,
    builder: (column) => column,
  );

  GeneratedColumn<String> get driverPhone => $composableBuilder(
    column: $table.driverPhone,
    builder: (column) => column,
  );

  GeneratedColumn<String> get invoiceUuid => $composableBuilder(
    column: $table.invoiceUuid,
    builder: (column) => column,
  );

  GeneratedColumn<String> get addressUuid => $composableBuilder(
    column: $table.addressUuid,
    builder: (column) => column,
  );

  GeneratedColumn<double> get weight =>
      $composableBuilder(column: $table.weight, builder: (column) => column);

  GeneratedColumn<String> get desc =>
      $composableBuilder(column: $table.desc, builder: (column) => column);

  GeneratedColumn<bool> get isByCustomer => $composableBuilder(
    column: $table.isByCustomer,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isTemp =>
      $composableBuilder(column: $table.isTemp, builder: (column) => column);

  GeneratedColumn<int> get fare =>
      $composableBuilder(column: $table.fare, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );
}

class $$SubmitTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SubmitTable,
          SubmitData,
          $$SubmitTableFilterComposer,
          $$SubmitTableOrderingComposer,
          $$SubmitTableAnnotationComposer,
          $$SubmitTableCreateCompanionBuilder,
          $$SubmitTableUpdateCompanionBuilder,
          (SubmitData, BaseReferences<_$AppDatabase, $SubmitTable, SubmitData>),
          SubmitData,
          PrefetchHooks Function()
        > {
  $$SubmitTableTableManager(_$AppDatabase db, $SubmitTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SubmitTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SubmitTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SubmitTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<String?> driverUuid = const Value.absent(),
                Value<String?> driverPhone = const Value.absent(),
                Value<String?> invoiceUuid = const Value.absent(),
                Value<String?> addressUuid = const Value.absent(),
                Value<double> weight = const Value.absent(),
                Value<String?> desc = const Value.absent(),
                Value<bool> isByCustomer = const Value.absent(),
                Value<bool> isTemp = const Value.absent(),
                Value<int> fare = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SubmitCompanion(
                uuid: uuid,
                date: date,
                driverUuid: driverUuid,
                driverPhone: driverPhone,
                invoiceUuid: invoiceUuid,
                addressUuid: addressUuid,
                weight: weight,
                desc: desc,
                isByCustomer: isByCustomer,
                isTemp: isTemp,
                fare: fare,
                createdAt: createdAt,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String uuid,
                required DateTime date,
                Value<String?> driverUuid = const Value.absent(),
                Value<String?> driverPhone = const Value.absent(),
                Value<String?> invoiceUuid = const Value.absent(),
                Value<String?> addressUuid = const Value.absent(),
                Value<double> weight = const Value.absent(),
                Value<String?> desc = const Value.absent(),
                Value<bool> isByCustomer = const Value.absent(),
                Value<bool> isTemp = const Value.absent(),
                Value<int> fare = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SubmitCompanion.insert(
                uuid: uuid,
                date: date,
                driverUuid: driverUuid,
                driverPhone: driverPhone,
                invoiceUuid: invoiceUuid,
                addressUuid: addressUuid,
                weight: weight,
                desc: desc,
                isByCustomer: isByCustomer,
                isTemp: isTemp,
                fare: fare,
                createdAt: createdAt,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SubmitTable, SubmitData>(table),
                  BaseReferences<_$AppDatabase, $SubmitTable, SubmitData>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SubmitTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SubmitTable,
      SubmitData,
      $$SubmitTableFilterComposer,
      $$SubmitTableOrderingComposer,
      $$SubmitTableAnnotationComposer,
      $$SubmitTableCreateCompanionBuilder,
      $$SubmitTableUpdateCompanionBuilder,
      (SubmitData, BaseReferences<_$AppDatabase, $SubmitTable, SubmitData>),
      SubmitData,
      PrefetchHooks Function()
    >;
typedef $$AppLogTableCreateCompanionBuilder = AppLogCompanion Function({
  required String uuid,
  required String table,
  required String kind,
  required String log,
  required DateTime logAt,
  Value<int> rowid,
});
typedef $$AppLogTableUpdateCompanionBuilder = AppLogCompanion Function({
  Value<String> uuid,
  Value<String> table,
  Value<String> kind,
  Value<String> log,
  Value<DateTime> logAt,
  Value<int> rowid,
});

class $$AppLogTableFilterComposer
    extends Composer<_$AppDatabase, $AppLogTable> {
  $$AppLogTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get table => $composableBuilder(
    column: $table.table,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get log => $composableBuilder(
    column: $table.log,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get logAt => $composableBuilder(
    column: $table.logAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppLogTableOrderingComposer
    extends Composer<_$AppDatabase, $AppLogTable> {
  $$AppLogTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get table => $composableBuilder(
    column: $table.table,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get log => $composableBuilder(
    column: $table.log,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get logAt => $composableBuilder(
    column: $table.logAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppLogTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppLogTable> {
  $$AppLogTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<String> get table =>
      $composableBuilder(column: $table.table, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get log =>
      $composableBuilder(column: $table.log, builder: (column) => column);

  GeneratedColumn<DateTime> get logAt =>
      $composableBuilder(column: $table.logAt, builder: (column) => column);
}

class $$AppLogTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppLogTable,
          AppLogData,
          $$AppLogTableFilterComposer,
          $$AppLogTableOrderingComposer,
          $$AppLogTableAnnotationComposer,
          $$AppLogTableCreateCompanionBuilder,
          $$AppLogTableUpdateCompanionBuilder,
          (AppLogData, BaseReferences<_$AppDatabase, $AppLogTable, AppLogData>),
          AppLogData,
          PrefetchHooks Function()
        > {
  $$AppLogTableTableManager(_$AppDatabase db, $AppLogTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppLogTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppLogTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppLogTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<String> table = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> log = const Value.absent(),
                Value<DateTime> logAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppLogCompanion(
                uuid: uuid,
                table: table,
                kind: kind,
                log: log,
                logAt: logAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String uuid,
                required String table,
                required String kind,
                required String log,
                required DateTime logAt,
                Value<int> rowid = const Value.absent(),
              }) => AppLogCompanion.insert(
                uuid: uuid,
                table: table,
                kind: kind,
                log: log,
                logAt: logAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppLogTable, AppLogData>(table),
                  BaseReferences<_$AppDatabase, $AppLogTable, AppLogData>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppLogTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppLogTable,
      AppLogData,
      $$AppLogTableFilterComposer,
      $$AppLogTableOrderingComposer,
      $$AppLogTableAnnotationComposer,
      $$AppLogTableCreateCompanionBuilder,
      $$AppLogTableUpdateCompanionBuilder,
      (AppLogData, BaseReferences<_$AppDatabase, $AppLogTable, AppLogData>),
      AppLogData,
      PrefetchHooks Function()
    >;
typedef $$FetchTableCreateCompanionBuilder = FetchCompanion Function({
  required String uuid,
  required String table,
  required int count,
  required DateTime fetchedAt,
  Value<int> rowid,
});
typedef $$FetchTableUpdateCompanionBuilder = FetchCompanion Function({
  Value<String> uuid,
  Value<String> table,
  Value<int> count,
  Value<DateTime> fetchedAt,
  Value<int> rowid,
});

class $$FetchTableFilterComposer extends Composer<_$AppDatabase, $FetchTable> {
  $$FetchTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get table => $composableBuilder(
    column: $table.table,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get count => $composableBuilder(
    column: $table.count,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FetchTableOrderingComposer
    extends Composer<_$AppDatabase, $FetchTable> {
  $$FetchTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get table => $composableBuilder(
    column: $table.table,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get count => $composableBuilder(
    column: $table.count,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fetchedAt => $composableBuilder(
    column: $table.fetchedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FetchTableAnnotationComposer
    extends Composer<_$AppDatabase, $FetchTable> {
  $$FetchTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<String> get table =>
      $composableBuilder(column: $table.table, builder: (column) => column);

  GeneratedColumn<int> get count =>
      $composableBuilder(column: $table.count, builder: (column) => column);

  GeneratedColumn<DateTime> get fetchedAt =>
      $composableBuilder(column: $table.fetchedAt, builder: (column) => column);
}

class $$FetchTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FetchTable,
          FetchData,
          $$FetchTableFilterComposer,
          $$FetchTableOrderingComposer,
          $$FetchTableAnnotationComposer,
          $$FetchTableCreateCompanionBuilder,
          $$FetchTableUpdateCompanionBuilder,
          (FetchData, BaseReferences<_$AppDatabase, $FetchTable, FetchData>),
          FetchData,
          PrefetchHooks Function()
        > {
  $$FetchTableTableManager(_$AppDatabase db, $FetchTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FetchTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FetchTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FetchTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<String> table = const Value.absent(),
                Value<int> count = const Value.absent(),
                Value<DateTime> fetchedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FetchCompanion(
                uuid: uuid,
                table: table,
                count: count,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String uuid,
                required String table,
                required int count,
                required DateTime fetchedAt,
                Value<int> rowid = const Value.absent(),
              }) => FetchCompanion.insert(
                uuid: uuid,
                table: table,
                count: count,
                fetchedAt: fetchedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FetchTable, FetchData>(table),
                  BaseReferences<_$AppDatabase, $FetchTable, FetchData>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FetchTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FetchTable,
      FetchData,
      $$FetchTableFilterComposer,
      $$FetchTableOrderingComposer,
      $$FetchTableAnnotationComposer,
      $$FetchTableCreateCompanionBuilder,
      $$FetchTableUpdateCompanionBuilder,
      (FetchData, BaseReferences<_$AppDatabase, $FetchTable, FetchData>),
      FetchData,
      PrefetchHooks Function()
    >;
typedef $$PersonTableCreateCompanionBuilder = PersonCompanion Function({
  required int id,
  required String uuid,
  required String name,
  Value<String?> marketerUuid,
  Value<String?> marketerDocumentMode,
  Value<String?> marketerSmsCopyPhone,
  Value<String?> introducedBy,
  Value<String?> phone,
  Value<String?> phone1,
  Value<String?> phone2,
  Value<String?> phone3,
  Value<bool> isSelected,
  Value<bool> isActive,
  Value<String?> desc,
  Value<String?> address,
  required int organization,
  required int kind,
  Value<String?> car,
  Value<String?> plate,
  Value<DateTime?> createdAt,
  Value<DateTime?> updatedAt,
  Value<int?> createdBy,
  Value<int?> updatedBy,
  Value<int> monthlySalary,
  Value<int> dailySalary,
  Value<int> hourlySalary,
  Value<bool> smsAllow,
  Value<String> syncStatus,
  Value<int> rowid,
});
typedef $$PersonTableUpdateCompanionBuilder = PersonCompanion Function({
  Value<int> id,
  Value<String> uuid,
  Value<String> name,
  Value<String?> marketerUuid,
  Value<String?> marketerDocumentMode,
  Value<String?> marketerSmsCopyPhone,
  Value<String?> introducedBy,
  Value<String?> phone,
  Value<String?> phone1,
  Value<String?> phone2,
  Value<String?> phone3,
  Value<bool> isSelected,
  Value<bool> isActive,
  Value<String?> desc,
  Value<String?> address,
  Value<int> organization,
  Value<int> kind,
  Value<String?> car,
  Value<String?> plate,
  Value<DateTime?> createdAt,
  Value<DateTime?> updatedAt,
  Value<int?> createdBy,
  Value<int?> updatedBy,
  Value<int> monthlySalary,
  Value<int> dailySalary,
  Value<int> hourlySalary,
  Value<bool> smsAllow,
  Value<String> syncStatus,
  Value<int> rowid,
});

final class $$PersonTableReferences
    extends BaseReferences<_$AppDatabase, $PersonTable, PersonData> {
  $$PersonTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$AddressTable, List<AddressData>>
  _addressRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.address,
    aliasName: 'person__uuid__address__person_uuid',
  );

  $$AddressTableProcessedTableManager get addressRefs {
    final manager = $$AddressTableTableManager(
      $_db,
      $_db.address,
    ).filter((f) => f.personUuid.uuid.sqlEquals($_itemColumn<String>('uuid')!));

    final cache = $_typedResult.readTableOrNull(_addressRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PhoneTable, List<PhoneData>> _phoneRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.phone,
    aliasName: 'person__uuid__phone__person_uuid',
  );

  $$PhoneTableProcessedTableManager get phoneRefs {
    final manager = $$PhoneTableTableManager(
      $_db,
      $_db.phone,
    ).filter((f) => f.personUuid.uuid.sqlEquals($_itemColumn<String>('uuid')!));

    final cache = $_typedResult.readTableOrNull(_phoneRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PersonTableFilterComposer
    extends Composer<_$AppDatabase, $PersonTable> {
  $$PersonTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get marketerUuid => $composableBuilder(
    column: $table.marketerUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get marketerDocumentMode => $composableBuilder(
    column: $table.marketerDocumentMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get marketerSmsCopyPhone => $composableBuilder(
    column: $table.marketerSmsCopyPhone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get introducedBy => $composableBuilder(
    column: $table.introducedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone1 => $composableBuilder(
    column: $table.phone1,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone2 => $composableBuilder(
    column: $table.phone2,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone3 => $composableBuilder(
    column: $table.phone3,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isSelected => $composableBuilder(
    column: $table.isSelected,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get desc => $composableBuilder(
    column: $table.desc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get organization => $composableBuilder(
    column: $table.organization,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get car => $composableBuilder(
    column: $table.car,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get plate => $composableBuilder(
    column: $table.plate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get monthlySalary => $composableBuilder(
    column: $table.monthlySalary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dailySalary => $composableBuilder(
    column: $table.dailySalary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hourlySalary => $composableBuilder(
    column: $table.hourlySalary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get smsAllow => $composableBuilder(
    column: $table.smsAllow,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> addressRefs(
    Expression<bool> Function($$AddressTableFilterComposer f) f,
  ) {
    final $$AddressTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.uuid,
      referencedTable: $db.address,
      getReferencedColumn: (t) => t.personUuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AddressTableFilterComposer(
            $db: $db,
            $table: $db.address,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> phoneRefs(
    Expression<bool> Function($$PhoneTableFilterComposer f) f,
  ) {
    final $$PhoneTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.uuid,
      referencedTable: $db.phone,
      getReferencedColumn: (t) => t.personUuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PhoneTableFilterComposer(
            $db: $db,
            $table: $db.phone,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PersonTableOrderingComposer
    extends Composer<_$AppDatabase, $PersonTable> {
  $$PersonTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get marketerUuid => $composableBuilder(
    column: $table.marketerUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get marketerDocumentMode => $composableBuilder(
    column: $table.marketerDocumentMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get marketerSmsCopyPhone => $composableBuilder(
    column: $table.marketerSmsCopyPhone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get introducedBy => $composableBuilder(
    column: $table.introducedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone1 => $composableBuilder(
    column: $table.phone1,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone2 => $composableBuilder(
    column: $table.phone2,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone3 => $composableBuilder(
    column: $table.phone3,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isSelected => $composableBuilder(
    column: $table.isSelected,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get desc => $composableBuilder(
    column: $table.desc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get organization => $composableBuilder(
    column: $table.organization,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get car => $composableBuilder(
    column: $table.car,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get plate => $composableBuilder(
    column: $table.plate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get monthlySalary => $composableBuilder(
    column: $table.monthlySalary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dailySalary => $composableBuilder(
    column: $table.dailySalary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hourlySalary => $composableBuilder(
    column: $table.hourlySalary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get smsAllow => $composableBuilder(
    column: $table.smsAllow,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PersonTableAnnotationComposer
    extends Composer<_$AppDatabase, $PersonTable> {
  $$PersonTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get marketerUuid => $composableBuilder(
    column: $table.marketerUuid,
    builder: (column) => column,
  );

  GeneratedColumn<String> get marketerDocumentMode => $composableBuilder(
    column: $table.marketerDocumentMode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get marketerSmsCopyPhone => $composableBuilder(
    column: $table.marketerSmsCopyPhone,
    builder: (column) => column,
  );

  GeneratedColumn<String> get introducedBy => $composableBuilder(
    column: $table.introducedBy,
    builder: (column) => column,
  );

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get phone1 =>
      $composableBuilder(column: $table.phone1, builder: (column) => column);

  GeneratedColumn<String> get phone2 =>
      $composableBuilder(column: $table.phone2, builder: (column) => column);

  GeneratedColumn<String> get phone3 =>
      $composableBuilder(column: $table.phone3, builder: (column) => column);

  GeneratedColumn<bool> get isSelected => $composableBuilder(
    column: $table.isSelected,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<String> get desc =>
      $composableBuilder(column: $table.desc, builder: (column) => column);

  GeneratedColumn<String> get address =>
      $composableBuilder(column: $table.address, builder: (column) => column);

  GeneratedColumn<int> get organization => $composableBuilder(
    column: $table.organization,
    builder: (column) => column,
  );

  GeneratedColumn<int> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get car =>
      $composableBuilder(column: $table.car, builder: (column) => column);

  GeneratedColumn<String> get plate =>
      $composableBuilder(column: $table.plate, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<int> get createdBy =>
      $composableBuilder(column: $table.createdBy, builder: (column) => column);

  GeneratedColumn<int> get updatedBy =>
      $composableBuilder(column: $table.updatedBy, builder: (column) => column);

  GeneratedColumn<int> get monthlySalary => $composableBuilder(
    column: $table.monthlySalary,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dailySalary => $composableBuilder(
    column: $table.dailySalary,
    builder: (column) => column,
  );

  GeneratedColumn<int> get hourlySalary => $composableBuilder(
    column: $table.hourlySalary,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get smsAllow =>
      $composableBuilder(column: $table.smsAllow, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );

  Expression<T> addressRefs<T extends Object>(
    Expression<T> Function($$AddressTableAnnotationComposer a) f,
  ) {
    final $$AddressTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.uuid,
      referencedTable: $db.address,
      getReferencedColumn: (t) => t.personUuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AddressTableAnnotationComposer(
            $db: $db,
            $table: $db.address,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> phoneRefs<T extends Object>(
    Expression<T> Function($$PhoneTableAnnotationComposer a) f,
  ) {
    final $$PhoneTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.uuid,
      referencedTable: $db.phone,
      getReferencedColumn: (t) => t.personUuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PhoneTableAnnotationComposer(
            $db: $db,
            $table: $db.phone,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PersonTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PersonTable,
          PersonData,
          $$PersonTableFilterComposer,
          $$PersonTableOrderingComposer,
          $$PersonTableAnnotationComposer,
          $$PersonTableCreateCompanionBuilder,
          $$PersonTableUpdateCompanionBuilder,
          (PersonData, $$PersonTableReferences),
          PersonData,
          PrefetchHooks Function({bool addressRefs, bool phoneRefs})
        > {
  $$PersonTableTableManager(_$AppDatabase db, $PersonTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PersonTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PersonTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PersonTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> uuid = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> marketerUuid = const Value.absent(),
                Value<String?> marketerDocumentMode = const Value.absent(),
                Value<String?> marketerSmsCopyPhone = const Value.absent(),
                Value<String?> introducedBy = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<String?> phone1 = const Value.absent(),
                Value<String?> phone2 = const Value.absent(),
                Value<String?> phone3 = const Value.absent(),
                Value<bool> isSelected = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<String?> desc = const Value.absent(),
                Value<String?> address = const Value.absent(),
                Value<int> organization = const Value.absent(),
                Value<int> kind = const Value.absent(),
                Value<String?> car = const Value.absent(),
                Value<String?> plate = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<int?> createdBy = const Value.absent(),
                Value<int?> updatedBy = const Value.absent(),
                Value<int> monthlySalary = const Value.absent(),
                Value<int> dailySalary = const Value.absent(),
                Value<int> hourlySalary = const Value.absent(),
                Value<bool> smsAllow = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PersonCompanion(
                id: id,
                uuid: uuid,
                name: name,
                marketerUuid: marketerUuid,
                marketerDocumentMode: marketerDocumentMode,
                marketerSmsCopyPhone: marketerSmsCopyPhone,
                introducedBy: introducedBy,
                phone: phone,
                phone1: phone1,
                phone2: phone2,
                phone3: phone3,
                isSelected: isSelected,
                isActive: isActive,
                desc: desc,
                address: address,
                organization: organization,
                kind: kind,
                car: car,
                plate: plate,
                createdAt: createdAt,
                updatedAt: updatedAt,
                createdBy: createdBy,
                updatedBy: updatedBy,
                monthlySalary: monthlySalary,
                dailySalary: dailySalary,
                hourlySalary: hourlySalary,
                smsAllow: smsAllow,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int id,
                required String uuid,
                required String name,
                Value<String?> marketerUuid = const Value.absent(),
                Value<String?> marketerDocumentMode = const Value.absent(),
                Value<String?> marketerSmsCopyPhone = const Value.absent(),
                Value<String?> introducedBy = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<String?> phone1 = const Value.absent(),
                Value<String?> phone2 = const Value.absent(),
                Value<String?> phone3 = const Value.absent(),
                Value<bool> isSelected = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<String?> desc = const Value.absent(),
                Value<String?> address = const Value.absent(),
                required int organization,
                required int kind,
                Value<String?> car = const Value.absent(),
                Value<String?> plate = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<int?> createdBy = const Value.absent(),
                Value<int?> updatedBy = const Value.absent(),
                Value<int> monthlySalary = const Value.absent(),
                Value<int> dailySalary = const Value.absent(),
                Value<int> hourlySalary = const Value.absent(),
                Value<bool> smsAllow = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PersonCompanion.insert(
                id: id,
                uuid: uuid,
                name: name,
                marketerUuid: marketerUuid,
                marketerDocumentMode: marketerDocumentMode,
                marketerSmsCopyPhone: marketerSmsCopyPhone,
                introducedBy: introducedBy,
                phone: phone,
                phone1: phone1,
                phone2: phone2,
                phone3: phone3,
                isSelected: isSelected,
                isActive: isActive,
                desc: desc,
                address: address,
                organization: organization,
                kind: kind,
                car: car,
                plate: plate,
                createdAt: createdAt,
                updatedAt: updatedAt,
                createdBy: createdBy,
                updatedBy: updatedBy,
                monthlySalary: monthlySalary,
                dailySalary: dailySalary,
                hourlySalary: hourlySalary,
                smsAllow: smsAllow,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PersonTable, PersonData>(table),
                  $$PersonTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({addressRefs = false, phoneRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (addressRefs) db.address,
                if (phoneRefs) db.phone,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (addressRefs)
                    await $_getPrefetchedData<
                      PersonData,
                      $PersonTable,
                      AddressData
                    >(
                      currentTable: table,
                      referencedTable: $$PersonTableReferences
                          ._addressRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$PersonTableReferences(db, table, p0).addressRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where(
                            (e) => e.personUuid == item.uuid,
                          ),
                      typedResults: items,
                    ),
                  if (phoneRefs)
                    await $_getPrefetchedData<
                      PersonData,
                      $PersonTable,
                      PhoneData
                    >(
                      currentTable: table,
                      referencedTable: $$PersonTableReferences._phoneRefsTable(
                        db,
                      ),
                      managerFromTypedResult: (p0) =>
                          $$PersonTableReferences(db, table, p0).phoneRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where(
                            (e) => e.personUuid == item.uuid,
                          ),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$PersonTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PersonTable,
      PersonData,
      $$PersonTableFilterComposer,
      $$PersonTableOrderingComposer,
      $$PersonTableAnnotationComposer,
      $$PersonTableCreateCompanionBuilder,
      $$PersonTableUpdateCompanionBuilder,
      (PersonData, $$PersonTableReferences),
      PersonData,
      PrefetchHooks Function({bool addressRefs, bool phoneRefs})
    >;
typedef $$AddressTableCreateCompanionBuilder = AddressCompanion Function({
  required String uuid,
  required String personUuid,
  Value<String?> tag,
  Value<String?> address,
  Value<DateTime?> createdAt,
  Value<DateTime?> updatedAt,
  Value<String> syncStatus,
  Value<int> rowid,
});
typedef $$AddressTableUpdateCompanionBuilder = AddressCompanion Function({
  Value<String> uuid,
  Value<String> personUuid,
  Value<String?> tag,
  Value<String?> address,
  Value<DateTime?> createdAt,
  Value<DateTime?> updatedAt,
  Value<String> syncStatus,
  Value<int> rowid,
});

final class $$AddressTableReferences
    extends BaseReferences<_$AppDatabase, $AddressTable, AddressData> {
  $$AddressTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PersonTable _personUuidTable(_$AppDatabase db) =>
      db.person.createAlias('address__person_uuid__person__uuid');

  $$PersonTableProcessedTableManager get personUuid {
    final $_column = $_itemColumn<String>('person_uuid')!;

    final manager = $$PersonTableTableManager(
      $_db,
      $_db.person,
    ).filter((f) => f.uuid.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_personUuidTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AddressTableFilterComposer
    extends Composer<_$AppDatabase, $AddressTable> {
  $$AddressTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tag => $composableBuilder(
    column: $table.tag,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );

  $$PersonTableFilterComposer get personUuid {
    final $$PersonTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personUuid,
      referencedTable: $db.person,
      getReferencedColumn: (t) => t.uuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PersonTableFilterComposer(
            $db: $db,
            $table: $db.person,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AddressTableOrderingComposer
    extends Composer<_$AppDatabase, $AddressTable> {
  $$AddressTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tag => $composableBuilder(
    column: $table.tag,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );

  $$PersonTableOrderingComposer get personUuid {
    final $$PersonTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personUuid,
      referencedTable: $db.person,
      getReferencedColumn: (t) => t.uuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PersonTableOrderingComposer(
            $db: $db,
            $table: $db.person,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AddressTableAnnotationComposer
    extends Composer<_$AppDatabase, $AddressTable> {
  $$AddressTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<String> get tag =>
      $composableBuilder(column: $table.tag, builder: (column) => column);

  GeneratedColumn<String> get address =>
      $composableBuilder(column: $table.address, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );

  $$PersonTableAnnotationComposer get personUuid {
    final $$PersonTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personUuid,
      referencedTable: $db.person,
      getReferencedColumn: (t) => t.uuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PersonTableAnnotationComposer(
            $db: $db,
            $table: $db.person,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AddressTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AddressTable,
          AddressData,
          $$AddressTableFilterComposer,
          $$AddressTableOrderingComposer,
          $$AddressTableAnnotationComposer,
          $$AddressTableCreateCompanionBuilder,
          $$AddressTableUpdateCompanionBuilder,
          (AddressData, $$AddressTableReferences),
          AddressData,
          PrefetchHooks Function({bool personUuid})
        > {
  $$AddressTableTableManager(_$AppDatabase db, $AddressTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AddressTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AddressTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AddressTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<String> personUuid = const Value.absent(),
                Value<String?> tag = const Value.absent(),
                Value<String?> address = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AddressCompanion(
                uuid: uuid,
                personUuid: personUuid,
                tag: tag,
                address: address,
                createdAt: createdAt,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String uuid,
                required String personUuid,
                Value<String?> tag = const Value.absent(),
                Value<String?> address = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AddressCompanion.insert(
                uuid: uuid,
                personUuid: personUuid,
                tag: tag,
                address: address,
                createdAt: createdAt,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AddressTable, AddressData>(table),
                  $$AddressTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({personUuid = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (personUuid) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.personUuid,
                        referencedTable: $$AddressTableReferences
                            ._personUuidTable(db),
                        referencedColumn: $$AddressTableReferences
                            ._personUuidTable(db)
                            .uuid,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$AddressTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AddressTable,
      AddressData,
      $$AddressTableFilterComposer,
      $$AddressTableOrderingComposer,
      $$AddressTableAnnotationComposer,
      $$AddressTableCreateCompanionBuilder,
      $$AddressTableUpdateCompanionBuilder,
      (AddressData, $$AddressTableReferences),
      AddressData,
      PrefetchHooks Function({bool personUuid})
    >;
typedef $$PersonRoleTableCreateCompanionBuilder = PersonRoleCompanion Function({
  required String uuid,
  required String personUuid,
  Value<String?> role,
  Value<DateTime?> createdAt,
  Value<DateTime?> updatedAt,
  Value<String> syncStatus,
  Value<int> rowid,
});
typedef $$PersonRoleTableUpdateCompanionBuilder = PersonRoleCompanion Function({
  Value<String> uuid,
  Value<String> personUuid,
  Value<String?> role,
  Value<DateTime?> createdAt,
  Value<DateTime?> updatedAt,
  Value<String> syncStatus,
  Value<int> rowid,
});

class $$PersonRoleTableFilterComposer
    extends Composer<_$AppDatabase, $PersonRoleTable> {
  $$PersonRoleTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get personUuid => $composableBuilder(
    column: $table.personUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PersonRoleTableOrderingComposer
    extends Composer<_$AppDatabase, $PersonRoleTable> {
  $$PersonRoleTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get personUuid => $composableBuilder(
    column: $table.personUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PersonRoleTableAnnotationComposer
    extends Composer<_$AppDatabase, $PersonRoleTable> {
  $$PersonRoleTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<String> get personUuid => $composableBuilder(
    column: $table.personUuid,
    builder: (column) => column,
  );

  GeneratedColumn<String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );
}

class $$PersonRoleTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PersonRoleTable,
          PersonRoleData,
          $$PersonRoleTableFilterComposer,
          $$PersonRoleTableOrderingComposer,
          $$PersonRoleTableAnnotationComposer,
          $$PersonRoleTableCreateCompanionBuilder,
          $$PersonRoleTableUpdateCompanionBuilder,
          (
            PersonRoleData,
            BaseReferences<_$AppDatabase, $PersonRoleTable, PersonRoleData>,
          ),
          PersonRoleData,
          PrefetchHooks Function()
        > {
  $$PersonRoleTableTableManager(_$AppDatabase db, $PersonRoleTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PersonRoleTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PersonRoleTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PersonRoleTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<String> personUuid = const Value.absent(),
                Value<String?> role = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PersonRoleCompanion(
                uuid: uuid,
                personUuid: personUuid,
                role: role,
                createdAt: createdAt,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String uuid,
                required String personUuid,
                Value<String?> role = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PersonRoleCompanion.insert(
                uuid: uuid,
                personUuid: personUuid,
                role: role,
                createdAt: createdAt,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PersonRoleTable, PersonRoleData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PersonRoleTable,
                    PersonRoleData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PersonRoleTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PersonRoleTable,
      PersonRoleData,
      $$PersonRoleTableFilterComposer,
      $$PersonRoleTableOrderingComposer,
      $$PersonRoleTableAnnotationComposer,
      $$PersonRoleTableCreateCompanionBuilder,
      $$PersonRoleTableUpdateCompanionBuilder,
      (
        PersonRoleData,
        BaseReferences<_$AppDatabase, $PersonRoleTable, PersonRoleData>,
      ),
      PersonRoleData,
      PrefetchHooks Function()
    >;
typedef $$InvoiceTableCreateCompanionBuilder = InvoiceCompanion Function({
  required int id,
  required String uuid,
  required DateTime date,
  required String customerUuid,
  Value<String?> marketerUuid,
  Value<String?> addressUuid,
  Value<String?> orderBy,
  Value<String?> desc,
  Value<double> total,
  Value<double> discount,
  Value<double> remain,
  Value<double> totalWeight,
  Value<double> remainWeight,
  Value<bool> isArchive,
  Value<bool> isMark,
  Value<bool> isTemp,
  Value<bool> smsAllow,
  Value<bool> smsSent,
  Value<int?> createdBy,
  Value<int?> updatedBy,
  Value<DateTime?> createdAt,
  Value<DateTime?> updatedAt,
  Value<String> syncStatus,
  Value<int> rowid,
});
typedef $$InvoiceTableUpdateCompanionBuilder = InvoiceCompanion Function({
  Value<int> id,
  Value<String> uuid,
  Value<DateTime> date,
  Value<String> customerUuid,
  Value<String?> marketerUuid,
  Value<String?> addressUuid,
  Value<String?> orderBy,
  Value<String?> desc,
  Value<double> total,
  Value<double> discount,
  Value<double> remain,
  Value<double> totalWeight,
  Value<double> remainWeight,
  Value<bool> isArchive,
  Value<bool> isMark,
  Value<bool> isTemp,
  Value<bool> smsAllow,
  Value<bool> smsSent,
  Value<int?> createdBy,
  Value<int?> updatedBy,
  Value<DateTime?> createdAt,
  Value<DateTime?> updatedAt,
  Value<String> syncStatus,
  Value<int> rowid,
});

class $$InvoiceTableFilterComposer
    extends Composer<_$AppDatabase, $InvoiceTable> {
  $$InvoiceTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customerUuid => $composableBuilder(
    column: $table.customerUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get marketerUuid => $composableBuilder(
    column: $table.marketerUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get addressUuid => $composableBuilder(
    column: $table.addressUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get orderBy => $composableBuilder(
    column: $table.orderBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get desc => $composableBuilder(
    column: $table.desc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get total => $composableBuilder(
    column: $table.total,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get discount => $composableBuilder(
    column: $table.discount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get remain => $composableBuilder(
    column: $table.remain,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get totalWeight => $composableBuilder(
    column: $table.totalWeight,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get remainWeight => $composableBuilder(
    column: $table.remainWeight,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isArchive => $composableBuilder(
    column: $table.isArchive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isMark => $composableBuilder(
    column: $table.isMark,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isTemp => $composableBuilder(
    column: $table.isTemp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get smsAllow => $composableBuilder(
    column: $table.smsAllow,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get smsSent => $composableBuilder(
    column: $table.smsSent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );
}

class $$InvoiceTableOrderingComposer
    extends Composer<_$AppDatabase, $InvoiceTable> {
  $$InvoiceTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customerUuid => $composableBuilder(
    column: $table.customerUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get marketerUuid => $composableBuilder(
    column: $table.marketerUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get addressUuid => $composableBuilder(
    column: $table.addressUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get orderBy => $composableBuilder(
    column: $table.orderBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get desc => $composableBuilder(
    column: $table.desc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get total => $composableBuilder(
    column: $table.total,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get discount => $composableBuilder(
    column: $table.discount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get remain => $composableBuilder(
    column: $table.remain,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get totalWeight => $composableBuilder(
    column: $table.totalWeight,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get remainWeight => $composableBuilder(
    column: $table.remainWeight,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isArchive => $composableBuilder(
    column: $table.isArchive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isMark => $composableBuilder(
    column: $table.isMark,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isTemp => $composableBuilder(
    column: $table.isTemp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get smsAllow => $composableBuilder(
    column: $table.smsAllow,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get smsSent => $composableBuilder(
    column: $table.smsSent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$InvoiceTableAnnotationComposer
    extends Composer<_$AppDatabase, $InvoiceTable> {
  $$InvoiceTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get customerUuid => $composableBuilder(
    column: $table.customerUuid,
    builder: (column) => column,
  );

  GeneratedColumn<String> get marketerUuid => $composableBuilder(
    column: $table.marketerUuid,
    builder: (column) => column,
  );

  GeneratedColumn<String> get addressUuid => $composableBuilder(
    column: $table.addressUuid,
    builder: (column) => column,
  );

  GeneratedColumn<String> get orderBy =>
      $composableBuilder(column: $table.orderBy, builder: (column) => column);

  GeneratedColumn<String> get desc =>
      $composableBuilder(column: $table.desc, builder: (column) => column);

  GeneratedColumn<double> get total =>
      $composableBuilder(column: $table.total, builder: (column) => column);

  GeneratedColumn<double> get discount =>
      $composableBuilder(column: $table.discount, builder: (column) => column);

  GeneratedColumn<double> get remain =>
      $composableBuilder(column: $table.remain, builder: (column) => column);

  GeneratedColumn<double> get totalWeight => $composableBuilder(
    column: $table.totalWeight,
    builder: (column) => column,
  );

  GeneratedColumn<double> get remainWeight => $composableBuilder(
    column: $table.remainWeight,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isArchive =>
      $composableBuilder(column: $table.isArchive, builder: (column) => column);

  GeneratedColumn<bool> get isMark =>
      $composableBuilder(column: $table.isMark, builder: (column) => column);

  GeneratedColumn<bool> get isTemp =>
      $composableBuilder(column: $table.isTemp, builder: (column) => column);

  GeneratedColumn<bool> get smsAllow =>
      $composableBuilder(column: $table.smsAllow, builder: (column) => column);

  GeneratedColumn<bool> get smsSent =>
      $composableBuilder(column: $table.smsSent, builder: (column) => column);

  GeneratedColumn<int> get createdBy =>
      $composableBuilder(column: $table.createdBy, builder: (column) => column);

  GeneratedColumn<int> get updatedBy =>
      $composableBuilder(column: $table.updatedBy, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );
}

class $$InvoiceTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InvoiceTable,
          InvoiceData,
          $$InvoiceTableFilterComposer,
          $$InvoiceTableOrderingComposer,
          $$InvoiceTableAnnotationComposer,
          $$InvoiceTableCreateCompanionBuilder,
          $$InvoiceTableUpdateCompanionBuilder,
          (
            InvoiceData,
            BaseReferences<_$AppDatabase, $InvoiceTable, InvoiceData>,
          ),
          InvoiceData,
          PrefetchHooks Function()
        > {
  $$InvoiceTableTableManager(_$AppDatabase db, $InvoiceTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InvoiceTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InvoiceTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InvoiceTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> uuid = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<String> customerUuid = const Value.absent(),
                Value<String?> marketerUuid = const Value.absent(),
                Value<String?> addressUuid = const Value.absent(),
                Value<String?> orderBy = const Value.absent(),
                Value<String?> desc = const Value.absent(),
                Value<double> total = const Value.absent(),
                Value<double> discount = const Value.absent(),
                Value<double> remain = const Value.absent(),
                Value<double> totalWeight = const Value.absent(),
                Value<double> remainWeight = const Value.absent(),
                Value<bool> isArchive = const Value.absent(),
                Value<bool> isMark = const Value.absent(),
                Value<bool> isTemp = const Value.absent(),
                Value<bool> smsAllow = const Value.absent(),
                Value<bool> smsSent = const Value.absent(),
                Value<int?> createdBy = const Value.absent(),
                Value<int?> updatedBy = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InvoiceCompanion(
                id: id,
                uuid: uuid,
                date: date,
                customerUuid: customerUuid,
                marketerUuid: marketerUuid,
                addressUuid: addressUuid,
                orderBy: orderBy,
                desc: desc,
                total: total,
                discount: discount,
                remain: remain,
                totalWeight: totalWeight,
                remainWeight: remainWeight,
                isArchive: isArchive,
                isMark: isMark,
                isTemp: isTemp,
                smsAllow: smsAllow,
                smsSent: smsSent,
                createdBy: createdBy,
                updatedBy: updatedBy,
                createdAt: createdAt,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int id,
                required String uuid,
                required DateTime date,
                required String customerUuid,
                Value<String?> marketerUuid = const Value.absent(),
                Value<String?> addressUuid = const Value.absent(),
                Value<String?> orderBy = const Value.absent(),
                Value<String?> desc = const Value.absent(),
                Value<double> total = const Value.absent(),
                Value<double> discount = const Value.absent(),
                Value<double> remain = const Value.absent(),
                Value<double> totalWeight = const Value.absent(),
                Value<double> remainWeight = const Value.absent(),
                Value<bool> isArchive = const Value.absent(),
                Value<bool> isMark = const Value.absent(),
                Value<bool> isTemp = const Value.absent(),
                Value<bool> smsAllow = const Value.absent(),
                Value<bool> smsSent = const Value.absent(),
                Value<int?> createdBy = const Value.absent(),
                Value<int?> updatedBy = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InvoiceCompanion.insert(
                id: id,
                uuid: uuid,
                date: date,
                customerUuid: customerUuid,
                marketerUuid: marketerUuid,
                addressUuid: addressUuid,
                orderBy: orderBy,
                desc: desc,
                total: total,
                discount: discount,
                remain: remain,
                totalWeight: totalWeight,
                remainWeight: remainWeight,
                isArchive: isArchive,
                isMark: isMark,
                isTemp: isTemp,
                smsAllow: smsAllow,
                smsSent: smsSent,
                createdBy: createdBy,
                updatedBy: updatedBy,
                createdAt: createdAt,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$InvoiceTable, InvoiceData>(table),
                  BaseReferences<_$AppDatabase, $InvoiceTable, InvoiceData>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$InvoiceTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InvoiceTable,
      InvoiceData,
      $$InvoiceTableFilterComposer,
      $$InvoiceTableOrderingComposer,
      $$InvoiceTableAnnotationComposer,
      $$InvoiceTableCreateCompanionBuilder,
      $$InvoiceTableUpdateCompanionBuilder,
      (InvoiceData, BaseReferences<_$AppDatabase, $InvoiceTable, InvoiceData>),
      InvoiceData,
      PrefetchHooks Function()
    >;
typedef $$InvoiceDetailTableCreateCompanionBuilder =
    InvoiceDetailCompanion Function({
      required String uuid,
      required String invoiceUuid,
      required String wareUuid,
      Value<String?> colorUuid,
      required int row,
      required double qty,
      required int price,
      Value<int?> buyPriceSnapshot,
      Value<int?> salePriceSnapshot,
      Value<String?> wareNameSnapshot,
      Value<String?> wareUnitSnapshot,
      Value<double?> wareUnitWeightSnapshot,
      Value<int?> wareNumberPerPackSnapshot,
      Value<double?> wareNumberPerMeterSnapshot,
      Value<double?> wareLengthSnapshot,
      Value<double?> wareWidthSnapshot,
      Value<double?> wareThicknessSnapshot,
      Value<DateTime?> createdAt,
      Value<DateTime?> updatedAt,
      Value<bool> isMiscellaneous,
      Value<String> syncStatus,
      Value<int> rowid,
    });
typedef $$InvoiceDetailTableUpdateCompanionBuilder =
    InvoiceDetailCompanion Function({
      Value<String> uuid,
      Value<String> invoiceUuid,
      Value<String> wareUuid,
      Value<String?> colorUuid,
      Value<int> row,
      Value<double> qty,
      Value<int> price,
      Value<int?> buyPriceSnapshot,
      Value<int?> salePriceSnapshot,
      Value<String?> wareNameSnapshot,
      Value<String?> wareUnitSnapshot,
      Value<double?> wareUnitWeightSnapshot,
      Value<int?> wareNumberPerPackSnapshot,
      Value<double?> wareNumberPerMeterSnapshot,
      Value<double?> wareLengthSnapshot,
      Value<double?> wareWidthSnapshot,
      Value<double?> wareThicknessSnapshot,
      Value<DateTime?> createdAt,
      Value<DateTime?> updatedAt,
      Value<bool> isMiscellaneous,
      Value<String> syncStatus,
      Value<int> rowid,
    });

class $$InvoiceDetailTableFilterComposer
    extends Composer<_$AppDatabase, $InvoiceDetailTable> {
  $$InvoiceDetailTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get invoiceUuid => $composableBuilder(
    column: $table.invoiceUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get wareUuid => $composableBuilder(
    column: $table.wareUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get colorUuid => $composableBuilder(
    column: $table.colorUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get row => $composableBuilder(
    column: $table.row,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get qty => $composableBuilder(
    column: $table.qty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get buyPriceSnapshot => $composableBuilder(
    column: $table.buyPriceSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get salePriceSnapshot => $composableBuilder(
    column: $table.salePriceSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get wareNameSnapshot => $composableBuilder(
    column: $table.wareNameSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get wareUnitSnapshot => $composableBuilder(
    column: $table.wareUnitSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get wareUnitWeightSnapshot => $composableBuilder(
    column: $table.wareUnitWeightSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wareNumberPerPackSnapshot => $composableBuilder(
    column: $table.wareNumberPerPackSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get wareNumberPerMeterSnapshot => $composableBuilder(
    column: $table.wareNumberPerMeterSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get wareLengthSnapshot => $composableBuilder(
    column: $table.wareLengthSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get wareWidthSnapshot => $composableBuilder(
    column: $table.wareWidthSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get wareThicknessSnapshot => $composableBuilder(
    column: $table.wareThicknessSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isMiscellaneous => $composableBuilder(
    column: $table.isMiscellaneous,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );
}

class $$InvoiceDetailTableOrderingComposer
    extends Composer<_$AppDatabase, $InvoiceDetailTable> {
  $$InvoiceDetailTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get invoiceUuid => $composableBuilder(
    column: $table.invoiceUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get wareUuid => $composableBuilder(
    column: $table.wareUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get colorUuid => $composableBuilder(
    column: $table.colorUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get row => $composableBuilder(
    column: $table.row,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get qty => $composableBuilder(
    column: $table.qty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get buyPriceSnapshot => $composableBuilder(
    column: $table.buyPriceSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get salePriceSnapshot => $composableBuilder(
    column: $table.salePriceSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get wareNameSnapshot => $composableBuilder(
    column: $table.wareNameSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get wareUnitSnapshot => $composableBuilder(
    column: $table.wareUnitSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get wareUnitWeightSnapshot => $composableBuilder(
    column: $table.wareUnitWeightSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wareNumberPerPackSnapshot => $composableBuilder(
    column: $table.wareNumberPerPackSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get wareNumberPerMeterSnapshot => $composableBuilder(
    column: $table.wareNumberPerMeterSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get wareLengthSnapshot => $composableBuilder(
    column: $table.wareLengthSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get wareWidthSnapshot => $composableBuilder(
    column: $table.wareWidthSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get wareThicknessSnapshot => $composableBuilder(
    column: $table.wareThicknessSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isMiscellaneous => $composableBuilder(
    column: $table.isMiscellaneous,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$InvoiceDetailTableAnnotationComposer
    extends Composer<_$AppDatabase, $InvoiceDetailTable> {
  $$InvoiceDetailTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<String> get invoiceUuid => $composableBuilder(
    column: $table.invoiceUuid,
    builder: (column) => column,
  );

  GeneratedColumn<String> get wareUuid =>
      $composableBuilder(column: $table.wareUuid, builder: (column) => column);

  GeneratedColumn<String> get colorUuid =>
      $composableBuilder(column: $table.colorUuid, builder: (column) => column);

  GeneratedColumn<int> get row =>
      $composableBuilder(column: $table.row, builder: (column) => column);

  GeneratedColumn<double> get qty =>
      $composableBuilder(column: $table.qty, builder: (column) => column);

  GeneratedColumn<int> get price =>
      $composableBuilder(column: $table.price, builder: (column) => column);

  GeneratedColumn<int> get buyPriceSnapshot => $composableBuilder(
    column: $table.buyPriceSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<int> get salePriceSnapshot => $composableBuilder(
    column: $table.salePriceSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<String> get wareNameSnapshot => $composableBuilder(
    column: $table.wareNameSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<String> get wareUnitSnapshot => $composableBuilder(
    column: $table.wareUnitSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<double> get wareUnitWeightSnapshot => $composableBuilder(
    column: $table.wareUnitWeightSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<int> get wareNumberPerPackSnapshot => $composableBuilder(
    column: $table.wareNumberPerPackSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<double> get wareNumberPerMeterSnapshot => $composableBuilder(
    column: $table.wareNumberPerMeterSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<double> get wareLengthSnapshot => $composableBuilder(
    column: $table.wareLengthSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<double> get wareWidthSnapshot => $composableBuilder(
    column: $table.wareWidthSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<double> get wareThicknessSnapshot => $composableBuilder(
    column: $table.wareThicknessSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get isMiscellaneous => $composableBuilder(
    column: $table.isMiscellaneous,
    builder: (column) => column,
  );

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );
}

class $$InvoiceDetailTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InvoiceDetailTable,
          InvoiceDetailData,
          $$InvoiceDetailTableFilterComposer,
          $$InvoiceDetailTableOrderingComposer,
          $$InvoiceDetailTableAnnotationComposer,
          $$InvoiceDetailTableCreateCompanionBuilder,
          $$InvoiceDetailTableUpdateCompanionBuilder,
          (
            InvoiceDetailData,
            BaseReferences<
              _$AppDatabase,
              $InvoiceDetailTable,
              InvoiceDetailData
            >,
          ),
          InvoiceDetailData,
          PrefetchHooks Function()
        > {
  $$InvoiceDetailTableTableManager(_$AppDatabase db, $InvoiceDetailTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InvoiceDetailTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InvoiceDetailTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InvoiceDetailTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<String> invoiceUuid = const Value.absent(),
                Value<String> wareUuid = const Value.absent(),
                Value<String?> colorUuid = const Value.absent(),
                Value<int> row = const Value.absent(),
                Value<double> qty = const Value.absent(),
                Value<int> price = const Value.absent(),
                Value<int?> buyPriceSnapshot = const Value.absent(),
                Value<int?> salePriceSnapshot = const Value.absent(),
                Value<String?> wareNameSnapshot = const Value.absent(),
                Value<String?> wareUnitSnapshot = const Value.absent(),
                Value<double?> wareUnitWeightSnapshot = const Value.absent(),
                Value<int?> wareNumberPerPackSnapshot = const Value.absent(),
                Value<double?> wareNumberPerMeterSnapshot =
                    const Value.absent(),
                Value<double?> wareLengthSnapshot = const Value.absent(),
                Value<double?> wareWidthSnapshot = const Value.absent(),
                Value<double?> wareThicknessSnapshot = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<bool> isMiscellaneous = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InvoiceDetailCompanion(
                uuid: uuid,
                invoiceUuid: invoiceUuid,
                wareUuid: wareUuid,
                colorUuid: colorUuid,
                row: row,
                qty: qty,
                price: price,
                buyPriceSnapshot: buyPriceSnapshot,
                salePriceSnapshot: salePriceSnapshot,
                wareNameSnapshot: wareNameSnapshot,
                wareUnitSnapshot: wareUnitSnapshot,
                wareUnitWeightSnapshot: wareUnitWeightSnapshot,
                wareNumberPerPackSnapshot: wareNumberPerPackSnapshot,
                wareNumberPerMeterSnapshot: wareNumberPerMeterSnapshot,
                wareLengthSnapshot: wareLengthSnapshot,
                wareWidthSnapshot: wareWidthSnapshot,
                wareThicknessSnapshot: wareThicknessSnapshot,
                createdAt: createdAt,
                updatedAt: updatedAt,
                isMiscellaneous: isMiscellaneous,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String uuid,
                required String invoiceUuid,
                required String wareUuid,
                Value<String?> colorUuid = const Value.absent(),
                required int row,
                required double qty,
                required int price,
                Value<int?> buyPriceSnapshot = const Value.absent(),
                Value<int?> salePriceSnapshot = const Value.absent(),
                Value<String?> wareNameSnapshot = const Value.absent(),
                Value<String?> wareUnitSnapshot = const Value.absent(),
                Value<double?> wareUnitWeightSnapshot = const Value.absent(),
                Value<int?> wareNumberPerPackSnapshot = const Value.absent(),
                Value<double?> wareNumberPerMeterSnapshot =
                    const Value.absent(),
                Value<double?> wareLengthSnapshot = const Value.absent(),
                Value<double?> wareWidthSnapshot = const Value.absent(),
                Value<double?> wareThicknessSnapshot = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<bool> isMiscellaneous = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InvoiceDetailCompanion.insert(
                uuid: uuid,
                invoiceUuid: invoiceUuid,
                wareUuid: wareUuid,
                colorUuid: colorUuid,
                row: row,
                qty: qty,
                price: price,
                buyPriceSnapshot: buyPriceSnapshot,
                salePriceSnapshot: salePriceSnapshot,
                wareNameSnapshot: wareNameSnapshot,
                wareUnitSnapshot: wareUnitSnapshot,
                wareUnitWeightSnapshot: wareUnitWeightSnapshot,
                wareNumberPerPackSnapshot: wareNumberPerPackSnapshot,
                wareNumberPerMeterSnapshot: wareNumberPerMeterSnapshot,
                wareLengthSnapshot: wareLengthSnapshot,
                wareWidthSnapshot: wareWidthSnapshot,
                wareThicknessSnapshot: wareThicknessSnapshot,
                createdAt: createdAt,
                updatedAt: updatedAt,
                isMiscellaneous: isMiscellaneous,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$InvoiceDetailTable, InvoiceDetailData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $InvoiceDetailTable,
                    InvoiceDetailData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$InvoiceDetailTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InvoiceDetailTable,
      InvoiceDetailData,
      $$InvoiceDetailTableFilterComposer,
      $$InvoiceDetailTableOrderingComposer,
      $$InvoiceDetailTableAnnotationComposer,
      $$InvoiceDetailTableCreateCompanionBuilder,
      $$InvoiceDetailTableUpdateCompanionBuilder,
      (
        InvoiceDetailData,
        BaseReferences<_$AppDatabase, $InvoiceDetailTable, InvoiceDetailData>,
      ),
      InvoiceDetailData,
      PrefetchHooks Function()
    >;
typedef $$ReturnedTableCreateCompanionBuilder = ReturnedCompanion Function({
  required String uuid,
  required String customerUuid,
  Value<String?> supplierUuid,
  Value<String?> invoiceUuid,
  Value<String?> submitDetailsUuid,
  required String wareUuid,
  Value<String?> colorUuid,
  required double qty,
  required int price,
  Value<double> weight,
  required int type,
  Value<String?> desc,
  required DateTime date,
  Value<double> remain,
  Value<bool> isTemp,
  Value<DateTime?> createdAt,
  Value<DateTime?> updatedAt,
  Value<String> syncStatus,
  Value<int> rowid,
});
typedef $$ReturnedTableUpdateCompanionBuilder = ReturnedCompanion Function({
  Value<String> uuid,
  Value<String> customerUuid,
  Value<String?> supplierUuid,
  Value<String?> invoiceUuid,
  Value<String?> submitDetailsUuid,
  Value<String> wareUuid,
  Value<String?> colorUuid,
  Value<double> qty,
  Value<int> price,
  Value<double> weight,
  Value<int> type,
  Value<String?> desc,
  Value<DateTime> date,
  Value<double> remain,
  Value<bool> isTemp,
  Value<DateTime?> createdAt,
  Value<DateTime?> updatedAt,
  Value<String> syncStatus,
  Value<int> rowid,
});

class $$ReturnedTableFilterComposer
    extends Composer<_$AppDatabase, $ReturnedTable> {
  $$ReturnedTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customerUuid => $composableBuilder(
    column: $table.customerUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get supplierUuid => $composableBuilder(
    column: $table.supplierUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get invoiceUuid => $composableBuilder(
    column: $table.invoiceUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get submitDetailsUuid => $composableBuilder(
    column: $table.submitDetailsUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get wareUuid => $composableBuilder(
    column: $table.wareUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get colorUuid => $composableBuilder(
    column: $table.colorUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get qty => $composableBuilder(
    column: $table.qty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get weight => $composableBuilder(
    column: $table.weight,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get desc => $composableBuilder(
    column: $table.desc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get remain => $composableBuilder(
    column: $table.remain,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isTemp => $composableBuilder(
    column: $table.isTemp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReturnedTableOrderingComposer
    extends Composer<_$AppDatabase, $ReturnedTable> {
  $$ReturnedTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customerUuid => $composableBuilder(
    column: $table.customerUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get supplierUuid => $composableBuilder(
    column: $table.supplierUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get invoiceUuid => $composableBuilder(
    column: $table.invoiceUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get submitDetailsUuid => $composableBuilder(
    column: $table.submitDetailsUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get wareUuid => $composableBuilder(
    column: $table.wareUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get colorUuid => $composableBuilder(
    column: $table.colorUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get qty => $composableBuilder(
    column: $table.qty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weight => $composableBuilder(
    column: $table.weight,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get desc => $composableBuilder(
    column: $table.desc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get remain => $composableBuilder(
    column: $table.remain,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isTemp => $composableBuilder(
    column: $table.isTemp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReturnedTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReturnedTable> {
  $$ReturnedTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<String> get customerUuid => $composableBuilder(
    column: $table.customerUuid,
    builder: (column) => column,
  );

  GeneratedColumn<String> get supplierUuid => $composableBuilder(
    column: $table.supplierUuid,
    builder: (column) => column,
  );

  GeneratedColumn<String> get invoiceUuid => $composableBuilder(
    column: $table.invoiceUuid,
    builder: (column) => column,
  );

  GeneratedColumn<String> get submitDetailsUuid => $composableBuilder(
    column: $table.submitDetailsUuid,
    builder: (column) => column,
  );

  GeneratedColumn<String> get wareUuid =>
      $composableBuilder(column: $table.wareUuid, builder: (column) => column);

  GeneratedColumn<String> get colorUuid =>
      $composableBuilder(column: $table.colorUuid, builder: (column) => column);

  GeneratedColumn<double> get qty =>
      $composableBuilder(column: $table.qty, builder: (column) => column);

  GeneratedColumn<int> get price =>
      $composableBuilder(column: $table.price, builder: (column) => column);

  GeneratedColumn<double> get weight =>
      $composableBuilder(column: $table.weight, builder: (column) => column);

  GeneratedColumn<int> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get desc =>
      $composableBuilder(column: $table.desc, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<double> get remain =>
      $composableBuilder(column: $table.remain, builder: (column) => column);

  GeneratedColumn<bool> get isTemp =>
      $composableBuilder(column: $table.isTemp, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );
}

class $$ReturnedTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReturnedTable,
          ReturnedData,
          $$ReturnedTableFilterComposer,
          $$ReturnedTableOrderingComposer,
          $$ReturnedTableAnnotationComposer,
          $$ReturnedTableCreateCompanionBuilder,
          $$ReturnedTableUpdateCompanionBuilder,
          (
            ReturnedData,
            BaseReferences<_$AppDatabase, $ReturnedTable, ReturnedData>,
          ),
          ReturnedData,
          PrefetchHooks Function()
        > {
  $$ReturnedTableTableManager(_$AppDatabase db, $ReturnedTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReturnedTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReturnedTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReturnedTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<String> customerUuid = const Value.absent(),
                Value<String?> supplierUuid = const Value.absent(),
                Value<String?> invoiceUuid = const Value.absent(),
                Value<String?> submitDetailsUuid = const Value.absent(),
                Value<String> wareUuid = const Value.absent(),
                Value<String?> colorUuid = const Value.absent(),
                Value<double> qty = const Value.absent(),
                Value<int> price = const Value.absent(),
                Value<double> weight = const Value.absent(),
                Value<int> type = const Value.absent(),
                Value<String?> desc = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<double> remain = const Value.absent(),
                Value<bool> isTemp = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReturnedCompanion(
                uuid: uuid,
                customerUuid: customerUuid,
                supplierUuid: supplierUuid,
                invoiceUuid: invoiceUuid,
                submitDetailsUuid: submitDetailsUuid,
                wareUuid: wareUuid,
                colorUuid: colorUuid,
                qty: qty,
                price: price,
                weight: weight,
                type: type,
                desc: desc,
                date: date,
                remain: remain,
                isTemp: isTemp,
                createdAt: createdAt,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String uuid,
                required String customerUuid,
                Value<String?> supplierUuid = const Value.absent(),
                Value<String?> invoiceUuid = const Value.absent(),
                Value<String?> submitDetailsUuid = const Value.absent(),
                required String wareUuid,
                Value<String?> colorUuid = const Value.absent(),
                required double qty,
                required int price,
                Value<double> weight = const Value.absent(),
                required int type,
                Value<String?> desc = const Value.absent(),
                required DateTime date,
                Value<double> remain = const Value.absent(),
                Value<bool> isTemp = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReturnedCompanion.insert(
                uuid: uuid,
                customerUuid: customerUuid,
                supplierUuid: supplierUuid,
                invoiceUuid: invoiceUuid,
                submitDetailsUuid: submitDetailsUuid,
                wareUuid: wareUuid,
                colorUuid: colorUuid,
                qty: qty,
                price: price,
                weight: weight,
                type: type,
                desc: desc,
                date: date,
                remain: remain,
                isTemp: isTemp,
                createdAt: createdAt,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReturnedTable, ReturnedData>(table),
                  BaseReferences<_$AppDatabase, $ReturnedTable, ReturnedData>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReturnedTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReturnedTable,
      ReturnedData,
      $$ReturnedTableFilterComposer,
      $$ReturnedTableOrderingComposer,
      $$ReturnedTableAnnotationComposer,
      $$ReturnedTableCreateCompanionBuilder,
      $$ReturnedTableUpdateCompanionBuilder,
      (
        ReturnedData,
        BaseReferences<_$AppDatabase, $ReturnedTable, ReturnedData>,
      ),
      ReturnedData,
      PrefetchHooks Function()
    >;
typedef $$PhoneTableCreateCompanionBuilder = PhoneCompanion Function({
  required String uuid,
  required String personUuid,
  Value<String?> phone,
  Value<String?> tag,
  Value<DateTime?> createdAt,
  Value<DateTime?> updatedAt,
  Value<String> syncStatus,
  Value<int> rowid,
});
typedef $$PhoneTableUpdateCompanionBuilder = PhoneCompanion Function({
  Value<String> uuid,
  Value<String> personUuid,
  Value<String?> phone,
  Value<String?> tag,
  Value<DateTime?> createdAt,
  Value<DateTime?> updatedAt,
  Value<String> syncStatus,
  Value<int> rowid,
});

final class $$PhoneTableReferences
    extends BaseReferences<_$AppDatabase, $PhoneTable, PhoneData> {
  $$PhoneTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PersonTable _personUuidTable(_$AppDatabase db) =>
      db.person.createAlias('phone__person_uuid__person__uuid');

  $$PersonTableProcessedTableManager get personUuid {
    final $_column = $_itemColumn<String>('person_uuid')!;

    final manager = $$PersonTableTableManager(
      $_db,
      $_db.person,
    ).filter((f) => f.uuid.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_personUuidTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PhoneTableFilterComposer extends Composer<_$AppDatabase, $PhoneTable> {
  $$PhoneTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tag => $composableBuilder(
    column: $table.tag,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );

  $$PersonTableFilterComposer get personUuid {
    final $$PersonTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personUuid,
      referencedTable: $db.person,
      getReferencedColumn: (t) => t.uuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PersonTableFilterComposer(
            $db: $db,
            $table: $db.person,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PhoneTableOrderingComposer
    extends Composer<_$AppDatabase, $PhoneTable> {
  $$PhoneTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tag => $composableBuilder(
    column: $table.tag,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );

  $$PersonTableOrderingComposer get personUuid {
    final $$PersonTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personUuid,
      referencedTable: $db.person,
      getReferencedColumn: (t) => t.uuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PersonTableOrderingComposer(
            $db: $db,
            $table: $db.person,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PhoneTableAnnotationComposer
    extends Composer<_$AppDatabase, $PhoneTable> {
  $$PhoneTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get tag =>
      $composableBuilder(column: $table.tag, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );

  $$PersonTableAnnotationComposer get personUuid {
    final $$PersonTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personUuid,
      referencedTable: $db.person,
      getReferencedColumn: (t) => t.uuid,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PersonTableAnnotationComposer(
            $db: $db,
            $table: $db.person,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PhoneTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PhoneTable,
          PhoneData,
          $$PhoneTableFilterComposer,
          $$PhoneTableOrderingComposer,
          $$PhoneTableAnnotationComposer,
          $$PhoneTableCreateCompanionBuilder,
          $$PhoneTableUpdateCompanionBuilder,
          (PhoneData, $$PhoneTableReferences),
          PhoneData,
          PrefetchHooks Function({bool personUuid})
        > {
  $$PhoneTableTableManager(_$AppDatabase db, $PhoneTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PhoneTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PhoneTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PhoneTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<String> personUuid = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<String?> tag = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PhoneCompanion(
                uuid: uuid,
                personUuid: personUuid,
                phone: phone,
                tag: tag,
                createdAt: createdAt,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String uuid,
                required String personUuid,
                Value<String?> phone = const Value.absent(),
                Value<String?> tag = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PhoneCompanion.insert(
                uuid: uuid,
                personUuid: personUuid,
                phone: phone,
                tag: tag,
                createdAt: createdAt,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PhoneTable, PhoneData>(table),
                  $$PhoneTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({personUuid = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (personUuid) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.personUuid,
                        referencedTable: $$PhoneTableReferences
                            ._personUuidTable(db),
                        referencedColumn: $$PhoneTableReferences
                            ._personUuidTable(db)
                            .uuid,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PhoneTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PhoneTable,
      PhoneData,
      $$PhoneTableFilterComposer,
      $$PhoneTableOrderingComposer,
      $$PhoneTableAnnotationComposer,
      $$PhoneTableCreateCompanionBuilder,
      $$PhoneTableUpdateCompanionBuilder,
      (PhoneData, $$PhoneTableReferences),
      PhoneData,
      PrefetchHooks Function({bool personUuid})
    >;
typedef $$MessageTableCreateCompanionBuilder = MessageCompanion Function({
  required String uuid,
  required String personUuid,
  Value<String?> submitUuid,
  Value<String?> invoiceUuid,
  Value<String?> phone,
  required String type,
  required String message,
  Value<DateTime?> createdAt,
  Value<DateTime?> updatedAt,
  Value<String> syncStatus,
  Value<int> rowid,
});
typedef $$MessageTableUpdateCompanionBuilder = MessageCompanion Function({
  Value<String> uuid,
  Value<String> personUuid,
  Value<String?> submitUuid,
  Value<String?> invoiceUuid,
  Value<String?> phone,
  Value<String> type,
  Value<String> message,
  Value<DateTime?> createdAt,
  Value<DateTime?> updatedAt,
  Value<String> syncStatus,
  Value<int> rowid,
});

class $$MessageTableFilterComposer
    extends Composer<_$AppDatabase, $MessageTable> {
  $$MessageTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get personUuid => $composableBuilder(
    column: $table.personUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get submitUuid => $composableBuilder(
    column: $table.submitUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get invoiceUuid => $composableBuilder(
    column: $table.invoiceUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get message => $composableBuilder(
    column: $table.message,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MessageTableOrderingComposer
    extends Composer<_$AppDatabase, $MessageTable> {
  $$MessageTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get personUuid => $composableBuilder(
    column: $table.personUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get submitUuid => $composableBuilder(
    column: $table.submitUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get invoiceUuid => $composableBuilder(
    column: $table.invoiceUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get message => $composableBuilder(
    column: $table.message,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MessageTableAnnotationComposer
    extends Composer<_$AppDatabase, $MessageTable> {
  $$MessageTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<String> get personUuid => $composableBuilder(
    column: $table.personUuid,
    builder: (column) => column,
  );

  GeneratedColumn<String> get submitUuid => $composableBuilder(
    column: $table.submitUuid,
    builder: (column) => column,
  );

  GeneratedColumn<String> get invoiceUuid => $composableBuilder(
    column: $table.invoiceUuid,
    builder: (column) => column,
  );

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get message =>
      $composableBuilder(column: $table.message, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );
}

class $$MessageTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MessageTable,
          MessageData,
          $$MessageTableFilterComposer,
          $$MessageTableOrderingComposer,
          $$MessageTableAnnotationComposer,
          $$MessageTableCreateCompanionBuilder,
          $$MessageTableUpdateCompanionBuilder,
          (
            MessageData,
            BaseReferences<_$AppDatabase, $MessageTable, MessageData>,
          ),
          MessageData,
          PrefetchHooks Function()
        > {
  $$MessageTableTableManager(_$AppDatabase db, $MessageTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MessageTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MessageTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MessageTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<String> personUuid = const Value.absent(),
                Value<String?> submitUuid = const Value.absent(),
                Value<String?> invoiceUuid = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> message = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MessageCompanion(
                uuid: uuid,
                personUuid: personUuid,
                submitUuid: submitUuid,
                invoiceUuid: invoiceUuid,
                phone: phone,
                type: type,
                message: message,
                createdAt: createdAt,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String uuid,
                required String personUuid,
                Value<String?> submitUuid = const Value.absent(),
                Value<String?> invoiceUuid = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                required String type,
                required String message,
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MessageCompanion.insert(
                uuid: uuid,
                personUuid: personUuid,
                submitUuid: submitUuid,
                invoiceUuid: invoiceUuid,
                phone: phone,
                type: type,
                message: message,
                createdAt: createdAt,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MessageTable, MessageData>(table),
                  BaseReferences<_$AppDatabase, $MessageTable, MessageData>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MessageTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MessageTable,
      MessageData,
      $$MessageTableFilterComposer,
      $$MessageTableOrderingComposer,
      $$MessageTableAnnotationComposer,
      $$MessageTableCreateCompanionBuilder,
      $$MessageTableUpdateCompanionBuilder,
      (MessageData, BaseReferences<_$AppDatabase, $MessageTable, MessageData>),
      MessageData,
      PrefetchHooks Function()
    >;
typedef $$ColorTableCreateCompanionBuilder = ColorCompanion Function({
  required String uuid,
  required String name,
  Value<DateTime?> createdAt,
  Value<DateTime?> updatedAt,
  Value<String> syncStatus,
  Value<int> rowid,
});
typedef $$ColorTableUpdateCompanionBuilder = ColorCompanion Function({
  Value<String> uuid,
  Value<String> name,
  Value<DateTime?> createdAt,
  Value<DateTime?> updatedAt,
  Value<String> syncStatus,
  Value<int> rowid,
});

class $$ColorTableFilterComposer extends Composer<_$AppDatabase, $ColorTable> {
  $$ColorTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ColorTableOrderingComposer
    extends Composer<_$AppDatabase, $ColorTable> {
  $$ColorTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ColorTableAnnotationComposer
    extends Composer<_$AppDatabase, $ColorTable> {
  $$ColorTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );
}

class $$ColorTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ColorTable,
          ColorData,
          $$ColorTableFilterComposer,
          $$ColorTableOrderingComposer,
          $$ColorTableAnnotationComposer,
          $$ColorTableCreateCompanionBuilder,
          $$ColorTableUpdateCompanionBuilder,
          (ColorData, BaseReferences<_$AppDatabase, $ColorTable, ColorData>),
          ColorData,
          PrefetchHooks Function()
        > {
  $$ColorTableTableManager(_$AppDatabase db, $ColorTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ColorTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ColorTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ColorTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ColorCompanion(
                uuid: uuid,
                name: name,
                createdAt: createdAt,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String uuid,
                required String name,
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ColorCompanion.insert(
                uuid: uuid,
                name: name,
                createdAt: createdAt,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ColorTable, ColorData>(table),
                  BaseReferences<_$AppDatabase, $ColorTable, ColorData>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ColorTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ColorTable,
      ColorData,
      $$ColorTableFilterComposer,
      $$ColorTableOrderingComposer,
      $$ColorTableAnnotationComposer,
      $$ColorTableCreateCompanionBuilder,
      $$ColorTableUpdateCompanionBuilder,
      (ColorData, BaseReferences<_$AppDatabase, $ColorTable, ColorData>),
      ColorData,
      PrefetchHooks Function()
    >;
typedef $$FactoryTableCreateCompanionBuilder = FactoryCompanion Function({
  required String uuid,
  required String name,
  Value<String?> address,
  Value<double?> discount,
  required bool isActive,
  Value<DateTime?> createdAt,
  Value<DateTime?> updatedAt,
  Value<String> syncStatus,
  Value<int> rowid,
});
typedef $$FactoryTableUpdateCompanionBuilder = FactoryCompanion Function({
  Value<String> uuid,
  Value<String> name,
  Value<String?> address,
  Value<double?> discount,
  Value<bool> isActive,
  Value<DateTime?> createdAt,
  Value<DateTime?> updatedAt,
  Value<String> syncStatus,
  Value<int> rowid,
});

class $$FactoryTableFilterComposer
    extends Composer<_$AppDatabase, $FactoryTable> {
  $$FactoryTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get discount => $composableBuilder(
    column: $table.discount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FactoryTableOrderingComposer
    extends Composer<_$AppDatabase, $FactoryTable> {
  $$FactoryTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get address => $composableBuilder(
    column: $table.address,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get discount => $composableBuilder(
    column: $table.discount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FactoryTableAnnotationComposer
    extends Composer<_$AppDatabase, $FactoryTable> {
  $$FactoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get address =>
      $composableBuilder(column: $table.address, builder: (column) => column);

  GeneratedColumn<double> get discount =>
      $composableBuilder(column: $table.discount, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );
}

class $$FactoryTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FactoryTable,
          FactoryData,
          $$FactoryTableFilterComposer,
          $$FactoryTableOrderingComposer,
          $$FactoryTableAnnotationComposer,
          $$FactoryTableCreateCompanionBuilder,
          $$FactoryTableUpdateCompanionBuilder,
          (
            FactoryData,
            BaseReferences<_$AppDatabase, $FactoryTable, FactoryData>,
          ),
          FactoryData,
          PrefetchHooks Function()
        > {
  $$FactoryTableTableManager(_$AppDatabase db, $FactoryTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FactoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FactoryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FactoryTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> address = const Value.absent(),
                Value<double?> discount = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FactoryCompanion(
                uuid: uuid,
                name: name,
                address: address,
                discount: discount,
                isActive: isActive,
                createdAt: createdAt,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String uuid,
                required String name,
                Value<String?> address = const Value.absent(),
                Value<double?> discount = const Value.absent(),
                required bool isActive,
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FactoryCompanion.insert(
                uuid: uuid,
                name: name,
                address: address,
                discount: discount,
                isActive: isActive,
                createdAt: createdAt,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FactoryTable, FactoryData>(table),
                  BaseReferences<_$AppDatabase, $FactoryTable, FactoryData>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FactoryTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FactoryTable,
      FactoryData,
      $$FactoryTableFilterComposer,
      $$FactoryTableOrderingComposer,
      $$FactoryTableAnnotationComposer,
      $$FactoryTableCreateCompanionBuilder,
      $$FactoryTableUpdateCompanionBuilder,
      (FactoryData, BaseReferences<_$AppDatabase, $FactoryTable, FactoryData>),
      FactoryData,
      PrefetchHooks Function()
    >;
typedef $$CategoryTableCreateCompanionBuilder = CategoryCompanion Function({
  required String uuid,
  required String factoryUuid,
  required String name,
  required bool isActive,
  Value<DateTime?> createdAt,
  Value<DateTime?> updatedAt,
  Value<String> syncStatus,
  Value<int> rowid,
});
typedef $$CategoryTableUpdateCompanionBuilder = CategoryCompanion Function({
  Value<String> uuid,
  Value<String> factoryUuid,
  Value<String> name,
  Value<bool> isActive,
  Value<DateTime?> createdAt,
  Value<DateTime?> updatedAt,
  Value<String> syncStatus,
  Value<int> rowid,
});

class $$CategoryTableFilterComposer
    extends Composer<_$AppDatabase, $CategoryTable> {
  $$CategoryTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get factoryUuid => $composableBuilder(
    column: $table.factoryUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CategoryTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoryTable> {
  $$CategoryTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get factoryUuid => $composableBuilder(
    column: $table.factoryUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CategoryTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoryTable> {
  $$CategoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<String> get factoryUuid => $composableBuilder(
    column: $table.factoryUuid,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );
}

class $$CategoryTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CategoryTable,
          CategoryData,
          $$CategoryTableFilterComposer,
          $$CategoryTableOrderingComposer,
          $$CategoryTableAnnotationComposer,
          $$CategoryTableCreateCompanionBuilder,
          $$CategoryTableUpdateCompanionBuilder,
          (
            CategoryData,
            BaseReferences<_$AppDatabase, $CategoryTable, CategoryData>,
          ),
          CategoryData,
          PrefetchHooks Function()
        > {
  $$CategoryTableTableManager(_$AppDatabase db, $CategoryTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoryTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<String> factoryUuid = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoryCompanion(
                uuid: uuid,
                factoryUuid: factoryUuid,
                name: name,
                isActive: isActive,
                createdAt: createdAt,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String uuid,
                required String factoryUuid,
                required String name,
                required bool isActive,
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoryCompanion.insert(
                uuid: uuid,
                factoryUuid: factoryUuid,
                name: name,
                isActive: isActive,
                createdAt: createdAt,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CategoryTable, CategoryData>(table),
                  BaseReferences<_$AppDatabase, $CategoryTable, CategoryData>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CategoryTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CategoryTable,
      CategoryData,
      $$CategoryTableFilterComposer,
      $$CategoryTableOrderingComposer,
      $$CategoryTableAnnotationComposer,
      $$CategoryTableCreateCompanionBuilder,
      $$CategoryTableUpdateCompanionBuilder,
      (
        CategoryData,
        BaseReferences<_$AppDatabase, $CategoryTable, CategoryData>,
      ),
      CategoryData,
      PrefetchHooks Function()
    >;
typedef $$CategoryColorTableCreateCompanionBuilder =
    CategoryColorCompanion Function({
      required String uuid,
      required String categoryUuid,
      required String colorUuid,
      Value<DateTime?> createdAt,
      Value<DateTime?> updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });
typedef $$CategoryColorTableUpdateCompanionBuilder =
    CategoryColorCompanion Function({
      Value<String> uuid,
      Value<String> categoryUuid,
      Value<String> colorUuid,
      Value<DateTime?> createdAt,
      Value<DateTime?> updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });

class $$CategoryColorTableFilterComposer
    extends Composer<_$AppDatabase, $CategoryColorTable> {
  $$CategoryColorTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryUuid => $composableBuilder(
    column: $table.categoryUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get colorUuid => $composableBuilder(
    column: $table.colorUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CategoryColorTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoryColorTable> {
  $$CategoryColorTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryUuid => $composableBuilder(
    column: $table.categoryUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get colorUuid => $composableBuilder(
    column: $table.colorUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CategoryColorTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoryColorTable> {
  $$CategoryColorTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<String> get categoryUuid => $composableBuilder(
    column: $table.categoryUuid,
    builder: (column) => column,
  );

  GeneratedColumn<String> get colorUuid =>
      $composableBuilder(column: $table.colorUuid, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );
}

class $$CategoryColorTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CategoryColorTable,
          CategoryColorData,
          $$CategoryColorTableFilterComposer,
          $$CategoryColorTableOrderingComposer,
          $$CategoryColorTableAnnotationComposer,
          $$CategoryColorTableCreateCompanionBuilder,
          $$CategoryColorTableUpdateCompanionBuilder,
          (
            CategoryColorData,
            BaseReferences<
              _$AppDatabase,
              $CategoryColorTable,
              CategoryColorData
            >,
          ),
          CategoryColorData,
          PrefetchHooks Function()
        > {
  $$CategoryColorTableTableManager(_$AppDatabase db, $CategoryColorTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoryColorTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoryColorTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoryColorTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<String> categoryUuid = const Value.absent(),
                Value<String> colorUuid = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoryColorCompanion(
                uuid: uuid,
                categoryUuid: categoryUuid,
                colorUuid: colorUuid,
                createdAt: createdAt,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String uuid,
                required String categoryUuid,
                required String colorUuid,
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CategoryColorCompanion.insert(
                uuid: uuid,
                categoryUuid: categoryUuid,
                colorUuid: colorUuid,
                createdAt: createdAt,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CategoryColorTable, CategoryColorData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CategoryColorTable,
                    CategoryColorData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CategoryColorTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CategoryColorTable,
      CategoryColorData,
      $$CategoryColorTableFilterComposer,
      $$CategoryColorTableOrderingComposer,
      $$CategoryColorTableAnnotationComposer,
      $$CategoryColorTableCreateCompanionBuilder,
      $$CategoryColorTableUpdateCompanionBuilder,
      (
        CategoryColorData,
        BaseReferences<_$AppDatabase, $CategoryColorTable, CategoryColorData>,
      ),
      CategoryColorData,
      PrefetchHooks Function()
    >;
typedef $$WareTableCreateCompanionBuilder = WareCompanion Function({
  required String uuid,
  required String name,
  required String categoryUuid,
  required String unit,
  Value<double?> unitWeight,
  Value<int?> numberPerPack,
  Value<double?> numberPerMeter,
  Value<int?> buyPrice,
  Value<int?> salePrice,
  Value<DateTime?> salePriceUpdatedAt,
  Value<double?> factoryDiscount,
  Value<double?> length,
  Value<double?> width,
  Value<double?> thickness,
  required bool isService,
  required bool isActive,
  Value<DateTime?> createdAt,
  Value<DateTime?> updatedAt,
  Value<String> syncStatus,
  Value<int> rowid,
});
typedef $$WareTableUpdateCompanionBuilder = WareCompanion Function({
  Value<String> uuid,
  Value<String> name,
  Value<String> categoryUuid,
  Value<String> unit,
  Value<double?> unitWeight,
  Value<int?> numberPerPack,
  Value<double?> numberPerMeter,
  Value<int?> buyPrice,
  Value<int?> salePrice,
  Value<DateTime?> salePriceUpdatedAt,
  Value<double?> factoryDiscount,
  Value<double?> length,
  Value<double?> width,
  Value<double?> thickness,
  Value<bool> isService,
  Value<bool> isActive,
  Value<DateTime?> createdAt,
  Value<DateTime?> updatedAt,
  Value<String> syncStatus,
  Value<int> rowid,
});

class $$WareTableFilterComposer extends Composer<_$AppDatabase, $WareTable> {
  $$WareTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoryUuid => $composableBuilder(
    column: $table.categoryUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get unitWeight => $composableBuilder(
    column: $table.unitWeight,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get numberPerPack => $composableBuilder(
    column: $table.numberPerPack,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get numberPerMeter => $composableBuilder(
    column: $table.numberPerMeter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get buyPrice => $composableBuilder(
    column: $table.buyPrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get salePrice => $composableBuilder(
    column: $table.salePrice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get salePriceUpdatedAt => $composableBuilder(
    column: $table.salePriceUpdatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get factoryDiscount => $composableBuilder(
    column: $table.factoryDiscount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get length => $composableBuilder(
    column: $table.length,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get thickness => $composableBuilder(
    column: $table.thickness,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isService => $composableBuilder(
    column: $table.isService,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WareTableOrderingComposer extends Composer<_$AppDatabase, $WareTable> {
  $$WareTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoryUuid => $composableBuilder(
    column: $table.categoryUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get unitWeight => $composableBuilder(
    column: $table.unitWeight,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get numberPerPack => $composableBuilder(
    column: $table.numberPerPack,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get numberPerMeter => $composableBuilder(
    column: $table.numberPerMeter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get buyPrice => $composableBuilder(
    column: $table.buyPrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get salePrice => $composableBuilder(
    column: $table.salePrice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get salePriceUpdatedAt => $composableBuilder(
    column: $table.salePriceUpdatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get factoryDiscount => $composableBuilder(
    column: $table.factoryDiscount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get length => $composableBuilder(
    column: $table.length,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get thickness => $composableBuilder(
    column: $table.thickness,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isService => $composableBuilder(
    column: $table.isService,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WareTableAnnotationComposer
    extends Composer<_$AppDatabase, $WareTable> {
  $$WareTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get categoryUuid => $composableBuilder(
    column: $table.categoryUuid,
    builder: (column) => column,
  );

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<double> get unitWeight => $composableBuilder(
    column: $table.unitWeight,
    builder: (column) => column,
  );

  GeneratedColumn<int> get numberPerPack => $composableBuilder(
    column: $table.numberPerPack,
    builder: (column) => column,
  );

  GeneratedColumn<double> get numberPerMeter => $composableBuilder(
    column: $table.numberPerMeter,
    builder: (column) => column,
  );

  GeneratedColumn<int> get buyPrice =>
      $composableBuilder(column: $table.buyPrice, builder: (column) => column);

  GeneratedColumn<int> get salePrice =>
      $composableBuilder(column: $table.salePrice, builder: (column) => column);

  GeneratedColumn<DateTime> get salePriceUpdatedAt => $composableBuilder(
    column: $table.salePriceUpdatedAt,
    builder: (column) => column,
  );

  GeneratedColumn<double> get factoryDiscount => $composableBuilder(
    column: $table.factoryDiscount,
    builder: (column) => column,
  );

  GeneratedColumn<double> get length =>
      $composableBuilder(column: $table.length, builder: (column) => column);

  GeneratedColumn<double> get width =>
      $composableBuilder(column: $table.width, builder: (column) => column);

  GeneratedColumn<double> get thickness =>
      $composableBuilder(column: $table.thickness, builder: (column) => column);

  GeneratedColumn<bool> get isService =>
      $composableBuilder(column: $table.isService, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );
}

class $$WareTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WareTable,
          WareData,
          $$WareTableFilterComposer,
          $$WareTableOrderingComposer,
          $$WareTableAnnotationComposer,
          $$WareTableCreateCompanionBuilder,
          $$WareTableUpdateCompanionBuilder,
          (WareData, BaseReferences<_$AppDatabase, $WareTable, WareData>),
          WareData,
          PrefetchHooks Function()
        > {
  $$WareTableTableManager(_$AppDatabase db, $WareTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WareTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WareTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WareTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> categoryUuid = const Value.absent(),
                Value<String> unit = const Value.absent(),
                Value<double?> unitWeight = const Value.absent(),
                Value<int?> numberPerPack = const Value.absent(),
                Value<double?> numberPerMeter = const Value.absent(),
                Value<int?> buyPrice = const Value.absent(),
                Value<int?> salePrice = const Value.absent(),
                Value<DateTime?> salePriceUpdatedAt = const Value.absent(),
                Value<double?> factoryDiscount = const Value.absent(),
                Value<double?> length = const Value.absent(),
                Value<double?> width = const Value.absent(),
                Value<double?> thickness = const Value.absent(),
                Value<bool> isService = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WareCompanion(
                uuid: uuid,
                name: name,
                categoryUuid: categoryUuid,
                unit: unit,
                unitWeight: unitWeight,
                numberPerPack: numberPerPack,
                numberPerMeter: numberPerMeter,
                buyPrice: buyPrice,
                salePrice: salePrice,
                salePriceUpdatedAt: salePriceUpdatedAt,
                factoryDiscount: factoryDiscount,
                length: length,
                width: width,
                thickness: thickness,
                isService: isService,
                isActive: isActive,
                createdAt: createdAt,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String uuid,
                required String name,
                required String categoryUuid,
                required String unit,
                Value<double?> unitWeight = const Value.absent(),
                Value<int?> numberPerPack = const Value.absent(),
                Value<double?> numberPerMeter = const Value.absent(),
                Value<int?> buyPrice = const Value.absent(),
                Value<int?> salePrice = const Value.absent(),
                Value<DateTime?> salePriceUpdatedAt = const Value.absent(),
                Value<double?> factoryDiscount = const Value.absent(),
                Value<double?> length = const Value.absent(),
                Value<double?> width = const Value.absent(),
                Value<double?> thickness = const Value.absent(),
                required bool isService,
                required bool isActive,
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WareCompanion.insert(
                uuid: uuid,
                name: name,
                categoryUuid: categoryUuid,
                unit: unit,
                unitWeight: unitWeight,
                numberPerPack: numberPerPack,
                numberPerMeter: numberPerMeter,
                buyPrice: buyPrice,
                salePrice: salePrice,
                salePriceUpdatedAt: salePriceUpdatedAt,
                factoryDiscount: factoryDiscount,
                length: length,
                width: width,
                thickness: thickness,
                isService: isService,
                isActive: isActive,
                createdAt: createdAt,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WareTable, WareData>(table),
                  BaseReferences<_$AppDatabase, $WareTable, WareData>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WareTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WareTable,
      WareData,
      $$WareTableFilterComposer,
      $$WareTableOrderingComposer,
      $$WareTableAnnotationComposer,
      $$WareTableCreateCompanionBuilder,
      $$WareTableUpdateCompanionBuilder,
      (WareData, BaseReferences<_$AppDatabase, $WareTable, WareData>),
      WareData,
      PrefetchHooks Function()
    >;
typedef $$PayTableCreateCompanionBuilder = PayCompanion Function({
  required String uuid,
  required DateTime date,
  Value<String?> personUuid,
  required String payMethod,
  required int amount,
  Value<String?> desc,
  required String type,
  Value<String?> chequeUuid,
  Value<DateTime?> createdAt,
  Value<DateTime?> updatedAt,
  Value<String> syncStatus,
  Value<int> rowid,
});
typedef $$PayTableUpdateCompanionBuilder = PayCompanion Function({
  Value<String> uuid,
  Value<DateTime> date,
  Value<String?> personUuid,
  Value<String> payMethod,
  Value<int> amount,
  Value<String?> desc,
  Value<String> type,
  Value<String?> chequeUuid,
  Value<DateTime?> createdAt,
  Value<DateTime?> updatedAt,
  Value<String> syncStatus,
  Value<int> rowid,
});

class $$PayTableFilterComposer extends Composer<_$AppDatabase, $PayTable> {
  $$PayTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get personUuid => $composableBuilder(
    column: $table.personUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payMethod => $composableBuilder(
    column: $table.payMethod,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get desc => $composableBuilder(
    column: $table.desc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get chequeUuid => $composableBuilder(
    column: $table.chequeUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PayTableOrderingComposer extends Composer<_$AppDatabase, $PayTable> {
  $$PayTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get personUuid => $composableBuilder(
    column: $table.personUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payMethod => $composableBuilder(
    column: $table.payMethod,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get desc => $composableBuilder(
    column: $table.desc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get chequeUuid => $composableBuilder(
    column: $table.chequeUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PayTableAnnotationComposer extends Composer<_$AppDatabase, $PayTable> {
  $$PayTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get personUuid => $composableBuilder(
    column: $table.personUuid,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payMethod =>
      $composableBuilder(column: $table.payMethod, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get desc =>
      $composableBuilder(column: $table.desc, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get chequeUuid => $composableBuilder(
    column: $table.chequeUuid,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );
}

class $$PayTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PayTable,
          PayData,
          $$PayTableFilterComposer,
          $$PayTableOrderingComposer,
          $$PayTableAnnotationComposer,
          $$PayTableCreateCompanionBuilder,
          $$PayTableUpdateCompanionBuilder,
          (PayData, BaseReferences<_$AppDatabase, $PayTable, PayData>),
          PayData,
          PrefetchHooks Function()
        > {
  $$PayTableTableManager(_$AppDatabase db, $PayTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PayTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PayTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PayTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<String?> personUuid = const Value.absent(),
                Value<String> payMethod = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<String?> desc = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String?> chequeUuid = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PayCompanion(
                uuid: uuid,
                date: date,
                personUuid: personUuid,
                payMethod: payMethod,
                amount: amount,
                desc: desc,
                type: type,
                chequeUuid: chequeUuid,
                createdAt: createdAt,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String uuid,
                required DateTime date,
                Value<String?> personUuid = const Value.absent(),
                required String payMethod,
                required int amount,
                Value<String?> desc = const Value.absent(),
                required String type,
                Value<String?> chequeUuid = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PayCompanion.insert(
                uuid: uuid,
                date: date,
                personUuid: personUuid,
                payMethod: payMethod,
                amount: amount,
                desc: desc,
                type: type,
                chequeUuid: chequeUuid,
                createdAt: createdAt,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PayTable, PayData>(table),
                  BaseReferences<_$AppDatabase, $PayTable, PayData>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PayTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PayTable,
      PayData,
      $$PayTableFilterComposer,
      $$PayTableOrderingComposer,
      $$PayTableAnnotationComposer,
      $$PayTableCreateCompanionBuilder,
      $$PayTableUpdateCompanionBuilder,
      (PayData, BaseReferences<_$AppDatabase, $PayTable, PayData>),
      PayData,
      PrefetchHooks Function()
    >;
typedef $$ChequeTableCreateCompanionBuilder = ChequeCompanion Function({
  required String uuid,
  required DateTime date,
  Value<String?> code,
  Value<String?> bank,
  Value<int?> bankCode,
  required String owner,
  Value<String?> receiver,
  Value<String?> receiverCode,
  required int amount,
  required String status,
  Value<String?> serie,
  Value<String?> sayad,
  Value<bool> sentBank,
  Value<bool> isRegistered,
  Value<DateTime?> createdAt,
  Value<DateTime?> updatedAt,
  Value<String> syncStatus,
  Value<int> rowid,
});
typedef $$ChequeTableUpdateCompanionBuilder = ChequeCompanion Function({
  Value<String> uuid,
  Value<DateTime> date,
  Value<String?> code,
  Value<String?> bank,
  Value<int?> bankCode,
  Value<String> owner,
  Value<String?> receiver,
  Value<String?> receiverCode,
  Value<int> amount,
  Value<String> status,
  Value<String?> serie,
  Value<String?> sayad,
  Value<bool> sentBank,
  Value<bool> isRegistered,
  Value<DateTime?> createdAt,
  Value<DateTime?> updatedAt,
  Value<String> syncStatus,
  Value<int> rowid,
});

class $$ChequeTableFilterComposer
    extends Composer<_$AppDatabase, $ChequeTable> {
  $$ChequeTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bank => $composableBuilder(
    column: $table.bank,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bankCode => $composableBuilder(
    column: $table.bankCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get receiver => $composableBuilder(
    column: $table.receiver,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get receiverCode => $composableBuilder(
    column: $table.receiverCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serie => $composableBuilder(
    column: $table.serie,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sayad => $composableBuilder(
    column: $table.sayad,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get sentBank => $composableBuilder(
    column: $table.sentBank,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isRegistered => $composableBuilder(
    column: $table.isRegistered,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ChequeTableOrderingComposer
    extends Composer<_$AppDatabase, $ChequeTable> {
  $$ChequeTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bank => $composableBuilder(
    column: $table.bank,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bankCode => $composableBuilder(
    column: $table.bankCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get receiver => $composableBuilder(
    column: $table.receiver,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get receiverCode => $composableBuilder(
    column: $table.receiverCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serie => $composableBuilder(
    column: $table.serie,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sayad => $composableBuilder(
    column: $table.sayad,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get sentBank => $composableBuilder(
    column: $table.sentBank,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isRegistered => $composableBuilder(
    column: $table.isRegistered,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ChequeTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChequeTable> {
  $$ChequeTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get bank =>
      $composableBuilder(column: $table.bank, builder: (column) => column);

  GeneratedColumn<int> get bankCode =>
      $composableBuilder(column: $table.bankCode, builder: (column) => column);

  GeneratedColumn<String> get owner =>
      $composableBuilder(column: $table.owner, builder: (column) => column);

  GeneratedColumn<String> get receiver =>
      $composableBuilder(column: $table.receiver, builder: (column) => column);

  GeneratedColumn<String> get receiverCode => $composableBuilder(
    column: $table.receiverCode,
    builder: (column) => column,
  );

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get serie =>
      $composableBuilder(column: $table.serie, builder: (column) => column);

  GeneratedColumn<String> get sayad =>
      $composableBuilder(column: $table.sayad, builder: (column) => column);

  GeneratedColumn<bool> get sentBank =>
      $composableBuilder(column: $table.sentBank, builder: (column) => column);

  GeneratedColumn<bool> get isRegistered => $composableBuilder(
    column: $table.isRegistered,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );
}

class $$ChequeTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChequeTable,
          ChequeData,
          $$ChequeTableFilterComposer,
          $$ChequeTableOrderingComposer,
          $$ChequeTableAnnotationComposer,
          $$ChequeTableCreateCompanionBuilder,
          $$ChequeTableUpdateCompanionBuilder,
          (ChequeData, BaseReferences<_$AppDatabase, $ChequeTable, ChequeData>),
          ChequeData,
          PrefetchHooks Function()
        > {
  $$ChequeTableTableManager(_$AppDatabase db, $ChequeTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChequeTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChequeTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChequeTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<String?> code = const Value.absent(),
                Value<String?> bank = const Value.absent(),
                Value<int?> bankCode = const Value.absent(),
                Value<String> owner = const Value.absent(),
                Value<String?> receiver = const Value.absent(),
                Value<String?> receiverCode = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String?> serie = const Value.absent(),
                Value<String?> sayad = const Value.absent(),
                Value<bool> sentBank = const Value.absent(),
                Value<bool> isRegistered = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChequeCompanion(
                uuid: uuid,
                date: date,
                code: code,
                bank: bank,
                bankCode: bankCode,
                owner: owner,
                receiver: receiver,
                receiverCode: receiverCode,
                amount: amount,
                status: status,
                serie: serie,
                sayad: sayad,
                sentBank: sentBank,
                isRegistered: isRegistered,
                createdAt: createdAt,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String uuid,
                required DateTime date,
                Value<String?> code = const Value.absent(),
                Value<String?> bank = const Value.absent(),
                Value<int?> bankCode = const Value.absent(),
                required String owner,
                Value<String?> receiver = const Value.absent(),
                Value<String?> receiverCode = const Value.absent(),
                required int amount,
                required String status,
                Value<String?> serie = const Value.absent(),
                Value<String?> sayad = const Value.absent(),
                Value<bool> sentBank = const Value.absent(),
                Value<bool> isRegistered = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ChequeCompanion.insert(
                uuid: uuid,
                date: date,
                code: code,
                bank: bank,
                bankCode: bankCode,
                owner: owner,
                receiver: receiver,
                receiverCode: receiverCode,
                amount: amount,
                status: status,
                serie: serie,
                sayad: sayad,
                sentBank: sentBank,
                isRegistered: isRegistered,
                createdAt: createdAt,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ChequeTable, ChequeData>(table),
                  BaseReferences<_$AppDatabase, $ChequeTable, ChequeData>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ChequeTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChequeTable,
      ChequeData,
      $$ChequeTableFilterComposer,
      $$ChequeTableOrderingComposer,
      $$ChequeTableAnnotationComposer,
      $$ChequeTableCreateCompanionBuilder,
      $$ChequeTableUpdateCompanionBuilder,
      (ChequeData, BaseReferences<_$AppDatabase, $ChequeTable, ChequeData>),
      ChequeData,
      PrefetchHooks Function()
    >;
typedef $$WareHouseTableCreateCompanionBuilder = WareHouseCompanion Function({
  required String uuid,
  required String name,
  required String description,
  required int costs,
  Value<DateTime?> createdAt,
  Value<DateTime?> updatedAt,
  Value<String> syncStatus,
  Value<int> rowid,
});
typedef $$WareHouseTableUpdateCompanionBuilder = WareHouseCompanion Function({
  Value<String> uuid,
  Value<String> name,
  Value<String> description,
  Value<int> costs,
  Value<DateTime?> createdAt,
  Value<DateTime?> updatedAt,
  Value<String> syncStatus,
  Value<int> rowid,
});

class $$WareHouseTableFilterComposer
    extends Composer<_$AppDatabase, $WareHouseTable> {
  $$WareHouseTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get costs => $composableBuilder(
    column: $table.costs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WareHouseTableOrderingComposer
    extends Composer<_$AppDatabase, $WareHouseTable> {
  $$WareHouseTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get costs => $composableBuilder(
    column: $table.costs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WareHouseTableAnnotationComposer
    extends Composer<_$AppDatabase, $WareHouseTable> {
  $$WareHouseTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<int> get costs =>
      $composableBuilder(column: $table.costs, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );
}

class $$WareHouseTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WareHouseTable,
          WareHouseData,
          $$WareHouseTableFilterComposer,
          $$WareHouseTableOrderingComposer,
          $$WareHouseTableAnnotationComposer,
          $$WareHouseTableCreateCompanionBuilder,
          $$WareHouseTableUpdateCompanionBuilder,
          (
            WareHouseData,
            BaseReferences<_$AppDatabase, $WareHouseTable, WareHouseData>,
          ),
          WareHouseData,
          PrefetchHooks Function()
        > {
  $$WareHouseTableTableManager(_$AppDatabase db, $WareHouseTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WareHouseTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WareHouseTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WareHouseTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<int> costs = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WareHouseCompanion(
                uuid: uuid,
                name: name,
                description: description,
                costs: costs,
                createdAt: createdAt,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String uuid,
                required String name,
                required String description,
                required int costs,
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WareHouseCompanion.insert(
                uuid: uuid,
                name: name,
                description: description,
                costs: costs,
                createdAt: createdAt,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WareHouseTable, WareHouseData>(table),
                  BaseReferences<_$AppDatabase, $WareHouseTable, WareHouseData>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WareHouseTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WareHouseTable,
      WareHouseData,
      $$WareHouseTableFilterComposer,
      $$WareHouseTableOrderingComposer,
      $$WareHouseTableAnnotationComposer,
      $$WareHouseTableCreateCompanionBuilder,
      $$WareHouseTableUpdateCompanionBuilder,
      (
        WareHouseData,
        BaseReferences<_$AppDatabase, $WareHouseTable, WareHouseData>,
      ),
      WareHouseData,
      PrefetchHooks Function()
    >;
typedef $$SummaryTableCreateCompanionBuilder = SummaryCompanion Function({
  required String personUuid,
  Value<int> totalSell,
  Value<int> totalDiscount,
  Value<int> sellCount,
  Value<DateTime?> lastSell,
  Value<int> notDeliveredWeight,
  Value<int> notDeliveredAmount,
  Value<int> totalReceive,
  Value<DateTime?> lastReceiveDate,
  Value<int> lastReceiveAmount,
  Value<int> receiveChequeCount,
  Value<int> totalReceiveCheque,
  Value<int> totalBuy,
  Value<DateTime?> lastBuy,
  Value<int> totalPay,
  Value<DateTime?> lastPayDate,
  Value<int> lastPayAmount,
  Value<int> payChequeCount,
  Value<int> totalPayCheque,
  Value<int> remain,
  Value<int> rowid,
});
typedef $$SummaryTableUpdateCompanionBuilder = SummaryCompanion Function({
  Value<String> personUuid,
  Value<int> totalSell,
  Value<int> totalDiscount,
  Value<int> sellCount,
  Value<DateTime?> lastSell,
  Value<int> notDeliveredWeight,
  Value<int> notDeliveredAmount,
  Value<int> totalReceive,
  Value<DateTime?> lastReceiveDate,
  Value<int> lastReceiveAmount,
  Value<int> receiveChequeCount,
  Value<int> totalReceiveCheque,
  Value<int> totalBuy,
  Value<DateTime?> lastBuy,
  Value<int> totalPay,
  Value<DateTime?> lastPayDate,
  Value<int> lastPayAmount,
  Value<int> payChequeCount,
  Value<int> totalPayCheque,
  Value<int> remain,
  Value<int> rowid,
});

class $$SummaryTableFilterComposer
    extends Composer<_$AppDatabase, $SummaryTable> {
  $$SummaryTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get personUuid => $composableBuilder(
    column: $table.personUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalSell => $composableBuilder(
    column: $table.totalSell,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalDiscount => $composableBuilder(
    column: $table.totalDiscount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sellCount => $composableBuilder(
    column: $table.sellCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSell => $composableBuilder(
    column: $table.lastSell,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get notDeliveredWeight => $composableBuilder(
    column: $table.notDeliveredWeight,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get notDeliveredAmount => $composableBuilder(
    column: $table.notDeliveredAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalReceive => $composableBuilder(
    column: $table.totalReceive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastReceiveDate => $composableBuilder(
    column: $table.lastReceiveDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastReceiveAmount => $composableBuilder(
    column: $table.lastReceiveAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get receiveChequeCount => $composableBuilder(
    column: $table.receiveChequeCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalReceiveCheque => $composableBuilder(
    column: $table.totalReceiveCheque,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalBuy => $composableBuilder(
    column: $table.totalBuy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastBuy => $composableBuilder(
    column: $table.lastBuy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalPay => $composableBuilder(
    column: $table.totalPay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastPayDate => $composableBuilder(
    column: $table.lastPayDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastPayAmount => $composableBuilder(
    column: $table.lastPayAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get payChequeCount => $composableBuilder(
    column: $table.payChequeCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalPayCheque => $composableBuilder(
    column: $table.totalPayCheque,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get remain => $composableBuilder(
    column: $table.remain,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SummaryTableOrderingComposer
    extends Composer<_$AppDatabase, $SummaryTable> {
  $$SummaryTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get personUuid => $composableBuilder(
    column: $table.personUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalSell => $composableBuilder(
    column: $table.totalSell,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalDiscount => $composableBuilder(
    column: $table.totalDiscount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sellCount => $composableBuilder(
    column: $table.sellCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSell => $composableBuilder(
    column: $table.lastSell,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get notDeliveredWeight => $composableBuilder(
    column: $table.notDeliveredWeight,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get notDeliveredAmount => $composableBuilder(
    column: $table.notDeliveredAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalReceive => $composableBuilder(
    column: $table.totalReceive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastReceiveDate => $composableBuilder(
    column: $table.lastReceiveDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastReceiveAmount => $composableBuilder(
    column: $table.lastReceiveAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get receiveChequeCount => $composableBuilder(
    column: $table.receiveChequeCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalReceiveCheque => $composableBuilder(
    column: $table.totalReceiveCheque,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalBuy => $composableBuilder(
    column: $table.totalBuy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastBuy => $composableBuilder(
    column: $table.lastBuy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalPay => $composableBuilder(
    column: $table.totalPay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastPayDate => $composableBuilder(
    column: $table.lastPayDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastPayAmount => $composableBuilder(
    column: $table.lastPayAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get payChequeCount => $composableBuilder(
    column: $table.payChequeCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalPayCheque => $composableBuilder(
    column: $table.totalPayCheque,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get remain => $composableBuilder(
    column: $table.remain,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SummaryTableAnnotationComposer
    extends Composer<_$AppDatabase, $SummaryTable> {
  $$SummaryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get personUuid => $composableBuilder(
    column: $table.personUuid,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalSell =>
      $composableBuilder(column: $table.totalSell, builder: (column) => column);

  GeneratedColumn<int> get totalDiscount => $composableBuilder(
    column: $table.totalDiscount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sellCount =>
      $composableBuilder(column: $table.sellCount, builder: (column) => column);

  GeneratedColumn<DateTime> get lastSell =>
      $composableBuilder(column: $table.lastSell, builder: (column) => column);

  GeneratedColumn<int> get notDeliveredWeight => $composableBuilder(
    column: $table.notDeliveredWeight,
    builder: (column) => column,
  );

  GeneratedColumn<int> get notDeliveredAmount => $composableBuilder(
    column: $table.notDeliveredAmount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalReceive => $composableBuilder(
    column: $table.totalReceive,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastReceiveDate => $composableBuilder(
    column: $table.lastReceiveDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastReceiveAmount => $composableBuilder(
    column: $table.lastReceiveAmount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get receiveChequeCount => $composableBuilder(
    column: $table.receiveChequeCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalReceiveCheque => $composableBuilder(
    column: $table.totalReceiveCheque,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalBuy =>
      $composableBuilder(column: $table.totalBuy, builder: (column) => column);

  GeneratedColumn<DateTime> get lastBuy =>
      $composableBuilder(column: $table.lastBuy, builder: (column) => column);

  GeneratedColumn<int> get totalPay =>
      $composableBuilder(column: $table.totalPay, builder: (column) => column);

  GeneratedColumn<DateTime> get lastPayDate => $composableBuilder(
    column: $table.lastPayDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastPayAmount => $composableBuilder(
    column: $table.lastPayAmount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get payChequeCount => $composableBuilder(
    column: $table.payChequeCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalPayCheque => $composableBuilder(
    column: $table.totalPayCheque,
    builder: (column) => column,
  );

  GeneratedColumn<int> get remain =>
      $composableBuilder(column: $table.remain, builder: (column) => column);
}

class $$SummaryTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SummaryTable,
          SummaryData,
          $$SummaryTableFilterComposer,
          $$SummaryTableOrderingComposer,
          $$SummaryTableAnnotationComposer,
          $$SummaryTableCreateCompanionBuilder,
          $$SummaryTableUpdateCompanionBuilder,
          (
            SummaryData,
            BaseReferences<_$AppDatabase, $SummaryTable, SummaryData>,
          ),
          SummaryData,
          PrefetchHooks Function()
        > {
  $$SummaryTableTableManager(_$AppDatabase db, $SummaryTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SummaryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SummaryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SummaryTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> personUuid = const Value.absent(),
                Value<int> totalSell = const Value.absent(),
                Value<int> totalDiscount = const Value.absent(),
                Value<int> sellCount = const Value.absent(),
                Value<DateTime?> lastSell = const Value.absent(),
                Value<int> notDeliveredWeight = const Value.absent(),
                Value<int> notDeliveredAmount = const Value.absent(),
                Value<int> totalReceive = const Value.absent(),
                Value<DateTime?> lastReceiveDate = const Value.absent(),
                Value<int> lastReceiveAmount = const Value.absent(),
                Value<int> receiveChequeCount = const Value.absent(),
                Value<int> totalReceiveCheque = const Value.absent(),
                Value<int> totalBuy = const Value.absent(),
                Value<DateTime?> lastBuy = const Value.absent(),
                Value<int> totalPay = const Value.absent(),
                Value<DateTime?> lastPayDate = const Value.absent(),
                Value<int> lastPayAmount = const Value.absent(),
                Value<int> payChequeCount = const Value.absent(),
                Value<int> totalPayCheque = const Value.absent(),
                Value<int> remain = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SummaryCompanion(
                personUuid: personUuid,
                totalSell: totalSell,
                totalDiscount: totalDiscount,
                sellCount: sellCount,
                lastSell: lastSell,
                notDeliveredWeight: notDeliveredWeight,
                notDeliveredAmount: notDeliveredAmount,
                totalReceive: totalReceive,
                lastReceiveDate: lastReceiveDate,
                lastReceiveAmount: lastReceiveAmount,
                receiveChequeCount: receiveChequeCount,
                totalReceiveCheque: totalReceiveCheque,
                totalBuy: totalBuy,
                lastBuy: lastBuy,
                totalPay: totalPay,
                lastPayDate: lastPayDate,
                lastPayAmount: lastPayAmount,
                payChequeCount: payChequeCount,
                totalPayCheque: totalPayCheque,
                remain: remain,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String personUuid,
                Value<int> totalSell = const Value.absent(),
                Value<int> totalDiscount = const Value.absent(),
                Value<int> sellCount = const Value.absent(),
                Value<DateTime?> lastSell = const Value.absent(),
                Value<int> notDeliveredWeight = const Value.absent(),
                Value<int> notDeliveredAmount = const Value.absent(),
                Value<int> totalReceive = const Value.absent(),
                Value<DateTime?> lastReceiveDate = const Value.absent(),
                Value<int> lastReceiveAmount = const Value.absent(),
                Value<int> receiveChequeCount = const Value.absent(),
                Value<int> totalReceiveCheque = const Value.absent(),
                Value<int> totalBuy = const Value.absent(),
                Value<DateTime?> lastBuy = const Value.absent(),
                Value<int> totalPay = const Value.absent(),
                Value<DateTime?> lastPayDate = const Value.absent(),
                Value<int> lastPayAmount = const Value.absent(),
                Value<int> payChequeCount = const Value.absent(),
                Value<int> totalPayCheque = const Value.absent(),
                Value<int> remain = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SummaryCompanion.insert(
                personUuid: personUuid,
                totalSell: totalSell,
                totalDiscount: totalDiscount,
                sellCount: sellCount,
                lastSell: lastSell,
                notDeliveredWeight: notDeliveredWeight,
                notDeliveredAmount: notDeliveredAmount,
                totalReceive: totalReceive,
                lastReceiveDate: lastReceiveDate,
                lastReceiveAmount: lastReceiveAmount,
                receiveChequeCount: receiveChequeCount,
                totalReceiveCheque: totalReceiveCheque,
                totalBuy: totalBuy,
                lastBuy: lastBuy,
                totalPay: totalPay,
                lastPayDate: lastPayDate,
                lastPayAmount: lastPayAmount,
                payChequeCount: payChequeCount,
                totalPayCheque: totalPayCheque,
                remain: remain,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SummaryTable, SummaryData>(table),
                  BaseReferences<_$AppDatabase, $SummaryTable, SummaryData>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SummaryTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SummaryTable,
      SummaryData,
      $$SummaryTableFilterComposer,
      $$SummaryTableOrderingComposer,
      $$SummaryTableAnnotationComposer,
      $$SummaryTableCreateCompanionBuilder,
      $$SummaryTableUpdateCompanionBuilder,
      (SummaryData, BaseReferences<_$AppDatabase, $SummaryTable, SummaryData>),
      SummaryData,
      PrefetchHooks Function()
    >;
typedef $$MonthlyReportTableCreateCompanionBuilder =
    MonthlyReportCompanion Function({
      Value<int> month,
      Value<int> year,
      Value<int> totalSell,
      Value<int> totalSellAmount,
      Value<int> totalDiscount,
      Value<int> sellCount,
      Value<int> customerCount,
      Value<DateTime?> lastSell,
      Value<int> notDeliveredWeight,
      Value<int> notDeliveredAmount,
      Value<int> totalReceive,
      Value<DateTime?> lastReceiveDate,
      Value<int> lastReceiveAmount,
      Value<int> receiveChequeCount,
      Value<int> totalReceiveCheque,
      Value<int> totalBuy,
      Value<DateTime?> lastBuy,
      Value<int> totalPay,
      Value<DateTime?> lastPayDate,
      Value<int> lastPayAmount,
      Value<int> payChequeCount,
      Value<int> totalPayCheque,
      Value<int> benefit,
      Value<int> sumDebts,
      Value<int> sumCredits,
      Value<int> bankBalance,
      Value<DateTime?> bankBalanceDate,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$MonthlyReportTableUpdateCompanionBuilder =
    MonthlyReportCompanion Function({
      Value<int> month,
      Value<int> year,
      Value<int> totalSell,
      Value<int> totalSellAmount,
      Value<int> totalDiscount,
      Value<int> sellCount,
      Value<int> customerCount,
      Value<DateTime?> lastSell,
      Value<int> notDeliveredWeight,
      Value<int> notDeliveredAmount,
      Value<int> totalReceive,
      Value<DateTime?> lastReceiveDate,
      Value<int> lastReceiveAmount,
      Value<int> receiveChequeCount,
      Value<int> totalReceiveCheque,
      Value<int> totalBuy,
      Value<DateTime?> lastBuy,
      Value<int> totalPay,
      Value<DateTime?> lastPayDate,
      Value<int> lastPayAmount,
      Value<int> payChequeCount,
      Value<int> totalPayCheque,
      Value<int> benefit,
      Value<int> sumDebts,
      Value<int> sumCredits,
      Value<int> bankBalance,
      Value<DateTime?> bankBalanceDate,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$MonthlyReportTableFilterComposer
    extends Composer<_$AppDatabase, $MonthlyReportTable> {
  $$MonthlyReportTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get month => $composableBuilder(
    column: $table.month,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalSell => $composableBuilder(
    column: $table.totalSell,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalSellAmount => $composableBuilder(
    column: $table.totalSellAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalDiscount => $composableBuilder(
    column: $table.totalDiscount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sellCount => $composableBuilder(
    column: $table.sellCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get customerCount => $composableBuilder(
    column: $table.customerCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastSell => $composableBuilder(
    column: $table.lastSell,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get notDeliveredWeight => $composableBuilder(
    column: $table.notDeliveredWeight,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get notDeliveredAmount => $composableBuilder(
    column: $table.notDeliveredAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalReceive => $composableBuilder(
    column: $table.totalReceive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastReceiveDate => $composableBuilder(
    column: $table.lastReceiveDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastReceiveAmount => $composableBuilder(
    column: $table.lastReceiveAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get receiveChequeCount => $composableBuilder(
    column: $table.receiveChequeCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalReceiveCheque => $composableBuilder(
    column: $table.totalReceiveCheque,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalBuy => $composableBuilder(
    column: $table.totalBuy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastBuy => $composableBuilder(
    column: $table.lastBuy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalPay => $composableBuilder(
    column: $table.totalPay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastPayDate => $composableBuilder(
    column: $table.lastPayDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastPayAmount => $composableBuilder(
    column: $table.lastPayAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get payChequeCount => $composableBuilder(
    column: $table.payChequeCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalPayCheque => $composableBuilder(
    column: $table.totalPayCheque,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get benefit => $composableBuilder(
    column: $table.benefit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sumDebts => $composableBuilder(
    column: $table.sumDebts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sumCredits => $composableBuilder(
    column: $table.sumCredits,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bankBalance => $composableBuilder(
    column: $table.bankBalance,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get bankBalanceDate => $composableBuilder(
    column: $table.bankBalanceDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MonthlyReportTableOrderingComposer
    extends Composer<_$AppDatabase, $MonthlyReportTable> {
  $$MonthlyReportTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get month => $composableBuilder(
    column: $table.month,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get year => $composableBuilder(
    column: $table.year,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalSell => $composableBuilder(
    column: $table.totalSell,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalSellAmount => $composableBuilder(
    column: $table.totalSellAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalDiscount => $composableBuilder(
    column: $table.totalDiscount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sellCount => $composableBuilder(
    column: $table.sellCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get customerCount => $composableBuilder(
    column: $table.customerCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastSell => $composableBuilder(
    column: $table.lastSell,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get notDeliveredWeight => $composableBuilder(
    column: $table.notDeliveredWeight,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get notDeliveredAmount => $composableBuilder(
    column: $table.notDeliveredAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalReceive => $composableBuilder(
    column: $table.totalReceive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastReceiveDate => $composableBuilder(
    column: $table.lastReceiveDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastReceiveAmount => $composableBuilder(
    column: $table.lastReceiveAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get receiveChequeCount => $composableBuilder(
    column: $table.receiveChequeCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalReceiveCheque => $composableBuilder(
    column: $table.totalReceiveCheque,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalBuy => $composableBuilder(
    column: $table.totalBuy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastBuy => $composableBuilder(
    column: $table.lastBuy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalPay => $composableBuilder(
    column: $table.totalPay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastPayDate => $composableBuilder(
    column: $table.lastPayDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastPayAmount => $composableBuilder(
    column: $table.lastPayAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get payChequeCount => $composableBuilder(
    column: $table.payChequeCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalPayCheque => $composableBuilder(
    column: $table.totalPayCheque,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get benefit => $composableBuilder(
    column: $table.benefit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sumDebts => $composableBuilder(
    column: $table.sumDebts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sumCredits => $composableBuilder(
    column: $table.sumCredits,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bankBalance => $composableBuilder(
    column: $table.bankBalance,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get bankBalanceDate => $composableBuilder(
    column: $table.bankBalanceDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MonthlyReportTableAnnotationComposer
    extends Composer<_$AppDatabase, $MonthlyReportTable> {
  $$MonthlyReportTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get month =>
      $composableBuilder(column: $table.month, builder: (column) => column);

  GeneratedColumn<int> get year =>
      $composableBuilder(column: $table.year, builder: (column) => column);

  GeneratedColumn<int> get totalSell =>
      $composableBuilder(column: $table.totalSell, builder: (column) => column);

  GeneratedColumn<int> get totalSellAmount => $composableBuilder(
    column: $table.totalSellAmount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalDiscount => $composableBuilder(
    column: $table.totalDiscount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sellCount =>
      $composableBuilder(column: $table.sellCount, builder: (column) => column);

  GeneratedColumn<int> get customerCount => $composableBuilder(
    column: $table.customerCount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastSell =>
      $composableBuilder(column: $table.lastSell, builder: (column) => column);

  GeneratedColumn<int> get notDeliveredWeight => $composableBuilder(
    column: $table.notDeliveredWeight,
    builder: (column) => column,
  );

  GeneratedColumn<int> get notDeliveredAmount => $composableBuilder(
    column: $table.notDeliveredAmount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalReceive => $composableBuilder(
    column: $table.totalReceive,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastReceiveDate => $composableBuilder(
    column: $table.lastReceiveDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastReceiveAmount => $composableBuilder(
    column: $table.lastReceiveAmount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get receiveChequeCount => $composableBuilder(
    column: $table.receiveChequeCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalReceiveCheque => $composableBuilder(
    column: $table.totalReceiveCheque,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalBuy =>
      $composableBuilder(column: $table.totalBuy, builder: (column) => column);

  GeneratedColumn<DateTime> get lastBuy =>
      $composableBuilder(column: $table.lastBuy, builder: (column) => column);

  GeneratedColumn<int> get totalPay =>
      $composableBuilder(column: $table.totalPay, builder: (column) => column);

  GeneratedColumn<DateTime> get lastPayDate => $composableBuilder(
    column: $table.lastPayDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastPayAmount => $composableBuilder(
    column: $table.lastPayAmount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get payChequeCount => $composableBuilder(
    column: $table.payChequeCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalPayCheque => $composableBuilder(
    column: $table.totalPayCheque,
    builder: (column) => column,
  );

  GeneratedColumn<int> get benefit =>
      $composableBuilder(column: $table.benefit, builder: (column) => column);

  GeneratedColumn<int> get sumDebts =>
      $composableBuilder(column: $table.sumDebts, builder: (column) => column);

  GeneratedColumn<int> get sumCredits => $composableBuilder(
    column: $table.sumCredits,
    builder: (column) => column,
  );

  GeneratedColumn<int> get bankBalance => $composableBuilder(
    column: $table.bankBalance,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get bankBalanceDate => $composableBuilder(
    column: $table.bankBalanceDate,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$MonthlyReportTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MonthlyReportTable,
          MonthlyReportData,
          $$MonthlyReportTableFilterComposer,
          $$MonthlyReportTableOrderingComposer,
          $$MonthlyReportTableAnnotationComposer,
          $$MonthlyReportTableCreateCompanionBuilder,
          $$MonthlyReportTableUpdateCompanionBuilder,
          (
            MonthlyReportData,
            BaseReferences<
              _$AppDatabase,
              $MonthlyReportTable,
              MonthlyReportData
            >,
          ),
          MonthlyReportData,
          PrefetchHooks Function()
        > {
  $$MonthlyReportTableTableManager(_$AppDatabase db, $MonthlyReportTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MonthlyReportTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MonthlyReportTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MonthlyReportTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> month = const Value.absent(),
                Value<int> year = const Value.absent(),
                Value<int> totalSell = const Value.absent(),
                Value<int> totalSellAmount = const Value.absent(),
                Value<int> totalDiscount = const Value.absent(),
                Value<int> sellCount = const Value.absent(),
                Value<int> customerCount = const Value.absent(),
                Value<DateTime?> lastSell = const Value.absent(),
                Value<int> notDeliveredWeight = const Value.absent(),
                Value<int> notDeliveredAmount = const Value.absent(),
                Value<int> totalReceive = const Value.absent(),
                Value<DateTime?> lastReceiveDate = const Value.absent(),
                Value<int> lastReceiveAmount = const Value.absent(),
                Value<int> receiveChequeCount = const Value.absent(),
                Value<int> totalReceiveCheque = const Value.absent(),
                Value<int> totalBuy = const Value.absent(),
                Value<DateTime?> lastBuy = const Value.absent(),
                Value<int> totalPay = const Value.absent(),
                Value<DateTime?> lastPayDate = const Value.absent(),
                Value<int> lastPayAmount = const Value.absent(),
                Value<int> payChequeCount = const Value.absent(),
                Value<int> totalPayCheque = const Value.absent(),
                Value<int> benefit = const Value.absent(),
                Value<int> sumDebts = const Value.absent(),
                Value<int> sumCredits = const Value.absent(),
                Value<int> bankBalance = const Value.absent(),
                Value<DateTime?> bankBalanceDate = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MonthlyReportCompanion(
                month: month,
                year: year,
                totalSell: totalSell,
                totalSellAmount: totalSellAmount,
                totalDiscount: totalDiscount,
                sellCount: sellCount,
                customerCount: customerCount,
                lastSell: lastSell,
                notDeliveredWeight: notDeliveredWeight,
                notDeliveredAmount: notDeliveredAmount,
                totalReceive: totalReceive,
                lastReceiveDate: lastReceiveDate,
                lastReceiveAmount: lastReceiveAmount,
                receiveChequeCount: receiveChequeCount,
                totalReceiveCheque: totalReceiveCheque,
                totalBuy: totalBuy,
                lastBuy: lastBuy,
                totalPay: totalPay,
                lastPayDate: lastPayDate,
                lastPayAmount: lastPayAmount,
                payChequeCount: payChequeCount,
                totalPayCheque: totalPayCheque,
                benefit: benefit,
                sumDebts: sumDebts,
                sumCredits: sumCredits,
                bankBalance: bankBalance,
                bankBalanceDate: bankBalanceDate,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<int> month = const Value.absent(),
                Value<int> year = const Value.absent(),
                Value<int> totalSell = const Value.absent(),
                Value<int> totalSellAmount = const Value.absent(),
                Value<int> totalDiscount = const Value.absent(),
                Value<int> sellCount = const Value.absent(),
                Value<int> customerCount = const Value.absent(),
                Value<DateTime?> lastSell = const Value.absent(),
                Value<int> notDeliveredWeight = const Value.absent(),
                Value<int> notDeliveredAmount = const Value.absent(),
                Value<int> totalReceive = const Value.absent(),
                Value<DateTime?> lastReceiveDate = const Value.absent(),
                Value<int> lastReceiveAmount = const Value.absent(),
                Value<int> receiveChequeCount = const Value.absent(),
                Value<int> totalReceiveCheque = const Value.absent(),
                Value<int> totalBuy = const Value.absent(),
                Value<DateTime?> lastBuy = const Value.absent(),
                Value<int> totalPay = const Value.absent(),
                Value<DateTime?> lastPayDate = const Value.absent(),
                Value<int> lastPayAmount = const Value.absent(),
                Value<int> payChequeCount = const Value.absent(),
                Value<int> totalPayCheque = const Value.absent(),
                Value<int> benefit = const Value.absent(),
                Value<int> sumDebts = const Value.absent(),
                Value<int> sumCredits = const Value.absent(),
                Value<int> bankBalance = const Value.absent(),
                Value<DateTime?> bankBalanceDate = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MonthlyReportCompanion.insert(
                month: month,
                year: year,
                totalSell: totalSell,
                totalSellAmount: totalSellAmount,
                totalDiscount: totalDiscount,
                sellCount: sellCount,
                customerCount: customerCount,
                lastSell: lastSell,
                notDeliveredWeight: notDeliveredWeight,
                notDeliveredAmount: notDeliveredAmount,
                totalReceive: totalReceive,
                lastReceiveDate: lastReceiveDate,
                lastReceiveAmount: lastReceiveAmount,
                receiveChequeCount: receiveChequeCount,
                totalReceiveCheque: totalReceiveCheque,
                totalBuy: totalBuy,
                lastBuy: lastBuy,
                totalPay: totalPay,
                lastPayDate: lastPayDate,
                lastPayAmount: lastPayAmount,
                payChequeCount: payChequeCount,
                totalPayCheque: totalPayCheque,
                benefit: benefit,
                sumDebts: sumDebts,
                sumCredits: sumCredits,
                bankBalance: bankBalance,
                bankBalanceDate: bankBalanceDate,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MonthlyReportTable, MonthlyReportData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $MonthlyReportTable,
                    MonthlyReportData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MonthlyReportTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MonthlyReportTable,
      MonthlyReportData,
      $$MonthlyReportTableFilterComposer,
      $$MonthlyReportTableOrderingComposer,
      $$MonthlyReportTableAnnotationComposer,
      $$MonthlyReportTableCreateCompanionBuilder,
      $$MonthlyReportTableUpdateCompanionBuilder,
      (
        MonthlyReportData,
        BaseReferences<_$AppDatabase, $MonthlyReportTable, MonthlyReportData>,
      ),
      MonthlyReportData,
      PrefetchHooks Function()
    >;
typedef $$BankTableCreateCompanionBuilder = BankCompanion Function({
  required String uuid,
  required String name,
  required String sender,
  required String balanceKey,
  Value<String> accountNumber,
  Value<int> balance,
  Value<DateTime?> balanceDate,
  Value<DateTime?> createdAt,
  Value<DateTime?> updatedAt,
  Value<String> syncStatus,
  Value<int> rowid,
});
typedef $$BankTableUpdateCompanionBuilder = BankCompanion Function({
  Value<String> uuid,
  Value<String> name,
  Value<String> sender,
  Value<String> balanceKey,
  Value<String> accountNumber,
  Value<int> balance,
  Value<DateTime?> balanceDate,
  Value<DateTime?> createdAt,
  Value<DateTime?> updatedAt,
  Value<String> syncStatus,
  Value<int> rowid,
});

class $$BankTableFilterComposer extends Composer<_$AppDatabase, $BankTable> {
  $$BankTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sender => $composableBuilder(
    column: $table.sender,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get balanceKey => $composableBuilder(
    column: $table.balanceKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accountNumber => $composableBuilder(
    column: $table.accountNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get balance => $composableBuilder(
    column: $table.balance,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get balanceDate => $composableBuilder(
    column: $table.balanceDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BankTableOrderingComposer extends Composer<_$AppDatabase, $BankTable> {
  $$BankTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sender => $composableBuilder(
    column: $table.sender,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get balanceKey => $composableBuilder(
    column: $table.balanceKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accountNumber => $composableBuilder(
    column: $table.accountNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get balance => $composableBuilder(
    column: $table.balance,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get balanceDate => $composableBuilder(
    column: $table.balanceDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BankTableAnnotationComposer
    extends Composer<_$AppDatabase, $BankTable> {
  $$BankTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get sender =>
      $composableBuilder(column: $table.sender, builder: (column) => column);

  GeneratedColumn<String> get balanceKey => $composableBuilder(
    column: $table.balanceKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get accountNumber => $composableBuilder(
    column: $table.accountNumber,
    builder: (column) => column,
  );

  GeneratedColumn<int> get balance =>
      $composableBuilder(column: $table.balance, builder: (column) => column);

  GeneratedColumn<DateTime> get balanceDate => $composableBuilder(
    column: $table.balanceDate,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );
}

class $$BankTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BankTable,
          BankData,
          $$BankTableFilterComposer,
          $$BankTableOrderingComposer,
          $$BankTableAnnotationComposer,
          $$BankTableCreateCompanionBuilder,
          $$BankTableUpdateCompanionBuilder,
          (BankData, BaseReferences<_$AppDatabase, $BankTable, BankData>),
          BankData,
          PrefetchHooks Function()
        > {
  $$BankTableTableManager(_$AppDatabase db, $BankTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BankTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BankTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BankTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> sender = const Value.absent(),
                Value<String> balanceKey = const Value.absent(),
                Value<String> accountNumber = const Value.absent(),
                Value<int> balance = const Value.absent(),
                Value<DateTime?> balanceDate = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BankCompanion(
                uuid: uuid,
                name: name,
                sender: sender,
                balanceKey: balanceKey,
                accountNumber: accountNumber,
                balance: balance,
                balanceDate: balanceDate,
                createdAt: createdAt,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String uuid,
                required String name,
                required String sender,
                required String balanceKey,
                Value<String> accountNumber = const Value.absent(),
                Value<int> balance = const Value.absent(),
                Value<DateTime?> balanceDate = const Value.absent(),
                Value<DateTime?> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BankCompanion.insert(
                uuid: uuid,
                name: name,
                sender: sender,
                balanceKey: balanceKey,
                accountNumber: accountNumber,
                balance: balance,
                balanceDate: balanceDate,
                createdAt: createdAt,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BankTable, BankData>(table),
                  BaseReferences<_$AppDatabase, $BankTable, BankData>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BankTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BankTable,
      BankData,
      $$BankTableFilterComposer,
      $$BankTableOrderingComposer,
      $$BankTableAnnotationComposer,
      $$BankTableCreateCompanionBuilder,
      $$BankTableUpdateCompanionBuilder,
      (BankData, BaseReferences<_$AppDatabase, $BankTable, BankData>),
      BankData,
      PrefetchHooks Function()
    >;
typedef $$UserTableCreateCompanionBuilder = UserCompanion Function({
  required String uuid,
  required String name,
  Value<String?> token,
  Value<String?> phone,
  Value<String> syncStatus,
  Value<int> rowid,
});
typedef $$UserTableUpdateCompanionBuilder = UserCompanion Function({
  Value<String> uuid,
  Value<String> name,
  Value<String?> token,
  Value<String?> phone,
  Value<String> syncStatus,
  Value<int> rowid,
});

class $$UserTableFilterComposer extends Composer<_$AppDatabase, $UserTable> {
  $$UserTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get token => $composableBuilder(
    column: $table.token,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UserTableOrderingComposer extends Composer<_$AppDatabase, $UserTable> {
  $$UserTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get uuid => $composableBuilder(
    column: $table.uuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get token => $composableBuilder(
    column: $table.token,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UserTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserTable> {
  $$UserTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get uuid =>
      $composableBuilder(column: $table.uuid, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get token =>
      $composableBuilder(column: $table.token, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );
}

class $$UserTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UserTable,
          UserData,
          $$UserTableFilterComposer,
          $$UserTableOrderingComposer,
          $$UserTableAnnotationComposer,
          $$UserTableCreateCompanionBuilder,
          $$UserTableUpdateCompanionBuilder,
          (UserData, BaseReferences<_$AppDatabase, $UserTable, UserData>),
          UserData,
          PrefetchHooks Function()
        > {
  $$UserTableTableManager(_$AppDatabase db, $UserTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> uuid = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> token = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserCompanion(
                uuid: uuid,
                name: name,
                token: token,
                phone: phone,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String uuid,
                required String name,
                Value<String?> token = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserCompanion.insert(
                uuid: uuid,
                name: name,
                token: token,
                phone: phone,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UserTable, UserData>(table),
                  BaseReferences<_$AppDatabase, $UserTable, UserData>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UserTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UserTable,
      UserData,
      $$UserTableFilterComposer,
      $$UserTableOrderingComposer,
      $$UserTableAnnotationComposer,
      $$UserTableCreateCompanionBuilder,
      $$UserTableUpdateCompanionBuilder,
      (UserData, BaseReferences<_$AppDatabase, $UserTable, UserData>),
      UserData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$SubmitDetailTableTableManager get submitDetail =>
      $$SubmitDetailTableTableManager(_db, _db.submitDetail);
  $$SubmitTableTableManager get submit =>
      $$SubmitTableTableManager(_db, _db.submit);
  $$AppLogTableTableManager get appLog =>
      $$AppLogTableTableManager(_db, _db.appLog);
  $$FetchTableTableManager get fetch =>
      $$FetchTableTableManager(_db, _db.fetch);
  $$PersonTableTableManager get person =>
      $$PersonTableTableManager(_db, _db.person);
  $$AddressTableTableManager get address =>
      $$AddressTableTableManager(_db, _db.address);
  $$PersonRoleTableTableManager get personRole =>
      $$PersonRoleTableTableManager(_db, _db.personRole);
  $$InvoiceTableTableManager get invoice =>
      $$InvoiceTableTableManager(_db, _db.invoice);
  $$InvoiceDetailTableTableManager get invoiceDetail =>
      $$InvoiceDetailTableTableManager(_db, _db.invoiceDetail);
  $$ReturnedTableTableManager get returned =>
      $$ReturnedTableTableManager(_db, _db.returned);
  $$PhoneTableTableManager get phone =>
      $$PhoneTableTableManager(_db, _db.phone);
  $$MessageTableTableManager get message =>
      $$MessageTableTableManager(_db, _db.message);
  $$ColorTableTableManager get color =>
      $$ColorTableTableManager(_db, _db.color);
  $$FactoryTableTableManager get factory =>
      $$FactoryTableTableManager(_db, _db.factory);
  $$CategoryTableTableManager get category =>
      $$CategoryTableTableManager(_db, _db.category);
  $$CategoryColorTableTableManager get categoryColor =>
      $$CategoryColorTableTableManager(_db, _db.categoryColor);
  $$WareTableTableManager get ware => $$WareTableTableManager(_db, _db.ware);
  $$PayTableTableManager get pay => $$PayTableTableManager(_db, _db.pay);
  $$ChequeTableTableManager get cheque =>
      $$ChequeTableTableManager(_db, _db.cheque);
  $$WareHouseTableTableManager get wareHouse =>
      $$WareHouseTableTableManager(_db, _db.wareHouse);
  $$SummaryTableTableManager get summary =>
      $$SummaryTableTableManager(_db, _db.summary);
  $$MonthlyReportTableTableManager get monthlyReport =>
      $$MonthlyReportTableTableManager(_db, _db.monthlyReport);
  $$BankTableTableManager get bank => $$BankTableTableManager(_db, _db.bank);
  $$UserTableTableManager get user => $$UserTableTableManager(_db, _db.user);
}

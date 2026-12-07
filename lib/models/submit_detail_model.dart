import 'package:drift/drift.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/models/color_model.dart';
import 'package:khesht/models/person_model.dart';
import 'package:khesht/models/returned_model.dart';
import 'package:khesht/models/submit_model.dart';
import 'package:khesht/models/ware_house_model.dart';
import 'package:khesht/models/ware_model.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:khesht/utils/server_date.dart';
import 'package:uuid/uuid.dart';

int _storedPrice(dynamic value) {
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

class SubmitDetail {
  String? uuid;
  String? invoiceDetailUuid;
  String? colorUuid;
  String? submitUuid;
  String? supplierUuid;
  String? wareHouseUuid;
  int wareHouseType;
  String wareUuid;
  double qty;
  int price;
  bool? warehouseCostFinal;
  // For supplier purchases, price is the unit purchase-price snapshot stored
  // on this row and must not be read again from the current Ware record.
  String? wareNameSnapshot;
  String? wareUnitSnapshot;
  double? wareUnitWeightSnapshot;
  int? wareNumberPerPackSnapshot;
  double? wareNumberPerMeterSnapshot;
  double? wareLengthSnapshot;
  double? wareWidthSnapshot;
  double? wareThicknessSnapshot;
  double weight;
  int costs;
  DateTime? createdAt;
  DateTime? updatedAt;
  bool fromLending;
  String syncStatus;
  bool selected = false;

  Person? supplier;
  WareHouse? wareHouse;
  Submit? submit;
  List<Returned> returneds = [];
  Ware? ware;
  Color? color;

  DateTime? get warehouseMovementDate => submit?.date ?? createdAt ?? updatedAt;

  bool matchesInvoiceLine(
    String? lineUuid,
    String itemUuid,
    String? itemColor,
  ) =>
      (invoiceDetailUuid == null || invoiceDetailUuid == lineUuid) &&
      wareUuid == itemUuid &&
      (colorUuid ?? '') == (itemColor ?? '');

  int get totalPrice => (price * qty).toInt();
  int get packCount =>
      (ware?.numberPerPack ?? 0) > 0 ? qty ~/ ware!.numberPerPack! : 0;
  double get returnedQty => returneds
      .where((element) => element.syncStatus != SyncStatus.deleted)
      .fold<double>(
        0.0,
        (previousValue, element) => element.qty + previousValue,
      );
  double get remainQty => qty - returnedQty;

  SubmitDetail({
    this.uuid,
    this.invoiceDetailUuid,
    this.colorUuid = "",
    this.submitUuid,
    this.supplierUuid,
    this.wareHouseUuid,
    this.wareHouseType = 0,
    this.wareUuid = "",
    this.qty = 0,
    this.price = 0,
    this.warehouseCostFinal,
    this.wareNameSnapshot,
    this.wareUnitSnapshot,
    this.wareUnitWeightSnapshot,
    this.wareNumberPerPackSnapshot,
    this.wareNumberPerMeterSnapshot,
    this.wareLengthSnapshot,
    this.wareWidthSnapshot,
    this.wareThicknessSnapshot,
    this.weight = 0,
    this.costs = 0,
    this.supplier,
    this.wareHouse,
    this.ware,
    this.color,
    this.createdAt,
    this.updatedAt,
    this.fromLending = false,
    this.syncStatus = SyncStatus.pending,
  });

  void applyWareSnapshot() {
    final currentWare = ware;
    if (currentWare == null) return;
    currentWare.name = wareNameSnapshot ?? currentWare.name;
    currentWare.unit = wareUnitSnapshot ?? currentWare.unit;
    currentWare.unitWeight = wareUnitWeightSnapshot ?? currentWare.unitWeight;
    currentWare.numberPerPack =
        wareNumberPerPackSnapshot ?? currentWare.numberPerPack;
    currentWare.numberPerMeter =
        wareNumberPerMeterSnapshot ?? currentWare.numberPerMeter;
    currentWare.length = wareLengthSnapshot ?? currentWare.length;
    currentWare.width = wareWidthSnapshot ?? currentWare.width;
    currentWare.thickness = wareThicknessSnapshot ?? currentWare.thickness;
  }

  factory SubmitDetail.fromJson(Map<String, dynamic> json) {
    final snapshotPrice = _storedPrice(json['buy_price_snapshot']);
    final rowPrice = _storedPrice(json['price']);
    return SubmitDetail(
      warehouseCostFinal: json['warehouse_cost_final'] == null
          ? null
          : json['warehouse_cost_final'] == true ||
                json['warehouse_cost_final'] == 1,
      uuid: json['uuid'],
      invoiceDetailUuid: json['invoice_detail_uuid'],
      colorUuid: json['color_uuid'],
      submitUuid: json['submit_uuid'],
      supplierUuid: json['supplier_uuid'],
      wareHouseUuid: json['ware_house_uuid'],
      wareUuid: json['ware_uuid'],
      qty: (json['qty'] ?? 0).toDouble(),
      // Legacy rows may contain buy_price_snapshot=0 while price still holds
      // the real supplier price. Zero must never erase that cost.
      price: snapshotPrice > 0 ? snapshotPrice : rowPrice,
      wareNameSnapshot: json['ware_name_snapshot'],
      wareUnitSnapshot: json['ware_unit_snapshot'],
      wareUnitWeightSnapshot: double.tryParse(
        (json['ware_unit_weight_snapshot'] ?? '').toString(),
      ),
      wareNumberPerPackSnapshot: int.tryParse(
        (json['ware_number_per_pack_snapshot'] ?? '').toString(),
      ),
      wareNumberPerMeterSnapshot: double.tryParse(
        (json['ware_number_per_meter_snapshot'] ?? '').toString(),
      ),
      wareLengthSnapshot: double.tryParse(
        (json['ware_length_snapshot'] ?? '').toString(),
      ),
      wareWidthSnapshot: double.tryParse(
        (json['ware_width_snapshot'] ?? '').toString(),
      ),
      wareThicknessSnapshot: double.tryParse(
        (json['ware_thickness_snapshot'] ?? '').toString(),
      ),
      weight: double.tryParse(json['weight'].toString()) ?? 0,
      costs: json['costs'],
      fromLending: json['from_lending'] == 1,
      wareHouseType: json['ware_house_type'],
      createdAt: json['created_at'] != null
          ? parseServerDate(json['created_at'])
          : null,
      updatedAt: json['updated_at'] != null
          ? parseServerDate(json['updated_at'])
          : null,
      syncStatus: SyncStatus.synced,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uuid': uuid,
      'invoice_detail_uuid': invoiceDetailUuid,
      'color_uuid': color?.uuid ?? colorUuid,
      'submit_uuid': submit?.uuid ?? submitUuid,
      'supplier_uuid': supplier?.uuid ?? supplierUuid,
      'ware_house_uuid': wareHouseUuid,
      'ware_house_type': wareHouseType,
      'ware_uuid': ware?.uuid ?? wareUuid,
      'qty': qty,
      'price': price,
      // Cost provenance is local; retain the existing server price contract.
      // Keep an explicit name in the sync payload while retaining the
      // existing price field used by the server and older clients.
      'buy_price_snapshot': price,
      'ware_name_snapshot': wareNameSnapshot ?? ware?.name,
      'ware_unit_snapshot': wareUnitSnapshot ?? ware?.unit,
      'ware_unit_weight_snapshot': wareUnitWeightSnapshot ?? ware?.unitWeight,
      'ware_number_per_pack_snapshot':
          wareNumberPerPackSnapshot ?? ware?.numberPerPack,
      'ware_number_per_meter_snapshot':
          wareNumberPerMeterSnapshot ?? ware?.numberPerMeter,
      'ware_length_snapshot': wareLengthSnapshot ?? ware?.length,
      'ware_width_snapshot': wareWidthSnapshot ?? ware?.width,
      'ware_thickness_snapshot': wareThicknessSnapshot ?? ware?.thickness,
      'weight': weight,
      'costs': costs,
      'from_lending': fromLending,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  SubmitDetail copyWith({
    String? uuid,
    String? invoiceDetailUuid,
    String? colorUuid,
    String? submitUuid,
    String? supplierUuid,
    String? wareHouseUuid,
    int? wareHouseType,
    String? wareUuid,
    double? qty,
    int? price,
    double? weight,
    int? costs,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? fromLending,
    String? syncStatus,
    bool? selected,
    Submit? submit,
    Person? supplier,
  }) {
    return SubmitDetail(
        uuid: uuid ?? this.uuid,
        invoiceDetailUuid: invoiceDetailUuid ?? this.invoiceDetailUuid,
        colorUuid: colorUuid ?? this.colorUuid,
        submitUuid: submitUuid ?? this.submitUuid,
        supplierUuid: supplierUuid ?? this.supplierUuid,
        wareHouseUuid: wareHouseUuid ?? this.wareHouseUuid,
        wareUuid: wareUuid ?? this.wareUuid,
        qty: qty ?? this.qty,
        price: price ?? this.price,
        warehouseCostFinal: warehouseCostFinal,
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
        wareHouseType: wareHouseType ?? this.wareHouseType,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        syncStatus: syncStatus ?? this.syncStatus,
      )
      ..selected = selected ?? this.selected
      ..ware = ware
      ..color = color
      ..returneds = List.from(returneds)
      ..submit = submit ?? this.submit
      ..supplier = supplier ?? this.supplier;
  }

  static SubmitDetail fromData(SubmitDetailData data) {
    return SubmitDetail(
      uuid: data.uuid,
      invoiceDetailUuid: data.invoiceDetailUuid,
      colorUuid: data.colorUuid,
      submitUuid: data.submitUuid,
      supplierUuid: data.supplierUuid,
      wareHouseUuid: data.wareHouseUuid,
      wareHouseType: data.wareHouseType,
      wareUuid: data.wareUuid,
      qty: data.qty,
      price: data.price,
      warehouseCostFinal: data.warehouseCostFinal,
      wareNameSnapshot: data.wareNameSnapshot,
      wareUnitSnapshot: data.wareUnitSnapshot,
      wareUnitWeightSnapshot: data.wareUnitWeightSnapshot,
      wareNumberPerPackSnapshot: data.wareNumberPerPackSnapshot,
      wareNumberPerMeterSnapshot: data.wareNumberPerMeterSnapshot,
      wareLengthSnapshot: data.wareLengthSnapshot,
      wareWidthSnapshot: data.wareWidthSnapshot,
      wareThicknessSnapshot: data.wareThicknessSnapshot,
      weight: data.weight,
      costs: data.costs,
      fromLending: data.fromLending,
      createdAt: data.createdAt,
      updatedAt: data.updatedAt,
      syncStatus: data.syncStatus,
    );
  }

  // تبدیل تیبل به مدل از کامپنین
  static SubmitDetail fromCompanion(SubmitDetailCompanion data) {
    return SubmitDetail(
      uuid: data.uuid.value,
      invoiceDetailUuid: data.invoiceDetailUuid.value,
      colorUuid: data.colorUuid.value,
      submitUuid: data.submitUuid.value,
      supplierUuid: data.supplierUuid.value,
      wareHouseUuid: data.wareHouseUuid.value,
      wareHouseType: data.wareHouseType.value,
      wareUuid: data.wareUuid.value,
      qty: data.qty.value,
      price: data.price.value,
      warehouseCostFinal: data.warehouseCostFinal.present
          ? data.warehouseCostFinal.value
          : null,
      wareNameSnapshot: data.wareNameSnapshot.value,
      wareUnitSnapshot: data.wareUnitSnapshot.value,
      wareUnitWeightSnapshot: data.wareUnitWeightSnapshot.value,
      wareNumberPerPackSnapshot: data.wareNumberPerPackSnapshot.value,
      wareNumberPerMeterSnapshot: data.wareNumberPerMeterSnapshot.value,
      wareLengthSnapshot: data.wareLengthSnapshot.value,
      wareWidthSnapshot: data.wareWidthSnapshot.value,
      wareThicknessSnapshot: data.wareThicknessSnapshot.value,
      weight: data.weight.value,
      costs: data.costs.value,
      fromLending: data.fromLending.value,
      createdAt: data.createdAt.value,
      updatedAt: data.updatedAt.value,
      syncStatus: data.syncStatus.value,
    );
  }

  static SubmitDetailCompanion toCompanion(SubmitDetail model) {
    return SubmitDetailCompanion.insert(
      uuid: model.uuid ??= const Uuid().v4(),
      invoiceDetailUuid: model.invoiceDetailUuid == null
          ? const Value.absent()
          : Value(model.invoiceDetailUuid),
      colorUuid: Value(model.colorUuid),
      submitUuid: Value(model.submitUuid),
      supplierUuid: Value(model.supplierUuid),
      wareHouseUuid: Value(model.wareHouseUuid),
      wareHouseType: model.wareHouseType,
      wareUuid: model.wareUuid,
      qty: model.qty,
      price: model.price,
      warehouseCostFinal: model.warehouseCostFinal == null
          ? const Value.absent()
          : Value(model.warehouseCostFinal),
      wareNameSnapshot: model.wareNameSnapshot != null || model.ware != null
          ? Value(model.wareNameSnapshot ?? model.ware?.name)
          : const Value.absent(),
      wareUnitSnapshot: model.wareUnitSnapshot != null || model.ware != null
          ? Value(model.wareUnitSnapshot ?? model.ware?.unit)
          : const Value.absent(),
      wareUnitWeightSnapshot:
          model.wareUnitWeightSnapshot != null || model.ware != null
          ? Value(model.wareUnitWeightSnapshot ?? model.ware?.unitWeight)
          : const Value.absent(),
      wareNumberPerPackSnapshot:
          model.wareNumberPerPackSnapshot != null || model.ware != null
          ? Value(model.wareNumberPerPackSnapshot ?? model.ware?.numberPerPack)
          : const Value.absent(),
      wareNumberPerMeterSnapshot:
          model.wareNumberPerMeterSnapshot != null || model.ware != null
          ? Value(
              model.wareNumberPerMeterSnapshot ?? model.ware?.numberPerMeter,
            )
          : const Value.absent(),
      wareLengthSnapshot: model.wareLengthSnapshot != null || model.ware != null
          ? Value(model.wareLengthSnapshot ?? model.ware?.length)
          : const Value.absent(),
      wareWidthSnapshot: model.wareWidthSnapshot != null || model.ware != null
          ? Value(model.wareWidthSnapshot ?? model.ware?.width)
          : const Value.absent(),
      wareThicknessSnapshot:
          model.wareThicknessSnapshot != null || model.ware != null
          ? Value(model.wareThicknessSnapshot ?? model.ware?.thickness)
          : const Value.absent(),
      weight: Value(model.weight),
      costs: model.costs,
      fromLending: Value(model.fromLending),
      createdAt: Value(model.createdAt),
      updatedAt: Value(model.updatedAt),
      syncStatus: Value(model.syncStatus),
    );
  }
}

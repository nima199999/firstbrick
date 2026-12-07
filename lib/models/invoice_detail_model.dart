import 'package:drift/drift.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/models/color_model.dart';
import 'package:khesht/models/submit_detail_model.dart';
import 'package:khesht/models/ware_model.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:khesht/utils/server_date.dart';
import 'package:uuid/uuid.dart';

class InvoiceDetail {
  String? uuid;
  String invoiceUuid;
  String wareUuid;
  int row;
  double qty;
  int price;
  int? buyPriceSnapshot;
  int? salePriceSnapshot;
  String? wareNameSnapshot;
  String? wareUnitSnapshot;
  double? wareUnitWeightSnapshot;
  int? wareNumberPerPackSnapshot;
  double? wareNumberPerMeterSnapshot;
  double? wareLengthSnapshot;
  double? wareWidthSnapshot;
  double? wareThicknessSnapshot;
  String? colorUuid;
  DateTime? createdAt;
  DateTime? updatedAt;
  bool isMiscellaneous;
  String syncStatus;

  Ware? ware;
  Color? color;
  List<SubmitDetail> submits = [];

  InvoiceDetail({
    this.uuid,
    this.invoiceUuid = "",
    this.wareUuid = "",
    this.row = 0,
    this.qty = 0,
    this.price = 0,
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
    this.colorUuid,
    this.color,
    this.createdAt,
    this.updatedAt,
    this.isMiscellaneous = false,
    this.ware,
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

  factory InvoiceDetail.fromJson(Map<String, dynamic> json) {
    return InvoiceDetail(
      uuid: json['uuid'],
      invoiceUuid: json['invoice_uuid'] ?? "",
      wareUuid: json['ware_uuid'] ?? "",
      row: json['row'] ?? 0,
      qty: double.tryParse(json['qty'].toString()) ?? 0,
      price: json['price'] ?? 0,
      buyPriceSnapshot: int.tryParse(
        (json['buy_price_snapshot'] ?? '').toString(),
      ),
      salePriceSnapshot: int.tryParse(
        (json['sale_price_snapshot'] ?? '').toString(),
      ),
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
      colorUuid: json['color_uuid'] ?? "",
      createdAt: json['created_at'] != null
          ? parseServerDate(json['created_at'])
          : null,
      updatedAt: json['updated_at'] != null
          ? parseServerDate(json['updated_at'])
          : null,
      isMiscellaneous: json['is_miscellaneous'] == true ||
          json['is_miscellaneous'] == 1,
      syncStatus: SyncStatus.synced,
    );
  }

  int get totalPrice => (price * qty).toInt();

  double get totalWeight => (ware?.unitWeight ?? 0) * qty;
  double get qtyRemain => qty - submittedQty;
  double get submitAbleQty => qty - totalSubmit(withCurrent: false);

  double submittedQty = 0;

  double totalSubmit({bool withCurrent = true}) {
    double result = 0;
    for (var element in submits) {
      if (withCurrent || element.submitUuid != null) {
        result += element.qty;
      }
    }
    return result;
  }

  Map<String, dynamic> toJson() {
    return {
      'uuid': uuid,
      'invoice_uuid': invoiceUuid,
      'ware_uuid': wareUuid,
      'color_uuid': colorUuid,
      'row': row,
      'qty': qty,
      'price': price,
      'buy_price_snapshot': buyPriceSnapshot ?? ware?.buyPrice,
      'sale_price_snapshot': salePriceSnapshot ?? price,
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
      'color': colorUuid,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'is_miscellaneous': isMiscellaneous,
      'sync_status': syncStatus,
    };
  }

  InvoiceDetail copyWith(List<SubmitDetail>? submits) {
    return InvoiceDetail(
        uuid: uuid,
        invoiceUuid: invoiceUuid,
        wareUuid: wareUuid,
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
        colorUuid: colorUuid,
        createdAt: createdAt != null
            ? DateTime.fromMillisecondsSinceEpoch(
                createdAt!.millisecondsSinceEpoch,
              )
            : null,
        updatedAt: updatedAt != null
            ? DateTime.fromMillisecondsSinceEpoch(
                updatedAt!.millisecondsSinceEpoch,
              )
            : null,
        isMiscellaneous: isMiscellaneous,
        syncStatus: syncStatus,
        ware: ware,
        color: color,
      )
      ..submittedQty = submittedQty
      ..submits = submits != null
          ? submits.map((e) => e.copyWith()).toList()
          : this.submits.map((e) => e.copyWith()).toList();
  }

  static InvoiceDetail fromData(InvoiceDetailData data) {
    return InvoiceDetail(
      uuid: data.uuid,
      invoiceUuid: data.invoiceUuid,
      wareUuid: data.wareUuid,
      row: data.row,
      qty: data.qty,
      price: data.price,
      buyPriceSnapshot: data.buyPriceSnapshot,
      salePriceSnapshot: data.salePriceSnapshot,
      wareNameSnapshot: data.wareNameSnapshot,
      wareUnitSnapshot: data.wareUnitSnapshot,
      wareUnitWeightSnapshot: data.wareUnitWeightSnapshot,
      wareNumberPerPackSnapshot: data.wareNumberPerPackSnapshot,
      wareNumberPerMeterSnapshot: data.wareNumberPerMeterSnapshot,
      wareLengthSnapshot: data.wareLengthSnapshot,
      wareWidthSnapshot: data.wareWidthSnapshot,
      wareThicknessSnapshot: data.wareThicknessSnapshot,
      colorUuid: data.colorUuid,
      createdAt: data.createdAt,
      updatedAt: data.updatedAt,
      isMiscellaneous: data.isMiscellaneous,
      syncStatus: data.syncStatus,
    );
  }

  static InvoiceDetail fromCompanion(InvoiceDetailCompanion data) {
    return InvoiceDetail(
      uuid: data.uuid.value,
      invoiceUuid: data.invoiceUuid.value,
      wareUuid: data.wareUuid.value,
      row: data.row.value,
      qty: data.qty.value,
      price: data.price.value,
      buyPriceSnapshot: data.buyPriceSnapshot.value,
      salePriceSnapshot: data.salePriceSnapshot.value,
      wareNameSnapshot: data.wareNameSnapshot.value,
      wareUnitSnapshot: data.wareUnitSnapshot.value,
      wareUnitWeightSnapshot: data.wareUnitWeightSnapshot.value,
      wareNumberPerPackSnapshot: data.wareNumberPerPackSnapshot.value,
      wareNumberPerMeterSnapshot: data.wareNumberPerMeterSnapshot.value,
      wareLengthSnapshot: data.wareLengthSnapshot.value,
      wareWidthSnapshot: data.wareWidthSnapshot.value,
      wareThicknessSnapshot: data.wareThicknessSnapshot.value,
      colorUuid: data.colorUuid.value,
      createdAt: data.createdAt.value,
      updatedAt: data.updatedAt.value,
      isMiscellaneous: data.isMiscellaneous.value,
      syncStatus: data.syncStatus.value,
    );
  }

  static InvoiceDetailCompanion toCompanion(InvoiceDetail detail) {
    return InvoiceDetailCompanion.insert(
      uuid: detail.uuid ??= const Uuid().v4(),
      invoiceUuid: detail.invoiceUuid,
      wareUuid: detail.wareUuid,
      row: detail.row,
      qty: detail.qty,
      price: detail.price,
      buyPriceSnapshot: Value(detail.buyPriceSnapshot ?? detail.ware?.buyPrice),
      salePriceSnapshot: Value(detail.salePriceSnapshot ?? detail.price),
      wareNameSnapshot: detail.wareNameSnapshot != null || detail.ware != null
          ? Value(detail.wareNameSnapshot ?? detail.ware?.name)
          : const Value.absent(),
      wareUnitSnapshot: detail.wareUnitSnapshot != null || detail.ware != null
          ? Value(detail.wareUnitSnapshot ?? detail.ware?.unit)
          : const Value.absent(),
      wareUnitWeightSnapshot:
          detail.wareUnitWeightSnapshot != null || detail.ware != null
          ? Value(detail.wareUnitWeightSnapshot ?? detail.ware?.unitWeight)
          : const Value.absent(),
      wareNumberPerPackSnapshot:
          detail.wareNumberPerPackSnapshot != null || detail.ware != null
          ? Value(
              detail.wareNumberPerPackSnapshot ?? detail.ware?.numberPerPack,
            )
          : const Value.absent(),
      wareNumberPerMeterSnapshot:
          detail.wareNumberPerMeterSnapshot != null || detail.ware != null
          ? Value(
              detail.wareNumberPerMeterSnapshot ?? detail.ware?.numberPerMeter,
            )
          : const Value.absent(),
      wareLengthSnapshot:
          detail.wareLengthSnapshot != null || detail.ware != null
          ? Value(detail.wareLengthSnapshot ?? detail.ware?.length)
          : const Value.absent(),
      wareWidthSnapshot: detail.wareWidthSnapshot != null || detail.ware != null
          ? Value(detail.wareWidthSnapshot ?? detail.ware?.width)
          : const Value.absent(),
      wareThicknessSnapshot:
          detail.wareThicknessSnapshot != null || detail.ware != null
          ? Value(detail.wareThicknessSnapshot ?? detail.ware?.thickness)
          : const Value.absent(),
      colorUuid: Value(detail.colorUuid),
      createdAt: Value(detail.createdAt),
      updatedAt: Value(detail.updatedAt),
      isMiscellaneous: Value(detail.isMiscellaneous),
      syncStatus: Value(detail.syncStatus),
    );
  }
}

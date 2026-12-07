
import 'package:drift/drift.dart';
import 'package:intl/intl.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/models/color_model.dart';
import 'package:khesht/models/invoice_model.dart';
import 'package:khesht/models/person_model.dart';
import 'package:khesht/models/submit_detail_model.dart';
import 'package:khesht/models/ware_model.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:khesht/utils/server_date.dart';
import 'package:uuid/uuid.dart';

class Returned {
  String? uuid;
  String customerUuid;
  String? supplierUuid;
  String? invoiceUuid;
  String? submitDetailsUuid;
  String wareUuid;
  String? colorUuid;
  double qty;
  int price;
  double weight;
  int type;
  String? desc;
  DateTime date;
  double remain;
  bool isTemp;
  DateTime? createdAt;
  DateTime? updatedAt;
  String syncStatus;
  bool selected = false;

  Person? customer;
  Person? supplier;
  Invoice? invoice;
  SubmitDetail? submitDetail;
  Ware? ware;
  Color? color;

  Returned({
    this.uuid,
    required this.customerUuid,
    this.supplierUuid,
    this.invoiceUuid,
    this.submitDetailsUuid,
    required this.wareUuid,
    this.colorUuid,
    this.qty = 0.0,
    required this.price,
    this.weight = 0.0,
    required this.type,
    this.desc,
    required this.date,
    this.remain = 0.0,
    this.isTemp = false,
    this.createdAt,
    this.updatedAt,
    this.syncStatus = SyncStatus.pending,
  });

  factory Returned.fromJson(Map<String, dynamic> json) {
    final parsedDate = parseServerDate(json['date']);
    final parsedCreatedAt = parseServerDate(json['created_at']);
    final parsedUpdatedAt = parseServerDate(json['updated_at']);
    return Returned(
      uuid: json['uuid'],
      customerUuid: json['customer_uuid'],
      supplierUuid: json['supplier_uuid'],
      invoiceUuid: json['invoice_uuid'],
      submitDetailsUuid: json['submit_details_uuid'],
      wareUuid: json['ware_uuid'],
      colorUuid: json['color_uuid'],
      qty: double.tryParse(json['qty'].toString()) ?? 0.0,
      price: json['price'],
      weight: double.tryParse(json['weight'].toString()) ?? 0.0,
      type: json['type'],
      desc: json['desc'],
      date: parsedDate ?? parsedCreatedAt ?? parsedUpdatedAt ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      remain: double.tryParse(json['remain'].toString()) ?? 0.0,
      isTemp: json['is_temp'] == 1,
      createdAt: parsedCreatedAt,
      updatedAt: parsedUpdatedAt,
      syncStatus: SyncStatus.synced,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uuid': uuid,
      'customer_uuid': customerUuid,
      'supplier_uuid': supplierUuid,
      'invoice_uuid': invoiceUuid,
      'submit_details_uuid': submitDetailsUuid,
      'ware_uuid': wareUuid,
      'color_uuid': colorUuid,
      'qty': qty,
      'price': price,
      'weight': weight,
      'type': type,
      'desc': desc,
      'date': DateFormat('yyyy-MM-dd hh:mm:ss').format(date),
      'remain': remain,
      'is_temp': isTemp ? 1 : 0,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'sync_status': syncStatus,
    };
  }

  Returned copyWith({
    String? uuid,
    String? customerUuid,
    String? supplierUuid,
    String? invoiceUuid,
    String? submitDetailsUuid,
    String? wareUuid,
    String? colorUuid,
    double? qty,
    int? price,
    double? weight,
    int? type,
    String? desc,
    DateTime? date,
    double? remain,
    bool? isTemp,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? syncStatus,
    bool? selected,
    Person? customer,
    Person? supplier,
    Invoice? invoice,
    SubmitDetail? submitDetail,
  }) {
    return Returned(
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
    )
      ..customer = customer ?? this.customer
      ..supplier = supplier ?? this.supplier
      ..invoice = invoice ?? this.invoice
      ..submitDetail = submitDetail ?? this.submitDetail;
  }

  // از دیتابیس به مدل
  static Returned fromData(ReturnedData data) {
    return Returned(
      uuid: data.uuid,
      customerUuid: data.customerUuid,
      supplierUuid: data.supplierUuid,
      invoiceUuid: data.invoiceUuid,
      submitDetailsUuid: data.submitDetailsUuid,
      wareUuid: data.wareUuid,
      colorUuid: data.colorUuid,
      qty: data.qty,
      price: data.price,
      weight: data.weight,
      type: data.type,
      desc: data.desc,
      date: data.date,
      remain: data.remain,
      isTemp: data.isTemp,
      createdAt: data.createdAt,
      updatedAt: data.updatedAt,
      syncStatus: data.syncStatus,
    );
  }

  // تبدیل تیبل به مدل از کامپنین
  static Returned fromCompanion(ReturnedCompanion returnedData) {
    return Returned(
      uuid: returnedData.uuid.value,
      customerUuid: returnedData.customerUuid.value,
      supplierUuid: returnedData.supplierUuid.value,
      invoiceUuid: returnedData.invoiceUuid.value,
      submitDetailsUuid: returnedData.submitDetailsUuid.value,
      wareUuid: returnedData.wareUuid.value,
      colorUuid: returnedData.colorUuid.value,
      qty: returnedData.qty.value,
      price: returnedData.price.value,
      weight: returnedData.weight.value,
      type: returnedData.type.value,
      desc: returnedData.desc.value,
      date: returnedData.date.value,
      remain: returnedData.remain.value,
      isTemp: returnedData.isTemp.value,
      createdAt: returnedData.createdAt.value,
      updatedAt: returnedData.updatedAt.value,
      syncStatus: returnedData.syncStatus.value,
    );
  }

  // مدل به Companion
  static ReturnedCompanion toCompanion(Returned model) {
    return ReturnedCompanion.insert(
      uuid: model.uuid ?? const Uuid().v4(),
      customerUuid: model.customerUuid,
      supplierUuid: Value(model.supplierUuid),
      invoiceUuid: Value(model.invoiceUuid),
      submitDetailsUuid: Value(model.submitDetailsUuid),
      wareUuid: model.wareUuid,
      colorUuid: Value(model.colorUuid),
      qty: model.qty,
      price: model.price,
      weight: Value(model.weight),
      type: model.type,
      desc: Value(model.desc),
      date: model.date,
      remain: Value(model.remain),
      isTemp: Value(model.isTemp),
      createdAt: Value(model.createdAt),
      updatedAt: Value(model.updatedAt),
      syncStatus: Value(model.syncStatus),
    );
  }

  static const List<String>  types=['برگشت به تامین کننده','برگشت به انبار','امانت نزد مشتری'];
  static const List<String>  reasons=['کسر موجودی','اشتباه در ارسال','تغییر خرید','امتناع راننده'];
}

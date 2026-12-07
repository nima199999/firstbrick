
import 'package:drift/drift.dart';
import 'package:intl/intl.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/models/address_model.dart';
import 'package:khesht/models/invoice_model.dart';
import 'package:khesht/models/message_model.dart';
import 'package:khesht/models/person_model.dart';
import 'package:khesht/models/submit_detail_model.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:khesht/utils/server_date.dart';
import 'package:shamsi_date/shamsi_date.dart';
import 'package:uuid/uuid.dart';

DateTime _safeSubmitDate(Iterable<DateTime?> candidates) {
  for (final candidate in candidates) {
    if (candidate == null || candidate.millisecondsSinceEpoch <= 0) continue;
    try {
      Jalali.fromDateTime(candidate);
      return candidate;
    } catch (_) {
      // Try the audit timestamps before using the sentinel date.
    }
  }
  return DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
}

class Submit {
  String? uuid;
  DateTime date;
  String? driverUuid;
  String? driverPhone;
  String? invoiceUuid;
  String? addressUuid;
  double weight;
  String? desc;
  bool isByCustomer;
  bool isTemp;
  int fare;
  DateTime? createdAt;
  DateTime? updatedAt;
  String syncStatus;
  bool selected = false;


  List<SubmitDetail> details=[];
  List<Message> messages=[];
  Person? driver;
  Address? address;
  Invoice? invoice;


  Submit({
    this.uuid,
    DateTime? date,
    this.driverUuid,
    this.driverPhone,
    this.invoiceUuid,
    this.addressUuid,
    this.weight = 0,
    this.desc,
    this.isByCustomer = false,
    this.isTemp = true,
    this.fare = 0,
    this.createdAt,
    this.updatedAt,
    this.syncStatus = SyncStatus.pending,
  }) : date = date ?? DateTime.now();

  factory Submit.fromJson(Map<String, dynamic> json) {
    final parsedDate = parseServerDate(json['date']);
    final parsedCreatedAt = parseServerDate(json['created_at']);
    final parsedUpdatedAt = parseServerDate(json['updated_at']);
    return Submit(
      uuid: json['uuid'],
      date: _safeSubmitDate([parsedDate, parsedCreatedAt, parsedUpdatedAt]),
      driverUuid: json['driver_uuid'],
      driverPhone: json['driver_phone'],
      invoiceUuid: json['invoice_uuid'],
      addressUuid: json['address_uuid'],
      weight:double.tryParse(json['weight'].toString())??0,
      desc: json['desc'],
      isByCustomer: json['is_by_customer'] == 1,
      isTemp: json['is_temp'] == 1,
      fare: json['fare'],
      createdAt: parsedCreatedAt,
      updatedAt: parsedUpdatedAt,
        syncStatus: SyncStatus.synced
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uuid': uuid,
      'date': DateFormat('yyyy-MM-dd hh:mm:ss').format(date),
      'driver_uuid': driver?.uuid??driverUuid,
      'driver_phone': driverPhone,
      'invoice_uuid': invoiceUuid,
      'address_uuid': addressUuid,
      'weight': weight,
      'desc': desc,
      'is_by_customer': isByCustomer ? 1 : 0,
      'is_temp': isTemp ? 1 : 0,
      'fare': fare,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  Submit copyWith({
    String? uuid,
    DateTime? date,
    String? driverUuid,
    String? invoiceUuid,
    String? addressUuid,
    double? weight,
    String? desc,
    bool? isByCustomer,
    bool? isTemp,
    int? fare,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? syncStatus,
    bool? selected,
    List<SubmitDetail>? details,
    Person? driver,
  }) {
    return Submit(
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
    )
      ..details = details != null
          ? details.map((e) => e.copyWith()).toList()
          : this.details.map((e) => e.copyWith()).toList()
      ..driver = driver ?? this.driver
      ..address = this.address
      ..invoice = this.invoice
      ..messages = List<Message>.from(this.messages);
  }

  // از دیتابیس به مدل
  static Submit fromData(SubmitData data) {
    return Submit(
      uuid: data.uuid,
      date: _safeSubmitDate([data.date, data.createdAt, data.updatedAt]),
      driverUuid: data.driverUuid,
      driverPhone: data.driverPhone,
      invoiceUuid: data.invoiceUuid,
      addressUuid: data.addressUuid,
      weight: data.weight,
      desc: data.desc,
      isByCustomer: data.isByCustomer,
      isTemp: data.isTemp,
      fare: data.fare,
      createdAt: data.createdAt,
      updatedAt: data.updatedAt,
      syncStatus: data.syncStatus,
    );
  }

  // تبدیل تیبل به مدل از کامپنین
  static Submit fromCompanion(SubmitCompanion submitData) {
    return Submit(
      uuid: submitData.uuid.value,
      date: _safeSubmitDate([
        submitData.date.value,
        submitData.createdAt.value,
        submitData.updatedAt.value,
      ]),
      driverUuid: submitData.driverUuid.value,
      driverPhone: submitData.driverPhone.value,
      invoiceUuid: submitData.invoiceUuid.value,
      addressUuid: submitData.addressUuid.value,
      weight: submitData.weight.value,
      desc: submitData.desc.value,
      isByCustomer: submitData.isByCustomer.value,
      isTemp: submitData.isTemp.value,
      fare: submitData.fare.value,
      createdAt: submitData.createdAt.value,
      updatedAt: submitData.updatedAt.value,
      syncStatus: submitData.syncStatus.value,
    );
  }

  // مدل به Companion
  static SubmitCompanion toCompanion(Submit model) {
    return SubmitCompanion.insert(
      uuid: model.uuid ??= const Uuid().v4(),
      date: model.date,
      driverUuid: Value(model.driverUuid),
      driverPhone: Value(model.driverPhone),
      invoiceUuid: Value(model.invoiceUuid),
      addressUuid: Value(model.addressUuid),
      weight: Value(model.weight),
      desc: Value(model.desc),
      isByCustomer: Value(model.isByCustomer),
      isTemp: Value(model.isTemp),
      fare: Value(model.fare),
      createdAt: Value(model.createdAt),
      updatedAt: Value(model.updatedAt),
      syncStatus: Value(model.syncStatus),
    );
  }
}

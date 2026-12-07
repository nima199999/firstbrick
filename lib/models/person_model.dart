import 'package:drift/drift.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/models/address_model.dart';
import 'package:khesht/models/invoice_model.dart';
import 'package:khesht/models/pay_model.dart';
import 'package:khesht/models/phone_model.dart';
import 'package:khesht/models/submit_detail_model.dart';
import 'package:khesht/models/summary_model.dart';
import 'package:khesht/services/supplier_payment_info_service.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:khesht/utils/server_date.dart';
import 'package:uuid/uuid.dart';

class Person {
  int? id;
  String? uuid;
  String name;
  String? marketerUuid;
  String? marketerDocumentMode;
  String? marketerSmsCopyPhone;
  String? introducedBy;
  String? phone;
  bool isSelected;
  bool isActive;
  String? desc;
  String? address;
  // آخرین آدرسی که روی فاکتور مشتری ثبت شده؛ فقط برای نمایش فهرست.
  String? latestInvoiceAddress;
  int organization;
  int kind;
  String? car;
  String? plate;
  DateTime? createdAt;
  DateTime? updatedAt;
  int? createdBy;
  int? updatedBy;
  int monthlySalary;
  int dailySalary;
  int hourlySalary;
  bool smsAllow;
  String syncStatus;
  SupplierPaymentInfo? supplierPaymentInfo;

  List<Invoice> invoices = [];

  /// Whether the latest non-deleted invoice is a proforma invoice.
  /// This is populated for customer-list rows without loading full invoices.
  bool? latestInvoiceIsTemp;
  int? latestInvoiceAmount;
  List<SubmitDetail> submits = [];
  List<Pay> pays = [];
  List<Phone> phones = [];
  List<Address> addresses = [];

  /// The phone selected as the person's primary contact number.
  String? get selectedPhone {
    final value = phone?.trim();
    if (value?.isNotEmpty == true) return value;
    for (final savedPhone in phones) {
      final fallback = savedPhone.phone?.trim();
      if (fallback?.isNotEmpty == true) return fallback;
    }
    return null;
  }

  //SummaryView summaryView=SummaryView();
  Summary summary = Summary(personUuid: '');

  Person({
    this.id,
    this.uuid,
    this.name = "",
    this.marketerUuid,
    this.marketerDocumentMode,
    this.marketerSmsCopyPhone,
    this.introducedBy,
    this.phone,
    this.isSelected = false,
    this.isActive = true,
    this.desc,
    this.address,
    this.latestInvoiceAddress,
    this.organization = 0,
    this.kind = 0,
    this.createdAt,
    this.car,
    this.plate,
    this.updatedAt,
    this.createdBy,
    this.updatedBy,
    this.monthlySalary = 0,
    this.dailySalary = 0,
    this.hourlySalary = 0,
    this.smsAllow = true,
    this.syncStatus = SyncStatus.pending,
  });

  factory Person.fromJson(Map<String, dynamic> json) {
    final unpacked = SupplierPaymentInfoService.unpackDescription(
      json['desc']?.toString(),
    );
    final person = Person(
      id: json['id'],
      uuid: json['uuid'],
      name: json['name'],
      marketerUuid: json['marketer_uuid'],
      marketerDocumentMode: json['marketer_document_mode'],
      marketerSmsCopyPhone: json['marketer_sms_copy_phone'],
      introducedBy: json['introduced_by'],
      phone: json['phone'],
      isSelected: json['is_selected'] == 1,
      isActive: json['is_active'] == 1,
      desc: unpacked.description,
      address: json['address'],
      organization: json['organization'],
      kind: json['kind'],
      car: json['car'],
      plate: json['plate'],
      createdBy: json['created_by'],
      updatedBy: json['updated_by'],
      monthlySalary: json['monthly_salary'],
      dailySalary: json['daily_salary'],
      hourlySalary: json['hourly_salary'],
      smsAllow: json['sms_allow'] == null ? true : json['sms_allow'] == 1,
      createdAt: json['created_at'] != null
          ? parseServerDate(json['created_at'])
          : null,
      updatedAt: json['updated_at'] != null
          ? parseServerDate(json['updated_at'])
          : null,
      syncStatus: SyncStatus.synced,
    );
    person.supplierPaymentInfo = unpacked.info;
    return person;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'uuid': uuid,
      'name': name,
      if (marketerUuid != null) 'marketer_uuid': marketerUuid,
      if (marketerDocumentMode != null)
        'marketer_document_mode': marketerDocumentMode,
      if (marketerSmsCopyPhone != null)
        'marketer_sms_copy_phone': marketerSmsCopyPhone,
      'introduced_by': introducedBy,
      'phone': phone,
      'is_selected': isSelected ? 1 : 0,
      'is_active': isActive ? 1 : 0,
      'desc': desc,
      'address': address,
      'organization': organization,
      'kind': kind,
      'car': car,
      'plate': plate,
      'created_by': createdBy,
      'updated_by': updatedBy,
      'monthly_salary': monthlySalary,
      'daily_salary': dailySalary,
      'hourly_salary': hourlySalary,
      'sms_allow': smsAllow ? 1 : 0,
    };
  }

  //<editor-fold desc="توابع استاتیک">
  //تبدیل دیتا به مدل
  static Person fromData(PersonData personData) {
    return Person(
      id: personData.id,
      uuid: personData.uuid,
      name: personData.name,
      marketerUuid: personData.marketerUuid,
      marketerDocumentMode: personData.marketerDocumentMode,
      marketerSmsCopyPhone: personData.marketerSmsCopyPhone,
      introducedBy: personData.introducedBy,
      phone: personData.phone,
      isSelected: personData.isSelected,
      isActive: personData.isActive,
      desc: personData.desc,
      address: personData.address,
      organization: personData.organization,
      kind: personData.kind,
      car: personData.car,
      plate: personData.plate,
      createdAt: personData.createdAt,
      updatedAt: personData.updatedAt,
      createdBy: personData.createdBy,
      updatedBy: personData.updatedBy,
      monthlySalary: personData.monthlySalary,
      dailySalary: personData.dailySalary,
      hourlySalary: personData.hourlySalary,
      smsAllow: personData.smsAllow,
      syncStatus: personData.syncStatus,
    );
  }

  //تبدیل تیبل به مدل
  static Person fromCompanion(PersonCompanion personData) {
    return Person(
      id: personData.id.value,
      uuid: personData.uuid.value,
      name: personData.name.value,
      marketerUuid: personData.marketerUuid.value,
      marketerDocumentMode: personData.marketerDocumentMode.value,
      marketerSmsCopyPhone: personData.marketerSmsCopyPhone.value,
      introducedBy: personData.introducedBy.value,
      phone: personData.phone.value,
      isSelected: personData.isSelected.value,
      isActive: personData.isActive.value,
      desc: personData.desc.value,
      address: personData.address.value,
      organization: personData.organization.value,
      kind: personData.kind.value,
      car: personData.car.value,
      plate: personData.plate.value,
      createdAt: personData.createdAt.value,
      updatedAt: personData.updatedAt.value,
      createdBy: personData.createdBy.value,
      updatedBy: personData.updatedBy.value,
      monthlySalary: personData.monthlySalary.value,
      dailySalary: personData.dailySalary.value,
      hourlySalary: personData.hourlySalary.value,
      smsAllow: personData.smsAllow.value,
      syncStatus: personData.syncStatus.value,
    );
  }

  //تبدیل مدل به تیبل
  static PersonCompanion toCompanion(Person person) {
    var result = PersonCompanion.insert(
      id: person.id ?? 0,
      uuid: person.uuid ?? const Uuid().v4(),
      name: person.name,
      marketerUuid: Value(person.marketerUuid),
      marketerDocumentMode: Value(person.marketerDocumentMode),
      marketerSmsCopyPhone: Value(person.marketerSmsCopyPhone),
      introducedBy: Value(person.introducedBy),
      phone: Value(person.phone),
      isSelected: Value(person.isSelected),
      isActive: Value(person.isActive),
      desc: Value(person.desc),
      address: Value(person.address),
      organization: person.organization,
      kind: person.kind,
      car: Value(person.car),
      plate: Value(person.plate),
      createdAt: Value(person.createdAt),
      updatedAt: Value(person.updatedAt),
      createdBy: Value(person.createdBy),
      updatedBy: Value(person.updatedBy),
      monthlySalary: Value(person.monthlySalary),
      dailySalary: Value(person.dailySalary),
      hourlySalary: Value(person.hourlySalary),
      smsAllow: Value(person.smsAllow),
      syncStatus: Value(person.syncStatus),
    );
    return result;
  }
  //</editor-fold>
}

class SummaryView {
  double totalSell = 0;
  double totalDiscount = 0;
  int sellCount = 0;
  DateTime? lastSell;
  int totalReceive = 0;
  int totalPay = 0;
  double totalBuy = 0;
  Pay? lastPay;

  SummaryView({
    this.totalSell = 0,
    this.totalDiscount = 0,
    this.sellCount = 0,
    this.lastSell,
    this.totalReceive = 0,
    this.totalPay = 0,
    this.totalBuy = 0,
  });

  double get remain =>
      totalDiscount + totalReceive + totalBuy - totalPay - totalSell;
}

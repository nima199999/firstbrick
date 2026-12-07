import 'package:drift/drift.dart';
import 'package:intl/intl.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/models/address_model.dart';
import 'package:khesht/models/color_model.dart';
import 'package:khesht/models/invoice_detail_model.dart';
import 'package:khesht/models/person_model.dart';
import 'package:khesht/models/submit_model.dart';
import 'package:khesht/models/submit_detail_model.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:khesht/utils/server_date.dart';
import 'package:uuid/uuid.dart';

class Invoice {
  int? id;
  String? uuid;
  DateTime date;
  String customerUuid;
  String? marketerUuid;
  String? addressUuid;
  String? orderBy;
  String? desc;
  double total;
  double discount;
  double remain;
  double totalWeight;
  double remainWeight;
  bool isArchive;
  bool isMark;
  bool isTemp;
  bool smsAllow;
  bool smsSent;
  int? createdBy;
  int? updatedBy;
  DateTime? createdAt;
  DateTime? updatedAt;
  String syncStatus;

  bool selected = false;

  int get payAble => isTemp ? 0 : (total - discount).toInt();

  List<InvoiceDetail> details = [];
  List<Submit> submits = [];

  Address? address;
  Person? customer;

  Invoice({
    this.id,
    this.uuid,
    this.customerUuid = "",
    this.marketerUuid,
    this.addressUuid,
    this.orderBy,
    this.desc,
    this.total = 0,
    this.discount = 0,
    this.remain = 0,
    this.totalWeight = 0,
    this.remainWeight = 0,
    this.isArchive = false,
    this.isMark = false,
    this.isTemp = false,
    this.smsAllow = false,
    this.smsSent = false,
    this.createdBy,
    this.updatedBy,
    this.createdAt,
    this.updatedAt,
    this.syncStatus = SyncStatus.pending,
    DateTime? date,
  }) : date = date ?? DateTime.now();

  factory Invoice.fromJson(Map<String, dynamic> json) {
    double number(dynamic value) => value is num
        ? value.toDouble()
        : double.tryParse(value?.toString() ?? '') ?? 0;

    final parsedDate = parseServerDate(json['date']);
    final parsedCreatedAt = parseServerDate(json['created_at']);
    final parsedUpdatedAt = parseServerDate(json['updated_at']);
    final rawDescription = json['desc']?.toString();
    final safeDescription = rawDescription == null || rawDescription.length <= 225
        ? rawDescription
        : rawDescription.substring(0, 225);
    return Invoice(
      id: json['id'],
      uuid: json['uuid']?.toString(),
      date: parsedDate ?? parsedCreatedAt ?? parsedUpdatedAt ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      customerUuid: json['customer_uuid']?.toString() ?? '',
      marketerUuid: json['marketer_uuid']?.toString(),
      addressUuid: json['address_uuid']?.toString(),
      orderBy: json['order_by']?.toString(),
      desc: safeDescription,
      total: number(json['total']),
      discount: number(json['discount']),
      remain: number(json['remain']),
      totalWeight: number(json['total_weight']),
      remainWeight: number(json['remain_weight']),
      isArchive: json['is_archive'] == 1,
      isMark: json['is_mark'] == 1,
      isTemp: json['is_temp'] == 1,
      smsAllow: json['sms_allow'] == 1,
      smsSent: json['sms_sent'] == 1,
      createdBy: json['created_by'],
      updatedBy: json['updated_by'],
      createdAt: parsedCreatedAt,
      updatedAt: parsedUpdatedAt,
      syncStatus: SyncStatus.synced,
    );
  }

  String? get submitAddress =>
      submits.isNotEmpty ? submits.last.address?.address : null;

  double get pendingSupplierWeight {
    if (!voidInvoice) return 0;

    final activeDetails = details
        .where(
          (detail) =>
              detail.syncStatus != SyncStatus.deleted &&
              detail.syncStatus != SyncStatus.deletedSynced,
        )
        .toList();
    final sentQuantities = _deliveredQuantitiesByLine();

    return activeDetails.fold<double>(0, (sum, detail) {
      final remaining = (detail.qty - (sentQuantities[detail] ?? 0)).clamp(
        0.0,
        detail.qty,
      );
      return sum + remaining * (detail.ware?.unitWeight ?? 0);
    });
  }

  double deliveredQtyFor(InvoiceDetail detail) {
    if (submits.isEmpty) return detail.submittedQty;
    return _deliveredQuantitiesByLine()[detail] ?? 0;
  }

  /// Computes delivery once per invoice line, including legacy supply rows
  /// that were saved without invoice_detail_uuid or without a color. Each
  /// legacy row is allocated only once and never makes a line exceed its sale
  /// quantity, so duplicate/old rows cannot keep an invoice falsely open.
  Map<InvoiceDetail, double> _deliveredQuantitiesByLine() {
    final activeDetails = details
        .where(
          (detail) =>
              detail.syncStatus != SyncStatus.deleted &&
              detail.syncStatus != SyncStatus.deletedSynced,
        )
        .toList();
    final delivered = <InvoiceDetail, double>{
      for (final detail in activeDetails) detail: 0,
    };
    if (submits.isEmpty) {
      for (final detail in activeDetails) {
        delivered[detail] = detail.submittedQty;
      }
      return delivered;
    }

    final supplyRows = submits
        .where(
          (submit) =>
              !submit.isTemp &&
              submit.syncStatus != SyncStatus.deleted &&
              submit.syncStatus != SyncStatus.deletedSynced,
        )
        .expand((submit) => submit.details)
        .where(
          (detail) =>
              detail.syncStatus != SyncStatus.deleted &&
              detail.syncStatus != SyncStatus.deletedSynced &&
              detail.qty > 0,
        );
    for (final supply in supplyRows) {
      final rawExplicit = supply.invoiceDetailUuid?.trim();
      final explicit = rawExplicit == null ||
              rawExplicit.isEmpty ||
              rawExplicit == '0'
          ? null
          : rawExplicit;
      final candidates = explicit != null
          ? activeDetails.where((detail) => detail.uuid == explicit).toList()
          : _legacyLineCandidates(activeDetails, supply);
      var remaining = supply.qty;
      for (final detail in candidates) {
        if (remaining <= 0) break;
        final available = detail.qty - (delivered[detail] ?? 0);
        if (available <= 0) continue;
        final allocated = remaining < available ? remaining : available;
        delivered[detail] = (delivered[detail] ?? 0) + allocated;
        remaining -= allocated;
      }
    }
    return delivered;
  }

  List<InvoiceDetail> _legacyLineCandidates(
    List<InvoiceDetail> activeDetails,
    SubmitDetail supply,
  ) {
    final sameWare = activeDetails
        .where((detail) => detail.wareUuid == supply.wareUuid)
        .toList();
    final color = (supply.colorUuid ?? '').trim();
    final exact = sameWare
        .where((detail) => (detail.colorUuid ?? '').trim() == color)
        .toList();
    if (exact.isNotEmpty) return exact;
    // A legacy colorless row is still a valid fulfillment when the invoice
    // line was saved with a later color snapshot. Allocate it by the shared
    // product identity instead of leaving the invoice permanently open.
    return color.isEmpty ? sameWare : sameWare.length == 1 ? sameWare : const [];
  }

  bool get hasRemainingLoad => details.any(
    (detail) => detail.qty - deliveredQtyFor(detail) > 0.000001,
  );

  // Use the same persisted quantities as the item table. A prepared load may
  // still await driver confirmation, but must not create contradictory weights
  // alongside a zero quantity remaining in this summary.
  double get remainingLoadWeight => !voidInvoice ? 0 : details
      .where(
        (detail) =>
            detail.syncStatus != SyncStatus.deleted &&
            detail.syncStatus != SyncStatus.deletedSynced,
      )
      .fold<double>(0, (sum, detail) => sum +
          (detail.qty - deliveredQtyFor(detail)).clamp(0.0, detail.qty) *
              (detail.ware?.unitWeight ?? 0));

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'uuid': uuid,
      'date': DateFormat('yyyy-MM-dd hh:mm:ss').format(date),
      'customer_uuid': customerUuid,
      if (marketerUuid != null) 'marketer_uuid': marketerUuid,
      'address_uuid': addressUuid,
      'order_by': orderBy,
      'desc': desc,
      'total': total,
      'discount': discount,
      'remain': remain,
      'total_weight': totalWeight,
      'remain_weight': remainWeight,
      'is_archive': isArchive ? 1 : 0,
      'is_mark': isMark ? 1 : 0,
      'is_temp': isTemp ? 1 : 0,
      'sms_sent': smsSent ? 1 : 0,
      'sms_allow': smsAllow ? 1 : 0,
      'created_by': createdBy,
      'updated_by': updatedBy,
    };
  }

  get voidInvoice =>
      syncStatus != SyncStatus.deleted &&
      syncStatus != SyncStatus.deletedSynced &&
      !isTemp;

  Invoice copyWith({
    int? id,
    String? uuid,
    DateTime? date,
    String? customerUuid,
    String? marketerUuid,
    String? addressUuid,
    String? orderBy,
    String? desc,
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
    int? createdBy,
    int? updatedBy,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? syncStatus,
    bool? selected,
    Address? address,
    List<InvoiceDetail>? details,
    List<Submit>? submits,
  }) {
    return Invoice(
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
      )
      ..details = details != null
          ? details.map((e) => e.copyWith(e.submits)).toList()
          : this.details.map((e) => e.copyWith(e.submits)).toList()
      ..submits = submits != null ? List<Submit>.from(submits) : List<Submit>.from(this.submits)
      ..address = address ?? this.address;
  }

  //<editor-fold desc="توابع کمکی">

  // تبدیل تیبل به مدل
  static Invoice fromData(InvoiceData invoiceData) {
    return Invoice(
      id: invoiceData.id,
      uuid: invoiceData.uuid,
      date: invoiceData.date,
      customerUuid: invoiceData.customerUuid,
      marketerUuid: invoiceData.marketerUuid,
      addressUuid: invoiceData.addressUuid,
      orderBy: invoiceData.orderBy,
      desc: invoiceData.desc,
      total: invoiceData.total,
      discount: invoiceData.discount,
      remain: invoiceData.remain,
      totalWeight: invoiceData.totalWeight,
      remainWeight: invoiceData.remainWeight,
      isArchive: invoiceData.isArchive,
      isMark: invoiceData.isMark,
      isTemp: invoiceData.isTemp,
      smsAllow: invoiceData.smsAllow,
      smsSent: invoiceData.smsSent,
      createdBy: invoiceData.createdBy,
      updatedBy: invoiceData.updatedBy,
      createdAt: invoiceData.createdAt,
      updatedAt: invoiceData.updatedAt,
      syncStatus: invoiceData.syncStatus,
    );
  }

  // تبدیل تیبل به مدل از کامپنین
  static Invoice fromCompanion(InvoiceCompanion invoiceData) {
    return Invoice(
      id: invoiceData.id.value,
      uuid: invoiceData.uuid.value,
      date: invoiceData.date.value,
      customerUuid: invoiceData.customerUuid.value,
      marketerUuid: invoiceData.marketerUuid.value,
      addressUuid: invoiceData.addressUuid.value,
      orderBy: invoiceData.orderBy.value,
      desc: invoiceData.desc.value,
      total: invoiceData.total.value,
      discount: invoiceData.discount.value,
      remain: invoiceData.remain.value,
      totalWeight: invoiceData.totalWeight.value,
      remainWeight: invoiceData.remainWeight.value,
      isArchive: invoiceData.isArchive.value,
      isMark: invoiceData.isMark.value,
      isTemp: invoiceData.isTemp.value,
      smsAllow: invoiceData.smsAllow.value,
      smsSent: invoiceData.smsSent.value,
      createdBy: invoiceData.createdBy.value,
      updatedBy: invoiceData.updatedBy.value,
      createdAt: invoiceData.createdAt.value,
      updatedAt: invoiceData.updatedAt.value,
      syncStatus: invoiceData.syncStatus.value,
    );
  }

  // تبدیل مدل به تیبل
  static InvoiceCompanion toCompanion(Invoice invoice) {
    return InvoiceCompanion.insert(
      id: invoice.id ?? 0,
      uuid: invoice.uuid ?? const Uuid().v4(),
      date: invoice.date,
      customerUuid: invoice.customerUuid,
      marketerUuid: Value(invoice.marketerUuid),
      addressUuid: Value(invoice.addressUuid),
      orderBy: Value(invoice.orderBy),
      desc: Value(invoice.desc),
      total: Value(invoice.total),
      discount: Value(invoice.discount),
      remain: Value(invoice.remain),
      totalWeight: Value(invoice.totalWeight),
      remainWeight: Value(invoice.remainWeight),
      isArchive: Value(invoice.isArchive),
      isMark: Value(invoice.isMark),
      isTemp: Value(invoice.isTemp),
      smsAllow: Value(invoice.smsAllow),
      smsSent: Value(invoice.smsSent),
      createdBy: Value(invoice.createdBy),
      updatedBy: Value(invoice.updatedBy),
      createdAt: Value(invoice.createdAt),
      updatedAt: Value(invoice.updatedAt),
      syncStatus: Value(invoice.syncStatus),
    );
  }

  //</editor-fold>
}

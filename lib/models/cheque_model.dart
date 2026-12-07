
import 'package:drift/drift.dart';
import 'package:intl/intl.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/models/category_color_model.dart';
import 'package:khesht/models/category_model.dart';
import 'package:khesht/models/pay_model.dart';
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/server_date.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:khesht/utils/theme.dart';
import 'package:shamsi_date/shamsi_date.dart';
import 'package:uuid/uuid.dart';

DateTime _safeChequeDate(Iterable<DateTime?> candidates) {
  for (final candidate in candidates) {
    if (candidate == null || candidate.millisecondsSinceEpoch <= 0) continue;
    try {
      // The date picker/report code supports only the Gregorian range that
      // can be converted by shamsi_date. Keep malformed legacy rows usable.
      Jalali.fromDateTime(candidate);
      return candidate;
    } catch (_) {
      // Try the creation/update timestamps before using the sentinel date.
    }
  }
  return DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
}

class Cheque {
  String? uuid;
  DateTime date;
  String? code;
  String? bank;
  int? bankCode;
  int amount;
  String owner;
  String? receiver;
  String? receiverCode;
  String status;
  String? serie;
  String? sayad;
  bool sentBank;
  bool isRegistered;
  DateTime? createdAt;
  DateTime? updatedAt;
  String syncStatus;

  List<Pay> pays=[];

  /// تاریخ نمایش و سررسید چک؛ تاریخ ثبت تراکنش در Pay.date نگهداری می‌شود.
  DateTime get dueDate => date;

  bool get isValid=>[wait].contains(status);


  Cheque({
    this.uuid,
    DateTime? date,
    this.code,
    this.bank,
    this.bankCode,
    this.amount=0,
    this.owner="",
    this.receiver,
    this.receiverCode,
    String? status,
    this.serie,
    this.sayad,
    this.sentBank=false,
    this.isRegistered=false,
    this.createdAt,
    this.updatedAt,
    this.syncStatus = SyncStatus.pending,
  }):date=date??DateTime.now(),status=status??Cheque.wait;

  factory Cheque.fromJson(Map<String, dynamic> json) {
    final parsedDate = parseServerDate(json['date']);
    final parsedCreatedAt = parseServerDate(json['created_at']);
    final parsedUpdatedAt = parseServerDate(json['updated_at']);
    return Cheque(
      uuid: json['uuid'],
      date: _safeChequeDate([parsedDate, parsedCreatedAt, parsedUpdatedAt]),
      code: json['code'],
      bank: json['bank'],
      bankCode: int.tryParse(json['bank_code'].toString()) ?? 0,
      amount: int.tryParse(json['amount'].toString()) ?? 0,
      owner: json['owner'] ?? '',
      receiver: json['receiver'],
      receiverCode: json['receiver_code'],
      status: json['status'],
      serie: json['serie'],
      sayad: json['sayad'],
      sentBank: (int.tryParse(json['sent_bank'].toString()) ?? 0)==1,
      isRegistered: (int.tryParse(json['is_registered'].toString()) ?? 0)==1,
      createdAt: parsedCreatedAt,
      updatedAt: parsedUpdatedAt,
      syncStatus: SyncStatus.synced,
    );
  }

  get deleteForbidden =>  status==Cheque.passed || status==Cheque.spent;
  get avoid =>  status==Cheque.returned || status==Cheque.invalidated || status==Cheque.emptyAccount;

  bool get isReceive => pays.isNotEmpty ? pays.first.isReceive : false;



  Cheque copyWith({
    String? uuid,
    DateTime? date,
    String? code,
    String? bank,
    int? bankCode,
    int? amount,
    String? owner,
    String? receiver,
    String? receiverCode,
    String? status,
    String? serie,
    String? sayad,
    bool? sentBank,
    bool? isRegistered,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? syncStatus,
    List<Pay>? pays,
  }) {
    final copiedCheque = Cheque(
      uuid: uuid ?? this.uuid,
      date: date ?? this.date ,
      code: code ?? this.code,
      bank: bank ?? this.bank,
      bankCode: bankCode ?? this.bankCode,
      amount: amount ?? this.amount ,
      owner: owner ?? this.owner ,
      receiver: receiver ?? this.receiver,
      receiverCode: receiverCode ?? this.receiverCode,
      status: status ?? this.status,
      serie: serie ?? this.serie,
      sayad: sayad ?? this.sayad,
      sentBank: sentBank ?? this.sentBank,
      isRegistered: isRegistered ?? this.isRegistered,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
    );
    copiedCheque.pays = List<Pay>.from(pays ?? this.pays);
    return copiedCheque;
  }

  Map<String, dynamic> toJson() {
    return {
      'uuid': uuid,
      'date': DateFormat('yyyy-MM-dd hh:mm:ss').format(date),
      'code': code,
      'bank': bank,
      'bank_code': bankCode,
      'amount': amount,
      'owner': owner,
      'receiver': receiver,
      'receiver_code': receiverCode,
      'status': status,
      'serie': serie,
      'sayad': sayad,
      'sent_bank': sentBank ? 1 : 0,
      'is_registered': isRegistered ? 1 : 0,
      'sync_status': syncStatus,
    };
  }

  static Cheque fromData(ChequeData data) {
    return Cheque(
      uuid: data.uuid,
      date: _safeChequeDate([data.date, data.createdAt, data.updatedAt]),
      code: data.code,
      bank: data.bank,
      bankCode: data.bankCode,
      amount: data.amount,
      owner: data.owner,
      receiver: data.receiver,
      receiverCode: data.receiverCode,
      status: data.status,
      serie: data.serie,
      sayad: data.sayad,
      sentBank: data.sentBank,
      isRegistered: data.isRegistered,
      createdAt: data.createdAt,
      updatedAt: data.updatedAt,
      syncStatus: data.syncStatus,
    );
  }

  // تبدیل تیبل به مدل از کامپنین
  static Cheque fromCompanion(ChequeCompanion data) {
    return Cheque(
      uuid: data.uuid.value,
      date: _safeChequeDate([
        data.date.value,
        data.createdAt.value,
        data.updatedAt.value,
      ]),
      code: data.code.value,
      bank: data.bank.value,
      bankCode: data.bankCode.value,
      amount: data.amount.value,
      owner: data.owner.value,
      receiver: data.receiver.value,
      receiverCode: data.receiverCode.value,
      status: data.status.value,
      serie: data.serie.value,
      sayad: data.sayad.value,
      sentBank: data.sentBank.value,
      isRegistered: data.isRegistered.value,
      createdAt: data.createdAt.value,
      updatedAt: data.updatedAt.value,
      syncStatus: data.syncStatus.value,
    );
  }

  static ChequeCompanion toCompanion(Cheque model) {
    return ChequeCompanion.insert(
      uuid: model.uuid ?? const Uuid().v4(),
      date: model.date,
      code: Value(model.code),
      bank: Value(model.bank),
      bankCode: Value(model.bankCode),
      amount: model.amount,
      owner: model.owner,
      receiver: Value(model.receiver),
      receiverCode: Value(model.receiverCode),
      status: model.status,
      serie: Value(model.serie),
      sayad: Value(model.sayad),
      sentBank: Value(model.sentBank),
      isRegistered: Value(model.isRegistered),
      createdAt: Value(model.createdAt),
      updatedAt: Value(model.updatedAt),
      syncStatus: Value(model.syncStatus),
    );
  }


  static const String wait='در انتظار';
  static const String passed='پاس شده';
  static const String invalidated='باطل شده';
  static const String emptyAccount='برگشت خورده';
  static const String spent='خرج شده';
  static const String returned='عودت شده';

  static const List<String> statuses=[
    wait,
    passed,
    invalidated,
    emptyAccount,
    returned,
    spent,
  ];



}

































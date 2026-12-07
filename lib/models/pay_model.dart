import 'package:drift/drift.dart';
import 'package:intl/intl.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/models/category_color_model.dart';
import 'package:khesht/models/category_model.dart';
import 'package:khesht/models/cheque_model.dart';
import 'package:khesht/models/person_model.dart';
import 'package:khesht/utils/strings.dart';
import 'package:khesht/utils/server_date.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:khesht/utils/theme.dart';
import 'package:shamsi_date/shamsi_date.dart';
import 'package:uuid/uuid.dart';

DateTime _safePayDate(Iterable<DateTime?> candidates) {
  for (final candidate in candidates) {
    if (candidate == null || candidate.millisecondsSinceEpoch <= 0) continue;
    try {
      Jalali.fromDateTime(candidate);
      return candidate;
    } catch (_) {
      // Ignore malformed server audit dates and try the next timestamp.
    }
  }
  // Never turn an incomplete server row into a transaction dated today.
  // The current date makes settlement filters report a false "last
  // settlement".  Keep the row at a deterministic sentinel date instead;
  // callers can still include its amount in the balance without presenting
  // a fabricated date to the user.
  return DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
}

class Pay {
  String? uuid;
  DateTime date;
  String? personUuid;
  String payMethod; // cheque, cash, pos,...
  int amount;
  String? desc;
  String type; // receive | pay
  String? chequeUuid;
  DateTime? createdAt;
  DateTime? updatedAt;
  String syncStatus;

  // فیلدهای مرتبط با دیتای ارتباطی
  String? personName;
  String? chequeNumber;

  Cheque? cheque;
  Person? person;

  Pay({
    this.uuid,
    DateTime? date,
    this.personUuid,
    String? payMethod,
    this.amount = 0,
    this.desc,
    this.type = Pay.receive,
    this.chequeUuid,
    this.createdAt,
    this.updatedAt,
    this.syncStatus = SyncStatus.pending,
  }) : date = date ?? DateTime.now(),
       payMethod = payMethod ?? Pay.pos;

  factory Pay.fromJson(Map<String, dynamic> json) {
    final payMethod = json['pay_method']?.toString() ?? Pay.pos;
    final serverType = json['type']?.toString() ?? Pay.receive;
    final parsedDate = parseServerDate(json['date']);
    final parsedCreatedAt = parseServerDate(json['created_at']);
    final parsedUpdatedAt = parseServerDate(json['updated_at']);
    return Pay(
      uuid: json['uuid'],
      date: _safePayDate([parsedDate, parsedCreatedAt, parsedUpdatedAt]),
      personUuid: json['person_uuid'],
      payMethod: payMethod,
      amount: int.tryParse(json['amount'].toString()) ?? 0,
      desc: json['desc']?.toString(),
      // The server only accepts RECEIVE/PAY. Discounts are represented there
      // as RECEIVE with the dedicated discount payment method.
      type: payMethod == Pay.discountMethod && serverType == Pay.receive
          ? Pay.discount
          : serverType,
      chequeUuid: json['cheque_uuid'],
      createdAt: parsedCreatedAt,
      updatedAt: parsedUpdatedAt,
      syncStatus: SyncStatus.synced,
    );
  }

  // Keep legacy/local rows with a different case from disappearing from
  // received-cheque counts.
  get isReceive => type.trim().toUpperCase() == Pay.receive;
  bool get isDiscount =>
      type == Pay.discount || payMethod == Pay.discountMethod;
  bool get isCheque => payMethod == Pay.chequeMethod;
  get voidPay =>
      syncStatus != SyncStatus.deleted && (cheque?.avoid ?? false) != true;

  Map<String, dynamic> toJson() {
    return {
      'uuid': uuid,
      'date': DateFormat('yyyy-MM-dd hh:mm:ss').format(date),
      'person_uuid': personUuid,
      'pay_method': payMethod,
      'amount': amount,
      // Notes stay local until the server's note field is supported explicitly.
      // Keep DISCOUNT in local storage/UI, but encode it using the server's
      // supported receive type. The discount method lets fromJson restore it.
      'type': type == Pay.discount ? Pay.receive : type,
      'cheque_uuid': chequeUuid,
      'sync_status': syncStatus,
    };
  }

  static Pay fromData(PayData data) {
    return Pay(
      uuid: data.uuid,
      date: _safePayDate([data.date, data.createdAt, data.updatedAt]),
      personUuid: data.personUuid,
      payMethod: data.payMethod,
      amount: data.amount,
      desc: data.desc,
      type: data.type,
      chequeUuid: data.chequeUuid,
      createdAt: data.createdAt,
      updatedAt: data.updatedAt,
      syncStatus: data.syncStatus,
    );
  }

  // تبدیل تیبل به مدل از کامپنین
  static Pay fromCompanion(PayCompanion data) {
    return Pay(
      uuid: data.uuid.value,
      date: _safePayDate([
        data.date.value,
        data.createdAt.value,
        data.updatedAt.value,
      ]),
      personUuid: data.personUuid.value,
      payMethod: data.payMethod.value,
      amount: data.amount.value,
      desc: data.desc.present ? data.desc.value : null,
      type: data.type.value,
      chequeUuid: data.chequeUuid.value,
      createdAt: data.createdAt.value,
      updatedAt: data.updatedAt.value,
      syncStatus: data.syncStatus.value,
    );
  }

  static PayCompanion toCompanion(Pay model) {
    return PayCompanion.insert(
      uuid: model.uuid ?? const Uuid().v4(),
      date: model.date,
      personUuid: Value(model.personUuid),
      payMethod: model.payMethod,
      amount: model.amount,
      // An older server may omit notes; do not erase locally stored notes.
      desc: model.desc == null ? const Value.absent() : Value(model.desc),
      type: model.type,
      chequeUuid: Value(model.chequeUuid),
      createdAt: Value(model.createdAt),
      updatedAt: Value(model.updatedAt),
      syncStatus: Value(model.syncStatus),
    );
  }

  static const String receive = 'RECEIVE';
  static const String pay = 'PAY';
  static const String discount = 'DISCOUNT';
  static const String discountMethod = 'تخفیف';

  static const String receiveText = 'دریافت';
  static const String payText = 'پرداخت';

  static const String pos = 'کارتخوان';
  static const String cash = 'نقد';
  static const String chequeMethod = 'چـک';
  static const String transfer = 'انتقال وجه';
  static const String etc = 'سایر';
  static const List<String> payMethods = [
    Pay.pos,
    Pay.cash,
    Pay.chequeMethod,
    Pay.transfer,
    Pay.etc,
  ];
}

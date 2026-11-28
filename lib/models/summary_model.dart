
import 'package:drift/drift.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/models/person_model.dart';

class Summary {
  String personUuid;
  int totalSell;
  int totalDiscount;
  int sellCount;
  DateTime? lastSell;
  int notDeliveredWeight;
  int notDeliveredAmount;
  int totalReceive;
  DateTime? lastReceiveDate;
  int lastReceiveAmount;
  int receiveChequeCount;
  int totalReceiveCheque;
  int totalBuy;
  DateTime? lastBuy;
  int totalPay;
  DateTime? lastPayDate;
  int lastPayAmount;
  int payChequeCount;
  int totalPayCheque;
  int remain;

  Person? person;

  Summary({
    required this.personUuid,
    this.totalSell = 0,
    this.totalDiscount = 0,
    this.sellCount = 0,
    this.lastSell,
    this.notDeliveredWeight = 0,
    this.notDeliveredAmount = 0,
    this.totalReceive = 0,
    this.lastReceiveDate,
    this.lastReceiveAmount = 0,
    this.receiveChequeCount = 0,
    this.totalReceiveCheque = 0,
    this.totalBuy = 0,
    this.lastBuy,
    this.totalPay = 0,
    this.lastPayDate,
    this.lastPayAmount = 0,
    this.payChequeCount = 0,
    this.totalPayCheque = 0,
    this.remain = 0,
  });

  //<editor-fold desc="توابع کمکی">

  static Summary fromData(SummaryData data) {
    return Summary(
      personUuid: data.personUuid,
      totalSell: data.totalSell,
      totalDiscount: data.totalDiscount,
      sellCount: data.sellCount,
      lastSell: data.lastSell,
      notDeliveredWeight: data.notDeliveredWeight,
      notDeliveredAmount: data.notDeliveredAmount,
      totalReceive: data.totalReceive,
      lastReceiveDate: data.lastReceiveDate,
      lastReceiveAmount: data.lastReceiveAmount,
      receiveChequeCount: data.receiveChequeCount,
      totalReceiveCheque: data.totalReceiveCheque,
      totalBuy: data.totalBuy,
      lastBuy: data.lastBuy,
      totalPay: data.totalPay,
      lastPayDate: data.lastPayDate,
      lastPayAmount: data.lastPayAmount,
      payChequeCount: data.payChequeCount,
      totalPayCheque: data.totalPayCheque,
      remain: data.remain,
    );
  }

  static Summary fromCompanion(SummaryCompanion c) {
    return Summary(
      personUuid: c.personUuid.value,
      totalSell: c.totalSell.value,
      totalDiscount: c.totalDiscount.value,
      sellCount: c.sellCount.value,
      lastSell: c.lastSell.value,
      notDeliveredWeight: c.notDeliveredWeight.value,
      notDeliveredAmount: c.notDeliveredAmount.value,
      totalReceive: c.totalReceive.value,
      lastReceiveDate: c.lastReceiveDate.value,
      lastReceiveAmount: c.lastReceiveAmount.value,
      receiveChequeCount: c.receiveChequeCount.value,
      totalReceiveCheque: c.totalReceiveCheque.value,
      totalBuy: c.totalBuy.value,
      lastBuy: c.lastBuy.value,
      totalPay: c.totalPay.value,
      lastPayDate: c.lastPayDate.value,
      lastPayAmount: c.lastPayAmount.value,
      payChequeCount: c.payChequeCount.value,
      totalPayCheque: c.totalPayCheque.value,
      remain: c.remain.value,
    );
  }

  static SummaryCompanion toCompanion(Summary m) {
    return SummaryCompanion.insert(
      personUuid: m.personUuid,
      totalSell: Value(m.totalSell),
      totalDiscount: Value(m.totalDiscount),
      sellCount: Value(m.sellCount),
      lastSell: Value(m.lastSell),
      notDeliveredWeight: Value(m.notDeliveredWeight),
      notDeliveredAmount: Value(m.notDeliveredAmount),
      totalReceive: Value(m.totalReceive),
      lastReceiveDate: Value(m.lastReceiveDate),
      lastReceiveAmount: Value(m.lastReceiveAmount),
      receiveChequeCount:Value(m.receiveChequeCount),
      totalReceiveCheque:Value(m.totalReceiveCheque),
      totalBuy: Value(m.totalBuy),
      lastBuy: Value(m.lastBuy),
      totalPay: Value(m.totalPay),
      lastPayDate: Value(m.lastPayDate),
      lastPayAmount:  Value(m.lastPayAmount),
      payChequeCount: Value(m.payChequeCount),
      totalPayCheque: Value(m.totalPayCheque),
      remain: Value(m.remain),
    );
  }

//</editor-fold>
}


import 'package:drift/drift.dart';
import 'package:khesht/local/database.dart';

class MonthlyReport {
  int month;
  int year;
  int totalSell;
  int totalSellAmount;
  int totalDiscount;
  int sellCount;
  int customerCount;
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
  int benefit;
  int sumDebts;
  int sumCredits;
  int bankBalance;
  DateTime? bankBalanceDate;
  DateTime updatedAt;
  int previewsStatus=0;

  int get totalRemain=>
      sumCredits+totalReceiveCheque+bankBalance //جمع طلبکاری ها
      -sumDebts-totalPayCheque-notDeliveredAmount;// جمع بدهکاری ها

  MonthlyReport({
    required this.month,
    required this.year,
    this.totalSell = 0,
    this.totalSellAmount = 0,
    this.totalDiscount = 0,
    this.sellCount = 0,
    this.customerCount = 0,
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
    this.benefit = 0,
    this.sumDebts = 0,
    this.sumCredits = 0,
    this.bankBalance = 0,
    this.bankBalanceDate,
    DateTime? updatedAt,
  }):updatedAt=updatedAt??DateTime.now();

  //<editor-fold desc="توابع کمکی">

  static MonthlyReport fromData(MonthlyReportData data) {
    return MonthlyReport(
      month: data.month,
      year: data.year,
      totalSell: data.totalSell,
      totalSellAmount: data.totalSellAmount,
      totalDiscount: data.totalDiscount,
      sellCount: data.sellCount,
      customerCount: data.customerCount,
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
      benefit: data.benefit,
      sumDebts: data.sumDebts,
      sumCredits: data.sumCredits,
      bankBalance: data.bankBalance,
      bankBalanceDate: data.bankBalanceDate,
      updatedAt: data.updatedAt,
    );
  }

  static MonthlyReport fromCompanion(MonthlyReportCompanion c) {
    return MonthlyReport(
      year: c.year.value,
      month: c.month.value,
      totalSell: c.totalSell.value,
      totalSellAmount: c.totalSellAmount.value,
      totalDiscount: c.totalDiscount.value,
      sellCount: c.sellCount.value,
      customerCount: c.customerCount.value,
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
      benefit: c.benefit.value,
      sumDebts: c.sumDebts.value,
      sumCredits: c.sumCredits.value,
      bankBalance: c.bankBalance.value,
      bankBalanceDate: c.bankBalanceDate.value,
    );
  }

  static MonthlyReportCompanion toCompanion(MonthlyReport m) {
    return MonthlyReportCompanion.insert(
      year: Value(m.year),
      month: Value(m.month),
      totalSell: Value(m.totalSell),
      totalSellAmount: Value(m.totalSellAmount),
      totalDiscount: Value(m.totalDiscount),
      sellCount: Value(m.sellCount),
      customerCount: Value(m.customerCount),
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
      benefit: Value(m.benefit),
      sumDebts: Value(m.sumDebts),
      sumCredits: Value(m.sumCredits),
      bankBalance: Value(m.bankBalance),
      bankBalanceDate: Value(m.bankBalanceDate),
      updatedAt: Value(m.updatedAt),
    );
  }

//</editor-fold>
}

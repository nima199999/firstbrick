import 'package:drift/drift.dart';

class MonthlyReport extends Table {

  IntColumn get month => integer().withDefault(const Constant(0))();
  IntColumn get year => integer().withDefault(const Constant(0))();

  // فروش
  IntColumn get totalSell => integer().withDefault(const Constant(0))();
  IntColumn get totalSellAmount => integer().withDefault(const Constant(0))();
  IntColumn get totalDiscount => integer().withDefault(const Constant(0))();
  IntColumn get sellCount => integer().withDefault(const Constant(0))();
  IntColumn get customerCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastSell => dateTime().nullable()();

  // بار ارسال نشده
  IntColumn get notDeliveredWeight => integer().withDefault(const Constant(0))();
  IntColumn get notDeliveredAmount => integer().withDefault(const Constant(0))();

  // دریافتی‌ها
  IntColumn get totalReceive => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastReceiveDate => dateTime().nullable()();
  IntColumn get lastReceiveAmount => integer().withDefault(const Constant(0))();
  IntColumn get receiveChequeCount => integer().withDefault(const Constant(0))();
  IntColumn get totalReceiveCheque => integer().withDefault(const Constant(0))();

  // خرید
  IntColumn get totalBuy => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastBuy => dateTime().nullable()();

  // پرداختی‌ها
  IntColumn get totalPay => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastPayDate => dateTime().nullable()();
  IntColumn get lastPayAmount => integer().withDefault(const Constant(0))();
  IntColumn get payChequeCount => integer().withDefault(const Constant(0))();
  IntColumn get totalPayCheque => integer().withDefault(const Constant(0))();

  //مجموع
  IntColumn get benefit => integer().withDefault(const Constant(0))();
  IntColumn get sumDebts => integer().withDefault(const Constant(0))();
  IntColumn get sumCredits => integer().withDefault(const Constant(0))();
  IntColumn get bankBalance => integer().withDefault(const Constant(0))();
  DateTimeColumn get bankBalanceDate => dateTime().nullable()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {month,year};
}

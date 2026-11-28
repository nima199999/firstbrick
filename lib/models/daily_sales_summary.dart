import 'package:khesht/models/submit_detail_model.dart';
import 'package:khesht/models/ware_model.dart';

class DailyPurchasePriceLine {
  final String key;
  final Ware ware;
  final String? colorName;
  double quantity;
  final List<SubmitDetail> deliveredSupplierDetails;
  final List<SubmitDetail> priceDetails;
  final String colorUuid;

  DailyPurchasePriceLine({
    required this.key,
    required this.ware,
    required this.colorName,
    required this.quantity,
    required this.deliveredSupplierDetails,
    required this.priceDetails,
    required this.colorUuid,
  });

  int get purchasePrice => ware.buyPrice ?? 0;
}

class DailySalesSummary {
  final int sales;
  final int discount;
  final int invoiceCount;
  final int purchaseCost;
  final List<DailyPurchasePriceLine> purchaseLines;

  const DailySalesSummary({
    required this.sales,
    required this.discount,
    required this.invoiceCount,
    required this.purchaseCost,
    required this.purchaseLines,
  });

  int get profit => sales - discount - purchaseCost;
}

class DailySalesDay {
  final DateTime date;
  final int sales;
  final int discount;
  final int profit;
  final List<DailySalesCustomer> customers;

  const DailySalesDay({
    required this.date,
    required this.sales,
    required this.discount,
    required this.profit,
    this.customers = const [],
  });
}

class DailySalesCustomer {
  final String uuid;
  final String name;
  final int sales;
  final int profit;

  const DailySalesCustomer({
    required this.uuid,
    required this.name,
    required this.sales,
    required this.profit,
  });
}

class DailySalesComparison {
  final int currentSales;
  final int previousSales;
  final int currentProfit;
  final int previousProfit;

  int get salesDifference => currentSales - previousSales;
  int get profitDifference => currentProfit - previousProfit;

  const DailySalesComparison({
    required this.currentSales,
    required this.previousSales,
    required this.currentProfit,
    required this.previousProfit,
  });
}

class MonthlySalesSummary {
  final int sales;
  final int invoiceCount;

  const MonthlySalesSummary({required this.sales, required this.invoiceCount});
}

/// One invoice row shown when a month is expanded on the report dashboard.
class MonthlyInvoiceSummary {
  final int? invoiceId;
  final String? invoiceUuid;
  final String customerName;
  final int sales;
  final int profit;

  const MonthlyInvoiceSummary({
    required this.invoiceId,
    this.invoiceUuid,
    required this.customerName,
    required this.sales,
    required this.profit,
  });
}

class CustomerPeriodSummary {
  final String title;
  final int sales;
  final int newCustomers;
  final int profit;
  final List<DailySalesCustomer> customers;

  const CustomerPeriodSummary({
    required this.title,
    required this.sales,
    required this.newCustomers,
    required this.profit,
    this.customers = const [],
  });
}

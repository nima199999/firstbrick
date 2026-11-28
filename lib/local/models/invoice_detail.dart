import 'package:drift/drift.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/local/models/submit_detail.dart';
import 'package:khesht/local/models/ware.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:khesht/local/tables/person_table.dart';


class InvoiceDetailModel {

  final InvoiceDetailData invoiceDetail;
  final WareModel ware;
  final ColorData? color;

  InvoiceDetailModel({required this.invoiceDetail, required this.ware, required this.color});
}

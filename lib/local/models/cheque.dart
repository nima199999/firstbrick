import 'package:drift/drift.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/local/models/invoice_detail.dart';
import 'package:khesht/local/models/pay.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:khesht/local/tables/person_table.dart';


class ChequeModel {
  final ChequeData cheque;
  final List<PayModel>? pays;

  ChequeModel({required this.cheque, this.pays});
}
import 'package:drift/drift.dart';
import 'package:khesht/local/database.dart';
import 'package:khesht/local/models/invoice_detail.dart';
import 'package:khesht/utils/sync_status.dart';
import 'package:khesht/local/tables/person_table.dart';


class PayModel {
  final PayData pay;
  final ChequeData? cheque;
  final PersonData? person;

  PayModel({required this.pay, this.cheque, this.person});
}
import 'package:khesht/local/database.dart';
import 'package:khesht/local/models/invoice_detail.dart';
import 'package:khesht/local/models/submit.dart';


class InvoiceModel {

  final InvoiceData invoice;
  final List<InvoiceDetailModel> details;
  final List<SubmitModel> submits;
  final PersonData? customer;

  InvoiceModel({required this.invoice, required this.details,this.submits=const[],this.customer});
}
import 'package:khesht/local/database.dart';
import 'package:khesht/local/models/invoice.dart';
import 'package:khesht/local/models/submit_detail.dart';


class SubmitModel {

  final SubmitData? submit;
  final PersonData? driver;
  final AddressData? address;
  List<SubmitDetailModel>? details;
  List<MessageData>? messages;
  InvoiceModel? invoice;

  SubmitModel({required this.submit,this.driver,this.details,this.messages,this.address,this.invoice});
}
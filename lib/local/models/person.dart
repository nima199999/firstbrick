import 'package:khesht/local/database.dart';
import 'package:khesht/local/models/invoice.dart';


class PersonModel {

  final PersonData? person;
  final SummaryData? summary;
  final List<InvoiceModel> invoices;
  final List<PhoneData> phones;
  final List<AddressData> addresses;
  PersonModel({this.invoices=const[],this.phones=const[],this.addresses=const[], this.person, this.summary});
}
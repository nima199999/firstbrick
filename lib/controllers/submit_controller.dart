import 'package:get/get.dart';
import 'package:khesht/models/invoice_detail_model.dart';
import 'package:khesht/models/submit_model.dart';
import 'package:khesht/repositories/submit_repository.dart';

class SubmitController extends GetxController {
  final SubmitRepository _submitRepository;
  Rx<Submit> selectedSubmit=Submit().obs;
  Rx<InvoiceDetail> selectedInvoiceDetail=InvoiceDetail().obs;
  List<InvoiceDetail>  details=[];
  SubmitController(this._submitRepository);



  selectInvoiceDetail(InvoiceDetail detail) {
    selectedInvoiceDetail.value=detail;
  }



}
